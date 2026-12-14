import { test } from "node:test";
import assert from "node:assert/strict";
import {
  slideLabel,
  slideNudge,
  slidePuckPercent,
  slideSpeeds,
} from "../src/slidePadMath";
import { fxUniforms } from "../src/catalog";

test("Slide pad centre is stopped and dead zone snaps to exact zero", () => {
  assert.deepEqual(slideSpeeds(100, 80, 200, 160), { speedX: 0, speedY: 0 });
  assert.deepEqual(slideSpeeds(105, 80, 200, 160), { speedX: 0, speedY: 0 });
  assert.equal(slideLabel(0, 0), "Stopped");

  const outside = slideSpeeds(108, 80, 200, 160);
  assert.ok(Math.abs(outside.speedX - -0.08) < 1e-9);
  assert.equal(outside.speedY, 0);
});

test("Slide pad maps corners with X sign flip and Y up positive", () => {
  assert.deepEqual(slideSpeeds(200, 0, 200, 160), { speedX: -1, speedY: 1 });
  assert.deepEqual(slideSpeeds(0, 0, 200, 160), { speedX: 1, speedY: 1 });
  assert.deepEqual(slideSpeeds(200, 160, 200, 160), { speedX: -1, speedY: -1 });
  assert.deepEqual(slideSpeeds(0, 160, 200, 160), { speedX: 1, speedY: -1 });
});

test("Slide pad axis snap zeroes small cross-axis offsets", () => {
  const horiz = slideSpeeds(160, 80 - 0.08 * 80, 200, 160);
  assert.ok(Math.abs(horiz.speedX - -0.6) < 1e-9);
  assert.equal(horiz.speedY, 0);

  const vert = slideSpeeds(100 - 0.1 * 100, 80 - 0.7 * 80, 200, 160);
  assert.equal(vert.speedX, 0);
  assert.ok(Math.abs(vert.speedY - 0.7) < 1e-9);

  const diag = slideSpeeds(150, 80 - 0.4 * 80, 200, 160);
  assert.ok(Math.abs(diag.speedX - -0.5) < 1e-9);
  assert.ok(Math.abs(diag.speedY - 0.4) < 1e-9);
});

test("Slide pad handles NaN, clamping, horizontal centre line, nudges and labels", () => {
  assert.deepEqual(slideSpeeds(Number.NaN, 40, 200, 160), {
    speedX: 0,
    speedY: 0,
  });
  assert.deepEqual(slideSpeeds(100, 80, 0, 0), { speedX: 0, speedY: 0 });
  assert.deepEqual(slideSpeeds(999, -999, 200, 160, 14), {
    speedX: -1,
    speedY: 1,
  });

  const horizPuck = slidePuckPercent(0.25, 0);
  assert.equal(horizPuck.topPct, 50);
  assert.equal(horizPuck.leftPct, 37.5);

  assert.equal(slideLabel(-0.25, 0), "Right 25");
  assert.equal(slideLabel(0.25, 0), "Left 25");
  assert.equal(slideLabel(0, 0.5), "Up 50");
  assert.equal(slideLabel(0.4, 0.4), "Up-left 40");

  const nudged = slideNudge(0, 0, 0.05, 0.05);
  assert.ok(Math.abs(nudged.speedX - -0.05) < 1e-9);
  assert.ok(Math.abs(nudged.speedY - 0.05) < 1e-9);

  assert.deepEqual(
    fxUniforms({ kind: "fx_slide", isEnabled: true, params: { speed: 0.25 } }),
    [11, 0.25, 1, 0],
  );
  assert.deepEqual(
    fxUniforms({
      kind: "fx_slide",
      isEnabled: true,
      params: { speed: -0.4, speedY: 0.6 },
    }),
    [11, -0.4, 1, 0.6],
  );
});
