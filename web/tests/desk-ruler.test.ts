import { test } from "node:test";
import assert from "node:assert/strict";
import {
  majorStep,
  label,
  timecode,
  stepKey,
  steps,
} from "../src/desk/timeline/ticks";
import { TICKS, zoomLimits } from "../src/desk/contracts";

test("majorStep picks the smallest listed step that keeps labels 64px apart", () => {
  assert.equal(majorStep({ pxPerSecond: 640 }), 0.1);
  assert.equal(majorStep({ pxPerSecond: 639 }), 0.5);
  assert.equal(majorStep({ pxPerSecond: 480 }), 0.5);
  assert.equal(majorStep({ pxPerSecond: 128 }), 0.5);
  assert.equal(majorStep({ pxPerSecond: 127 }), 1);
  assert.equal(majorStep({ pxPerSecond: 72 }), 1);
  assert.equal(majorStep({ pxPerSecond: 64 }), 1);
  assert.equal(majorStep({ pxPerSecond: 63 }), 2);
  assert.equal(majorStep({ pxPerSecond: 32 }), 2);
  assert.equal(majorStep({ pxPerSecond: 12 }), 10);
  assert.equal(majorStep({ pxPerSecond: 8 }), 10);
  assert.equal(majorStep({ pxPerSecond: 2 }), 60);
  assert.equal(majorStep({ pxPerSecond: 0.01 }), 300);
});

test("majorStep always keeps labels at least 64px apart across the zoom range", () => {
  for (let px = zoomLimits.min; px <= zoomLimits.max; px += 0.5) {
    const step = majorStep({ pxPerSecond: px });
    assert.ok((steps as readonly number[]).includes(step));
    assert.ok(step * px >= 64, `step ${step} at ${px}px/s`);
  }
});

test("label formats whole seconds as m:ss and sub-second steps with a tenth", () => {
  assert.equal(label(0, 1), "0:00");
  assert.equal(label(5, 1), "0:05");
  assert.equal(label(90, 30), "1:30");
  assert.equal(label(600, 300), "10:00");
  assert.equal(label(0.5, 0.5), "0:00.5");
  assert.equal(label(0, 0.5), "0:00.0");
  assert.equal(label(61.5, 0.5), "1:01.5");
  // Floating-point drift from j * step must not leak into the label.
  assert.equal(label(3 * 0.1, 0.1), "0:00.3");
  assert.equal(label(59.99999999, 1), "1:00");
});

test("timecode shows minutes, seconds and hundredths of the playhead", () => {
  assert.equal(timecode(0), "00:00.00");
  assert.equal(timecode(TICKS * 1.5), "00:01.50");
  assert.equal(timecode(TICKS * 65 + 20), "01:05.03");
});

test("stepKey moves one frame, one second with Shift, and Home/End to the ends", () => {
  const end = TICKS * 10;
  assert.equal(stepKey("ArrowRight", false, 100, end), 120);
  assert.equal(stepKey("ArrowLeft", false, 100, end), 80);
  assert.equal(stepKey("ArrowRight", true, 100, end), 700);
  assert.equal(stepKey("ArrowLeft", true, 100, end), 0);
  assert.equal(stepKey("ArrowRight", false, end - 5, end), end);
  assert.equal(stepKey("Home", false, 500, end), 0);
  assert.equal(stepKey("End", false, 500, end), end);
  assert.equal(stepKey("Enter", false, 500, end), null);
  assert.equal(stepKey("a", true, 500, end), null);
});
