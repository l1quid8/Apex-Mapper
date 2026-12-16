// Keyframe engine for animating from the sliders. Pure helpers operate on one
// lane; `toggleKey` and `setAnimated` are store actions. Keyframe times are
// 0…1 fractions of the clip, as in the project file.
import { dials, effects, spec } from "../catalog";
import type { Clip, Lane, Slot } from "../document";
import { clamp } from "../geometry";
import type { Studio } from "../store";
import {
  evaluate,
  fxLaneFor,
  isFX,
  laneFor,
  refit,
  resolve,
  setBend,
  setValue,
  total,
  uid,
  type AnyLane,
  type Param,
} from "../timeline";
import type { LaneTarget } from "./contracts";

export type Keyframe = Lane["keyframes"][number];

/** Smallest gap kept between neighbouring keyframes when one is moved. */
const GAP = 0.001;

export function targetOf(lane: AnyLane): LaneTarget {
  return isFX(lane)
    ? { slotID: lane.slotID, kind: "fx", effect: lane.effect, key: lane.key }
    : { slotID: lane.slotID, kind: "param", param: lane.param };
}

export function findLane(clip: Clip, t: LaneTarget): AnyLane | undefined {
  return t.kind === "param"
    ? clip.apexParamLanes.find(
        (l) => l.slotID === t.slotID && l.param === t.param,
      )
    : clip.apexFXLanes?.find(
        (l) =>
          l.slotID === t.slotID && l.effect === t.effect && l.key === t.key,
      );
}

/** The clip under the playhead when it shows the active scene; `time` is 0…1 within it. */
export function clipAt(app: Studio): { clip: Clip; time: number } | undefined {
  const show = app.doc.play.show;
  if (app.playheadTicks > total(show.clips)) return;
  const hit = resolve(show.clips, app.playheadTicks);
  if (!hit || hit.clip.sceneID !== show.activeSceneID) return;
  return { clip: hit.clip, time: clamp(hit.local / hit.clip.durationTicks) };
}

export function keyAt(
  lane: AnyLane,
  time: number,
  tolerance = 0.004,
): Keyframe | undefined {
  let best: Keyframe | undefined;
  for (const k of lane.keyframes)
    if (
      Math.abs(k.time - time) <= tolerance &&
      (!best || Math.abs(k.time - time) < Math.abs(best.time - time))
    )
      best = k;
  return best;
}

/**
 * Updates the keyframe at `time` (within tolerance) or inserts one in order.
 * A key inserted on a bent segment at the curve's own value refits both
 * halves so the curve keeps its shape; any other value leaves the earlier
 * key's bend alone and the new key straight.
 */
export function writeKey(lane: AnyLane, time: number, value: number): void {
  const v = clamp(value),
    at = clamp(time),
    hit = keyAt(lane, at);
  if (hit) {
    hit.value = v;
    return;
  }
  const ks = lane.keyframes,
    i = ks.findIndex((k) => k.time > at);
  const key: Keyframe = { id: uid(), time: at, value: v };
  if (i < 0) {
    ks.push(key);
    return;
  }
  if (i > 0 && ks[i - 1].bend) {
    const fit = refit(ks, i - 1, at);
    if (Math.abs(fit.value - v) <= 1e-6) {
      setBend(ks[i - 1], fit.left ?? 0);
      setBend(key, fit.right ?? 0);
    }
  }
  ks.splice(i, 0, key);
}

/** Sets the bend of the segment starting at `keyID` (clamped; 0 deletes the property). False for the last keyframe or an unknown id. */
export function bendKey(lane: AnyLane, keyID: string, bend: number): boolean {
  const i = lane.keyframes.findIndex((k) => k.id === keyID);
  if (i < 0 || i === lane.keyframes.length - 1) return false;
  setBend(lane.keyframes[i], bend);
  return true;
}

/** The first and last keyframes keep their time; interior ones stay strictly between neighbours. */
export function moveKey(
  lane: AnyLane,
  keyID: string,
  time: number,
  value: number,
): void {
  const ks = lane.keyframes,
    i = ks.findIndex((k) => k.id === keyID);
  if (i < 0) return;
  const k = ks[i];
  k.value = clamp(value);
  if (i === 0 || i === ks.length - 1) return;
  const lo = ks[i - 1].time + GAP,
    hi = ks[i + 1].time - GAP;
  const t = Number.isFinite(time) ? time : k.time;
  k.time = lo > hi ? (ks[i - 1].time + ks[i + 1].time) / 2 : clamp(t, lo, hi);
}

/** Removes an interior keyframe; the first and last cannot be removed. */
export function deleteKey(lane: AnyLane, keyID: string): boolean {
  const i = lane.keyframes.findIndex((k) => k.id === keyID);
  if (i <= 0 || i === lane.keyframes.length - 1) return false;
  lane.keyframes.splice(i, 1);
  return true;
}

/** The nearest keyframe before (-1) or after (1) `time`, skipping one under it. */
export function neighbourKey(
  lane: AnyLane,
  time: number,
  dir: -1 | 1,
): Keyframe | undefined {
  const tolerance = 0.004;
  return dir > 0
    ? lane.keyframes.find((k) => k.time > time + tolerance)
    : lane.keyframes.findLast((k) => k.time < time - tolerance);
}

