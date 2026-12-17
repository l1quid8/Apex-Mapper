"use strict";

const crypto = require("node:crypto");
const fs = require("node:fs");
const https = require("node:https");
const os = require("node:os");
const path = require("node:path");
const { WebSocketServer, WebSocket } = require("ws");
const { loadOrCreateIdentity } = require("./cert.cjs");

const DEFAULT_PORT = 45844;
const DEFAULT_PAIRING_TTL_MS = 120_000;
const DEFAULT_PENDING_TTL_MS = 120_000;
const DEFAULT_AUTH_TIMEOUT_MS = 120_000;
const MAX_UNAUTHENTICATED_SOCKETS = 16;
const DEFAULT_HEARTBEAT_INTERVAL_MS = 5_000;
const DEFAULT_LEASE_TIMEOUT_MS = 15_000;
const DEFAULT_RATE_LIMIT_MAX_FAILURES = 5;
const DEFAULT_RATE_LIMIT_WINDOW_MS = 60_000;
const MAX_CLIENT_PAYLOAD_BYTES = 256 * 1024;
const MAX_SNAPSHOT_BYTES = 8 * 1024 * 1024;
const MAX_SEEN_COMMANDS = 10_000;
const MAX_SESSION_ACKS = 512;

const ALLOWED_ACTIONS = new Set([
  "enable",
  "disable",
  "pair",
  "cancel",
  "approve",
  "deny",
  "transfer",
  "revoke",
]);

function defaultMachineName() {
  const raw = os.hostname() || "";
  const cleaned = raw
    .replace(/\.(local|lan|home|internal)$/i, "")
    .replace(/[\u0000-\u001f\u007f]/g, "")
    .trim();
  return cleaned.slice(0, 64) || "Apex Mapper";
}

function isVirtualInterface(name) {
  return /^(utun|awdl|llw|lo|docker|veth|br-|vmnet|vboxnet|tailscale|tun|tap|wg)/i.test(
    name,
  );
}

function scoreIpv4(name, address) {
  let score = isVirtualInterface(name) ? -100 : 0;
  if (/^(en0|en1|eth0|wlan0|wi-?fi|ethernet)/i.test(name)) score += 20;
  if (address.startsWith("192.168.")) score += 30;
  else if (address.startsWith("10.")) score += 25;
  else if (/^172\.(1[6-9]|2\d|3[0-1])\./.test(address)) score += 20;
  else if (address.startsWith("169.254.")) score -= 50;
  return score;
}

function detectLanAddresses() {
  const nets = os.networkInterfaces();
  const candidates = [];
  for (const [name, entries] of Object.entries(nets)) {
    if (!Array.isArray(entries)) continue;
    for (const entry of entries) {
      const family =
        typeof entry.family === "number"
          ? entry.family === 4
            ? "IPv4"
            : String(entry.family)
          : entry.family;
      if (family !== "IPv4" || entry.internal || !entry.address) continue;
      candidates.push({
        name,
        address: entry.address,
        score: scoreIpv4(name, entry.address),
      });
    }
  }
  candidates.sort((a, b) => b.score - a.score);
  return candidates.map((c) => c.address);
}

function sha256Hex(text) {
  return crypto.createHash("sha256").update(String(text), "utf8").digest("hex");
}

function timingSafeHexEqual(hexA, hexB) {
  if (
    typeof hexA !== "string" ||
    typeof hexB !== "string" ||
    hexA.length !== hexB.length
  ) {
    return false;
  }
  const bufA = Buffer.from(hexA, "utf8");
  const bufB = Buffer.from(hexB, "utf8");
  if (bufA.length !== bufB.length) return false;
  return crypto.timingSafeEqual(bufA, bufB);
}

function timingSafeStringEqual(a, b) {
  return timingSafeHexEqual(sha256Hex(a), sha256Hex(b));
}

function sanitizeDeviceName(name) {
  if (typeof name !== "string") return "";
  return name
    .replace(/[\u0000-\u001f\u007f]/g, "")
    .trim()
    .slice(0, 64);
}

function isPlainObject(value) {
  if (value === null || typeof value !== "object" || Array.isArray(value)) {
    return false;
  }
  const proto = Object.getPrototypeOf(value);
  return proto === Object.prototype || proto === null;
}

function safeSend(ws, payload) {
  if (!ws || ws.readyState !== WebSocket.OPEN) return false;
  try {
    ws.send(JSON.stringify(payload));
    return true;
  } catch {
    return false;
  }
}

function gracefulClose(ws, code = 1008) {
  if (!ws) return;
  try {
    if (
      ws.readyState === WebSocket.OPEN ||
      ws.readyState === WebSocket.CONNECTING
    ) {
      ws.close(code);
      const timer = setTimeout(() => {
        try {
          if (ws.readyState !== WebSocket.CLOSED) ws.terminate();
        } catch {}
      }, 1000);
      if (typeof timer.unref === "function") timer.unref();
    }
  } catch {
    try {
      ws.terminate();
    } catch {}
  }
}

