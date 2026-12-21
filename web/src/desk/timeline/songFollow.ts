// "Follow song": traces a parameter or effect curve from the song's loudness.
// The result is ordinary keyframes, so it saves, edits, undoes and plays back
// exactly like a hand-drawn curve on every build, including iOS, and needs no
// audio analysis at playback time. Pure numbers here so it can be unit tested;
// iOS `SongFollow` uses the same steps and constants.
import { clamp } from "../../geometry";

/** Seconds of audio averaged into each loudness reading. */
export const FOLLOW_WINDOW = 0.2;
/** Loudness readings per second of clip, before thinning. */
export const FOLLOW_RATE = 12;
/** Largest value error a thinned-away reading may leave behind. */
export const FOLLOW_TOLERANCE = 0.02;
/** Most keyframes one traced curve keeps; long clips thin harder. */
export const FOLLOW_MAX_KEYS = 400;

/**
 * Average of the peak bins overlapping `window` seconds centred on `seconds`.
 * Outside the track (before it or after it ends) the song is silent: 0.
 */
export function loudnessAt(
  peaks: readonly number[],
  trackSeconds: number,
  seconds: number,
  window = FOLLOW_WINDOW,
): number {
  const n = peaks.length;
  if (!n || !(trackSeconds > 0) || !(seconds >= 0) || seconds >= trackSeconds)
    return 0;
  const bin = trackSeconds / n,
    half = Math.max(window, 0) / 2,
    from = clamp(Math.floor((seconds - half) / bin), 0, n - 1),
    to = clamp(Math.ceil((seconds + half) / bin) - 1, from, n - 1);
  let sum = 0;
  for (let i = from; i <= to; i++) {
    const p = peaks[i];
    sum += Number.isFinite(p) ? clamp(p) : 0;
  }
  return sum / (to - from + 1);
}

/** Value range a traced curve spans: silence → `low`, the clip's loudest moment → `high`. */
export type FollowRange = { low: number; high: number };

/**
 * Range for a lane: quiet sits at 0 (or at "stopped" for speed, whose middle
 * is still) and loud reaches the curve's current highest value, so tracing
 * again keeps the same range. A curve with nothing to scale reaches full.
 */
export function followRange(
  values: readonly number[],
  param?: string,
): FollowRange {
  const low = param === "speed" ? 0.5 : 0,
    top = Math.max(...values.filter(Number.isFinite), -Infinity);
  return { low, high: top > low + 0.05 ? clamp(top) : 1 };
}

type Point = { time: number; value: number };

/**
 * Drops points the straight line between their kept neighbours already
 * follows to within `tolerance` (Ramer–Douglas–Peucker on value error).
 * The first and last points are always kept.
 */
export function thin(points: readonly Point[], tolerance: number): Point[] {
  if (points.length <= 2) return points.slice();
  const keep = new Uint8Array(points.length);
  keep[0] = keep[points.length - 1] = 1;
  const stack: [number, number][] = [[0, points.length - 1]];
  while (stack.length) {
    const [a, b] = stack.pop()!,
      pa = points[a],
      pb = points[b],
      span = pb.time - pa.time || 1;
    let worst = -1,
      at = -1;
    for (let i = a + 1; i < b; i++) {
      const p = points[i],
        line = pa.value + ((pb.value - pa.value) * (p.time - pa.time)) / span,
        err = Math.abs(p.value - line);
      if (err > worst) {
        worst = err;
        at = i;
      }
    }
    if (at > 0 && worst > tolerance) {
      keep[at] = 1;
      stack.push([a, at], [at, b]);
    }
  }
  return points.filter((_, i) => keep[i]);
}

/** Loudness readings across a clip, FOLLOW_RATE per second, ends included. */
function readings(
  peaks: readonly number[],
  trackSeconds: number,
  clipStart: number,
  clipSeconds: number,
): number[] {
  const count = Math.max(2, Math.ceil(clipSeconds * FOLLOW_RATE) + 1);
  return Array.from({ length: count }, (_, j) =>
    loudnessAt(
      peaks,
      trackSeconds,
      clipStart + (clipSeconds * j) / (count - 1),
    ),
  );
}

/** The loudest reading over a clip; 0 for silence or nothing to read. */
export function clipLoudness(
  peaks: readonly number[],
  trackSeconds: number,
  clipStart: number,
  clipSeconds: number,
): number {
  if (!peaks.length || !(trackSeconds > 0) || !(clipSeconds > 0)) return 0;
  return readings(peaks, trackSeconds, clipStart, clipSeconds).reduce(
    (m, v) => (v > m ? v : m),
    0,
  );
}

/**
 * Keyframes (time 0…1 across the clip) tracing the song's loudness over the
 * clip that starts `clipStart` seconds into the show and lasts `clipSeconds`.
 * Loudness is scaled so `loudest` reaches `high` — by default the clip's own
 * loudest moment, so a quiet section still moves the full range; pieces of
 * one split row pass the row's loudest so they meet at the cut.
 * Returns [] when there is nothing to trace.
 */
export function traceSong(
  peaks: readonly number[],
  trackSeconds: number,
  clipStart: number,
  clipSeconds: number,
  range: FollowRange,
  loudest?: number,
): Point[] {
  if (!peaks.length || !(trackSeconds > 0) || !(clipSeconds > 0)) return [];
  const levels = readings(peaks, trackSeconds, clipStart, clipSeconds),
    top = loudest ?? levels.reduce((m, v) => (v > m ? v : m), 0),
    low = clamp(range.low),
    high = clamp(range.high),
    round = (v: number) => Math.round(v * 10000) / 10000;
  const points = levels.map((level, j) => ({
    time: j / (levels.length - 1),
    value: round(low + (high - low) * (top > 1e-6 ? clamp(level / top) : 0)),
  }));
  let tolerance = FOLLOW_TOLERANCE,
    kept = thin(points, tolerance);
  while (kept.length > FOLLOW_MAX_KEYS) {
    tolerance *= 1.5;
    kept = thin(points, tolerance);
  }
  return kept;
}
