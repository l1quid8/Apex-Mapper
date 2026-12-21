import assert from "node:assert/strict";
import test from "node:test";
import type { Lane } from "../src/document";
import { evaluate } from "../src/timeline";
import {
  loadWaveOverlay,
  overlaySignature,
  saveWaveOverlay,
  visibleCurvePoints,
  type WaveOverlay,
} from "../src/desk/timeline/waveOverlay";

const lane = (keys: [time: number, value: number, bend?: number][]): Lane => ({
  id: "lane-1",
  slotID: "slot-1",
  param: "opacity",
  keyframes: keys.map(([time, value, bend], i) => ({
    id: "k" + i,
    time,
    value,
    ...(bend != null ? { bend } : {}),
  })),
});

const yFor = (value: number, height: number, pad: number) =>
  pad + (1 - value) * (height - 2 * pad);

test("visibleCurvePoints maps values 0…1 to bottom…top with a pad inset", () => {
  const l = lane([
    [0, 0],
    [1, 1],
  ]);
  // A 100px card with 10px padding: values run between y = 90 and y = 10.
  const points = visibleCurvePoints(l, 0, 100, 0, 100, 100, 10, 100);
  assert.equal(points.length, 2);
  assert.deepEqual(points[0], { x: 0, y: yFor(0, 100, 10) });
  assert.deepEqual(points[1], { x: 100, y: yFor(1, 100, 10) });
  assert.equal(yFor(0, 100, 10), 90);
  assert.equal(yFor(1, 100, 10), 10);

  // The midpoint follows a straight segment.
  const mid = visibleCurvePoints(l, 0, 100, 50, 50, 100, 10, 1);
  assert.equal(mid.length, 1);
  assert.equal(mid[0].x, 0);
  assert.ok(Math.abs(mid[0].y - yFor(0.5, 100, 10)) < 1e-9);
});

test("visibleCurvePoints clips to the visible slice and keeps keys' flat lead-in and lead-out", () => {
  // Piece starts at 100px and is 200px wide; visible window is 150…250px.
  const l = lane([
    [0.25, 0.8],
    [0.75, 0.2],
  ]);
  const points = visibleCurvePoints(l, 100, 200, 150, 250, 80, 4, 25);
  assert.ok(points.length >= 2);
  // x is relative to fromPx, so the first point sits on the slice's left edge.
  assert.equal(points[0].x, 0);
  assert.equal(points[points.length - 1].x, 100);
  assert.ok(Math.abs(points[0].y - yFor(evaluate(l, 0.25), 80, 4)) < 1e-9);
  assert.ok(
    Math.abs(points[points.length - 1].y - yFor(evaluate(l, 0.75), 80, 4)) <
      1e-9,
  );

  // Before the first key and after the last key the curve stays flat.
  const edges = visibleCurvePoints(l, 100, 200, 100, 300, 80, 4, 100);
  assert.ok(Math.abs(edges[0].y - yFor(0.8, 80, 4)) < 1e-9);
  assert.ok(Math.abs(edges[edges.length - 1].y - yFor(0.2, 80, 4)) < 1e-9);

  // A piece entirely outside the visible slice draws nothing.
  assert.deepEqual(visibleCurvePoints(l, 0, 50, 60, 200, 80, 4), []);
  assert.deepEqual(visibleCurvePoints(l, 300, 50, 0, 250, 80, 4), []);
});

test("visibleCurvePoints follows bent segments like evaluate", () => {
  const l = lane([
    [0, 0, 1],
    [1, 1],
  ]);
  const points = visibleCurvePoints(l, 0, 200, 0, 200, 100, 10, 1);
  // 201 samples across 200px, one per pixel.
  assert.equal(points.length, 201);
  for (const x of [0, 25, 50, 100, 150, 199, 200]) {
    const p = points[x];
    assert.ok(
      Math.abs(p.y - yFor(evaluate(l, x / 200), 100, 10)) < 1e-9,
      `y at x=${x}`,
    );
  }
  // Positive bend rises early, so the quarter point sits above the straight line.
  const quarter = points[50].y,
    straight = yFor(0.25, 100, 10);
  assert.ok(quarter < straight - 10);
});