function loadPersistedDevices(storageDir) {
  const filePath = path.join(storageDir, "devices.json");
  try {
    if (!fs.existsSync(filePath)) return { port: undefined, devices: [] };
    const parsed = JSON.parse(fs.readFileSync(filePath, "utf8"));
    const port =
      Number.isInteger(parsed?.port) &&
      parsed.port > 0 &&
      parsed.port <= 65535
        ? parsed.port
        : undefined;
    const devices = [];
    if (Array.isArray(parsed?.devices)) {
      for (const item of parsed.devices) {
        const cleanName = sanitizeDeviceName(item?.name);
        if (
          typeof item?.id === "string" &&
          item.id.length > 0 &&
          item.id.length <= 128 &&
          cleanName &&
          typeof item?.tokenHash === "string" &&
          /^[0-9a-f]{64}$/.test(item.tokenHash)
        ) {
          devices.push({
            id: item.id,
            name: cleanName,
            tokenHash: item.tokenHash,
            pairedAt: Number.isFinite(item.pairedAt) ? item.pairedAt : 0,
          });
        }
      }
    }
    return { port, devices };
  } catch {
    return { port: undefined, devices: [] };
  }
}

function savePersistedDevices(storageDir, port, devicesMap) {
  fs.mkdirSync(storageDir, { recursive: true, mode: 0o700 });
  const filePath = path.join(storageDir, "devices.json");
  const tmpPath = `${filePath}.${process.pid}.${Date.now()}.tmp`;
  const payload = {
    version: 1,
    ...(Number.isInteger(port) && port > 0 ? { port } : {}),
    devices: [...devicesMap.values()].map((d) => ({
      id: d.id,
      name: d.name,
      tokenHash: d.tokenHash,
      pairedAt: d.pairedAt,
    })),
  };
  fs.writeFileSync(tmpPath, JSON.stringify(payload, null, 2), {
    encoding: "utf8",
    mode: 0o600,
  });
  fs.renameSync(tmpPath, filePath);
}

