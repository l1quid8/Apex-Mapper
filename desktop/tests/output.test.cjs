const test = require("node:test");
const assert = require("node:assert/strict");
const { target, choices } = require("../output.cjs");
const displays = [
  {
    id: 42,
    label: "Left",
    bounds: { x: -1600, y: 0, width: 1600, height: 900 },
    scaleFactor: 2,
  },
];
test("uses logical window bounds and physical render pixels", () => {
  const [item] = choices(displays);
  assert.deepEqual(item, {
    name: "mapper-display-42",
    label: "Left",
    width: 3200,
    height: 1800,
  });
  const placement = target("about:blank", item.name, displays);
  assert.equal(placement.x, -1600);
  assert.equal(placement.frame, false);
  assert.equal(placement.width, 1600);
});
test("rejects unknown windows, navigation and unplugged targets", () => {
  assert.equal(
    target("file:///tmp/index.html", "mapper-preview", displays),
    null,
  );
  assert.equal(target("about:blank", "other", displays), null);
  assert.equal(target("about:blank", "mapper-display-42", []), null);
  assert.equal(target("about:blank", "mapper-preview", []).width, 800);
});
