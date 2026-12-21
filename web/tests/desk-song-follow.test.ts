import assert from "node:assert/strict";
import test from "node:test";
import {
  clipLoudness,
  FOLLOW_MAX_KEYS,
  FOLLOW_TOLERANCE,
  followRange,
  loudnessAt,
  thin,
  traceSong,
} from "../src/desk/timeline/songFollow";

// 10 s track, 10 bins per second: silent first half, loud second half.
const step = Array.from({ length: 100 }, (_, i) => (i < 50 ? 0 : 1));

test("loudnessAt averages the bins around a moment and is silent outside the track", () => {
  assert.equal(loudnessAt(step, 10, 2), 0);
  assert.equal(loudnessAt(step, 10, 8), 1);
  // Window 0.2 s centred on the step edge covers two silent and two loud bins.
  assert.equal(loudnessAt(step, 10, 5), 0.5);
  assert.equal(loudnessAt(step, 10, -1), 0);
  assert.equal(loudnessAt(step, 10, 10), 0);
  assert.equal(loudnessAt([], 10, 1), 0);
  assert.equal(loudnessAt([NaN, 2, -1, 0.5], 4, 1.5, 4), (0 + 1 + 0 + 0.5) / 4);
});

test("followRange keeps the curve's top, starts at 0, and speed rests at stopped", () => {
  assert.deepEqual(followRange([0.4, 0.8]), { low: 0, high: 0.8 });
  assert.deepEqual(followRange([0.02, 0.02]), { low: 0, high: 1 });
  assert.deepEqual(followRange([]), { low: 0, high: 1 });
  assert.deepEqual(followRange([0.9], "speed"), { low: 0.5, high: 0.9 });
  assert.deepEqual(followRange([0.5], "speed"), { low: 0.5, high: 1 });
});

test("thin keeps the ends and corners and drops points on straight runs", () => {
  const pts = [0, 0.25, 0.5, 0.75, 1].map((time) => ({
    time,
    value: time <= 0.5 ? time * 2 : 1,
  }));
  assert.deepEqual(
    thin(pts, 0.01).map((p) => p.time),
    [0, 0.5, 1],
  );
  assert.equal(thin(pts.slice(0, 2), 0.01).length, 2);
});

test("traceSong maps silence to low and the clip's loudest moment to high", () => {
  const keys = traceSong(step, 10, 0, 10, { low: 0.1, high: 0.9 });
  assert.equal(keys[0].time, 0);
  assert.equal(keys.at(-1)!.time, 1);
  for (let i = 1; i < keys.length; i++)
    assert.ok(keys[i].time > keys[i - 1].time);
  const at = (t: number) => keys.find((k) => Math.abs(k.time - t) < 0.05);
  assert.ok(keys.every((k) => k.value >= 0.1 && k.value <= 0.9));
  assert.equal(keys[0].value, 0.1);
  // A long flat stretch is thinned to its ends, and the step survives.
  assert.ok(keys.length < 12, "thinned to " + keys.length);
  assert.ok(keys.some((k) => k.time > 0.45 && k.time < 0.55));
  assert.equal(at(0.8)?.value ?? 0.9, 0.9);
});

test("traceSong reads the song at the clip's own place in the show", () => {
  // A clip from 5 s to 10 s only hears the loud half, so it sits at high.
  const keys = traceSong(step, 10, 5.5, 4, { low: 0, high: 1 });
  assert.deepEqual(
    keys.map((k) => k.value),
    [1, 1],
  );
  // A clip after the song ends is silent: one flat line at low.
  assert.deepEqual(
    traceSong(step, 10, 20, 4, { low: 0.3, high: 1 }).map((k) => k.value),
    [0.3, 0.3],
  );
  assert.deepEqual(traceSong([], 10, 0, 4, { low: 0, high: 1 }), []);
  assert.deepEqual(traceSong(step, 10, 0, 0, { low: 0, high: 1 }), []);
});

test("traceSong caps very busy curves while keeping their ends", () => {
  // Alternating loud and quiet every bin across a 10 minute clip.
  const busy = Array.from({ length: 6000 }, (_, i) => (i % 3 === 0 ? 1 : 0.1));
  const noisy = Array.from({ length: 6000 }, (_, i) =>
    Math.abs(Math.sin(i * 0.37) * Math.sin(i * 0.011)),
  );
  for (const peaks of [busy, noisy]) {
    const keys = traceSong(peaks, 600, 0, 600, { low: 0, high: 1 });
    assert.ok(keys.length <= FOLLOW_MAX_KEYS, String(keys.length));
    assert.equal(keys[0].time, 0);
    assert.equal(keys.at(-1)!.time, 1);
  }
  assert.ok(FOLLOW_TOLERANCE > 0);
});

test("pieces of a split row share one loudness scale so they meet at the cut", () => {
  // Quiet left piece (0.5) and loud right piece (1): on the row scale the
  // quiet piece reaches only half way; on its own it would reach the top.
  const ramp = Array.from({ length: 100 }, (_, i) => (i < 50 ? 0.5 : 1));
  const row = Math.max(
    clipLoudness(ramp, 10, 0, 4),
    clipLoudness(ramp, 10, 6, 4),
  );
  assert.equal(row, 1);
  assert.equal(clipLoudness(ramp, 10, 0, 4), 0.5);
  assert.deepEqual(
    traceSong(ramp, 10, 0, 4, { low: 0, high: 1 }, row).map((k) => k.value),
    [0.5, 0.5],
  );
  assert.deepEqual(
    traceSong(ramp, 10, 0, 4, { low: 0, high: 1 }).map((k) => k.value),
    [1, 1],
  );
  assert.equal(clipLoudness([], 10, 0, 4), 0);
});
