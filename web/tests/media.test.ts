import test from "node:test";
import assert from "node:assert/strict";
import {
  MAX_FILE_BYTES,
  createMediaStore,
  describeError,
  desktopRequested,
  formatBytes,
  kindOf,
  memoryBackend,
  validateEntry,
} from "../src/media";

const blob = (body: string, type = "video/mp4") =>
  new Blob([body], { type }) as Blob;

test("desktop flag is opt-in and off in a plain browser", () => {
  assert.equal(desktopRequested(""), false);
  assert.equal(desktopRequested("?focus"), false);
  assert.equal(desktopRequested("?desktop"), true);
  assert.equal(desktopRequested("?desktop=1&focus"), true);
  assert.equal(desktopRequested("?desktop=0"), false);
  assert.equal(desktopRequested("?desktop=false"), false);
});

test("media kind comes from the MIME type, then the extension", () => {
  assert.equal(kindOf(blob("x", "image/png"), "a.bin"), "image");
  assert.equal(kindOf(blob("x", "video/quicktime"), "a.mov"), "video");
  assert.equal(kindOf(blob("x", ""), "frame.JPG"), "image");
  assert.equal(kindOf(blob("x", ""), "clip.mp4"), "video");
  assert.equal(kindOf(blob("x", "application/octet-stream"), "a.png"), "image");
});

test("stored rows are validated before they reach the renderer", () => {
  const good = validateEntry({
    name: "loop.mp4",
    blob: blob("abc"),
    kind: "video",
    savedAt: new Date().toISOString(),
  });
  assert.ok(good);
  assert.equal(good!.name, "loop.mp4");
  assert.equal(good!.size, 3);
  assert.equal(good!.type, "video/mp4");
  assert.equal(validateEntry(null), null);
  assert.equal(validateEntry("loop.mp4"), null);
  assert.equal(validateEntry({ blob: blob("a") }), null);
  assert.equal(validateEntry({ name: "   ", blob: blob("a") }), null);
  assert.equal(validateEntry({ name: "a".repeat(256), blob: blob("a") }), null);
  assert.equal(validateEntry({ name: "a.mp4", blob: "nope" }), null);
  // Unknown kind is derived from the name instead of trusted blindly.
  assert.equal(
    validateEntry({ name: "still.png", blob: blob("a", ""), kind: "bogus" })!
      .kind,
    "image",
  );
  // A bad timestamp falls back to the epoch so sorting never sees NaN.
  assert.equal(
    validateEntry({ name: "a.mp4", blob: blob("a"), savedAt: "never" })!
      .savedAt,
    new Date(0).toISOString(),
  );
});

test("a row over the size limit is rejected", () => {
  const huge = {
    size: MAX_FILE_BYTES + 1,
    slice: () => new Blob(),
  } as unknown as Blob;
  assert.equal(validateEntry({ name: "big.mp4", blob: huge }), null);
});

test("bytes and errors read like plain English", () => {
  assert.equal(formatBytes(512), "512 B");
  assert.equal(formatBytes(2048), "2.0 KB");
  assert.equal(formatBytes(5 * 1024 * 1024), "5.0 MB");
  assert.equal(formatBytes(3 * 1024 * 1024 * 1024), "3.0 GB");
  assert.equal(formatBytes(-1), "—");
  assert.equal(formatBytes(Number.NaN), "—");
  const quota = new Error("no room");
  quota.name = "QuotaExceededError";
  assert.match(describeError(quota), /disk space/);
  const blocked = new Error("nope");
  blocked.name = "SecurityError";
  assert.match(describeError(blocked), /blocked/);
  assert.equal(describeError(new Error("disk gone")), "disk gone");
  assert.equal(describeError(undefined), "Media storage failed");
});

test("the store saves, lists newest first, loads and removes", async () => {
  const store = createMediaStore(memoryBackend());
  assert.deepEqual(await store.list(), []);
  await store.save("older.mp4", blob("one"));
  const first = await store.load("older.mp4");
  assert.ok(first);
  assert.equal(first!.kind, "video");
  await store.save("still.png", blob("two", "image/png"));
  const rows = await store.list();
  assert.equal(rows.length, 2);
  assert.equal(rows.find((r) => r.name === "still.png")!.kind, "image");
  assert.ok(rows[0].savedAt >= rows[1].savedAt);
  await store.remove("older.mp4");
  assert.equal(await store.load("older.mp4"), undefined);
  await store.clear();
  assert.deepEqual(await store.list(), []);
});

test("a saved name is trimmed before it becomes a key", async () => {
  const backend = memoryBackend();
  const store = createMediaStore(backend);
  const entry = await store.save("  spaced.mp4  ", blob("a"));
  assert.equal(entry.name, "spaced.mp4");
  assert.deepEqual(
    (await backend.all()).map((r) => r.name),
    ["spaced.mp4"],
  );
  await store.remove(entry.name);
  assert.deepEqual(await backend.all(), []);
});

test("saving over a name replaces the row instead of duplicating it", async () => {
  const store = createMediaStore(memoryBackend());
  await store.save("clip.mp4", blob("short"));
  await store.save("clip.mp4", blob("a much longer file"));
  const rows = await store.list();
  assert.equal(rows.length, 1);
  assert.equal(rows[0].size, "a much longer file".length);
});

test("a corrupt or oversized row never lists", async () => {
  const backend = memoryBackend();
  const store = createMediaStore(backend);
  await backend.put({
    name: "ok.mp4",
    blob: blob("a"),
    kind: "video",
    type: "",
    size: 1,
    savedAt: new Date().toISOString(),
  });
  await backend.put({ name: "bad.mp4" } as never);
  const rows = await store.list();
  assert.deepEqual(
    rows.map((r) => r.name),
    ["ok.mp4"],
  );
});

test("saving an oversized file fails with a readable message", async () => {
  const store = createMediaStore(memoryBackend());
  const huge = {
    size: MAX_FILE_BYTES + 1,
    type: "video/mp4",
    slice: () => new Blob(),
  } as unknown as Blob;
  await assert.rejects(() => store.save("big.mp4", huge), /too large/i);
});
