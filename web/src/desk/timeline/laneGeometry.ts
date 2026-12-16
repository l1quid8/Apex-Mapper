// Pure geometry for a lane row: keyframe times run left to right across the
// clip, values run bottom (0) to top (1). Points are in px relative to the
// top-left of the plot area. A plot with zero height is the collapsed row,
// where every keyframe sits on the centre line (y = 0).
import type { Lane } from "../../document";
import { bendThrough, shape } from "../../timeline";

export type Key = Lane["keyframes"][number];
export type Point = { x: number; y: number };
export type Size = { width: number; height: number };
export type CurvePoint = { time: number; value: number };
export type BendKey = CurvePoint & { id: string; bend?: number };

const clamp01 = (v: number) => Math.min(1, Math.max(0, v));
const clampBend = (v: number) => Math.min(1, Math.max(-1, v));
/** Bends are kept to 1e-6 so repeated nudges do not drift. */
const roundBend = (v: number) => Math.round(clampBend(v) * 1e6) / 1e6 || 0;

/** A segment whose ends differ by less than this cannot visibly bend. */
export const FLAT = 0.01;

/** Drawn half-extent of an expanded keyframe dot: r 5 plus half its 1.5 stroke. */
export const KEY_HALF = 5.75;
/**
 * Drawn half-extent of a collapsed keyframe diamond: an 8 px square turned 45°
 * reaches 4·√2 across, plus half its 1.5 stroke.
 */
export const KEY_HALF_COLLAPSED = 4 * Math.SQRT2 + 0.75;
/** Drawn half-extent of a bend handle diamond: a 7 px square, likewise. */
export const BEND_HALF = 3.5 * Math.SQRT2 + 0.75;

export const keyPoint = (k: CurvePoint, size: Size): Point => ({
  x: k.time * size.width,
  y: (1 - k.value) * size.height,
});

/**
 * The x a mark is actually drawn at: `x` pulled `half` px inside a `width`
 * piece so it never overhangs a neighbouring piece across a split seam. A
 * piece too narrow to hold both halves centres the mark instead.
 */
export const drawnX = (x: number, width: number, half: number) =>
  width <= half * 2 ? width / 2 : Math.min(width - half, Math.max(half, x));

/** Drawn half-extent for a row: expanded dots, or collapsed diamonds. */
export const keyHalf = (expanded: boolean) =>
  expanded ? KEY_HALF : KEY_HALF_COLLAPSED;

/**
 * The mark nearest to `point` by 2-D distance within `radius`, else null.
 * Marks are measured where they are drawn, pulled `half` px inside the piece,
 * and two marks close together split the space between them at their midpoint
 * so a trailing mark can never bury the leading one. When marks pile onto the
 * same drawn x *and* the same height (a piece too narrow to hold them apart)
 * the space is split by where they sit in time instead, so the trailing one
 * stays reachable: right of the pile belongs to it, left of the pile to the
 * leading one. Marks that share an x but stand apart vertically keep their own
 * share, so dragging a visible keyframe moves that key and not its neighbour.
 * `keys` must be in time order.
 */
export function hitKey<K extends CurvePoint>(
  point: Point,
  keys: readonly K[],
  size: Size,
  radius = 9,
  half = KEY_HALF,
): K | null {
  let near: K | null = null,
    nearD = Infinity,
    any: K | null = null,
    anyD = Infinity;
  const raw = keys.map((k) => k.time * size.width);
  const xs = raw.map((x) => drawnX(x, size.width, half));
  const ys = keys.map((k) => keyPoint(k, size).y);
  // Two marks crowd each other when they are close in height and either sit at
  // different drawn x, or are piled on the same drawn x within one mark's drawn
  // half-height — the only case 2-D distance cannot tell apart.
  const crowds = (i: number, j: number) =>
    j >= 0 &&
    j < keys.length &&
    Math.abs(ys[j] - ys[i]) < (xs[j] === xs[i] ? half : radius * 2);
  // Where the space between two crowding marks is split: the midpoint of the
  // x they are drawn at, or of their unclamped x when they share one — piling
  // onto one spot no longer costs a mark its share, so the trailing key stays
  // reachable.
  const split = (i: number, j: number) =>
    xs[j] !== xs[i] ? (xs[i] + xs[j]) / 2 : (raw[i] + raw[j]) / 2;
  keys.forEach((k, i) => {
    const x = xs[i],
      y = ys[i];
    const d = Math.hypot(x - point.x, y - point.y);
    if (d > radius) return;
    if (d < anyD) {
      any = k;
      anyD = d;
    }
    // Its own share of the width: up to the split with each crowding neighbour.
    if (crowds(i, i + 1) && point.x > split(i, i + 1)) return;
    if (crowds(i, i - 1) && point.x < split(i, i - 1)) return;
    if (d < nearD) {
      near = k;
      nearD = d;
    }
  });
  // A mark outside its share only wins when nothing inside it is in reach.
  return near ?? any;
}