/** The lane for `t` in the clip under the playhead and its curve value there. */
export function animated(
  app: Studio,
  t: LaneTarget,
): { lane: AnyLane; clip: Clip; time: number; value: number } | undefined {
  // Curves only reach the picture while the timeline preview is live; outside
  // it the slider shows and edits the base value, like the preview does.
  if (!app.isTimelinePreviewActive) return;
  const at = clipAt(app);
  const lane = at && findLane(at.clip, t);
  if (!at || !lane || !lane.keyframes.length) return;
  return {
    lane,
    clip: at.clip,
    time: at.time,
    value: evaluate(lane, at.time),
  };
}

/** The clip a slider animates: the one under the playhead, else the first of the active scene. */
export function sceneClip(app: Studio): Clip | undefined {
  const show = app.doc.play.show;
  return (
    clipAt(app)?.clip ??
    show.clips.find((c) => c.sceneID === show.activeSceneID)
  );
}

function dialFor(t: Extract<LaneTarget, { kind: "fx" }>) {
  const e = effects.find((x) => x.kind === t.effect),
    d = e && dials(e).find((x) => x.key === t.key);
  return e && d ? ([e, d] as const) : undefined;
}

function newLane(slot: Slot, t: LaneTarget): AnyLane | undefined {
  if (t.kind === "param") return laneFor(slot, t.param as Param);
  const dial = dialFor(t);
  return dial && fxLaneFor(slot, ...dial);
}

/**
 * The diamond beside a slider. No lane: create a flat one (and a key at the
 * playhead when it is strictly inside the clip). A key under the playhead:
 * remove it (interior only). Otherwise: key the current curve value there.
 * `label` names the parameter, e.g. "Opacity".
 */
export function toggleKey(
  app: Studio,
  slot: Slot,
  t: LaneTarget,
  label: string,
): void {
  const show = app.doc.play.show;
  const existing = sceneClip(app);
  const clip: Clip = existing ?? {
    id: uid(),
    sceneID: show.activeSceneID,
    durationTicks: 1800,
    sourceStartTicks: 0,
    apexParamLanes: [],
  };
  const lane = findLane(clip, t);
  // A clip made here for an empty timeline starts at 0, under the playhead.
  const at =
    clipAt(app) ??
    (!existing && !show.clips.length && app.playheadTicks <= clip.durationTicks
      ? { clip, time: clamp(app.playheadTicks / clip.durationTicks) }
      : undefined);
  // Keying over this scene's clip turns the timeline preview on, so the curve
  // being written is the one on screen. A scene recalled away from the
  // playhead stays on screen instead.
  if (at && app.desktop && app.mode !== "Stage")
    app.isTimelinePreviewActive = true;
  const here = at?.clip === clip ? at.time : undefined;
  if (!lane) {
    const created = newLane(slot, t);
    if (!created) return;
    app.edit(
      "Animate " + label,
      () => {
        if (!existing) show.clips.push(clip);
        if (isFX(created)) (clip.apexFXLanes ??= []).push(created);
        else clip.apexParamLanes.push(created);
        // Positions just inside an end merge into the end keyframe.
        if (here !== undefined && here > 0 && here < 1)
          writeKey(created, here, created.keyframes[0].value);
      },
      true,
    );
    return;
  }
  if (here === undefined) {
    app.toast("Move the playhead over this scene's clip to add a keyframe");
    return;
  }
  const key = keyAt(lane, here);
  if (key) {
    const i = lane.keyframes.indexOf(key);
    if (i === 0 || i === lane.keyframes.length - 1) {
      app.toast("The first and last keyframes stay");
      return;
    }
    app.edit("Remove keyframe · " + label, () => deleteKey(lane, key.id), true);
  } else
    app.edit(
      "Add keyframe · " + label,
      () => writeKey(lane, here, evaluate(lane, here)),
      true,
    );
}

/**
 * A slider moved to normalized `value` (0…1, the curve's units). Animated:
 * key it at the playhead. Otherwise the ordinary base-value edit.
 */
export function setAnimated(
  app: Studio,
  slot: Slot,
  t: LaneTarget,
  value: number,
  label: string,
): void {
  const a = animated(app, t);
  if (a) {
    app.edit(label, () => writeKey(a.lane, a.time, value), true);
    return;
  }
  if (t.kind === "param") {
    app.edit(label, () => setValue(slot, t.param as Param, value));
    return;
  }
  const dial = dialFor(t);
  const item = slot.fxStack.find((x) => spec(x)?.kind === t.effect);
  if (!dial || !item) return;
  app.edit(
    label,
    () => (item.params[t.key] = fromCurve(t.key, value, dial[1])),
  );
}

/** Converts a normalized curve value to an effect dial's own units. */
export function fromCurve(
  key: string,
  value: number,
  d: { min: number; max: number },
): number {
  const raw = d.min + clamp(value) * (d.max - d.min);
  return ["slices", "tiles"].includes(key)
    ? Math.round(raw)
    : Math.round(raw * 1e6) / 1e6;
}
