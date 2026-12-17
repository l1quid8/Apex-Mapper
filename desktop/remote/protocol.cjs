// Pairing, sequence gating and action de-duplication for the phone remote.
// Pure on purpose: the rules can be tested without sockets, Electron or a
// browser, and the main process stays the only authority over them.
const crypto = require("node:crypto");

const TTL = 120_000;
const DEVICES = 4;
const ACTIONS = 256;
const GESTURES = 64;
const CODE = "23456789abcdefghjkmnpqrstuvwxyz";

function token() {
  return crypto.randomBytes(24).toString("base64url");
}

/** Six characters people can compare across the two screens. */
function code() {
  let out = "";
  for (let i = 0; i < 6; i++) out += CODE[crypto.randomInt(CODE.length)];
  return out.slice(0, 3) + "-" + out.slice(3);
}

const finite = (v) => typeof v === "number" && Number.isFinite(v);
const id = (v) => typeof v === "string" && v.length > 0 && v.length <= 64;
const ratio = (v) => finite(v) && v >= -1 && v <= 2;
const corner = (v) => Number.isInteger(v) && v >= -1 && v <= 3;

/** Which pairing codes exist, which were redeemed and which are approved. */
class Sessions {
  constructor({ now = Date.now, ttl = TTL, limit = DEVICES } = {}) {
    this.now = now;
    this.ttl = ttl;
    this.limit = limit;
    this.pending = null;
    this.waiting = new Map();
    this.devices = new Map();
    this.sequence = 0;
    // One active controller. Everyone else watches; the desk decides transfers.
    this.controller = null;
    this.claiming = null;
  }

  /** A new code replaces the last one, so only one is ever live. */
  pair() {
    const issued = {
      token: token(),
      code: code(),
      expiresAt: this.now() + this.ttl,
    };
    this.pending = issued;
    return issued;
  }

  live() {
    return !!this.pending && this.pending.expiresAt > this.now();
  }

  /** Single use: a second redeem of the same token fails. */
  redeem(raw) {
    if (typeof raw !== "string" || !this.live()) return null;
    if (this.pending.token !== raw) return null;
    this.pending = null;
    const waiting = {
      id: "d" + ++this.sequence,
      code: code(),
      label: "Phone",
    };
    this.waiting.set(waiting.id, waiting);
    return waiting;
  }

  approve(waitingID, label) {
    const waiting = this.waiting.get(waitingID);
    if (!waiting || this.devices.size >= this.limit) return null;
    this.waiting.delete(waitingID);
    const device = {
      id: waiting.id,
      code: waiting.code,
      label: typeof label === "string" && label.trim()
        ? label.trim().slice(0, 40)
        : waiting.label,
      since: this.now(),
    };
    this.devices.set(device.id, device);
    if (!this.controller) this.controller = device.id;
    return device;
  }

  reject(waitingID) {
    return this.waiting.delete(waitingID);
  }

  revoke(deviceID) {
    if (!this.devices.delete(deviceID)) return false;
    if (this.claiming === deviceID) this.claiming = null;
    // The desk keeps authority: nobody drives until it hands control on.
    if (this.controller === deviceID) this.controller = null;
    return true;
  }

  /** A paired device asks for control; the desk transfers or denies. */
  claim(deviceID) {
    if (!this.devices.has(deviceID) || deviceID === this.controller) return false;
    this.claiming = deviceID;
    return true;
  }

  transfer(deviceID) {
    if (!this.devices.has(deviceID)) return false;
    this.controller = deviceID;
    this.claiming = null;
    return true;
  }

  denyClaim() {
    const had = this.claiming;
    this.claiming = null;
    return !!had;
  }

  controls(deviceID) {
    return !!deviceID && this.controller === deviceID;
  }

  get(deviceID) {
    return this.devices.get(deviceID) || null;
  }

  list() {
    return [...this.devices.values()].map((d) => ({ ...d }));
  }

  summary() {
    return {
      live: this.live(),
      waiting: [...this.waiting.values()],
      devices: this.list(),
      controller: this.controller,
      claiming: this.claiming,
    };
  }
}

