import { test } from "node:test";
import assert from "node:assert/strict";
import {
  buildDuration,
  canvasSize,
  edgeProgress,
  fade,
  gridProgress,
  hold,
  isComplete,
  letterCell,
  letterProgress,
  letterSpans,
  sparkOpacity,
  wantsSplash,
} from "../src/splashArtwork";

test("splash timing matches iOS: 1.2s build, 2.0s hold, 0.4s fade", () => {
  assert.equal(buildDuration, 1.2);
  assert.equal(hold, 2.0);
  assert.equal(fade, 0.4);
  assert.ok(hold - buildDuration >= 0.8, "finished logo stays up to be read");
});

test("every part of the build has finished by the end of the build", () => {
  assert.equal(edgeProgress(buildDuration), 1);
  assert.equal(gridProgress(buildDuration), 1);
  letterSpans.forEach((_, i) =>
    assert.equal(letterProgress(i, buildDuration), 1),
  );
  assert.equal(sparkOpacity(edgeProgress(buildDuration)), 0);
  assert.ok(isComplete(buildDuration));
  assert.ok(!isComplete(buildDuration - 0.01));
});

test("nothing is drawn at the first frame", () => {
  assert.equal(edgeProgress(0), 0);
  assert.equal(gridProgress(0), 0);
  letterSpans.forEach((_, i) => assert.equal(letterProgress(i, 0), 0));
  assert.equal(sparkOpacity(0), 0);
});

test("letter cells don't overlap and stay on the canvas", () => {
  const cells = letterSpans.map(letterCell);
  cells.forEach(([x, y, w, h], i) => {
    assert.ok(x >= 0 && x + w <= canvasSize.width);
    assert.equal(y + h, canvasSize.height);
    if (i > 0) {
      const [px, , pw] = cells[i - 1];
      assert.ok(px + pw <= x, `letters ${i - 1} and ${i} overlap`);
    }
  });
});

test("the splash shows on normal loads, not on the Map Pad or in automated tests", () => {
  assert.equal(wantsSplash(false, "", false), true);
  assert.equal(wantsSplash(false, "?desktop=1", false), true);
  assert.equal(wantsSplash(true, "", false), false);
  assert.equal(wantsSplash(false, "", true), false);
  assert.equal(wantsSplash(false, "?splash", true), true);
  assert.equal(wantsSplash(true, "?splash", true), false);
});
