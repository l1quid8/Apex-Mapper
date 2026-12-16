import { test } from "node:test";
import assert from "node:assert/strict";
import {
  BEND_HALF,
  FLAT,
  KEY_HALF,
  KEY_HALF_COLLAPSED,
  bendHandles,
  bendText,
  dragBend,
  dragKey,
  drawnX,
  hitBend,
  hitKey,
  hitSegment,
  keyHalf,
  nudgeBend,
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

// Bends: a rising segment a→b, a flat b→c, and a falling c→d.
const bent = [
  { id: "a", time: 0, value: 0.2, bend: 0.5 },
  { id: "b", time: 0.5, value: 0.8 },
  { id: "c", time: 0.6, value: 0.8 + FLAT / 2, bend: 1 },
  { id: "d", time: 1, value: 0.2 },
];

test("bendHandles sits mid-time on the curve and skips flat segments", () => {
  const hs = bendHandles(bent);
  assert.deepEqual(
    hs.map((h) => [h.id, h.index]),
    [
      ["a", 0],
      ["c", 2],
    ],
  );
  // a→b: m = 0.5 + 0.45 × 0.5 = 0.725 of the way from 0.2 to 0.8.
  assert.equal(hs[0].time, 0.25);
  assert.ok(Math.abs(hs[0].value - (0.2 + 0.6 * 0.725)) < 1e-9);
  assert.equal(hs[0].bend, 0.5);
  // c→d falls; a straight one would sit halfway.
  const straight = bendHandles([{ ...bent[0], bend: 0 }, bent[1]]);
  assert.equal(straight[0].value, 0.5);
  assert.equal(bendHandles([bent[3]]).length, 0);
});

test("hitBend finds handles within the radius only", () => {
  const hs = bendHandles(bent);
  const p = keyPoint(hs[0], size);
  assert.equal(hitBend({ x: p.x + 3, y: p.y - 3 }, hs, size)?.id, "a");
  assert.equal(hitBend({ x: p.x + 20, y: p.y }, hs, size), null);
});

test("hitSegment follows the bent curve within 6px vertically", () => {
  // At t = 0.25 the bent a→b curve is at the handle, not the straight midpoint.
  const h = bendHandles(bent)[0];
  const y = (1 - h.value) * size.height;
  assert.equal(hitSegment({ x: 100, y: y + 5 }, bent, size)?.id, "a");
  assert.equal(hitSegment({ x: 100, y: y + 8 }, bent, size), null);
  assert.equal(hitSegment({ x: 100, y: 50 }, bent, size), null);
  // The flat b→c segment cannot be bent.
  assert.equal(hitSegment({ x: 220, y: 20 }, bent, size), null);
  // Nothing to hit on a collapsed row.
  assert.equal(
    hitSegment({ x: 100, y: 0 }, bent, { width: 400, height: 0 }),
    null,
  );
});

test("dragBend moves the handle by the pointer's movement", () => {
  const h = bendHandles(bent)[0];
  assert.equal(dragBend(h, 0, size), 0.5);
  // 0.6 of span = 60px; raising the handle 13.5px adds 0.135/0.6/0.45 = 0.5.
  assert.ok(Math.abs(dragBend(h, -13.5, size) - 1) < 1e-6);
  assert.ok(Math.abs(dragBend(h, 13.5, size) - 0) < 1e-6);
  assert.equal(dragBend(h, -500, size), 1);
  assert.equal(dragBend(h, 500, size), -1);
  // On a falling segment, dragging down raises the bend.
  const f = bendHandles([
    { id: "x", time: 0, value: 0.8 },
    { id: "y", time: 1, value: 0.2 },
  ])[0];
  assert.ok(dragBend(f, 10, size) > 0);
  assert.equal(dragBend(h, 30, { width: 400, height: 0 }), 0.5);
});

test("nudgeBend moves the handle the way the arrow points", () => {
  const [up, down] = bendHandles(bent);
  assert.equal(nudgeBend(up, "ArrowUp", false), 0.55);
  assert.equal(nudgeBend(up, "ArrowDown", true), 0.25);
  // Falling segment: ArrowUp lowers the bend; it stays within -1…1.
  assert.equal(down.bend, 1);
  assert.equal(nudgeBend(down, "ArrowUp", false), 0.95);
  assert.equal(nudgeBend(down, "ArrowDown", true), 1);
  assert.equal(nudgeBend(up, "ArrowLeft", false), null);
  // Repeated small steps land on round numbers.
  let h = { ...up, bend: 0 };
  for (let i = 0; i < 3; i++)
    h = { ...h, bend: nudgeBend(h, "ArrowUp", false)! };
  assert.equal(h.bend, 0.15);
});

test("drawnX keeps a mark inside its piece and centres it on a tiny one", () => {
  // A mark wants to sit at the piece's very edge; it is pulled half inside.
  assert.equal(drawnX(0, 400, KEY_HALF), KEY_HALF);
  assert.equal(drawnX(400, 400, KEY_HALF), 400 - KEY_HALF);
  assert.equal(drawnX(200, 400, KEY_HALF), 200);
  // Collapsed diamonds reach further, so they are pulled further in.
  assert.ok(KEY_HALF_COLLAPSED > KEY_HALF);
  assert.equal(drawnX(0, 400, KEY_HALF_COLLAPSED), KEY_HALF_COLLAPSED);
  assert.equal(drawnX(0, 400, BEND_HALF), BEND_HALF);
  // A piece too narrow for both halves centres the mark instead of going negative.
  assert.equal(drawnX(0, 6, KEY_HALF), 3);
  assert.equal(drawnX(6, 6, KEY_HALF), 3);
  // Once a piece is wide enough for both halves, no mark ever leaves it.
  for (const w of [13, 40, 400]) {
    for (const x of [-5, 0, w / 2, w, w + 5]) {
      const d = drawnX(x, w, KEY_HALF_COLLAPSED);
      assert.ok(
        d - KEY_HALF_COLLAPSED >= -1e-9 && d + KEY_HALF_COLLAPSED <= w + 1e-9,
      );
    }
  }
});

test("hitKey measures marks where they are drawn, not where the curve is", () => {
  // The end keys sit at the piece's edges on the curve but are drawn 5.75px in.
  // A pointer on the drawn dot hits it; a pointer out past the edge does not.
  assert.equal(hitKey({ x: KEY_HALF, y: 80 }, keys, size)?.id, "a");
  assert.equal(
    hitKey({ x: size.width - KEY_HALF, y: 80 }, keys, size)?.id,
    "d",
  );
  assert.equal(hitKey({ x: -20, y: 80 }, keys, size), null);
  assert.equal(hitKey({ x: size.width + 20, y: 80 }, keys, size), null);
});

test("two marks clamped onto the same x split the space at their midpoint", () => {
  // A 6px piece: both keys clamp to x = 3, so the midpoint is 3 too.
  const tiny = { width: 6, height: 100 };
  const two = [
    { id: "l", time: 0, value: 0.5 },
    { id: "r", time: 1, value: 0.5 },
  ];
  assert.equal(hitKey({ x: 3, y: 50 }, two, tiny), two[0]);
  // A 9 px piece, as a short split leaves at default zoom: both endpoints draw
  // at its centre. Right of the pile reaches the trailing key, left the leading
  // one, so the end key can still be grabbed and dragged.
  const short = { width: 9, height: 100 };
  const ends = [
    { id: "k0", time: 0, value: 0.5 },
    { id: "k1", time: 1, value: 0.5 },
  ];
  assert.deepEqual(
    [0.5, 3, 4.5, 6, 8.5].map((x) => hitKey({ x, y: 50 }, ends, short)?.id),
    ["k0", "k0", "k0", "k1", "k1"],
  );
  // Three keys piled at that centre each keep a stretch of the piece, split by
  // where they sit in time: left of the pile, the middle, then the right.
  const three = [
    { id: "a", time: 0, value: 0.5 },
    { id: "b", time: 0.5, value: 0.5 },
    { id: "c", time: 1, value: 0.5 },
  ];
  assert.deepEqual(
    [1, 5, 8].map((x) => hitKey({ x, y: 50 }, three, short)?.id),
    ["a", "b", "c"],
  );
  // Neighbours that clamp onto different x split at their midpoint: a pointer
  // left of the split reaches only the leading mark, right of it only the next.
  const narrow = { width: 16, height: 100 };
  const pair = [
    { id: "first", time: 0, value: 0.5 },
    { id: "second", time: 1, value: 0.5 },
  ];
  const lx = drawnX(0, narrow.width, KEY_HALF),
    rx = drawnX(narrow.width, narrow.width, KEY_HALF);
  assert.equal(hitKey({ x: lx, y: 50 }, pair, narrow)?.id, "first");
  assert.equal(hitKey({ x: rx, y: 50 }, pair, narrow)?.id, "second");
  const mid = (lx + rx) / 2;
  assert.equal(hitKey({ x: mid - 0.5, y: 50 }, pair, narrow)?.id, "first");
  assert.equal(hitKey({ x: mid + 0.5, y: 50 }, pair, narrow)?.id, "second");
});

test("keys piled on one x but standing apart vertically keep their own hit areas", () => {
  // Two keys clamped to the same drawn x, 8px apart vertically. Dragging from
  // the centre of either one grabs that key — the later one in time must not
  // steal the click just because a time split would put the pointer on its side.
  const piece = { width: 20, height: 100 };
  const pair = [
    { id: "upper", time: 0.05, value: 0.5 },
    { id: "lower", time: 0.2, value: 0.42 },
  ];
  const x = drawnX(0.05 * piece.width, piece.width, KEY_HALF);
  assert.equal(x, drawnX(0.2 * piece.width, piece.width, KEY_HALF));
  assert.equal(hitKey({ x, y: 50 }, pair, piece)?.id, "upper");
  assert.equal(hitKey({ x, y: 58 }, pair, piece)?.id, "lower");
  // Within a mark's drawn half-extent (5.75px here) they are still piled, so
  // the time split holds and right of the pile picks the trailing key.
  const close = [
    { id: "upper", time: 0.05, value: 0.5 },
    { id: "lower", time: 0.2, value: 0.48 },
  ];
  assert.equal(hitKey({ x, y: 50 }, close, piece)?.id, "lower");
});

test("two pieces either side of a seam keep their end marks apart", () => {
  // The left piece's last key and the right piece's first key sit at the seam
  // in time, but each is drawn inside its own piece, so the boxes cannot meet.
  const left = { width: 100, height: 100 },
    right = { width: 100, height: 100 };
  const l = drawnX(left.width, left.width, KEY_HALF);
  const r = drawnX(0, right.width, KEY_HALF);
  assert.ok(l + KEY_HALF <= left.width);
  assert.ok(r - KEY_HALF >= 0);
  // A pointer just inside the left piece reaches the left end key, not the
  // right one, and the other way round.
  const lk = [{ id: "lk", time: 1, value: 0.5 }];
  const rk = [{ id: "rk", time: 0, value: 0.5 }];
  assert.equal(hitKey({ x: left.width - 0.5, y: 50 }, lk, left)?.id, "lk");
  assert.equal(hitKey({ x: 0.5, y: 50 }, rk, right)?.id, "rk");
});

test("bend handles are contained the same way as keyframes", () => {
  const rising = [
    { id: "a", time: 0, value: 0.2 },
    { id: "b", time: 1, value: 0.9 },
  ];
  const h = bendHandles(rising)[0];
  // A roomy piece leaves the handle at mid-time, where the curve is.
  const roomy = { width: 400, height: 100 };
  assert.equal(drawnX(h.time * roomy.width, roomy.width, BEND_HALF), 200);
  // A piece too narrow for the diamond centres the handle, still inside.
  const tiny = { width: 8, height: 100 };
  const x = drawnX(h.time * tiny.width, tiny.width, BEND_HALF);
  assert.equal(x, 4);
  const y = (1 - h.value) * tiny.height;
  assert.equal(hitBend({ x, y }, [h], tiny)?.id, "a");
  // A piece just wide enough keeps the diamond's edges inside its own bounds.
  const narrow = { width: 13, height: 100 };
  const nx = drawnX(h.time * narrow.width, narrow.width, BEND_HALF);
  assert.ok(nx - BEND_HALF >= 0 && nx + BEND_HALF <= narrow.width);
});

test("bendText reads Straight or a signed percent", () => {
  assert.equal(bendText(0), "Straight");
  assert.equal(bendText(0.004), "Straight");
  assert.equal(bendText(0.4), "+40%");
  assert.equal(bendText(-1), "-100%");
});