/**
 * Newest position wins: a gesture carries a monotonic `seq` and anything at or
 * below the last one seen is dropped. A completed gesture is remembered so a
 * replayed `end` cannot apply twice.
 */
class Inbox {
  constructor({ gestures = GESTURES, actions = ACTIONS } = {}) {
    this.gestures = gestures;
    this.actions = actions;
    this.open = new Map();
    this.done = new Set();
    this.doneOrder = [];
    this.acked = new Map();
    this.ackedOrder = [];
  }

  /** "accept", "stale" or "replay". */
  gesture(gid, seq, ending) {
    if (!id(gid) || !Number.isInteger(seq) || seq < 1) return "stale";
    if (this.done.has(gid)) return "replay";
    const last = this.open.get(gid) || 0;
    if (seq <= last) return "stale";
    this.open.set(gid, seq);
    if (this.open.size > this.gestures) {
      const oldest = this.open.keys().next().value;
      this.open.delete(oldest);
      this.done.add(oldest);
    }
    if (ending) {
      this.open.delete(gid);
      this.done.add(gid);
      this.doneOrder.push(gid);
      if (this.doneOrder.length > this.gestures) {
        this.done.delete(this.doneOrder.shift());
      }
    }
    return "accept";
  }

  /** The rev the action produced, or null when it was already applied. */
  action(aid) {
    if (!id(aid)) return undefined;
    return this.acked.has(aid) ? this.acked.get(aid) : null;
  }

  ack(aid, rev) {
    this.acked.set(aid, rev);
    this.ackedOrder.push(aid);
    if (this.ackedOrder.length > this.actions) {
      this.acked.delete(this.ackedOrder.shift());
    }
  }

  reset() {
    this.open.clear();
    this.done.clear();
    this.doneOrder = [];
  }
}

/**
 * Turns a raw message into a checked command. `null` means the message is
 * unusable; the host answers with an error rather than guessing.
 */
function command(raw) {
  let message = raw;
  if (typeof raw === "string") {
    if (raw.length > 4096) return null;
    try {
      message = JSON.parse(raw);
    } catch {
      return null;
    }
  }
  if (!message || typeof message !== "object") return null;
  const { t } = message;
  if (t === "hello") {
    return typeof message.token === "string" ? { t, token: message.token } : null;
  }
  if (t === "gesture") {
    const { gid, seq, kind, warpID, index, x, y, dx, dy, ending } = message;
    if (!id(gid) || !Number.isInteger(seq) || !id(warpID) || !corner(index)) return null;
    if (kind === "corner" && ratio(x) && ratio(y)) {
      return { t, gid, seq, kind, warpID, index, x, y, ending: !!ending };
    }
    if (kind === "nudge" && finite(dx) && finite(dy) && Math.abs(dx) < 5000 && Math.abs(dy) < 5000) {
      return { t, gid, seq, kind, warpID, index, dx, dy, ending: !!ending };
    }
    return null;
  }
  if (t === "claim") {
    return id(message.device) ? { t, device: message.device } : null;
  }
  if (t === "action") {
    const { aid, kind } = message;
    if (!id(aid) || typeof kind !== "string") return null;
    switch (kind) {
      case "select-warp":
      case "slot-select":
      case "recall-scene":
        return id(message.id) ? { t, aid, kind, id: message.id } : null;
      case "slot-opacity":
        return finite(message.value) && message.value >= 0 && message.value <= 1
          ? { t, aid, kind, index: message.index, value: message.value }
          : null;
      case "slot-visibility":
        return Number.isInteger(message.index) && message.index >= 0
          ? { t, aid, kind, index: message.index, on: !!message.on }
          : null;
      case "transport":
        return ["play", "pause", "restart", "seek"].includes(message.how)
          ? { t, aid, kind, how: message.how, ticks: Number.isInteger(message.ticks) ? message.ticks : 0 }
          : null;
      case "undo":
        return { t, aid, kind };
      default:
        return null;
    }
  }
  return null;
}

module.exports = { Sessions, Inbox, command, TTL, DEVICES };
