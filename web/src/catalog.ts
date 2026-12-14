import { library } from "./library";
import type { Slot } from "./document";
export const names = library.map((x) => x.name);
export const groups: Record<string, number[]> = {
  "Light Lines": [3, 4, 5, 6, 42, 36, 47],
  Pulse: [7, 8, 9, 10, 48, 41, 37],
  "Orb visuals": [11, 12, 13, 14, 38, 27],
  Contours: [15, 16, 17, 18, 44, 39],
  Videos: [],
  Abstract: [24, 1, 21, 22, 40, 39, 37],
  Neon: [16, 23, 7, 10, 45, 44, 42],
  Geometric: [19, 20, 0, 2, 43, 46, 45],
  Psychedelic: [22, 23, 21, 20, 38, 46, 40],
  Christmas: [25, 28, 32, 26, 29, 34, 31, 35, 33, 36, 30, 27, 37],
  Shaders: library.map((_, i) => i),
};
export type FX = Slot["fxStack"][number];
export type Spec = {
  label: string;
  kind: string;
  code: number;
  key: string;
  min: number;
  max: number;
  initial: number;
  intensity: number;
};
export const effects: Spec[] = [
  ["Tile", "tile", 5, "tiles", 2, 10, 2, 1],
  ["Slide", "slide", 11, "speed", -1, 1, 0.25, 1],
  ["Kaleidoscope", "kaleido", 4, "slices", 2, 64, 6, 1],
  ["Rotate", "rotate", 10, "speed", -1, 1, 0.25, 1],
  ["Zoom", "zoom", 6, "zoom", 0.5, 4, 1.5, 1],
  ["Blur", "gaussian_blur", 12, "radius", 0, 8, 2.5, 0.65],
  ["B&W", "black_and_white", 1, "intensity", 0, 1, 1, 1],
  ["Invert", "invert", 2, "", 0, 1, 1, 1],
  ["Color Cycle", "color_cycle", 3, "speed", 0, 2, 0.35, 1],
  ["CRT", "crt", 7, "scanlines", 0, 1, 1, 0.75],
  ["Fisheye", "fisheye", 8, "strength", 0, 1, 1.4, 0.6],
  ["Vintage", "vintage", 9, "intensity", 0, 1, 0.8, 0.8],
].map(([label, kind, code, key, min, max, initial, intensity]) => ({
  label: String(label),
  kind: "fx_" + kind,
  code: +code,
  key: String(key),
  min: +min,
  max: +max,
  initial: +initial,
  intensity: +intensity,
}));
const aliases = [
  "blackandwhite bw monochrome grayscale",
  "invert negative",
  "colorcycle huecycle hueshift",
  "kaleido kaleidoscope",
  "tile tiling mirrorgrid",
  "zoom scale",
  "crt scanlines",
  "fisheye bulge",
  "vintage sepia retro",
  "rotate spin",
  "slide scroll offset",
  "gaussianblur blur",
];
export function spec(item: FX) {
  const key = item.kind
    .toLowerCase()
    .replace(/[-_ &]/g, "")
    .replace(/^fx/, "");
  return effects.find((e) => aliases[e.code - 1].split(" ").includes(key));
}
export function fxUniforms(item: FX): [number, number, number, number] {
  const e = spec(item);
  if (!e) return [0, 0, 0, 0];
  const p1 = item.params[e.key] ?? item.params.param1 ?? e.initial;
  const intensity = item.params.intensity ?? item.params.amount ?? e.intensity;
  const rawY = e.code === 11 ? item.params.speedY : 0;
  const p2 = Number.isFinite(rawY) ? rawY : 0;
  return [e.code, p1, intensity, p2];
}
export type Dial = { key: string; label: string; min: number; max: number };
// Dials a timeline effect curve can drive, intensity first. Matches the iOS
// `PostFXKind.curveDials` table; ranges follow the effect sliders above.
const secondDials: Record<string, Dial[]> = {
  fx_tile: [{ key: "tiles", label: "Tiles", min: 2, max: 10 }],
  fx_kaleido: [{ key: "slices", label: "Slices", min: 2, max: 64 }],
  fx_zoom: [{ key: "zoom", label: "Amount", min: 0.5, max: 4 }],
  fx_rotate: [{ key: "speed", label: "Speed", min: -1, max: 1 }],
  fx_color_cycle: [{ key: "speed", label: "Speed", min: 0, max: 2 }],
  fx_gaussian_blur: [{ key: "radius", label: "Radius", min: 0, max: 8 }],
  fx_slide: [
    { key: "speed", label: "Speed X", min: -1, max: 1 },
    { key: "speedY", label: "Speed Y", min: -1, max: 1 },
  ],
};
export const dials = (e: Spec): Dial[] => [
  { key: "intensity", label: "Intensity", min: 0, max: 1 },
  ...(secondDials[e.kind] ?? []),
];
export function moveFX(s: Slot, from: number, to: number, pre: boolean) {
  const arr = s.fxStack,
    wasPre = from < s.fxCropSplitIndex;
  const [item] = arr.splice(from, 1);
  if (wasPre) s.fxCropSplitIndex--;
  if (pre) s.fxCropSplitIndex++;
  arr.splice(to, 0, item);
}
