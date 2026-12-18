import assert from "node:assert/strict";
import test from "node:test";
import {
  computePeaks,
  waveformBins,
  waveformColumns,
  waveformRange,
} from "../src/desk/timeline/waveform";

test("computePeaks keeps the loudest sample in each slice across channels", () => {
  const left = new Float32Array([0, 0.2, 0.8, 0.1, 0, 0, 0, 0]);
  const right = new Float32Array([0.1, 0, 0.3, 0.5, 0, 0, 0.4, 0]);
  // Four slices of two frames: 0.2, 0.8, 0, 0.4, scaled to a loudest bin of 1.
  assert.deepEqual(computePeaks([left, right], 4), [0.25, 1, 0, 0.5]);
});

test("computePeaks handles silence, missing channels and bad samples", () => {
  assert.deepEqual(computePeaks([new Float32Array(8)], 4), [0, 0, 0, 0]);
  assert.deepEqual(computePeaks([], 4), [0, 0, 0, 0]);
  assert.deepEqual(computePeaks([new Float32Array(8)], 0), []);
  assert.deepEqual(
    computePeaks([new Float32Array([Number.NaN, Infinity, 0.5, -0.25])], 2),
    [0, 1],
  );
  // A shorter channel stops at its own end instead of reading past it.
  assert.deepEqual(
    computePeaks([new Float32Array([1, 0, 1, 0]), new Float32Array([0])], 2),
    [1, 1],
  );
});

test("waveformColumns takes the max peak under each drawn column", () => {
  assert.deepEqual(waveformColumns([0, 0.2, 1, 0.4, 0.1, 0.8], 3), [
    0.2, 1, 0.8,
  ]);
  assert.deepEqual(waveformColumns([0, 1], 4), [0, 0, 1, 1]);
  assert.deepEqual(waveformColumns([], 3), [0, 0, 0]);
  assert.deepEqual(waveformColumns([0.5, Number.NaN, 1], 2), [0.5, 1]);
  assert.deepEqual(waveformColumns([1, 1], 0), []);
});

test("waveformBins scales with duration and stays within its limits", () => {
  assert.equal(waveformBins(0), 64);
  assert.equal(waveformBins(-3), 64);
  assert.equal(waveformBins(Number.NaN), 64);
  assert.equal(waveformBins(1), 160);
  assert.equal(waveformBins(600), 32768);
});

test("waveformRange keeps a visible slice at the same columns as the full draw", () => {
  const peaks = [0, 0.2, 1, 0.4, 0.1, 0.8],
    full = waveformColumns(peaks, 12);
  assert.deepEqual(waveformRange(peaks, 12, 4, 5), full.slice(4, 9));
  assert.deepEqual(waveformRange(peaks, 12, 0, 0), []);
  // A range running past the card stops at its last column.
  assert.deepEqual(waveformRange(peaks, 12, 10, 4), [full[10], full[11], 0, 0]);
  assert.deepEqual(waveformRange([], 12, 0, 4), [0, 0, 0, 0]);
  assert.deepEqual(waveformRange(peaks, 0, 0, 3), [0, 0, 0]);
});