/** Time and value under `point`, clamped to 0…1. Value is 0 with no height. */
export function toCurve(point: Point, size: Size): CurvePoint {
  return {
    time: size.width > 0 ? clamp01(point.x / size.width) : 0,
    value: size.height > 0 ? clamp01(1 - point.y / size.height) : 0,
  };
}

/**
 * Where a dragged keyframe goes: its own starting position plus the pointer's
 * movement since pointer down, so it never jumps to the cursor. Shift keeps
 * only the larger of the two movements. With no height, value is unchanged.
 */
export function dragKey(
  start: CurvePoint,
  delta: { dx: number; dy: number },
  size: Size,
  lockAxis: boolean,
): CurvePoint {
  let { dx, dy } = delta;
  if (size.height <= 0) dy = 0;
  if (lockAxis) {
    if (Math.abs(dx) >= Math.abs(dy)) dy = 0;
    else dx = 0;
  }
  return {
    time:
      dx && size.width > 0 ? clamp01(start.time + dx / size.width) : start.time,
    value:
      dy && size.height > 0
        ? clamp01(start.value - dy / size.height)
        : start.value,
  };
}

/** Arrow-key nudge: 0.01 in time or value, 0.1 with Shift; null for other keys. */
export function nudgeKey(
  k: CurvePoint,
  key: string,
  big: boolean,
): CurvePoint | null {
  const step = big ? 0.1 : 0.01;
  const d: Record<string, [number, number]> = {
    ArrowLeft: [-step, 0],
    ArrowRight: [step, 0],
    ArrowUp: [0, step],
    ArrowDown: [0, -step],
  };
  const m = d[key];
  if (!m) return null;
  return {
    time: m[0] ? clamp01(k.time + m[0]) : k.time,
    value: m[1] ? clamp01(k.value + m[1]) : k.value,
  };
}

/**
 * The bend handle of one segment: it sits at the segment's mid-time, on the
 * curve, and is keyed by the segment's starting keyframe. `index` is the
 * segment's position among all segments (flat ones included).
 */
export type BendHandle = CurvePoint & {
  id: string;
  index: number;
  bend: number;
  /** Value at each end of the segment. */
  from: number;
  to: number;
};

/** One handle per segment that is not flat, in order. */
export function bendHandles(keys: readonly BendKey[]): BendHandle[] {
  const out: BendHandle[] = [];
  for (let i = 0; i + 1 < keys.length; i++) {
    const a = keys[i],
      b = keys[i + 1];
    if (Math.abs(b.value - a.value) < FLAT) continue;
    const bend = clampBend(a.bend ?? 0);
    out.push({
      id: a.id,
      index: i,
      bend,
      from: a.value,
      to: b.value,
      time: (a.time + b.time) / 2,
      value: a.value + (b.value - a.value) * shape(0.5, bend),
    });
  }
  return out;
}

/** The handle nearest to `point` by 2-D distance within `radius`, else null. */
export function hitBend(
  point: Point,
  handles: readonly BendHandle[],
  size: Size,
  radius = 8,
): BendHandle | null {
  return hitKey(point, handles, size, radius, BEND_HALF);
}

/**
 * The handle of the non-flat segment whose drawn curve passes within
 * `tolerance` px vertically of `point` (the Alt-drag shortcut), else null.
 */
export function hitSegment(
  point: Point,
  keys: readonly BendKey[],
  size: Size,
  tolerance = 6,
): BendHandle | null {
  if (size.width <= 0 || size.height <= 0) return null;
  const handles = bendHandles(keys);
  const t = point.x / size.width;
  for (const h of handles) {
    const a = keys[h.index],
      b = keys[h.index + 1];
    if (t < a.time || t > b.time || b.time <= a.time) continue;
    const f = (t - a.time) / (b.time - a.time);
    const v = a.value + (b.value - a.value) * shape(f, h.bend);
    if (Math.abs((1 - v) * size.height - point.y) <= tolerance) return h;
  }
  return null;
}

/**
 * The bend after dragging a handle `dy` px down from where it was grabbed:
 * the handle follows the pointer's movement, never jumping to the cursor.
 */
export function dragBend(start: BendHandle, dy: number, size: Size): number {
  if (size.height <= 0) return start.bend;
  const mid = start.value - dy / size.height;
  return roundBend(bendThrough(start.from, start.to, mid));
}

/**
 * Arrow-key nudge of a bend: ArrowUp moves the handle up on screen, so on a
 * descending segment it lowers the bend. 0.05 a step, 0.25 with Shift; null
 * for other keys.
 */
export function nudgeBend(
  h: BendHandle,
  key: string,
  big: boolean,
): number | null {
  const dir = key === "ArrowUp" ? 1 : key === "ArrowDown" ? -1 : 0;
  if (!dir) return null;
  const step = (big ? 0.25 : 0.05) * dir * Math.sign(h.to - h.from);
  return roundBend(h.bend + step);
}

/** Screen-reader text for a bend: "Straight" or a signed percent. */
export function bendText(bend: number): string {
  const pct = Math.round(clampBend(bend) * 100);
  return pct === 0 ? "Straight" : (pct > 0 ? "+" : "-") + Math.abs(pct) + "%";
}
