import test from "node:test";
import assert from "node:assert/strict";
import type { Clip } from "../src/document";
import {
  reorderIndex,
  snap,
  starts,
  trimEnd,
  trimStart,
} from "../src/desk/timeline/clipMath";

const clip = (durationTicks: number, sourceStartTicks = 0): Clip => ({
  id: String(Math.random()),
  sceneID: "s",
  durationTicks,
  sourceStartTicks,
  apexParamLanes: [],
});

test("starts are the running sum of durations", () => {
  assert.deepEqual(starts([]), []);
  assert.deepEqual(starts([clip(600), clip(1200), clip(300)]), [0, 600, 1800]);
});

test("reorderIndex swaps once the dragged centre passes a neighbour's centre", () => {
  // Three 600-tick clips: centres at 300, 900, 1500.
  const clips = [clip(600), clip(600), clip(600)];
  assert.equal(reorderIndex(clips, 0, 300), 0);
  assert.equal(reorderIndex(clips, 0, 899), 0);
  assert.equal(reorderIndex(clips, 0, 901), 1);
  assert.equal(reorderIndex(clips, 0, 1501), 2);
  assert.equal(reorderIndex(clips, 0, 99999), 2);
  assert.equal(reorderIndex(clips, 2, 1500), 2);
  assert.equal(reorderIndex(clips, 2, 899), 1);
  assert.equal(reorderIndex(clips, 2, -50), 0);
  assert.equal(reorderIndex(clips, 1, 900), 1);
  assert.equal(reorderIndex([clip(600)], 0, 5000), 0);
});

test("reorderIndex accounts for different widths", () => {
  // Centres: [0] 1500, [1] 3300, [2] 3900.
  const clips = [clip(3000), clip(600), clip(600)];
  assert.equal(reorderIndex(clips, 2, 3400), 2);
  assert.equal(reorderIndex(clips, 2, 3200), 1);
  assert.equal(reorderIndex(clips, 2, 1400), 0);
  assert.equal(reorderIndex(clips, 0, 3301), 1);
  assert.equal(reorderIndex(clips, 0, 3901), 2);
});

test("trimEnd changes only the duration, floors at 60 and keeps whole ticks", () => {
  assert.deepEqual(trimEnd(clip(1800), 120), { durationTicks: 1920 });
  assert.deepEqual(trimEnd(clip(1800), -600.4), { durationTicks: 1200 });
  assert.deepEqual(trimEnd(clip(1800), -5000), { durationTicks: 60 });
  assert.deepEqual(trimEnd(clip(40), 0), { durationTicks: 60 });
});

test("trimStart moves the source start by the same amount", () => {
  assert.deepEqual(trimStart(clip(1800, 0), 300), {
    durationTicks: 1500,
    sourceStartTicks: 300,
  });
  assert.deepEqual(trimStart(clip(1800, 600), -200.6), {
    durationTicks: 2001,
    sourceStartTicks: 399,
  });
});

test("trimStart floors the source start at 0 and the duration at 60", () => {
  assert.deepEqual(trimStart(clip(1800, 100), -400), {
    durationTicks: 2200,
    sourceStartTicks: 0,
  });
  assert.deepEqual(trimStart(clip(1800, 0), 5000), {
    durationTicks: 60,
    sourceStartTicks: 1740,
  });
  const r = trimStart(clip(1800, 0), 1739.6);
  assert.ok(Number.isInteger(r.durationTicks));
  assert.ok(Number.isInteger(r.sourceStartTicks));
  assert.equal(r.durationTicks, 60);
});

test("snap picks the nearest candidate within the threshold", () => {
  assert.equal(snap(1000, [600, 1200, 1030], 40), 1030);
  assert.equal(snap(1000, [600, 1200], 40), 1000);
  assert.equal(snap(1000, [], 40), 1000);
  assert.equal(snap(1000, [960, 1035], 40), 1035);
  assert.equal(snap(1000, [1040], 40), 1040);
  assert.equal(snap(1000.4, [], 40), 1000);
});
