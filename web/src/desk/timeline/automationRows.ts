// Groups animated lanes across clips into shared horizontal rows, so splitting
// a clip cuts each curve in place at the playhead instead of stacking a second
// copy of the row underneath. Pure; the Timeline supplies the clip starts.
import type { Clip } from "../../document";
import { isFX, lanesOf, type AnyLane } from "../../timeline";

export type AutomationEntry = {
  clip: Clip;
  lane: AnyLane;
  startTicks: number;
};

export type AutomationRow = {
  key: string;
  /** Header text: the lane's label, numbered only where two clips share it. */
  label: string;
  entries: AutomationEntry[];
};

/**
 * What a lane animates, ignoring the clip and the slot that own it. The slot
 * is left out on purpose so the two halves of a split (which keep their slot)
 * pair up on one row; the iOS timeline keys its rows the same way, so the two
 * apps group identically.
 */
const targetOf = (lane: AnyLane) =>
  isFX(lane) ? "fx:" + lane.effect + ":" + lane.key : "param:" + lane.param;

/**
 * One row per distinct animated target, in first-seen order, holding that
 * target's lane from every clip. A second lane for the same target inside one
 * clip (a different slot) gets its own row, numbered from the second one on.
 */
export function automationRows(
  clips: readonly Clip[],
  starts: readonly number[],
  label: (lane: AnyLane, clip: Clip) => string,
): AutomationRow[] {
  const order: string[] = [];
  const rows = new Map<string, AutomationRow>();
  clips.forEach((clip, i) => {
    const seen = new Map<string, number>();
    for (const lane of lanesOf(clip)) {
      const target = targetOf(lane);
      const occurrence = seen.get(target) ?? 0;
      seen.set(target, occurrence + 1);
      const key = target + "#" + occurrence;
      let row = rows.get(key);
      if (!row) {
        row = {
          key,
          label:
            label(lane, clip) + (occurrence ? " · " + (occurrence + 1) : ""),
          entries: [],
        };
        rows.set(key, row);
        order.push(key);
      }
      row.entries.push({ clip, lane, startTicks: starts[i] ?? 0 });
    }
  });
  return order.map((key) => rows.get(key)!);
}

/** Keyframe tolerance, in clip time, matching `keyAt`/`neighbourKey`. */
export const KEY_EPS = 0.004;

/**
 * Where a header's previous (-1) or next (1) keyframe step lands, in ticks.
 * The shown piece goes first, from `local` (0…1 inside it); at its edge the
 * step carries on into the neighbouring piece, skipping keys that sit on the
 * boundary the playhead already stands on. A split leaves the playhead at the
 * cut, where the left half's last key and the right half's first key both sit,
 * so a bare in-piece step would dead-end. Undefined when nothing is left.
 */
export function stepTarget(
  entries: readonly AutomationEntry[],
  shown: number,
  local: number,
  dir: -1 | 1,
): number | undefined {
  const at = (e: AutomationEntry, time: number) =>
    e.startTicks + Math.round(time * e.clip.durationTicks);
  const here = entries[shown];
  if (here) {
    const keys = here.lane.keyframes,
      near =
        dir > 0
          ? keys.find((k) => k.time > local + KEY_EPS)
          : keys.findLast((k) => k.time < local - KEY_EPS);
    if (near) return at(here, near.time);
  }
  const hereEnd = here ? here.startTicks + here.clip.durationTicks : NaN;
  for (let i = shown + dir; i >= 0 && i < entries.length; i += dir) {
    const e = entries[i],
      atBoundary =
        dir > 0
          ? i === shown + 1 && e.startTicks === hereEnd && local >= 1 - KEY_EPS
          : i === shown - 1 &&
            !!here &&
            e.startTicks + e.clip.durationTicks === here.startTicks &&
            local <= KEY_EPS,
      key =
        dir > 0
          ? e.lane.keyframes.find((k) => !atBoundary || k.time > KEY_EPS)
          : e.lane.keyframes.findLast(
              (k) => !atBoundary || k.time < 1 - KEY_EPS,
            );
    if (key) return at(e, key.time);
  }
}

/**
 * True when the playhead lies on the piece, half-open `[start, end)` like
 * `resolve`, so the cut itself belongs to the piece on its right. Only the
 * last piece takes its own end, because there the playhead has nowhere else
 * to be.
 */
const covers = (
  entry: AutomationEntry,
  playheadTicks: number,
  endTicks: number,
) => {
  const pieceEnd = entry.startTicks + entry.clip.durationTicks;
  return (
    playheadTicks >= entry.startTicks &&
    (playheadTicks < pieceEnd ||
      (playheadTicks >= endTicks && pieceEnd >= endTicks))
  );
};

/**
 * The piece a row's header acts on. The playhead's own piece wins, with a
 * half-open [start, end) span so a cut belongs to the right-hand piece, the
 * same as `resolve`; at or past the end of the show the last piece wins. A
 * piece the person picked by hand wins while the playhead sits inside it,
 * which stops at the cut so the header and the Inspector agree on the half
 * a key or a slider lands on.
 */
export function pieceAt(
  entries: readonly AutomationEntry[],
  playheadTicks: number,
  endTicks: number,
  selectedLaneID: string | null,
): AutomationEntry {
  const chosen = entries.find((e) => e.lane.id === selectedLaneID);
  if (chosen && covers(chosen, playheadTicks, endTicks)) return chosen;
  if (playheadTicks >= endTicks) return entries[entries.length - 1];
  const under = entries.find(
    (e) => playheadTicks < e.startTicks + e.clip.durationTicks,
  );
  return under ?? entries[entries.length - 1];
}
