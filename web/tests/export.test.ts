import test from "node:test";
import assert from "node:assert/strict";
import { exportDoc } from "../src/exportDoc";

function run(save?: Parameters<typeof exportDoc>[3]) {
  const toasts: string[] = [];
  const fallback: string[] = [];
  return exportDoc(
    "a.mapping.json",
    "{}",
    (m) => toasts.push(m),
    save,
    (n) => fallback.push(n),
  ).then(() => ({ toasts, fallback }));
}

test("saved toasts the written file name", async () => {
  const r = await run(async () => ({ status: "saved", name: "b.json" }));
  assert.deepEqual(r.toasts, ["Exported b.json"]);
  assert.deepEqual(r.fallback, []);
});
test("cancelled never claims success", async () => {
  const r = await run(async () => ({ status: "cancelled" }));
  assert.deepEqual(r.toasts, ["Export cancelled"]);
});
test("failure toasts an error", async () => {
  const r = await run(async () => {
    throw new Error("disk full");
  });
  assert.deepEqual(r.toasts, ["Export failed · disk full"]);
});
test("browser download says started, not exported", async () => {
  const r = await run();
  assert.deepEqual(r.toasts, ["Download started · a.mapping.json"]);
  assert.deepEqual(r.fallback, ["a.mapping.json"]);
});
