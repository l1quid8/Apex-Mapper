"use strict";

const test = require("node:test");
const assert = require("node:assert/strict");
const crypto = require("node:crypto");
const fs = require("node:fs");
const https = require("node:https");
const os = require("node:os");
const path = require("node:path");
const { WebSocket } = require("ws");
const { createRemoteHost, detectLanAddresses } = require("../remote.cjs");

function makeTempDir() {
  return fs.mkdtempSync(path.join(os.tmpdir(), "apex-remote-test-"));
}

function connectPinnedClient(address, expectedFingerprint, options = {}) {
  const urlPath = options.path ?? "/remote";
  const headers = options.headers ?? {};
  const agent = new https.Agent({
    rejectUnauthorized: false,
  });
  const ws = new WebSocket(`wss://${address}${urlPath}`, {
    headers,
    agent,
  });

  let pinError = null;
  ws.on("upgrade", (res) => {
    const cert = res.socket.getPeerCertificate();
    const actual = cert?.raw
      ? crypto.createHash("sha256").update(cert.raw).digest("hex")
      : "";
    if (actual !== expectedFingerprint) {
      pinError = new Error(
        `Fingerprint mismatch: expected ${expectedFingerprint}, got ${actual}`,
      );
      ws.terminate();
      return;
    }
    if (typeof options.onCert === "function") {
      options.onCert(cert);
    }
  });

  const queue = [];
  const waiters = [];

  ws.on("message", (raw, isBinary) => {
    const parsed = isBinary
      ? { __binary: Buffer.isBuffer(raw) ? raw : Buffer.from(raw) }
      : JSON.parse(raw.toString("utf8"));
    if (waiters.length > 0) {
      const next = waiters.shift();
      next.resolve(parsed);
    } else {
      queue.push(parsed);
    }
  });

  function nextMessage(timeoutMs = 3000) {
    if (queue.length > 0) {
      return Promise.resolve(queue.shift());
    }
    return new Promise((resolve, reject) => {
      const timer = setTimeout(() => {
        const idx = waiters.findIndex((w) => w.resolve === resolve);
        if (idx !== -1) waiters.splice(idx, 1);
        reject(new Error("Timed out waiting for WebSocket message"));
      }, timeoutMs);
      waiters.push({
        resolve: (msg) => {
          clearTimeout(timer);
          resolve(msg);
        },
      });
    });
  }

  function waitOpen(timeoutMs = 3000) {
    if (pinError) return Promise.reject(pinError);
    if (ws.readyState === WebSocket.OPEN) return Promise.resolve();
    return new Promise((resolve, reject) => {
      const timer = setTimeout(
        () => reject(new Error("Timed out opening WebSocket")),
        timeoutMs,
      );
      ws.once("open", () => {
        clearTimeout(timer);
        if (pinError) reject(pinError);
        else resolve();
      });
      ws.once("close", () => {
        if (pinError) {
          clearTimeout(timer);
          reject(pinError);
        }
      });
      ws.once("error", (err) => {
        clearTimeout(timer);
        reject(pinError || err);
      });
      ws.once("unexpected-response", (_req, res) => {
        clearTimeout(timer);
        const err = new Error(`Unexpected HTTP ${res.statusCode}`);
        err.statusCode = res.statusCode;
        res.resume();
        reject(err);
      });
    });
  }

  function waitClose(timeoutMs = 3000) {
    if (ws.readyState === WebSocket.CLOSED) return Promise.resolve();
    return new Promise((resolve, reject) => {
      const timer = setTimeout(
        () => reject(new Error("Timed out closing WebSocket")),
        timeoutMs,
      );
      ws.once("close", () => {
        clearTimeout(timer);
        resolve();
      });
    });
  }

  function send(obj) {
    ws.send(JSON.stringify(obj));
  }

  return { ws, queue, waitOpen, waitClose, nextMessage, send };
}

