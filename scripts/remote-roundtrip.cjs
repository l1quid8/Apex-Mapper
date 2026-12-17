// Run after npm ci in desktop and web and npm run pretest in web.
// node scripts/remote-roundtrip.cjs
const { createRequire } = require("node:module");
const { mkdtempSync, rmSync } = require("node:fs");
const path = require("node:path");
const { tmpdir } = require("node:os");
const { once } = require("node:events");
const assert = require("node:assert/strict");
const { randomUUID } = require("node:crypto");
const desktop = createRequire(
  path.resolve(__dirname, "../desktop/package.json"),
);
const web = createRequire(path.resolve(__dirname, "../web/package.json"));
web("tsx/cjs");
const { Studio } = web("./src/store.ts");
const { connectRemote } = web("./src/remote.ts");
const { createRemoteHost } = desktop("./remote.cjs");
const WebSocket = desktop("ws");

async function run() {
  const storageDir = mkdtempSync(path.join(tmpdir(), "apex-remote-"));
  const app = new Studio();
  app.schedule = app.toast = app.layout = () => {};
  global.window = global;
  global.requestAnimationFrame = (cb) => setTimeout(cb, 16);
  global.cancelAnimationFrame = clearTimeout;
  const host = createRemoteHost({
    storageDir,
    bindHost: "127.0.0.1",
    host: "127.0.0.1",
    port: 0,
  });
  const detach = connectRemote(app, host);
  const sockets = [];
  async function pair(name) {
    const { pairing, address, fingerprint } = await host.manage("pair");
    assert.ok(pairing, "pairing failed");
    const port = address.split(":").at(-1);
    // Only this loopback fixture accepts a generated certificate. Check its
    // exact fingerprint before transmitting any credentials.
    const ws = new WebSocket("wss://127.0.0.1:" + port + "/remote", {
      rejectUnauthorized: false,
    });
    sockets.push(ws);
    const messages = [];
    ws.on("message", (data) => messages.push(JSON.parse(data)));
    await once(ws, "open");
    assert.equal(
      ws._socket
        .getPeerCertificate()
        .fingerprint256.replaceAll(":", "")
        .toLowerCase(),
      fingerprint,
    );
    const send = (data) => ws.send(JSON.stringify(data));
    async function next(type, id) {
      const deadline = Date.now() + 3000;
      while (Date.now() < deadline) {
        const index = messages.findIndex(
          (m) => m.type === type && (!id || m.id === id),
        );
        if (index >= 0) return messages.splice(index, 1)[0];
        await new Promise((resolve) => setTimeout(resolve, 5));
      }
      throw new Error(
        "No " +
          type +
          " from host. Received " +
          messages.map((m) => m.type).join(", "),
      );
    }
    send({ type: "pair", name, code: pairing.code });
    await next("pending");
    await host.manage("approve", (await host.status()).pending.id);
    const { id } = await next("paired");
    const role = await next("role");
    const { snapshot } = await next("snapshot");
    async function command(data, commandId = randomUUID()) {
      send({ type: "command", id: commandId, command: data });
      return next("ack", commandId);
    }
    return { id, role, snapshot, command, next, send };
  }
  try {
    const phone = await pair("Test iPhone");
    assert.equal(phone.role.controlling, true);
    const { revision, surface } = phone.snapshot;
    const move = {
      type: "move",
      revision,
      surface,
      corner: 0,
      gesture: randomUUID(),
      x: 0.51,
      y: 0.19,
      seq: 0,
      final: false,
    };
    assert.equal((await phone.command(move)).ok, true);
    const queued = phone.command({ ...move, x: 0.52, seq: 1 });
    const final = phone.command({ ...move, x: 0.53, seq: 2, final: true });
    assert.equal((await final).ok, true);
    await queued;
    assert.equal(app.selected.points[0].x, 0.53);
    assert.equal(app.undoStack.length, 1);
    const second = await pair("Test iPad");
    assert.equal(second.role.controlling, false);
    const append = {
      type: "append",
      id: second.snapshot.active,
      revision: second.snapshot.revision,
    };
    assert.equal((await second.command(append)).ok, false);
    const commandId = randomUUID();
    assert.equal((await phone.command(append, commandId)).ok, true);
    await phone.command(append, commandId);
    assert.equal(app.doc.play.show.clips.length, 1);
    await host.manage("transfer", second.id);
    assert.equal((await second.next("role")).controlling, true);
    assert.equal((await phone.command(append)).ok, false);
    await host.manage("revoke", second.id);
    assert.equal((await second.next("error")).error, "revoked");
    console.log(
      "Loopback TLS pairing, real editor movement, final undo, duplicate cue, transfer and revoke passed",
    );
  } finally {
    detach();
    for (const ws of sockets) ws.terminate();
    await host.close();
    rmSync(storageDir, { recursive: true, force: true });
  }
}
run().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
