// The remote host: a tiny http server that serves the phone remote page and a
// websocket that carries pairing, gestures and actions. The main process is the
// authority over pairing and ordering; the editor window applies what survives.
const http = require("node:http");
const os = require("node:os");
const fs = require("node:fs/promises");
const path = require("node:path");
const { WebSocketServer } = require("ws");
const QR = require("qrcode");
const { Sessions, Inbox, command } = require("./protocol.cjs");

const PAGE = path.join(__dirname, "remote.html");
const STATE_MS = 80;
const MAX_SOCKETS = 8;

function lan() {
  const found = [];
  for (const [name, rows] of Object.entries(os.networkInterfaces())) {
    for (const row of rows || []) {
      if (row.family !== "IPv4" || row.internal) continue;
      found.push({ name, address: row.address, private: /^(10\.|192\.168\.|172\.(1[6-9]|2\d|3[01])\.)/.test(row.address) });
    }
  }
  return found.sort((a, b) => b.private - a.private);
}

/**
 * @param {object} options
 * @param {() => string} options.name project label shown to the phone
 * @param {(cmd: object) => Promise<{rev?: number}>} options.apply hands an
 *   accepted command to the editor and resolves once it has been applied
 */
function createHost({ name, apply }) {
  const sessions = new Sessions();
  const inbox = new Inbox();
  const sockets = new Map();
  let server = null;
  let wss = null;
  let port = 0;
  let publish = 0;
  let latest = { rev: 0 };
  let qr = "";
  let error = "";

  function send(socket, message) {
    if (socket.readyState === 1) socket.send(JSON.stringify(message));
  }

  function broadcast(message) {
    for (const [socket, row] of sockets) if (row.approved) send(socket, message);
  }

  function devices() {
    return sessions.list().map((d) => {
      const row = [...sockets.values()].find((r) => r.device && r.device.id === d.id);
      return { ...d, online: !!row };
    });
  }

  function summary() {
    return {
      running: !!server,
      port,
      qr,
      expiresAt: sessions.pending ? sessions.pending.expiresAt : 0,
      waiting: [...sessions.waiting.values()],
      devices: devices(),
      controller: sessions.controller,
      claiming: sessions.claiming,
      error,
    };
  }

  async function snapshot(state) {
    latest = state;
    broadcast({ t: "state", state });
  }

  function setState(state) {
    latest = state;
    if (!publish) {
      publish = setTimeout(() => {
        publish = 0;
        broadcast({ t: "state", state: latest });
      }, STATE_MS);
    }
  }

  async function pair() {
    if (!server) throw new Error("The remote host is not running");
    const issued = sessions.pair();
    const address = lan()[0];
    if (!address) throw new Error("No local network address");
    const url = `http://${address.address}:${port}/remote?token=${issued.token}`;
    qr = await QR.toDataURL(url, { margin: 1, width: 512 });
    broadcast({ t: "pairing", waiting: [], expiresAt: issued.expiresAt });
    return { url, address: address.address, code: issued.code, expiresAt: issued.expiresAt, qr };
  }

  function handle(socket, raw) {
    const row = sockets.get(socket);
    if (!row) return;
    const message = command(raw);
    if (!message) return send(socket, { t: "error", reason: "unreadable" });

    if (message.t === "hello") {
      if (row.approved) return;
      const device = row.device || sessions.redeem(message.token);
      if (!device) return send(socket, { t: "rejected", reason: "expired" });
      row.device = device;
      row.approved = false;
      send(socket, { t: "waiting", code: device.code, name: name() });
      return;
    }

    if (!row.approved) return send(socket, { t: "error", reason: "unapproved" });

    if (message.t === "claim") {
      const deviceID = row.device && row.device.id;
      if (!sessions.claim(deviceID)) return send(socket, { t: "claimed", granted: false });
      for (const [peer, other] of sockets) {
        if (other.approved && sessions.controls(other.device && other.device.id))
          send(peer, { t: "claimed", granted: false, pending: true });
      }
      return send(socket, { t: "claimed", granted: false, pending: true });
    }

    // A watching phone still gets acknowledgements, but its edits are held back
    // so two phones cannot quietly fight over the same corner.
    if (!sessions.controls(row.device && row.device.id))
      return send(socket, { t: "error", reason: "not-controller" });

    if (message.t === "gesture") {
      const verdict = inbox.gesture(message.gid, message.seq, message.ending);
      if (verdict !== "accept") return;
      void apply(message)
        .then((result) => send(socket, { t: "applied", gid: message.gid, seq: message.seq, rev: result?.rev ?? 0 }))
        .catch(() => send(socket, { t: "rejected", reason: "failed" }));
      return;
    }

    const done = inbox.action(message.aid);
    if (done !== null) return send(socket, { t: "applied", aid: message.aid, rev: done });
    void apply(message)
      .then((result) => {
        inbox.ack(message.aid, result?.rev ?? 0);
        send(socket, { t: "applied", aid: message.aid, rev: result?.rev ?? 0 });
      })
      .catch(() => send(socket, { t: "rejected", reason: "failed" }));
  }

  function approve(deviceID, label) {
    const device = sessions.approve(deviceID, label);
    if (!device) return false;
    for (const [socket, row] of sockets) {
      if (row.device && row.device.id === device.id) {
        row.approved = true;
        row.device = device;
        send(socket, { t: "control", driving: sessions.controls(device.id) });
        send(socket, { t: "welcome", device: { id: device.id, label: device.label }, name: name() });
        send(socket, { t: "state", state: latest });
      }
    }
    return true;
  }

  function revoke(deviceID) {
    if (!sessions.revoke(deviceID)) return false;
    for (const [socket, row] of sockets) {
      if (row.device && row.device.id === deviceID) {
        row.approved = false;
        row.device = null;
        send(socket, { t: "revoked" });
        socket.close();
      }
    }
    return true;
  }

  function transfer(deviceID) {
    if (!sessions.transfer(deviceID)) return false;
    for (const [socket, row] of sockets) {
      if (row.approved && row.device) send(socket, { t: "control", driving: sessions.controls(row.device.id) });
    }
    return true;
  }

  function denyClaim() {
    if (!sessions.denyClaim()) return false;
    for (const [socket, row] of sockets) {
      if (row.approved && row.device) send(socket, { t: "claimed", granted: false });
    }
    return true;
  }

  function approveCode(code) {
    const waiting = [...sessions.waiting.values()].find((w) => w.code === code);
    return waiting ? approve(waiting.id, waiting.label) : false;
  }

  async function start() {
    if (server) return summary();
    if (!lan().length) {
      error = "No local network address. Join a Wi-Fi or wired network and try again.";
      return summary();
    }
    error = "";
    const page = await fs.readFile(PAGE, "utf8");
    server = http.createServer((req, res) => {
      const url = new URL(req.url || "/", "http://localhost");
      if (url.pathname === "/remote") {
        res.writeHead(200, {
          "Content-Type": "text/html; charset=utf-8",
          "Cache-Control": "no-store",
          "Content-Security-Policy":
            "default-src 'none'; style-src 'unsafe-inline'; script-src 'unsafe-inline'; connect-src ws:; img-src data:",
        });
        return res.end(page);
      }
      if (url.pathname === "/health") {
        res.writeHead(200, { "Content-Type": "text/plain" });
        return res.end("ok");
      }
      res.writeHead(404).end();
    });
    wss = new WebSocketServer({ server, path: "/ws", maxPayload: 8192 });
    wss.on("connection", (socket) => {
      if (sockets.size >= MAX_SOCKETS) return socket.close(1013, "busy");
      sockets.set(socket, { device: null, approved: false });
      socket.on("message", (data) => handle(socket, data.toString()));
      socket.on("close", () => sockets.delete(socket));
      socket.on("error", () => sockets.delete(socket));
    });
    await new Promise((resolve, reject) => {
      server.once("error", reject);
      server.listen(0, "0.0.0.0", resolve);
    });
    port = server.address().port;
    await pair();
    return summary();
  }

  async function stop() {
    clearTimeout(publish);
    for (const socket of sockets.keys()) socket.close(1001, "stopped");
    sockets.clear();
    if (wss) wss.close();
    wss = null;
    if (server) await new Promise((resolve) => server.close(resolve));
    server = null;
    port = 0;
    qr = "";
    inbox.reset();
    return summary();
  }

  return {
    start, stop, pair, summary, snapshot, setState,
    approve, approveCode, revoke, transfer, denyClaim, devices,
  };
}

module.exports = { createHost, lan };
