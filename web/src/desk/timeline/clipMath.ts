// Pure clip-track arithmetic. Clips play back to back, so a clip's place on
// the axis is the sum of the durations before it. All results are whole ticks.
import type { Clip } from "../../document";

/** The shortest clip a trim may leave, in ticks (0.1 s). */
export const MIN_CLIP_TICKS = 60;

/** Start tick of every clip on the shared axis. */
export function starts(clips: readonly Clip[]): number[] {
  const out: number[] = [];
  let at = 0;
  for (const c of clips) {
    out.push(at);
    at += c.durationTicks;
  }
  return out;
}

/**
 * Where the dragged clip lands when its centre sits at `centreTicks`: the
 * number of other clips whose centre, at their current place on the axis,
 * lies before that point. A clip swaps with a neighbour once its centre
 * passes the neighbour's centre. The result is an index into the reordered
 * array (the dragged clip removed and reinserted).
 */
export function reorderIndex(
  clips: readonly Clip[],
  draggedIndex: number,
  centreTicks: number,
): number {
  let at = 0,
    index = 0;
  clips.forEach((c, i) => {
    if (i !== draggedIndex && at + c.durationTicks / 2 < centreTicks) index++;
    at += c.durationTicks;
  });
  return index;
}

/** Moves the clip's end edge; nothing else changes. */
export function trimEnd(
  clip: Clip,
  deltaTicks: number,
): { durationTicks: number } {
  return {
    durationTicks: Math.max(
      MIN_CLIP_TICKS,
      Math.round(clip.durationTicks + deltaTicks),
    ),
  };
}

/**
 * Moves the clip's start edge by `deltaTicks` (positive shortens). The
 * source start follows by the same amount and never goes below 0; the
 * duration never goes below MIN_CLIP_TICKS.
 */
export function trimStart(
  clip: Clip,
  deltaTicks: number,
): { durationTicks: number; sourceStartTicks: number } {
  const delta = Math.min(
    Math.round(deltaTicks),
    clip.durationTicks - MIN_CLIP_TICKS,
  );
  return {
    durationTicks: Math.max(MIN_CLIP_TICKS, clip.durationTicks - delta),
    sourceStartTicks: Math.max(0, clip.sourceStartTicks + delta),
  };
}

/** The nearest candidate within `thresholdTicks`, else `ticks` itself. */
export function snap(
  ticks: number,
  candidates: readonly number[],
  thresholdTicks: number,
): number {
  let best = Math.round(ticks),
    distance = thresholdTicks;
  for (const c of candidates) {
    const d = Math.abs(c - ticks);
    if (d <= distance) {
      best = Math.round(c);
      distance = d;
    }
  }
  return best;
}
