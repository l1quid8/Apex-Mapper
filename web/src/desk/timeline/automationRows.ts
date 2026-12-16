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
  /** Header text: the lane's label, numbered only where two rows share it. */
  label: string;
  entries: AutomationEntry[];
};

/**
 * What a lane animates on one slot, ignoring the clip that owns it: target
 * *and* slot identity (`slotID`). A split's two halves keep their slot, so
 * they still share one row. Two different slots never do — even two slots that
 * carry the same name — so a row's label always names the curve its header
 * edits, Remove included.
 */
const targetOf = (lane: AnyLane) =>
  (isFX(lane) ? "fx:" + lane.effect + ":" + lane.key : "param:" + lane.param) +
  "@" +
  lane.slotID;

/**
 * The name a row shows for one lane: its slot's name when the clip's scene has
 * more than one slot, then the parameter or effect label.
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
 * One row per animated target and slot, in first-seen order, holding that
 * slot's lane from every clip that animates it. Labels are made distinct at
 * the end: two slots can carry the same name (or share a name across scenes),
 * and two rows showing the same text could not say which curve they edit.
 */
export function automationRows(
  clips: readonly Clip[],
  starts: readonly number[],
  label: (lane: AnyLane, clip: Clip) => string,
): AutomationRow[] {
  const order: string[] = [];
  const rows = new Map<string, AutomationRow>();
  const names = new Map<string, string>();
  clips.forEach((clip, i) => {
    const seen = new Map<string, number>();
    for (const lane of lanesOf(clip)) {
      const target = targetOf(lane);
      const occurrence = seen.get(target) ?? 0;
      seen.set(target, occurrence + 1);
      const key = target + "#" + occurrence;
      let row = rows.get(key);
      if (!row) {
        row = { key, label: "", entries: [] };
        rows.set(key, row);
        names.set(key, label(lane, clip));
        order.push(key);
      }
      row.entries.push({ clip, lane, startTicks: starts[i] ?? 0 });
    }
  });
  const used = new Set<string>();
  return order.map((key) => {
    const row = rows.get(key)!,
      name = names.get(key)!;
    let shown = name,
      n = 2;
    while (used.has(shown)) shown = name + " · " + n++;
    used.add(shown);
    row.label = shown;
    return row;
  });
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
 * How close, in ticks, a key must be to the playhead to count as standing on
 * it. The playhead sits on whole ticks and keys round to whole ticks, so this
 * only absorbs floating-point noise. It is measured in ticks, never scaled to
 * a clip's length: a short gap after a long clip is still a gap, and the key
 * at the far side of it is still the next key to step onto.
 */
const TICK_EPS = 0.5;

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
      key =
        dir > 0
          ? e.lane.keyframes.find((k) => at(e, k.time) > now + TICK_EPS)
          : e.lane.keyframes.findLast((k) => at(e, k.time) < now - TICK_EPS);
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