test("stays off until enabled, enforces TLS DER pin, and rejects browser origins and wrong paths", async (t) => {
  const dir = makeTempDir();
  const host = createRemoteHost({
    storageDir: dir,
    name: "Studio MacBook",
    host: "127.0.0.1",
    port: 0,
  });
  t.after(async () => {
    await host.close();
    fs.rmSync(dir, { recursive: true, force: true });
  });

  const initial = await host.status();
  assert.equal(initial.enabled, false);
  assert.equal(initial.address, "");
  assert.equal(initial.name, "Studio MacBook");
  assert.match(initial.fingerprint, /^[0-9a-f]{64}$/);
  assert.deepEqual(initial.devices, []);

  const enabled = await host.manage("enable");
  assert.equal(enabled.enabled, true);
  assert.match(enabled.address, /^127\.0\.0\.1:\d+$/);

  // Wrong pin MUST fail during TLS handshake.
  const badPin = "0".repeat(64);
  const wrongPinClient = connectPinnedClient(enabled.address, badPin);
  await assert.rejects(() => wrongPinClient.waitOpen(), /Fingerprint mismatch/);

  // Browser Origin header MUST be rejected with 403 Forbidden (even Origin: null).
  for (const origin of ["https://evil.example", "null"]) {
    const browserClient = connectPinnedClient(
      enabled.address,
      enabled.fingerprint,
      { headers: { Origin: origin } },
    );
    await assert.rejects(
      () => browserClient.waitOpen(),
      (err) => err.statusCode === 403,
    );
  }

  // Plain HTTPS request with Origin header MUST also be 403.
  const [hostname, portStr] = enabled.address.split(":");
  const httpStatus = await new Promise((resolve, reject) => {
    const req = https.request(
      {
        hostname,
        port: Number(portStr),
        path: "/remote",
        method: "GET",
        rejectUnauthorized: false,
        headers: { Origin: "http://localhost:5173" },
      },
      (res) => {
        res.resume();
        resolve(res.statusCode);
      },
    );
    req.on("error", reject);
    req.end();
  });
  assert.equal(httpStatus, 403);

  // Wrong WebSocket path MUST return 404.
  const wrongPath = connectPinnedClient(enabled.address, enabled.fingerprint, {
    path: "/not-remote",
  });
  await assert.rejects(
    () => wrongPath.waitOpen(),
    (err) => err.statusCode === 404,
  );

  // Matching pin exposes desktop machine name in leaf certificate CN for manual confirmation.
  let certSubjectCn = "";
  const okClient = connectPinnedClient(enabled.address, enabled.fingerprint, {
    onCert: (cert) => {
      certSubjectCn = cert.subject?.CN || "";
    },
  });
  await okClient.waitOpen();
  assert.equal(certSubjectCn, "Studio MacBook");
  okClient.ws.close();
  await okClient.waitClose();
});

