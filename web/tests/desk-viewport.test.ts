import test from "node:test";
import assert from "node:assert/strict";
import { TICKS, zoomLimits } from "../src/desk/contracts";
import {
  SCALE_KEY,
  clampScale,
  fitScale,
  follow,
  loadScale,
  saveScale,
  sliderToScale,
  scaleToSlider,
  wheelFactor,
  zoomAround,
} from "../src/desk/timeline/viewport";

test("clampScale keeps the scale inside zoomLimits and repairs junk", () => {
  assert.deepEqual(clampScale({ pxPerSecond: 100 }), { pxPerSecond: 100 });
  assert.deepEqual(clampScale({ pxPerSecond: 1 }), {
    pxPerSecond: zoomLimits.min,
  });
  assert.deepEqual(clampScale({ pxPerSecond: 1e6 }), {
    pxPerSecond: zoomLimits.max,
  });
  assert.deepEqual(clampScale({ pxPerSecond: NaN }), {
    pxPerSecond: zoomLimits.initial,
  });
  assert.deepEqual(clampScale({ pxPerSecond: Infinity }), {
    pxPerSecond: zoomLimits.initial,
  });
  assert.deepEqual(clampScale(200), { pxPerSecond: 200 });
});

test("fitScale shows the whole show inside the viewport minus padding", () => {
  // 60 s into 1000 px with 40 px padding → 16 px per second.
  assert.equal(fitScale(60 * TICKS, 1000, 40).pxPerSecond, 16);
  // Default padding is 48 px.
  assert.equal(fitScale(10 * TICKS, 1048).pxPerSecond, 100);
  // Clamped at both ends.
  assert.equal(fitScale(TICKS / 10, 2000).pxPerSecond, zoomLimits.max);
  assert.equal(fitScale(3600 * TICKS, 500).pxPerSecond, zoomLimits.min);
  // An empty show or a hidden viewport gives a usable scale, never NaN.
  assert.equal(fitScale(0, 1000).pxPerSecond, zoomLimits.initial);
  assert.equal(fitScale(60 * TICKS, 0).pxPerSecond, zoomLimits.min);
});

test("zoomAround keeps the time under the anchor under the anchor", () => {
  const scale = { pxPerSecond: 50 };
  const scrollLeft = 300;
  const anchor = 200; // px from the viewport's left edge
  const before = (scrollLeft + anchor) / scale.pxPerSecond; // 10 s
  const next = zoomAround(scale, 2, anchor, scrollLeft);
  assert.equal(next.scale.pxPerSecond, 100);
  assert.equal((next.scrollLeft + anchor) / next.scale.pxPerSecond, before);
  assert.equal(next.scrollLeft, 800);
});

test("zoomAround clamps the factor and never scrolls before zero", () => {
  const out = zoomAround({ pxPerSecond: 50 }, 0.01, 400, 100);
  assert.equal(out.scale.pxPerSecond, zoomLimits.min);
  assert.equal(out.scrollLeft, 0);
  const capped = zoomAround({ pxPerSecond: 400 }, 4, 0, 1000);
  assert.equal(capped.scale.pxPerSecond, zoomLimits.max);
  assert.equal(capped.scrollLeft, 1200);
  const junk = zoomAround({ pxPerSecond: 50 }, NaN, 10, 10);
  assert.deepEqual(junk, { scale: { pxPerSecond: 50 }, scrollLeft: 10 });
});

test("follow pages forward past the right margin and back past the left", () => {
  // Inside the view: unchanged.
  assert.equal(follow(500, 0, 1000), 0);
  // Right margin crossed: page so the playhead sits at the left margin.
  assert.equal(follow(950, 0, 1000), 950 - 64);
  assert.equal(follow(950, 0, 1000, 100), 850);
  // Left of the view (a loop back to 0): scroll back.
  assert.equal(follow(10, 2000, 1000), 0);
  assert.equal(follow(1500, 2000, 1000), 1500 - 64);
  // Never negative.
  assert.equal(follow(0, 50, 1000), 0);
});

test("wheelFactor zooms in on wheel up and out on wheel down", () => {
  assert.ok(wheelFactor(-100, 0) > 1);
  assert.ok(wheelFactor(100, 0) < 1);
  assert.equal(wheelFactor(0, 0), 1);
  // Line-mode deltas are converted to pixels, and one event is capped.
  assert.equal(wheelFactor(3, 1), wheelFactor(48, 0));
  assert.equal(wheelFactor(-10000, 0), wheelFactor(-100, 0));
});

test("the slider maps scale on a log axis and round-trips", () => {
  assert.equal(scaleToSlider({ pxPerSecond: zoomLimits.min }), 0);
  assert.equal(scaleToSlider({ pxPerSecond: zoomLimits.max }), 1000);
  for (const pps of [8, 20, 72, 150, 480]) {
    const back = sliderToScale(scaleToSlider({ pxPerSecond: pps }));
    assert.ok(Math.abs(back.pxPerSecond - pps) / pps < 0.01, String(pps));
  }
  // The ends land exactly on the limits, so Home/End reach them.
  assert.equal(sliderToScale(0).pxPerSecond, zoomLimits.min);
  assert.equal(sliderToScale(1000).pxPerSecond, zoomLimits.max);
  assert.equal(sliderToScale(-50).pxPerSecond, zoomLimits.min);
  assert.equal(sliderToScale(5000).pxPerSecond, zoomLimits.max);
  assert.equal(sliderToScale(NaN).pxPerSecond, zoomLimits.initial);
  // The middle of the slider is the geometric mean, not the arithmetic one.
  const mid = sliderToScale(500).pxPerSecond;
  assert.ok(Math.abs(mid - Math.sqrt(zoomLimits.min * zoomLimits.max)) < 0.5);
});

test("loadScale validates what was stored and survives storage errors", () => {
  const store = (value: string | null) => ({
    getItem: (key: string) => (key === SCALE_KEY ? value : null),
    setItem: () => {},
  });
  assert.equal(SCALE_KEY, "mapper.timeline.scale");
  assert.equal(loadScale(store("120")).pxPerSecond, 120);
  assert.equal(loadScale(store("5")).pxPerSecond, zoomLimits.min);
  assert.equal(loadScale(store("9999")).pxPerSecond, zoomLimits.max);
  assert.equal(loadScale(store("-5")).pxPerSecond, zoomLimits.min);
  for (const junk of [null, "", " ", "abc", "NaN", "Infinity", "{}", "-3e999"])
    assert.equal(
      loadScale(store(junk)).pxPerSecond,
      zoomLimits.initial,
      String(junk),
    );
  const throwing = {
    getItem: () => {
      throw new Error("denied");
    },
    setItem: () => {
      throw new Error("quota");
    },
  };
  assert.equal(loadScale(throwing).pxPerSecond, zoomLimits.initial);
  assert.doesNotThrow(() => saveScale({ pxPerSecond: 90 }, throwing));
  assert.equal(loadScale(undefined).pxPerSecond, zoomLimits.initial);
});

test("saveScale writes the number under the scale key", () => {
  const written: Record<string, string> = {};
  saveScale(
    { pxPerSecond: 96.5 },
    {
      getItem: () => null,
      setItem: (k, v) => {
        written[k] = v;
      },
    },
  );
  assert.deepEqual(written, { [SCALE_KEY]: "96.5" });
});
