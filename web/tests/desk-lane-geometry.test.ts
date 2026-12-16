import { test } from "node:test";
import assert from "node:assert/strict";
import {
  dragKey,
  hitKey,
  keyPoint,
  nudgeKey,
  toCurve,
} from "../src/desk/timeline/laneGeometry";

const size = { width: 400, height: 100 };
const keys = [
  { id: "a", time: 0, value: 0.2 },
  { id: "b", time: 0.25, value: 0.5 },
  { id: "c", time: 0.27, value: 1 },
  { id: "d", time: 1, value: 0.2 },
];

test("keyPoint puts time across and value up", () => {
  assert.deepEqual(keyPoint(keys[1], size), { x: 100, y: 50 });
  assert.deepEqual(keyPoint(keys[2], size), { x: 108, y: 0 });
});

test("hitKey picks the nearest keyframe in two dimensions, not by time alone", () => {
  // 7px right of b and 1px left of c, but level with b: b is nearer in 2-D.
  assert.equal(hitKey({ x: 107, y: 50 }, keys, size)?.id, "b");
  assert.equal(hitKey({ x: 107, y: 2 }, keys, size)?.id, "c");
});

test("hitKey returns null outside the radius and honours a custom radius", () => {
  assert.equal(hitKey({ x: 200, y: 50 }, keys, size), null);
  assert.equal(hitKey({ x: 100, y: 62 }, keys, size), null);
  assert.equal(hitKey({ x: 100, y: 62 }, keys, size, 14)?.id, "b");
  assert.equal(hitKey({ x: 0, y: 0 }, [], size), null);
});

test("hitKey with zero height measures distance from the row centre line", () => {
  const flat = { width: 400, height: 0 };
  assert.equal(hitKey({ x: 103, y: 4 }, keys, flat)?.id, "b");
  assert.equal(hitKey({ x: 103, y: 12 }, keys, flat), null);
});

test("toCurve maps a point to clamped time and value", () => {
  assert.deepEqual(toCurve({ x: 100, y: 25 }, size), {
    time: 0.25,
    value: 0.75,
  });
  assert.deepEqual(toCurve({ x: -40, y: 500 }, size), { time: 0, value: 0 });
  assert.deepEqual(toCurve({ x: 900, y: -20 }, size), { time: 1, value: 1 });
  assert.deepEqual(toCurve({ x: 50, y: 0 }, { width: 400, height: 0 }), {
    time: 0.125,
    value: 0,
  });
});

test("dragKey moves from the key's own position by the pointer delta", () => {
  const moved = dragKey(keys[1], { dx: 40, dy: -20 }, size, false);
  assert.ok(Math.abs(moved.time - 0.35) < 1e-9);
  assert.ok(Math.abs(moved.value - 0.7) < 1e-9);
  // No movement leaves the key where it was, wherever the pointer went down.
  assert.deepEqual(dragKey(keys[1], { dx: 0, dy: 0 }, size, false), {
    time: 0.25,
    value: 0.5,
  });
});

test("dragKey with shift locks to the dominant axis", () => {
  const horizontal = dragKey(keys[1], { dx: 40, dy: -10 }, size, true);
  assert.ok(Math.abs(horizontal.time - 0.35) < 1e-9);
  assert.equal(horizontal.value, 0.5);
  const vertical = dragKey(keys[1], { dx: 8, dy: -30 }, size, true);
  assert.equal(vertical.time, 0.25);
  assert.ok(Math.abs(vertical.value - 0.8) < 1e-9);
});

test("dragKey clamps to the curve and ignores value when there is no height", () => {
  assert.deepEqual(dragKey(keys[1], { dx: 1000, dy: -1000 }, size, false), {
    time: 1,
    value: 1,
  });
  assert.deepEqual(
    dragKey(keys[1], { dx: 40, dy: -50 }, { width: 400, height: 0 }, false),
    { time: 0.35, value: 0.5 },
  );
});

test("nudgeKey steps time and value by 0.01, or 0.1 with shift", () => {
  const near = (a: number, b: number) => Math.abs(a - b) < 1e-9;
  let n = nudgeKey(keys[1], "ArrowRight", false)!;
  assert.ok(near(n.time, 0.26) && near(n.value, 0.5));
  n = nudgeKey(keys[1], "ArrowLeft", true)!;
  assert.ok(near(n.time, 0.15) && near(n.value, 0.5));
  n = nudgeKey(keys[1], "ArrowUp", true)!;
  assert.ok(near(n.time, 0.25) && near(n.value, 0.6));
  n = nudgeKey(keys[1], "ArrowDown", false)!;
  assert.ok(near(n.value, 0.49));
  assert.deepEqual(nudgeKey(keys[3], "ArrowRight", false), {
    time: 1,
    value: 0.2,
  });
  assert.equal(nudgeKey(keys[1], "Enter", false), null);
});