test("enforces single-use 120s pairing, deny, expiry, rate limiting, and separate persistence", async (t) => {
  const dir = makeTempDir();
  let fakeNow = 1_700_000_000_000;
  const host = createRemoteHost({
    storageDir: dir,
    name: "Main Desk",
    host: "127.0.0.1",
    port: 0,
    now: () => fakeNow,
    rateLimitMaxFailures: 3,
    rateLimitWindowMs: 60_000,
  });
  t.after(async () => {
    await host.close();
    fs.rmSync(dir, { recursive: true, force: true });
  });

  // Pair auto-enables server and formats QR payload per spec.
  const pairingStatus = await host.manage("pair");
  assert.equal(pairingStatus.enabled, true);
  assert.ok(pairingStatus.pairing);
  assert.match(pairingStatus.pairing.code, /^\d{6}$/);
  assert.equal(pairingStatus.pairing.expiresAt, fakeNow + 120_000);

  const qr = JSON.parse(pairingStatus.pairing.qr);
  assert.deepEqual(qr, {
    v: 1,
    address: pairingStatus.address,
    fingerprint: pairingStatus.fingerprint,
    code: pairingStatus.pairing.code,
    name: "Main Desk",
  });

  // Short-lived pairing codes MUST NOT be persisted to disk.
  const devicesFile = path.join(dir, "devices.json");
  if (fs.existsSync(devicesFile)) {
    assert.ok(!fs.readFileSync(devicesFile, "utf8").includes(qr.code));
  }

  // Advance clock past 120s -> code expires.
  fakeNow += 120_001;
  const expiredClient = connectPinnedClient(qr.address, qr.fingerprint);
  await expiredClient.waitOpen();
  expiredClient.send({ type: "pair", code: qr.code, name: "Late iPhone" });
  assert.deepEqual(await expiredClient.nextMessage(), {
    type: "error",
    error: "expired",
  });
  await expiredClient.waitClose();

  // Start fresh code, consume once, verify second attempt is rejected, then deny first.
  const secondPair = await host.manage("pair");
  const code2 = secondPair.pairing.code;

  const phone1 = connectPinnedClient(
    secondPair.address,
    secondPair.fingerprint,
  );
  await phone1.waitOpen();
  phone1.send({ type: "pair", code: code2, name: "Tyler iPhone" });
  assert.deepEqual(await phone1.nextMessage(), { type: "pending" });

  const afterPending = await host.status();
  assert.equal(afterPending.pairing, undefined);
  assert.equal(afterPending.pending?.name, "Tyler iPhone");

  // Concurrent pairing attempt while pending gets "busy".
  const intruder = connectPinnedClient(
    secondPair.address,
    secondPair.fingerprint,
  );
  await intruder.waitOpen();
  intruder.send({ type: "pair", code: code2, name: "Intruder" });
  assert.deepEqual(await intruder.nextMessage(), {
    type: "error",
    error: "busy",
  });
  await intruder.waitClose();

  // Editor denies phone1.
  await host.manage("deny", afterPending.pending.id);
  assert.deepEqual(await phone1.nextMessage(), {
    type: "error",
    error: "denied",
  });
  await phone1.waitClose();

  // Reusing consumed code2 after pending finishes gets "expired".
  const replayCode = connectPinnedClient(
    secondPair.address,
    secondPair.fingerprint,
  );
  await replayCode.waitOpen();
  replayCode.send({ type: "pair", code: code2, name: "Reused Code" });
  assert.deepEqual(await replayCode.nextMessage(), {
    type: "error",
    error: "expired",
  });
  await replayCode.waitClose();

  // Rate limiting: 3 bad guesses lock out further attempts with "busy".
  const thirdPair = await host.manage("pair");
  const wrongCode = thirdPair.pairing.code === "000000" ? "111111" : "000000";
  for (let i = 0; i < 3; i++) {
    const guesser = connectPinnedClient(
      thirdPair.address,
      thirdPair.fingerprint,
    );
    await guesser.waitOpen();
    guesser.send({ type: "pair", code: wrongCode, name: "Brute" });
    assert.deepEqual(await guesser.nextMessage(), {
      type: "error",
      error: "invalid",
    });
    await guesser.waitClose();
  }

  const rateLimited = connectPinnedClient(
    thirdPair.address,
    thirdPair.fingerprint,
  );
  await rateLimited.waitOpen();
  rateLimited.send({
    type: "pair",
    code: thirdPair.pairing.code,
    name: "Locked Out",
  });
  assert.deepEqual(await rateLimited.nextMessage(), {
    type: "error",
    error: "busy",
  });
  await rateLimited.waitClose();
});