test("visibleCurvePoints handles degenerate sizes and empty lanes", () => {
  const l = lane([
    [0, 0],
    [1, 1],
  ]);
  assert.deepEqual(visibleCurvePoints(l, 0, 0, 0, 100, 80, 4), []);
  assert.deepEqual(visibleCurvePoints(l, 0, -5, 0, 100, 80, 4), []);
  assert.deepEqual(visibleCurvePoints(l, 0, 100, 50, 10, 80, 4), []);
  assert.deepEqual(visibleCurvePoints(lane([]), 0, 100, 0, 100, 80, 4), []);
  // A zero-height plot still returns points on the pad line.
  const flat = visibleCurvePoints(l, 0, 10, 0, 10, 2, 4, 10);
  assert.ok(flat.every((p) => Number.isFinite(p.x) && Number.isFinite(p.y)));
  // Non-finite steps fall back to one pixel.
  const bad = visibleCurvePoints(l, 0, 3, 0, 3, 80, 4, Number.NaN);
  assert.equal(bad.length, 4);
});

test("overlaySignature changes only when what is drawn changes", () => {
  const base: WaveOverlay = {
    label: "Opacity",
    entries: [
      {
        lane: lane([
          [0, 0.2],
          [1, 0.8],
        ]),
        startTicks: 0,
        durationTicks: 600,
      },
    ],
  };
  const clone: WaveOverlay = {
    label: "Renamed",
    entries: [
      {
        lane: lane([
          [0, 0.2],
          [1, 0.8],
        ]),
        startTicks: 0,
        durationTicks: 600,
      },
    ],
  };
  assert.equal(overlaySignature(base), overlaySignature(clone));
  assert.equal(overlaySignature(null), "");
  assert.equal(overlaySignature(undefined), "");

  const moved: WaveOverlay = {
    ...base,
    entries: [{ ...base.entries[0], startTicks: 1200 }],
  };
  const longer: WaveOverlay = {
    ...base,
    entries: [{ ...base.entries[0], durationTicks: 1200 }],
  };
  const bent: WaveOverlay = {
    ...base,
    entries: [
      {
        lane: lane([
          [0, 0.2, 0.5],
          [1, 0.8],
        ]),
        startTicks: 0,
        durationTicks: 600,
      },
    ],
  };
  const shifted: WaveOverlay = {
    ...base,
    entries: [
      {
        lane: lane([
          [0.1, 0.2],
          [1, 0.8],
        ]),
        startTicks: 0,
        durationTicks: 600,
      },
    ],
  };
  assert.notEqual(overlaySignature(base), overlaySignature(moved));
  assert.notEqual(overlaySignature(base), overlaySignature(longer));
  assert.notEqual(overlaySignature(base), overlaySignature(bent));
  assert.notEqual(overlaySignature(base), overlaySignature(shifted));
});

test("the overlay setting is remembered, with junk and failures treated as off", () => {
  const memory = new Map<string, string>();
  const storage = {
    getItem: (key: string) => memory.get(key) ?? null,
    setItem: (key: string, value: string) => {
      memory.set(key, value);
    },
  };
  assert.equal(loadWaveOverlay(storage), false);
  saveWaveOverlay(true, storage);
  assert.equal(loadWaveOverlay(storage), true);
  saveWaveOverlay(false, storage);
  assert.equal(loadWaveOverlay(storage), false);

  memory.set("mapper.timeline.waveOverlay.v1", "yes");
  assert.equal(loadWaveOverlay(storage), false);
  memory.set("mapper.timeline.waveOverlay.v1", "0");
  assert.equal(loadWaveOverlay(storage), false);

  const broken = {
    getItem: () => {
      throw new Error("blocked");
    },
    setItem: () => {
      throw new Error("blocked");
    },
  };
  assert.equal(loadWaveOverlay(broken), false);
  assert.doesNotThrow(() => saveWaveOverlay(true, broken));
  assert.equal(loadWaveOverlay(undefined), false);
});
