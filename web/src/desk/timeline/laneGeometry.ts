// Pure geometry for a lane row: keyframe times run left to right across the
// clip, values run bottom (0) to top (1). Points are in px relative to the
// top-left of the plot area. A plot with zero height is the collapsed row,
// where every keyframe sits on the centre line (y = 0).
import type { Lane } from "../../document";

export type Key = Lane["keyframes"][number];
export type Point = { x: number; y: number };
export type Size = { width: number; height: number };
export type CurvePoint = { time: number; value: number };

const clamp01 = (v: number) => Math.min(1, Math.max(0, v));

export const keyPoint = (k: CurvePoint, size: Size): Point => ({
  x: k.time * size.width,
  y: (1 - k.value) * size.height,
});

/** The keyframe nearest to `point` by 2-D distance within `radius`, else null. */
export function hitKey<K extends CurvePoint>(
  point: Point,
  keys: readonly K[],
  size: Size,
  radius = 9,
): K | null {
  let best: K | null = null,
    bestD = radius;
  for (const k of keys) {
    const p = keyPoint(k, size),
      d = Math.hypot(p.x - point.x, p.y - point.y);
    if (d <= bestD) {
      best = k;
      bestD = d;
    }
  }
  return best;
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