test("arms control only after fresh snapshot, deduplicates commands, prevents cross-socket replay, and handles multi-device transfer + cancel", async (t) => {
  const dir = makeTempDir();
  const host = createRemoteHost({
    storageDir: dir,
    name: "Stage MacBook",
    host: "127.0.0.1",
    port: 0,
    heartbeatIntervalMs: 60,
    leaseTimeoutMs: 5000,
  });
  t.after(async () => {
    await host.close();
    fs.rmSync(dir, { recursive: true, force: true });
  });

  const commands = [];
  const cmdWaiters = [];
  host.onCommand((evt) => {
    commands.push(evt);
    if (cmdWaiters.length > 0) cmdWaiters.shift()(evt);
  });
  const waitForCommandCount = (count, timeoutMs = 2000) => {
    if (commands.length >= count) return Promise.resolve();
    return new Promise((resolve, reject) => {
      const timer = setTimeout(
        () =>
          reject(
            new Error(
              `Timed out waiting for command count ${count} (got ${commands.length})`,
            ),
          ),
        timeoutMs,
      );
      const check = () => {
        if (commands.length >= count) {
          clearTimeout(timer);
          resolve();
        } else {
          cmdWaiters.push(check);
        }
      };
      cmdWaiters.push(check);
    });
  };

  // Pair Phone A BEFORE any snapshot has been published.
  const pairA = await host.manage("pair");
  const phoneA = connectPinnedClient(pairA.address, pairA.fingerprint);
  await phoneA.waitOpen();
  phoneA.send({ type: "pair", code: pairA.pairing.code, name: "Stage iPhone" });
  assert.deepEqual(await phoneA.nextMessage(), { type: "pending" });

  const approvedA = await host.manage("approve");
  assert.equal(approvedA.devices.length, 1);
  assert.equal(approvedA.devices[0].online, true);
  assert.equal(approvedA.devices[0].controlling, true);

  const pairedMsgA = await phoneA.nextMessage();
  assert.equal(pairedMsgA.type, "paired");
  assert.equal(pairedMsgA.name, "Stage MacBook");
  assert.ok(pairedMsgA.id);
  assert.ok(pairedMsgA.token.length >= 32);

  // Raw token MUST NOT appear in persisted devices.json (only SHA-256 hash).
  const rawDisk = fs.readFileSync(path.join(dir, "devices.json"), "utf8");
  assert.ok(!rawDisk.includes(pairedMsgA.token));

  assert.deepEqual(await phoneA.nextMessage(), {
    type: "role",
    controlling: true,
  });

  // Command sent BEFORE initial snapshot arms control MUST be rejected!
  phoneA.send({
    type: "command",
    id: "pre-snap-1",
    command: { type: "nudge", dx: 1, dy: 0 },
  });
  assert.deepEqual(await phoneA.nextMessage(), {
    type: "ack",
    id: "pre-snap-1",
    ok: false,
    error: "busy",
  });
  assert.equal(commands.length, 0);

  // Publishing initial snapshot delivers it to Phone A and arms control.
  host.publish({ project: "Folded Light", rev: 1 });
  assert.deepEqual(await phoneA.nextMessage(), {
    type: "snapshot",
    snapshot: { project: "Folded Light", rev: 1 },
  });

  // Discrete command + deduplication on same socket.
  phoneA.send({
    type: "command",
    id: "cmd-uuid-1",
    command: { type: "scene.recall", index: 2 },
  });
  await waitForCommandCount(1);
  assert.equal(commands.length, 1);
  assert.deepEqual(commands[0], {
    id: "cmd-uuid-1",
    command: { type: "scene.recall", index: 2 },
  });
  host.ack("cmd-uuid-1", true);
  assert.deepEqual(await phoneA.nextMessage(), {
    type: "ack",
    id: "cmd-uuid-1",
    ok: true,
  });

  // Retry of same UUID on same socket returns cached ack WITHOUT firing editor again!
  phoneA.send({
    type: "command",
    id: "cmd-uuid-1",
    command: { type: "scene.recall", index: 2 },
  });
  assert.deepEqual(await phoneA.nextMessage(), {
    type: "ack",
    id: "cmd-uuid-1",
    ok: true,
  });
  assert.equal(commands.length, 1);

  // Client ping/pong RTT echo + server WS ping measurement.
  phoneA.send({ type: "ping", time: 424242 });
  assert.deepEqual(await phoneA.nextMessage(), { type: "pong", time: 424242 });
  await new Promise((r) => setTimeout(r, 140));
  const withPing = await host.status();
  assert.equal(typeof withPing.devices[0].ping, "number");

  // Pair Tablet B while Phone A is controlling -> Tablet B starts in watching mode!
  const pairB = await host.manage("pair");
  const tabletB = connectPinnedClient(pairB.address, pairB.fingerprint);
  await tabletB.waitOpen();
  tabletB.send({ type: "pair", code: pairB.pairing.code, name: "Booth iPad" });
  assert.deepEqual(await tabletB.nextMessage(), { type: "pending" });
  await host.manage("approve");

  const pairedMsgB = await tabletB.nextMessage();
  assert.equal(pairedMsgB.type, "paired");
  assert.deepEqual(await tabletB.nextMessage(), {
    type: "role",
    controlling: false,
  });
  host.publish({ project: "Folded Light", rev: 1 });
  await phoneA.nextMessage(); // matching snapshot
  assert.deepEqual(await tabletB.nextMessage(), {
    type: "snapshot",
    snapshot: { project: "Folded Light", rev: 1 },
  });

  // Watching Tablet B cannot send commands.
  tabletB.send({
    type: "command",
    id: "unauth-cmd",
    command: { type: "play" },
  });
  assert.deepEqual(await tabletB.nextMessage(), {
    type: "ack",
    id: "unauth-cmd",
    ok: false,
    error: "busy",
  });
  assert.equal(commands.length, 1);

  // Phone A starts an in-flight command (not yet acked) when Tablet B requests control.
  phoneA.send({
    type: "command",
    id: "inflight-drag-1",
    command: { type: "corner.drag", x: 120, y: 80 },
  });
  await waitForCommandCount(2);
  assert.equal(commands.length, 2);

  tabletB.send({ type: "control" });
  await new Promise((r) => setTimeout(r, 30));
  const pendingTransfer = await host.status();
  assert.deepEqual(pendingTransfer.pending, {
    id: pairedMsgB.id,
    name: "Booth iPad",
  });

  // Deny control request first -> Tablet B gets "denied" but stays connected watching!
  await host.manage("deny", pairedMsgB.id);
  assert.deepEqual(await tabletB.nextMessage(), {
    type: "error",
    error: "denied",
  });

  // Request control again and approve/transfer -> editor gets synthetic {type:"cancel"}!
  tabletB.send({ type: "control" });
  await new Promise((r) => setTimeout(r, 30));
  await host.manage("transfer", pairedMsgB.id);

  assert.equal(commands.length, 3);
  assert.deepEqual(commands[2].command, { type: "cancel" });

  // Late ack for Phone A's invalidated command is safely dropped.
  host.ack("inflight-drag-1", true);

  assert.deepEqual(await phoneA.nextMessage(), {
    type: "role",
    controlling: false,
  });
  assert.deepEqual(await tabletB.nextMessage(), {
    type: "role",
    controlling: true,
  });
  host.publish({ project: "Folded Light", rev: 1 });
  await phoneA.nextMessage(); // matching snapshot
  assert.deepEqual(await tabletB.nextMessage(), {
    type: "snapshot",
    snapshot: { project: "Folded Light", rev: 1 },
  });

  // Tablet B can now send commands.
  tabletB.send({
    type: "command",
    id: "ipad-cmd-1",
    command: { type: "transport.play" },
  });
  await waitForCommandCount(4);
  assert.equal(commands.length, 4);
  host.ack("ipad-cmd-1", false, "Timeline locked");
  assert.deepEqual(await tabletB.nextMessage(), {
    type: "ack",
    id: "ipad-cmd-1",
    ok: false,
    error: "Timeline locked",
  });

  // Reconnect Tablet B on a new socket and verify cross-socket command replay is rejected!
  tabletB.ws.close();
  await tabletB.waitClose();
  // Owner disconnect emitted synthetic cancel (#5)
  await new Promise((r) => setTimeout(r, 30));
  assert.equal(commands.length, 5);
  assert.deepEqual(commands[4].command, { type: "cancel" });

  const tabletB2 = connectPinnedClient(pairB.address, pairB.fingerprint);
  await tabletB2.waitOpen();
  tabletB2.send({
    type: "resume",
    id: pairedMsgB.id,
    token: pairedMsgB.token,
  });
  assert.deepEqual(await tabletB2.nextMessage(), {
    type: "role",
    controlling: true,
  });
  host.publish({ project: "Folded Light", rev: 1 });
  assert.deepEqual(await tabletB2.nextMessage(), {
    type: "snapshot",
    snapshot: { project: "Folded Light", rev: 1 },
  });

  // Replay of "ipad-cmd-1" or "cmd-uuid-1" on new socket MUST fail with "expired" and NOT execute!
  tabletB2.send({
    type: "command",
    id: "ipad-cmd-1",
    command: { type: "transport.play" },
  });
  assert.deepEqual(await tabletB2.nextMessage(), {
    type: "ack",
    id: "ipad-cmd-1",
    ok: false,
    error: "expired",
  });
  assert.equal(commands.length, 5);

  phoneA.ws.close();
  tabletB2.ws.close();
  await Promise.all([phoneA.waitClose(), tabletB2.waitClose()]);
});