function createRemoteHost(options = {}) {
  if (!options.storageDir || typeof options.storageDir !== "string") {
    throw new Error("storageDir is required");
  }
  const storageDir = options.storageDir;
  const now = typeof options.now === "function" ? options.now : () => Date.now();
  const hostName = sanitizeDeviceName(options.name) || defaultMachineName();
  const bindHost = options.bindHost || "0.0.0.0";
  const pairingTtlMs = options.pairingTtlMs ?? DEFAULT_PAIRING_TTL_MS;
  const pendingTtlMs = options.pendingTtlMs ?? DEFAULT_PENDING_TTL_MS;
  const authTimeoutMs = options.authTimeoutMs ?? DEFAULT_AUTH_TIMEOUT_MS;
  const heartbeatIntervalMs =
    options.heartbeatIntervalMs ?? DEFAULT_HEARTBEAT_INTERVAL_MS;
  const leaseTimeoutMs = options.leaseTimeoutMs ?? DEFAULT_LEASE_TIMEOUT_MS;
  const rateLimitMaxFailures =
    options.rateLimitMaxFailures ?? DEFAULT_RATE_LIMIT_MAX_FAILURES;
  const rateLimitWindowMs =
    options.rateLimitWindowMs ?? DEFAULT_RATE_LIMIT_WINDOW_MS;

  const lanIps = detectLanAddresses();
  const identity = loadOrCreateIdentity(storageDir, {
    commonName: hostName,
    hosts: options.host ? [options.host, ...lanIps] : lanIps,
  });

  const persisted = loadPersistedDevices(storageDir);
  let preferredPort =
    options.port !== undefined
      ? options.port
      : persisted.port ?? DEFAULT_PORT;
  const persistAssignedPort = options.port === undefined;

  const pairedDevices = new Map();
  for (const dev of persisted.devices) {
    pairedDevices.set(dev.id, dev);
  }

  let httpsServer = null;
  let wss = null;
  let enabled = false;
  let boundPort = 0;
  let lastError = "";

  let activePairing = null; // { code, expiresAt, qr, timer, failures }
  let lastConsumedOrExpiredCode = "";
  let hadExpiredPairingWindow = false;
  let activePending = null; // { kind: "pair"|"control", id, name, ws?, timer }

  // Map<deviceId, Session>
  const sessions = new Map();
  const unauthenticatedSockets = new Set();
  let controllingId = null;
  let latestSnapshot = null;
  let heartbeatTimer = null;

  // Map<commandId, { deviceId, session }>
  const inFlightCommands = new Map();
  // Bounded insertion-ordered Map<commandId, session> of command IDs accepted across sockets
  const seenCommandSessions = new Map();

  // Map<ipKey, number[]> timestamps of recent auth failures
  const failuresByIp = new Map();

  const statusListeners = new Set();
  const commandListeners = new Set();

  function resolveAdvertisedAddress() {
    if (!enabled || !boundPort) return "";
    const ip =
      options.host ||
      detectLanAddresses()[0] ||
      "127.0.0.1";
    return `${ip}:${boundPort}`;
  }

  function refreshPairingIfExpired(emit = false) {
    if (activePairing && now() >= activePairing.expiresAt) {
      if (activePairing.timer) clearTimeout(activePairing.timer);
      lastConsumedOrExpiredCode = activePairing.code;
      hadExpiredPairingWindow = true;
      activePairing = null;
      if (emit) emitStatus();
    }
  }

  function buildStatus() {
    refreshPairingIfExpired(false);
    const address = resolveAdvertisedAddress();
    const devices = [...pairedDevices.values()].map((dev) => {
      const sess = sessions.get(dev.id);
      const online = Boolean(sess);
      const controlling = online && controllingId === dev.id;
      const item = {
        id: dev.id,
        name: dev.name,
        online,
        controlling,
      };
      if (online && typeof sess.ping === "number") {
        item.ping = sess.ping;
      }
      return item;
    });

    const out = {
      enabled,
      name: hostName,
      address,
      fingerprint: identity.fingerprint,
      devices,
    };
    if (activePairing) {
      out.pairing = {
        qr: activePairing.qr,
        code: activePairing.code,
        expiresAt: activePairing.expiresAt,
      };
    }
    if (activePending) {
      out.pending = {
        id: activePending.id,
        name: activePending.name,
      };
    }
    if (lastError) {
      out.error = lastError;
    }
    return out;
  }

  function emitStatus() {
    const snapshot = buildStatus();
    for (const listener of statusListeners) {
      try {
        listener(snapshot);
      } catch {}
    }
  }

  function emitCommand(event) {
    for (const listener of commandListeners) {
      try {
        listener(event);
      } catch {}
    }
  }

  function emitSyntheticCancel() {
    emitCommand({
      id: `cancel-${crypto.randomUUID()}`,
      command: { type: "cancel" },
    });
  }

  function invalidateInFlightForDevice(deviceId) {
    for (const [cmdId, entry] of inFlightCommands.entries()) {
      if (entry.deviceId === deviceId) {
        inFlightCommands.delete(cmdId);
      }
    }
  }

  function rememberCommandSession(cmdId, session) {
    if (!seenCommandSessions.has(cmdId)) {
      seenCommandSessions.set(cmdId, session);
      if (seenCommandSessions.size > MAX_SEEN_COMMANDS) {
        const oldest = seenCommandSessions.keys().next().value;
        if (oldest !== undefined) seenCommandSessions.delete(oldest);
      }
    }
  }

  function rememberGestureStep(session, cmdId, seq, isFinal) {
    session.sequencedGestures.set(cmdId, {
      lastSeq: seq,
      finalSeen: Boolean(isFinal),
    });
    if (session.sequencedGestures.size > MAX_SESSION_ACKS) {
      const oldest = session.sequencedGestures.keys().next().value;
      if (oldest !== undefined) session.sequencedGestures.delete(oldest);
    }
  }

  function cancelOpenGestures(session) {
    if (!session) return;
    for (const gesture of session.sequencedGestures.values()) {
      gesture.finalSeen = true;
    }
  }

  function rememberSessionAck(session, cmdId, ackPayload) {
    session.completedAcks.set(cmdId, ackPayload);
    if (session.completedAcks.size > MAX_SESSION_ACKS) {
      const oldest = session.completedAcks.keys().next().value;
      if (oldest !== undefined) session.completedAcks.delete(oldest);
    }
  }

  function persistDevices() {
    savePersistedDevices(
      storageDir,
      persistAssignedPort ? boundPort || preferredPort : persisted.port,
      pairedDevices,
    );
  }

  function ipKey(req) {
    return String(req?.socket?.remoteAddress || "unknown");
  }

  function isRateLimited(ip) {
    const cutoff = now() - rateLimitWindowMs;
    const list = failuresByIp.get(ip);
    if (!list) return false;
    const recent = list.filter((t) => t > cutoff);
    if (recent.length === 0) {
      failuresByIp.delete(ip);
      return false;
    }
    failuresByIp.set(ip, recent);
    return recent.length >= rateLimitMaxFailures;
  }

  function recordAuthFailure(ip) {
    const cutoff = now() - rateLimitWindowMs;
    const list = (failuresByIp.get(ip) || []).filter((t) => t > cutoff);
    list.push(now());
    failuresByIp.set(ip, list);
  }

  function clearPairing() {
    if (activePairing) {
      if (activePairing.timer) clearTimeout(activePairing.timer);
      activePairing = null;
    }
  }

  function clearPending(reasonError) {
    if (!activePending) return;
    const current = activePending;
    activePending = null;
    if (current.timer) clearTimeout(current.timer);
    if (current.kind === "pair" && current.ws) {
      if (reasonError) {
        safeSend(current.ws, { type: "error", error: reasonError });
      }
      gracefulClose(current.ws, 1008);
    } else if (current.kind === "control" && reasonError) {
      const sess = sessions.get(current.id);
      if (sess) {
        safeSend(sess.ws, { type: "error", error: reasonError });
      }
    }
  }

  function sendRoleAndArmSnapshot(session, controlling) {
    session.controlArmed = false;
    session.roleSent = true;
    safeSend(session.ws, { type: "role", controlling });
    if (latestSnapshot !== null) {
      const sent = safeSend(session.ws, {
        type: "snapshot",
        snapshot: latestSnapshot,
      });
      if (controlling && sent) {
        session.controlArmed = true;
      }
    }
  }

  function attachAuthenticatedSession(deviceId, ws, ip) {
    const existing = sessions.get(deviceId);
    const wasControlling = controllingId === deviceId;
    if (existing) {
      sessions.delete(deviceId);
      existing.replaced = true;
      if (wasControlling) {
        invalidateInFlightForDevice(deviceId);
        emitSyntheticCancel();
      }
      gracefulClose(existing.ws, 1000);
    }

    const session = {
      deviceId,
      ws,
      ip,
      lastSeenAt: now(),
      pingSentAt: 0,
      ping: undefined,
      roleSent: false,
      controlArmed: false,
      replaced: false,
      revoked: false,
      completedAcks: new Map(),
      sequencedGestures: new Map(),
    };
    sessions.set(deviceId, session);

    let controlling = false;
    if (controllingId === null || controllingId === deviceId) {
      controllingId = deviceId;
      controlling = true;
    }

    sendRoleAndArmSnapshot(session, controlling);
    return session;
  }

  function handleSessionDisconnect(session) {
    if (session.replaced) return;
    const current = sessions.get(session.deviceId);
    if (current !== session) return;
    sessions.delete(session.deviceId);

    if (
      activePending &&
      activePending.kind === "control" &&
      activePending.id === session.deviceId
    ) {
      if (activePending.timer) clearTimeout(activePending.timer);
      activePending = null;
    }

    const wasOwner = controllingId === session.deviceId;
    invalidateInFlightForDevice(session.deviceId);
    if (wasOwner) {
      controllingId = null;
      emitSyntheticCancel();
    }
    emitStatus();
  }

  function transferControl(targetDeviceId) {
    const nextSession = sessions.get(targetDeviceId);
    if (!nextSession || !pairedDevices.has(targetDeviceId)) return false;

    if (controllingId === targetDeviceId) {
      if (!nextSession.controlArmed && latestSnapshot !== null) {
        sendRoleAndArmSnapshot(nextSession, true);
      }
      return true;
    }

    const prevOwnerId = controllingId;
    controllingId = targetDeviceId;

    if (prevOwnerId) {
      invalidateInFlightForDevice(prevOwnerId);
      emitSyntheticCancel();
      const prevSession = sessions.get(prevOwnerId);
      if (prevSession) {
        prevSession.controlArmed = false;
        cancelOpenGestures(prevSession);
        safeSend(prevSession.ws, { type: "role", controlling: false });
      }
    }

    sendRoleAndArmSnapshot(nextSession, true);
    return true;
  }

  function handleClientMessage(ws, ip, state, rawData) {
    let msg;
    try {
      const text =
        typeof rawData === "string" ? rawData : rawData.toString("utf8");
      msg = JSON.parse(text);
    } catch {
      safeSend(ws, { type: "error", error: "invalid" });
      if (!state.session) gracefulClose(ws, 1008);
      return;
    }

    if (!isPlainObject(msg) || typeof msg.type !== "string") {
      safeSend(ws, { type: "error", error: "invalid" });
      if (!state.session) gracefulClose(ws, 1008);
      return;
    }

    if (state.session) {
      state.session.lastSeenAt = now();
    }

    if (msg.type === "ping") {
      safeSend(ws, { type: "pong", time: msg.time });
      return;
    }

    // Unauthenticated phase: only "pair" or "resume" allowed.
    if (!state.session) {
      if (state.pendingPair) {
        safeSend(ws, { type: "error", error: "busy" });
        return;
      }

      if (isRateLimited(ip)) {
        safeSend(ws, { type: "error", error: "busy" });
        gracefulClose(ws, 1008);
        return;
      }

      if (msg.type === "pair") {
        const cleanName = sanitizeDeviceName(msg.name);
        const code = typeof msg.code === "string" ? msg.code.trim() : "";
        if (!cleanName || !/^\d{6}$/.test(code)) {
          recordAuthFailure(ip);
          safeSend(ws, { type: "error", error: "invalid" });
          gracefulClose(ws, 1008);
          return;
        }

        if (activePending && activePending.kind === "pair") {
          safeSend(ws, { type: "error", error: "busy" });
          gracefulClose(ws, 1008);
          return;
        }

        refreshPairingIfExpired(true);

        if (!activePairing) {
          if (
            (lastConsumedOrExpiredCode &&
              timingSafeStringEqual(code, lastConsumedOrExpiredCode)) ||
            hadExpiredPairingWindow
          ) {
            safeSend(ws, { type: "error", error: "expired" });
          } else {
            recordAuthFailure(ip);
            safeSend(ws, { type: "error", error: "invalid" });
          }
          gracefulClose(ws, 1008);
          return;
        }

        if (!timingSafeStringEqual(code, activePairing.code)) {
          recordAuthFailure(ip);
          activePairing.failures += 1;
          if (activePairing.failures >= rateLimitMaxFailures) {
            lastConsumedOrExpiredCode = activePairing.code;
            clearPairing();
            emitStatus();
          }
          safeSend(ws, { type: "error", error: "invalid" });
          gracefulClose(ws, 1008);
          return;
        }

        // Valid single-use code: consume immediately!
        lastConsumedOrExpiredCode = activePairing.code;
        hadExpiredPairingWindow = false;
        clearPairing();
        if (state.authTimer) {
          clearTimeout(state.authTimer);
          state.authTimer = null;
        }
        unauthenticatedSockets.delete(ws);

        // If a watching device had a pending control transfer prompt, pairing takes precedence or wait:
        if (activePending && activePending.kind === "control") {
          clearPending("busy");
        }

        const pendingId = crypto.randomUUID();
        state.pendingPair = true;
        state.pendingId = pendingId;
        const pendingTimer = setTimeout(() => {
          if (activePending && activePending.id === pendingId) {
            clearPending("expired");
            emitStatus();
          }
        }, pendingTtlMs);
        if (typeof pendingTimer.unref === "function") pendingTimer.unref();

        activePending = {
          kind: "pair",
          id: pendingId,
          name: cleanName,
          ws,
          ip,
          state,
          timer: pendingTimer,
        };

        safeSend(ws, { type: "pending" });
        emitStatus();
        return;
      }

      if (msg.type === "resume") {
        const id = typeof msg.id === "string" ? msg.id : "";
        const token = typeof msg.token === "string" ? msg.token : "";
        if (!id || id.length > 128 || !token || token.length > 256) {
          recordAuthFailure(ip);
          safeSend(ws, { type: "error", error: "invalid" });
          gracefulClose(ws, 1008);
          return;
        }

        const device = pairedDevices.get(id);
        if (!device) {
          recordAuthFailure(ip);
          safeSend(ws, { type: "error", error: "revoked" });
          gracefulClose(ws, 1008);
          return;
        }

        const candidateHash = sha256Hex(token);
        if (!timingSafeHexEqual(candidateHash, device.tokenHash)) {
          recordAuthFailure(ip);
          safeSend(ws, { type: "error", error: "invalid" });
          gracefulClose(ws, 1008);
          return;
        }

        if (state.authTimer) {
          clearTimeout(state.authTimer);
          state.authTimer = null;
        }
        unauthenticatedSockets.delete(ws);
        state.session = attachAuthenticatedSession(device.id, ws, ip);
        emitStatus();
        return;
      }

      safeSend(ws, { type: "error", error: "invalid" });
      gracefulClose(ws, 1008);
      return;
    }

    // Authenticated phase
    const session = state.session;
    if (sessions.get(session.deviceId) !== session) {
      return;
    }

    if (msg.type === "control") {
      if (controllingId === session.deviceId) {
        sendRoleAndArmSnapshot(session, true);
        return;
      }
      if (activePending) {
        if (
          activePending.kind === "control" &&
          activePending.id === session.deviceId
        ) {
          return;
        }
        safeSend(ws, { type: "error", error: "busy" });
        return;
      }
      const device = pairedDevices.get(session.deviceId);
      if (!device) {
        safeSend(ws, { type: "error", error: "revoked" });
        gracefulClose(ws, 1008);
        return;
      }
      const pendingTimer = setTimeout(() => {
        if (activePending && activePending.id === device.id) {
          clearPending("expired");
          emitStatus();
        }
      }, pendingTtlMs);
      if (typeof pendingTimer.unref === "function") pendingTimer.unref();

      activePending = {
        kind: "control",
        id: device.id,
        name: device.name,
        timer: pendingTimer,
      };
      emitStatus();
      return;
    }

    if (msg.type === "command") {
      const cmdId = typeof msg.id === "string" ? msg.id : "";
      if (!cmdId || cmdId.length > 128 || !isPlainObject(msg.command)) {
        safeSend(ws, { type: "error", error: "invalid" });
        return;
      }

      // Cross-socket replay rejection: never replay command IDs across sockets!
      const originSession = seenCommandSessions.get(cmdId);
      if (originSession && originSession !== session) {
        safeSend(ws, {
          type: "ack",
          id: cmdId,
          ok: false,
          error: "expired",
        });
        return;
      }

      const hasSeq =
        typeof msg.command.seq === "number" &&
        Number.isInteger(msg.command.seq) &&
        msg.command.seq >= 0;

      if (hasSeq) {
        const gesture = session.sequencedGestures.get(cmdId);
        if (gesture) {
          if (gesture.finalSeen) {
            const cached = session.completedAcks.get(cmdId);
            if (cached && msg.command.seq === gesture.lastSeq) {
              safeSend(ws, cached);
            }
            return;
          }
          if (msg.command.seq < gesture.lastSeq) {
            // Discard stale out-of-order intermediate gesture move.
            return;
          }
          if (msg.command.seq === gesture.lastSeq) {
            const cached = session.completedAcks.get(cmdId);
            if (cached) safeSend(ws, cached);
            return;
          }
        }

        if (controllingId !== session.deviceId || !session.controlArmed) {
          safeSend(ws, {
            type: "ack",
            id: cmdId,
            ok: false,
            error: "busy",
          });
          return;
        }

        rememberGestureStep(
          session,
          cmdId,
          msg.command.seq,
          msg.command.final === true,
        );
        session.completedAcks.delete(cmdId);
        rememberCommandSession(cmdId, session);
        inFlightCommands.set(cmdId, {
          deviceId: session.deviceId,
          session,
        });
        emitCommand({
          id: cmdId,
          command: msg.command,
        });
        return;
      }

      // Discrete non-sequenced command: deduplicate by UUID on active socket.
      const cachedAck = session.completedAcks.get(cmdId);
      if (cachedAck) {
        safeSend(ws, cachedAck);
        return;
      }
      const existingFlight = inFlightCommands.get(cmdId);
      if (existingFlight && existingFlight.session === session) {
        return;
      }

      // Authorize only current owner after fresh snapshot has armed control.
      if (controllingId !== session.deviceId || !session.controlArmed) {
        safeSend(ws, {
          type: "ack",
          id: cmdId,
          ok: false,
          error: "busy",
        });
        return;
      }

      rememberCommandSession(cmdId, session);
      inFlightCommands.set(cmdId, {
        deviceId: session.deviceId,
        session,
      });
      emitCommand({
        id: cmdId,
        command: msg.command,
      });
      return;
    }

    safeSend(ws, { type: "error", error: "invalid" });
  }

  function runHeartbeatTick() {
    const currentNow = now();
    let statusDirty = false;
    for (const session of [...sessions.values()]) {
      if (currentNow - session.lastSeenAt > leaseTimeoutMs) {
        try {
          session.ws.terminate();
        } catch {}
        handleSessionDisconnect(session);
        continue;
      }
      if (session.ws.readyState === WebSocket.OPEN) {
        session.pingSentAt = currentNow;
        try {
          session.ws.ping();
        } catch {}
      }
    }
    if (statusDirty) emitStatus();
  }

  function listenOnPort(server, portToTry) {
    return new Promise((resolve, reject) => {
      const onError = (err) => {
        server.off("listening", onListening);
        reject(err);
      };
      const onListening = () => {
        server.off("error", onError);
        resolve(server.address().port);
      };
      server.once("error", onError);
      server.once("listening", onListening);
      server.listen(portToTry, bindHost);
    });
  }

  async function startServer() {
    if (enabled && httpsServer) return;
    lastError = "";

    const server = https.createServer(
      {
        key: identity.keyPem,
        cert: identity.certPem,
        minVersion: "TLSv1.2",
      },
      (req, res) => {
        // Reject browser origins strictly.
        if (req.headers.origin !== undefined) {
          res.writeHead(403, { "Content-Type": "text/plain; charset=utf-8" });
          res.end("Forbidden");
          return;
        }
        res.writeHead(426, { "Content-Type": "text/plain; charset=utf-8" });
        res.end("Upgrade Required");
      },
    );

    // Disable Nagle's algorithm for <=50ms live projection mapping latency.
    server.on("connection", (socket) => {
      socket.setNoDelay(true);
    });
    server.on("tlsClientError", () => {
      // Expected when probing or untrusted peers abort handshake.
    });
    server.on("error", (err) => {
      lastError = err?.message || "Remote server error";
      emitStatus();
    });

    const socketServer = new WebSocketServer({
      noServer: true,
      perMessageDeflate: false,
      maxPayload: MAX_CLIENT_PAYLOAD_BYTES,
    });
    socketServer.on("error", () => {});

    server.on("upgrade", (req, socket, head) => {
      socket.setNoDelay(true);
      socket.on("error", () => {});

      // Block all browser origins (including "null").
      if (req.headers.origin !== undefined) {
        socket.write("HTTP/1.1 403 Forbidden\r\nConnection: close\r\n\r\n");
        socket.destroy();
        return;
      }

      let pathname = "";
      try {
        pathname = new URL(req.url || "/", "wss://localhost").pathname;
      } catch {
        socket.write("HTTP/1.1 400 Bad Request\r\nConnection: close\r\n\r\n");
        socket.destroy();
        return;
      }

      if (pathname !== "/remote") {
        socket.write("HTTP/1.1 404 Not Found\r\nConnection: close\r\n\r\n");
        socket.destroy();
        return;
      }

      socketServer.handleUpgrade(req, socket, head, (ws) => {
        socketServer.emit("connection", ws, req);
      });
    });

    socketServer.on("connection", (ws, req) => {
      const ip = ipKey(req);
      while (unauthenticatedSockets.size >= MAX_UNAUTHENTICATED_SOCKETS) {
        const oldest = unauthenticatedSockets.values().next().value;
        if (!oldest) break;
        unauthenticatedSockets.delete(oldest);
        gracefulClose(oldest, 1008);
      }
      unauthenticatedSockets.add(ws);
      const state = {
        session: null,
        pendingPair: false,
        pendingId: null,
        authTimer: null,
      };

      state.authTimer = setTimeout(() => {
        if (!state.session && !state.pendingPair) {
          unauthenticatedSockets.delete(ws);
          gracefulClose(ws, 1008);
        }
      }, authTimeoutMs);
      if (typeof state.authTimer.unref === "function") {
        state.authTimer.unref();
      }

      ws.on("error", () => {});

      ws.on("pong", () => {
        if (!state.session) return;
        const receivedAt = now();
        state.session.lastSeenAt = receivedAt;
        if (state.session.pingSentAt > 0) {
          const rtt = Math.max(
            1,
            Math.round(receivedAt - state.session.pingSentAt),
          );
          const prev = state.session.ping;
          state.session.ping = rtt;
          if (prev === undefined || Math.abs(prev - rtt) >= 2) {
            emitStatus();
          }
        }
      });

      ws.on("message", (data, isBinary) => {
        if (isBinary) {
          safeSend(ws, { type: "error", error: "invalid" });
          if (!state.session) gracefulClose(ws, 1008);
          return;
        }
        handleClientMessage(ws, ip, state, data);
      });

      ws.on("close", () => {
        if (state.authTimer) {
          clearTimeout(state.authTimer);
          state.authTimer = null;
        }
        unauthenticatedSockets.delete(ws);
        if (
          state.pendingPair &&
          activePending &&
          activePending.kind === "pair" &&
          activePending.id === state.pendingId
        ) {
          if (activePending.timer) clearTimeout(activePending.timer);
          activePending = null;
          emitStatus();
          return;
        }
        if (state.session) {
          handleSessionDisconnect(state.session);
        }
      });
    });

    let assignedPort;
    try {
      assignedPort = await listenOnPort(server, preferredPort);
    } catch (err) {
      if (err && err.code === "EADDRINUSE" && preferredPort !== 0) {
        try {
          assignedPort = await listenOnPort(server, 0);
        } catch (fallbackErr) {
          try {
            server.close();
          } catch {}
          lastError = fallbackErr?.message || "Failed to bind remote port";
          return;
        }
      } else {
        try {
          server.close();
        } catch {}
        lastError = err?.message || "Failed to start remote host";
        return;
      }
    }

    httpsServer = server;
    wss = socketServer;
    boundPort = assignedPort;
    preferredPort = assignedPort;
    enabled = true;
    if (persistAssignedPort) {
      try {
        persistDevices();
      } catch {}
    }

    heartbeatTimer = setInterval(runHeartbeatTick, heartbeatIntervalMs);
    if (typeof heartbeatTimer.unref === "function") {
      heartbeatTimer.unref();
    }
  }

  async function stopServer() {
    clearPairing();
    clearPending("denied");

    if (heartbeatTimer) {
      clearInterval(heartbeatTimer);
      heartbeatTimer = null;
    }

    for (const ws of unauthenticatedSockets) {
      try {
        ws.terminate();
      } catch {}
    }
    unauthenticatedSockets.clear();

    const hadOwner = controllingId !== null;
    controllingId = null;
    inFlightCommands.clear();

    for (const sess of [...sessions.values()]) {
      sess.replaced = true;
      try {
        sess.ws.close(1001);
        sess.ws.terminate();
      } catch {}
    }
    sessions.clear();

    if (hadOwner) {
      emitSyntheticCancel();
    }

    const serverToClose = httpsServer;
    const wssToClose = wss;
    httpsServer = null;
    wss = null;
    enabled = false;
    boundPort = 0;

    if (wssToClose) {
      try {
        wssToClose.close();
      } catch {}
    }
    if (serverToClose) {
      await new Promise((resolve) => {
        try {
          serverToClose.close(() => resolve());
        } catch {
          resolve();
        }
      });
    }
  }

  async function manage(action, id) {
    if (!ALLOWED_ACTIONS.has(action)) {
      throw new Error("Invalid remote action");
    }
    if (id !== undefined && (typeof id !== "string" || id.length > 128)) {
      throw new Error("Invalid device id");
    }

    switch (action) {
      case "enable": {
        await startServer();
        emitStatus();
        return buildStatus();
      }
      case "disable": {
        lastError = "";
        await stopServer();
        emitStatus();
        return buildStatus();
      }
      case "pair": {
        if (!enabled) {
          await startServer();
        }
        if (!enabled) {
          emitStatus();
          return buildStatus();
        }
        if (activePending && activePending.kind === "pair") {
          clearPending("denied");
        }
        clearPairing();
        hadExpiredPairingWindow = false;
        const code = String(crypto.randomInt(100000, 1000000));
        const expiresAt = now() + pairingTtlMs;
        const address = resolveAdvertisedAddress();
        const qr = JSON.stringify({
          v: 1,
          address,
          fingerprint: identity.fingerprint,
          code,
          name: hostName,
        });
        const timer = setTimeout(() => {
          if (activePairing && activePairing.code === code) {
            lastConsumedOrExpiredCode = code;
            hadExpiredPairingWindow = true;
            activePairing = null;
            emitStatus();
          }
        }, pairingTtlMs);
        if (typeof timer.unref === "function") timer.unref();

        activePairing = {
          code,
          expiresAt,
          qr,
          timer,
          failures: 0,
        };
        emitStatus();
        return buildStatus();
      }
      case "cancel": {
        if (activePairing) {
          lastConsumedOrExpiredCode = activePairing.code;
        }
        hadExpiredPairingWindow = false;
        clearPairing();
        clearPending("denied");
        emitStatus();
        return buildStatus();
      }
      case "approve": {
        if (!activePending) return buildStatus();
        if (id !== undefined && activePending.id !== id) return buildStatus();

        const pending = activePending;
        if (pending.timer) clearTimeout(pending.timer);
        activePending = null;

        if (pending.kind === "pair") {
          const ws = pending.ws;
          if (!ws || ws.readyState !== WebSocket.OPEN) {
            emitStatus();
            return buildStatus();
          }
          const token = crypto.randomBytes(32).toString("base64url");
          const deviceRecord = {
            id: pending.id,
            name: pending.name,
            tokenHash: sha256Hex(token),
            pairedAt: now(),
          };
          pairedDevices.set(deviceRecord.id, deviceRecord);
          persistDevices();

          pending.state.pendingPair = false;
          safeSend(ws, {
            type: "paired",
            id: deviceRecord.id,
            token,
            name: hostName,
          });
          pending.state.session = attachAuthenticatedSession(
            deviceRecord.id,
            ws,
            pending.ip,
          );
          emitStatus();
          return buildStatus();
        }

        if (pending.kind === "control") {
          transferControl(pending.id);
          emitStatus();
          return buildStatus();
        }
        return buildStatus();
      }
      case "deny": {
        if (!activePending) return buildStatus();
        if (id !== undefined && activePending.id !== id) return buildStatus();
        clearPending("denied");
        emitStatus();
        return buildStatus();
      }
      case "transfer": {
        const targetId =
          id ??
          (activePending && activePending.kind === "control"
            ? activePending.id
            : undefined);
        if (!targetId) return buildStatus();
        if (activePending && activePending.id === targetId) {
          if (activePending.timer) clearTimeout(activePending.timer);
          activePending = null;
        }
        if (transferControl(targetId)) {
          emitStatus();
        }
        return buildStatus();
      }
      case "revoke": {
        if (!id) return buildStatus();
        let changed = false;
        if (activePending && activePending.id === id) {
          clearPending("denied");
          changed = true;
        }
        if (pairedDevices.has(id)) {
          pairedDevices.delete(id);
          persistDevices();
          changed = true;
          const wasOwner = controllingId === id;
          if (wasOwner) {
            controllingId = null;
            invalidateInFlightForDevice(id);
          }
          const sess = sessions.get(id);
          if (sess) {
            sessions.delete(id);
            sess.replaced = true;
            sess.revoked = true;
            safeSend(sess.ws, { type: "error", error: "revoked" });
            gracefulClose(sess.ws, 1008);
          }
          if (wasOwner) {
            emitSyntheticCancel();
          }
        }
        if (changed) emitStatus();
        return buildStatus();
      }
    }
    return buildStatus();
  }

  function publish(snapshot) {
    if (!isPlainObject(snapshot)) {
      throw new Error("Invalid snapshot");
    }
    const serialized = JSON.stringify(snapshot);
    if (Buffer.byteLength(serialized, "utf8") > MAX_SNAPSHOT_BYTES) {
      throw new Error("Snapshot too large");
    }
    latestSnapshot = JSON.parse(serialized);
    for (const sess of sessions.values()) {
      const sent = safeSend(sess.ws, {
        type: "snapshot",
        snapshot: latestSnapshot,
      });
      if (
        sent &&
        controllingId === sess.deviceId &&
        sess.roleSent &&
        !sess.controlArmed
      ) {
        sess.controlArmed = true;
      }
    }
  }

  function ack(id, ok, error) {
    if (typeof id !== "string" || !id || id.length > 128) return;
    const entry = inFlightCommands.get(id);
    if (!entry) return;
    inFlightCommands.delete(id);
    const sess = sessions.get(entry.deviceId);
    if (!sess || sess !== entry.session) return;

    const payload = {
      type: "ack",
      id,
      ok: Boolean(ok),
    };
    if (!payload.ok && typeof error === "string" && error) {
      payload.error = error.slice(0, 512);
    }
    rememberSessionAck(sess, id, payload);
    safeSend(sess.ws, payload);
  }

  function resetRendererState() {
    latestSnapshot = null;
    for (const [cmdId, entry] of inFlightCommands.entries()) {
      inFlightCommands.delete(cmdId);
      const sess = sessions.get(entry.deviceId);
      if (sess && sess === entry.session) {
        safeSend(sess.ws, {
          type: "ack",
          id: cmdId,
          ok: false,
          error: "busy",
        });
      }
    }
    for (const sess of sessions.values()) {
      sess.controlArmed = false;
      cancelOpenGestures(sess);
    }
  }

  return {
    status: () => Promise.resolve(buildStatus()),
    manage,
    publish,
    ack,
    resetRendererState,
    close: stopServer,
    onStatus(callback) {
      statusListeners.add(callback);
      return () => {
        statusListeners.delete(callback);
      };
    },
    onCommand(callback) {
      commandListeners.add(callback);
      return () => {
        commandListeners.delete(callback);
      };
    },
  };
}

module.exports = {
  createRemoteHost,
  ALLOWED_ACTIONS,
  detectLanAddresses,
  defaultMachineName,
};
