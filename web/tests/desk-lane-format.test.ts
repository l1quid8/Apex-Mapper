import assert from "node:assert/strict";
import test from "node:test";
import type { FXLane, Lane } from "../src/document";
import { laneFormat, laneLabel } from "../src/desk/laneFormat";

const param = (p: string): Lane => ({
  id: "l",
  slotID: "s",
  param: p,
  keyframes: [],
});
const fx = (effect: string, key: string): FXLane => ({
  id: "f",
  slotID: "s",
  effect,
  key,
  keyframes: [],
});
const at = (l: Lane | FXLane) => [0, 0.5, 1].map(laneFormat(l));

test("parameter labels are human names", () => {
  assert.deepEqual(
    [
      "opacity",
      "speed",
      "density",
      "glow",
      "hue",
      "saturation",
      "brightness",
    ].map((p) => laneLabel(param(p))),
    ["Opacity", "Speed", "Density", "Glow", "Hue", "Saturation", "Brightness"],
  );
});

test("parameters format as the Tune and Mixer sliders show them", () => {
  assert.deepEqual(at(param("opacity")), ["0%", "50%", "100%"]);
  assert.deepEqual(at(param("speed")), ["-100", "0", "+100"]);
  assert.deepEqual(at(param("density")), ["0%", "50%", "100%"]);
  assert.deepEqual(at(param("glow")), ["0%", "50%", "100%"]);
  assert.deepEqual(at(param("hue")), ["0°", "180°", "360°"]);
  assert.deepEqual(at(param("saturation")), ["0%", "50%", "100%"]);
  assert.deepEqual(at(param("brightness")), ["0%", "50%", "100%"]);
});

test("speed rounds like the slider and never shows a negative zero", () => {
  const f = laneFormat(param("speed"));
  assert.equal(f(0.25), "-50");
  assert.equal(f(0.5004), "0");
  assert.equal(f(0.4996), "0");
  assert.equal(f(0.626), "+25");
});

test("effect labels pair the effect with its dial", () => {
  assert.equal(laneLabel(fx("fx_tile", "intensity")), "Tile Intensity");
  assert.equal(laneLabel(fx("fx_tile", "tiles")), "Tile Tiles");
  assert.equal(laneLabel(fx("fx_zoom", "zoom")), "Zoom Amount");
  assert.equal(laneLabel(fx("fx_slide", "speedY")), "Slide Speed Y");
  assert.equal(
    laneLabel(fx("fx_gaussian_blur", "intensity")),
    "Blur Intensity",
  );
  assert.equal(
    laneLabel(fx("fx_black_and_white", "intensity")),
    "B&W Intensity",
  );
});

test("effect intensity reads as a percentage for every effect", () => {
  for (const kind of [
    "fx_tile",
    "fx_kaleido",
    "fx_zoom",
    "fx_rotate",
    "fx_slide",
    "fx_gaussian_blur",
    "fx_color_cycle",
    "fx_black_and_white",
    "fx_crt",
    "fx_vintage",
  ])
    assert.deepEqual(at(fx(kind, "intensity")), ["0%", "50%", "100%"], kind);
});

test("effect dials format as the FX sliders show them", () => {
  assert.deepEqual(at(fx("fx_tile", "tiles")), ["2", "6", "10"]);
  assert.deepEqual(at(fx("fx_kaleido", "slices")), ["2", "33", "64"]);
  assert.deepEqual(at(fx("fx_zoom", "zoom")), ["0.5×", "2.3×", "4.0×"]);
  assert.deepEqual(at(fx("fx_rotate", "speed")), ["-100", "0", "+100"]);
  assert.deepEqual(at(fx("fx_slide", "speed")), ["-100", "0", "+100"]);
  assert.deepEqual(at(fx("fx_slide", "speedY")), ["-100", "0", "+100"]);
  assert.deepEqual(at(fx("fx_color_cycle", "speed")), ["0", "50", "100"]);
  assert.deepEqual(at(fx("fx_gaussian_blur", "radius")), ["0", "50", "100"]);
});

test("integer dials round to whole steps between keyframes", () => {
  assert.equal(laneFormat(fx("fx_tile", "tiles"))(0.3), "4");
  assert.equal(laneFormat(fx("fx_kaleido", "slices"))(0.1), "8");
});

test("unknown lanes never show raw keys and still format", () => {
  assert.equal(laneLabel(param("warp_amount")), "Warp Amount");
  assert.equal(
    laneLabel(fx("fx_mystery_glow", "intensity")),
    "Mystery Glow Intensity",
  );
  assert.equal(laneLabel(fx("fx_tile", "spinRate")), "Tile Spin Rate");
  assert.deepEqual(at(param("warp_amount")), ["0%", "50%", "100%"]);
  assert.deepEqual(at(fx("fx_tile", "spinRate")), ["0%", "50%", "100%"]);
});

test("values outside 0…1 are clamped before formatting", () => {
  assert.equal(laneFormat(param("hue"))(1.4), "360°");
  assert.equal(laneFormat(param("opacity"))(-0.2), "0%");
  assert.equal(laneFormat(param("opacity"))(Number.NaN), "0%");
});