test("persists paired devices across restarts, enforces heartbeat lease timeout, and revokes immediately", async (t) => {
  const dir = makeTempDir();
  let fakeNow = 1_700_000_000_000;

  const host1 = createRemoteHost({
    storageDir: dir,
    name: "Booth Host",
    host: "127.0.0.1",
    port: 0,
    now: () => fakeNow,
  });
  host1.publish({ scene: "Opening" });

  const pair = await host1.manage("pair");
  const client1 = connectPinnedClient(pair.address, pair.fingerprint);
  await client1.waitOpen();
  client1.send({ type: "pair", code: pair.pairing.code, name: "Show Phone" });
  await client1.nextMessage(); // pending
  await host1.manage("approve");
  const creds = await client1.nextMessage(); // paired
  await client1.nextMessage(); // role
  host1.publish({ scene: "Opening" });
  await client1.nextMessage(); // snapshot
  await host1.close();
  await client1.waitClose();

  // Restart new host instance from the same storageDir!
  const cancels = [];
  const host2 = createRemoteHost({
    storageDir: dir,
    name: "Booth Host",
    host: "127.0.0.1",
    port: 0,
    now: () => fakeNow,
    heartbeatIntervalMs: 40,
    leaseTimeoutMs: 120,
  });
  t.after(async () => {
    await host2.close();
    fs.rmSync(dir, { recursive: true, force: true });
  });
  host2.onCommand((evt) => {
    if (evt.command.type === "cancel") cancels.push(evt);
  });

  const bootStatus = await host2.status();
  assert.equal(bootStatus.enabled, false);
  assert.equal(bootStatus.fingerprint, pair.fingerprint);
  assert.deepEqual(bootStatus.devices, [
    {
      id: creds.id,
      name: "Show Phone",
      online: false,
      controlling: false,
    },
  ]);

  host2.publish({ scene: "Encore" });
  const liveStatus = await host2.manage("enable");

  // Bad token on resume MUST be rejected with "invalid".
  const badResume = connectPinnedClient(
    liveStatus.address,
    liveStatus.fingerprint,
  );
  await badResume.waitOpen();
  badResume.send({ type: "resume", id: creds.id, token: "wrong-token-value" });
  assert.deepEqual(await badResume.nextMessage(), {
    type: "error",
    error: "invalid",
  });
  await badResume.waitClose();

  // Valid resume restores ownership and snapshot.
  const resumed = connectPinnedClient(
    liveStatus.address,
    liveStatus.fingerprint,
  );
  await resumed.waitOpen();
  resumed.send({ type: "resume", id: creds.id, token: creds.token });
  assert.deepEqual(await resumed.nextMessage(), {
    type: "role",
    controlling: true,
  });
  host2.publish({ scene: "Encore" });
  assert.deepEqual(await resumed.nextMessage(), {
    type: "snapshot",
    snapshot: { scene: "Encore" },
  });

  // Simulate silent dead Wi-Fi drop by jumping clock beyond leaseTimeoutMs and suppressing auto-pong.
  resumed.ws.pong = () => {};
  fakeNow += 500;
  await resumed.waitClose();
  assert.equal(cancels.length, 1);

  // Reconnect once more, then revoke mid-session.
  const beforeRevoke = connectPinnedClient(
    liveStatus.address,
    liveStatus.fingerprint,
  );
  await beforeRevoke.waitOpen();
  beforeRevoke.send({ type: "resume", id: creds.id, token: creds.token });
  assert.deepEqual(await beforeRevoke.nextMessage(), {
    type: "role",
    controlling: true,
  });
  host2.publish({ scene: "Encore" });
  await beforeRevoke.nextMessage(); // snapshot

  const afterRevoke = await host2.manage("revoke", creds.id);
  assert.deepEqual(afterRevoke.devices, []);
  assert.deepEqual(await beforeRevoke.nextMessage(), {
    type: "error",
    error: "revoked",
  });
  await beforeRevoke.waitClose();
  assert.equal(cancels.length, 2);

  // Revoked token attempting to resume MUST receive "revoked".
  const afterRevokeResume = connectPinnedClient(
    liveStatus.address,
    liveStatus.fingerprint,
  );
  await afterRevokeResume.waitOpen();
  afterRevokeResume.send({ type: "resume", id: creds.id, token: creds.token });
  assert.deepEqual(await afterRevokeResume.nextMessage(), {
    type: "error",
    error: "revoked",
  });
  await afterRevokeResume.waitClose();
});

