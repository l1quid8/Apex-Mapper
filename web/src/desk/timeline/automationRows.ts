// Groups animated lanes across clips into shared horizontal rows, so splitting
// a clip cuts each curve in place at the playhead instead of stacking a second
// copy of the row underneath. Pure; the Timeline supplies the clip starts.
import type { Clip, Scene } from "../../document";
import { isFX, lanesOf, type AnyLane } from "../../timeline";
import { laneLabel } from "../laneFormat";
import { starts } from "./clipMath";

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
 * is paired in through the lane's name instead (see `automationRows`): a
 * split's two halves keep both their slot and their name, so they still share
 * one row.
 */
const targetOf = (lane: AnyLane) =>
  isFX(lane) ? "fx:" + lane.effect + ":" + lane.key : "param:" + lane.param;

/**
 * The name a row shows for one lane: its slot's name when the clip's scene has
 * more than one slot, then the parameter or effect label. Every lane on a row
 * shares this name, so the row's label always names the lane its header acts
 * on — the one Remove deletes included.
 */
export function laneRowLabel(
  lane: AnyLane,
  clip: Clip,
  scenes: readonly Scene[],
): string {
  const scene = scenes.find((s) => s.id === clip.sceneID),
    many = (scene?.slots.length ?? 0) > 1,
    slot = scene?.slots.find((s) => s.slotID === lane.slotID);
  return (many && slot ? slot.name + " " : "") + laneLabel(lane);
}

/**
 * One row per animated target and name, in first-seen order, holding that
 * target's lane from every clip. Lanes on different slots of a scene carry
 * different names and so get their own rows; a second lane sharing both a
 * target and a name inside one clip is numbered from the second one on.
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
      const name = label(lane, clip);
      // Target *and* name: lanes that would show different labels (different
      // slots, say Foreground and Backdrop opacity) never share a row, so a
      // row's fixed label is always the lane its header and Remove edit.
      const target = targetOf(lane) + "|" + name;
      const occurrence = seen.get(target) ?? 0;
      seen.set(target, occurrence + 1);
      const key = target + "#" + occurrence;
      let row = rows.get(key);
      if (!row) {
        row = {
          key,
          label: name + (occurrence ? " · " + (occurrence + 1) : ""),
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

/**
 * The rows for a show's clips, named the way the timeline shows them: clip
 * starts from the running total, slot names from the show's scenes.
 */
export function automationRowsFor(
  clips: readonly Clip[],
  scenes: readonly Scene[],
): AutomationRow[] {
  return automationRows(clips, starts(clips), (lane, clip) =>
    laneRowLabel(lane, clip, scenes),
  );
}

/** Keyframe tolerance, in clip time, matching `keyAt`/`neighbourKey`. */
export const KEY_EPS = 0.004;

/**
 * Where a header's previous (-1) or next (1) keyframe step lands, in ticks:
 * the first key beyond the playhead in that direction, searching the shown
 * piece first and then its neighbours in order. Keys sitting on the playhead
 * are skipped, so the cut of a split — where the left half's last key and the
 * right half's first key both sit — never dead-ends, and neither does a gap
 * (an unanimated clip between two animated ones). `local` is the playhead as
 * a 0…1 time inside the shown piece and may fall outside it when the playhead
 * is over a clip that does not animate this row. Undefined when nothing is left.
 */
export function stepTarget(
  entries: readonly AutomationEntry[],
  shown: number,
  local: number,
  dir: -1 | 1,
): number | undefined {
  const here = entries[shown];
  if (!here) return undefined;
  const at = (e: AutomationEntry, time: number) =>
    e.startTicks + Math.round(time * e.clip.durationTicks);
  // The playhead in ticks, measured from the shown piece so a gap before it
  // (negative `local`) lands on the right tick rather than inside the piece.
  const now = here.startTicks + local * here.clip.durationTicks;
  for (let i = shown; i >= 0 && i < entries.length; i += dir) {
    const e = entries[i],
      // A key counts as under the playhead within this piece's own tolerance.
      slack = KEY_EPS * e.clip.durationTicks,
      key =
        dir > 0
          ? e.lane.keyframes.find((k) => at(e, k.time) > now + slack)
          : e.lane.keyframes.findLast((k) => at(e, k.time) < now - slack);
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