test("streams binary APXF preview frames to authenticated sessions and drops invalid frames", async (t) => {
  const dir = makeTempDir();
  const host = createRemoteHost({
    storageDir: dir,
    name: "Preview MacBook",
    host: "127.0.0.1",
    port: 0,
  });
  t.after(async () => {
    await host.close();
    fs.rmSync(dir, { recursive: true, force: true });
  });

  const pair = await host.manage("pair");
  const phone = connectPinnedClient(pair.address, pair.fingerprint);
  await phone.waitOpen();
  phone.send({ type: "pair", code: pair.pairing.code, name: "Stage iPhone" });
  assert.deepEqual(await phone.nextMessage(), { type: "pending" });

  await host.manage("approve");
  assert.equal((await phone.nextMessage()).type, "paired");
  assert.deepEqual(await phone.nextMessage(), {
    type: "role",
    controlling: true,
  });

  // Invalid frames are ignored silently.
  host.publishFrame({ bytes: new Uint8Array([]), width: 640, height: 360 });
  host.publishFrame({
    bytes: new Uint8Array([0xff, 0xd8]),
    width: 0,
    height: 360,
  });
  host.publishFrame({
    bytes: new Uint8Array(600 * 1024),
    width: 640,
    height: 360,
  });

  const jpeg = Uint8Array.from([0xff, 0xd8, 0xff, 0xe0, 0x00, 0x10, 0xff, 0xd9]);
  host.publishFrame({ bytes: jpeg, width: 640, height: 360 });

  const frame = await phone.nextMessage();
  assert.ok(Buffer.isBuffer(frame.__binary));
  assert.equal(frame.__binary.subarray(0, 4).toString("ascii"), "APXF");
  assert.equal(frame.__binary.readUInt16BE(4), 640);
  assert.equal(frame.__binary.readUInt16BE(6), 360);
  assert.deepEqual(Array.from(frame.__binary.subarray(8)), Array.from(jpeg));
});

test("advertises the real Windows adapter over VPN and virtual machine ones", (t) => {
  const ipv4 = (address) => [{ family: "IPv4", internal: false, address }];
  t.mock.method(os, "networkInterfaces", () => ({
    "VMware Network Adapter VMnet8": ipv4("192.168.80.1"),
    "VirtualBox Host-Only Network": ipv4("192.168.56.1"),
    "vEthernet (WSL (Hyper-V firewall))": ipv4("172.28.0.1"),
    "OpenVPN Data Channel Offload": ipv4("10.8.0.2"),
    Tailscale: ipv4("100.91.0.1"),
    WLAN: ipv4("10.0.0.7"),
  }));
  assert.equal(detectLanAddresses()[0], "10.0.0.7");
});
