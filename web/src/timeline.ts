import { dials, effects, spec, type Dial, type Spec } from "./catalog";
import type { Clip, FXLane, Lane, Project, Scene, Slot } from "./document";
import { clamp } from "./geometry";
import type { Studio } from "./store";
export const params = [
  "opacity",
  "speed",
  "density",
  "glow",
  "hue",
  "saturation",
  "brightness",
] as const;
export type Param = (typeof params)[number];
export const uid = () => crypto.randomUUID();
export const total = (clips: Clip[]) =>
  clips.reduce((s, c) => s + c.durationTicks, 0);
export function resolve(clips: Clip[], ticks: number) {
  let start = 0;
  for (const [index, clip] of clips.entries()) {
    const end = start + clip.durationTicks;
    if (ticks < end || index === clips.length - 1)
      return {
        clip,
        index,
        start,
        local: clamp(ticks - start, 0, clip.durationTicks),
      };
    start = end;
  }
}
export function value(slot: Slot, param: Param) {
  return param === "opacity"
    ? slot.opacity
    : param === "speed"
      ? (slot.apexAdjust.speed + 1) / 2
      : slot.apexAdjust[param];
}
export function setValue(slot: Slot, param: Param, v: number) {
  if (param === "opacity") slot.opacity = clamp(v);
  else slot.apexAdjust[param] = param === "speed" ? clamp(v) * 2 - 1 : clamp(v);
  if (param === "glow") slot.borderGlowEnabled = v > 0.02;
}
export function laneFor(slot: Slot, param: Param): Lane {
  return {
    id: uid(),
    slotID: slot.slotID,
    param,
    keyframes: [0, 1].map((time) => ({
      id: uid(),
      time,
      value: value(slot, param),
    })),
  };
}
export type AnyLane = Lane | FXLane;
export const isFX = (l: AnyLane): l is FXLane => "effect" in l;
/** Parameter curves then effect curves; both arrays share the editing code. */
export const lanesOf = (c: Clip): AnyLane[] => [
  ...c.apexParamLanes,
  ...(c.apexFXLanes ?? []),
];
export function dialOf(l: FXLane): [Spec, Dial] | undefined {
  const e = effects.find((x) => x.kind === l.effect),
    d = e && dials(e).find((x) => x.key === l.key);
  return e && d ? [e, d] : undefined;
}
export function laneName(l: AnyLane) {
  if (!isFX(l)) return l.param;
  const [e, d] = dialOf(l) ?? [];
  return !e || !d || d.key === "intensity"
    ? (e?.label ?? l.effect)
    : e.label + " " + d.label;
}
/** Effect value as a normalized curve value; a missing or disabled effect reads as 0 intensity. */
export function fxValue(slot: Slot, e: Spec, d: Dial) {
  const item = slot.fxStack.find((x) => spec(x)?.kind === e.kind);
  if (d.key === "intensity")
    return item
      ? item.isEnabled
        ? clamp(item.params.intensity ?? item.params.amount ?? e.intensity)
        : 0
      : e.intensity;
  const raw =
    item?.params[d.key] ??
    (d.key === e.key ? (item?.params.param1 ?? e.initial) : 0);
  return d.max > d.min ? clamp((raw - d.min) / (d.max - d.min)) : 0;
}
/** Writes a curve value onto the first matching effect; intensity near 0 turns it off.
 * When the slot lacks the effect, the curve supplies a default one on this
 * rendered copy only, so the scene never changes. Matches iOS `EffectCurveTarget.apply`. */
export function setFX(slot: Slot, l: FXLane, v: number) {
  const [e, d] = dialOf(l) ?? [];
  if (!e || !d) return;
  let i = slot.fxStack.findIndex((x) => spec(x)?.kind === l.effect);
  if (i < 0) {
    slot.fxStack = [...slot.fxStack, defaultFX(e)];
    i = slot.fxStack.length - 1;
  }
  const item = { ...slot.fxStack[i], params: { ...slot.fxStack[i].params } };
  if (d.key === "intensity") {
    item.params.intensity = clamp(v);
    delete item.params.amount;
    item.isEnabled = clamp(v) > 0.005;
  } else item.params[d.key] = d.min + clamp(v) * (d.max - d.min);
  slot.fxStack = slot.fxStack.slice();
  slot.fxStack[i] = item;
}
export const defaultFX = (e: Spec): Slot["fxStack"][number] => ({
  kind: e.kind,
  isEnabled: true,
  params: { intensity: e.intensity, ...(e.key && { [e.key]: e.initial }) },
});
export function fxLaneFor(slot: Slot, e: Spec, d: Dial): FXLane {
  const v = fxValue(slot, e, d);
  return {
    id: uid(),
    slotID: slot.slotID,
    effect: e.kind,
    key: d.key,
    keyframes: [0, 1].map((time) => ({ id: uid(), time, value: v })),
  };
}
export function evaluate(l: AnyLane, t: number) {
  const ks = l.keyframes;
  const i = ks.findIndex((k) => k.time >= t);
  if (i <= 0) return ks[i === 0 ? 0 : ks.length - 1].value;
  const a = ks[i - 1],
    b = ks[i];
  return (
    a.value + ((b.value - a.value) * (t - a.time)) / (b.time - a.time || 1)
  );
}
export function split(clip: Clip, at: number) {
  if (at < 60 || clip.durationTicks - at < 60) return;
  const ratio = at / clip.durationTicks,
    right = structuredClone(clip);
  right.id = uid();
  right.durationTicks -= at;
  right.sourceStartTicks += at;
  clip.durationTicks = at;
  const rightLanes = lanesOf(right);
  lanesOf(clip).forEach((l, i) => {
    const boundary = evaluate(l, ratio),
      r = rightLanes[i];
    r.id = uid();
    r.keyframes = [
      { id: uid(), time: 0, value: boundary },
      ...l.keyframes
        .filter((k) => k.time > ratio)
        .map((k) => ({
          ...k,
          id: uid(),
          time: (k.time - ratio) / (1 - ratio),
        })),
    ];
    l.keyframes = [
      ...l.keyframes
        .filter((k) => k.time < ratio)
        .map((k) => ({ ...k, time: k.time / ratio })),
      { id: uid(), time: 1, value: boundary },
    ];
  });
  return right;
}
export function fork(scene: Scene, clip?: Clip) {
  const copy = structuredClone(scene);
  copy.id = uid();
  copy.name += clip ? " (Unique)" : " copy";
  for (const s of copy.slots) {
    const id = uid();
    if (clip)
      for (const l of lanesOf(clip)) if (l.slotID === s.slotID) l.slotID = id;
    s.slotID = id;
  }
  if (clip) clip.sceneID = copy.id;
  return copy;
}
export function presentation(app: Studio): Project {
  const d = app.doc,
    show = d.play.show;
  if (!app.isTimelinePreviewActive) return d;
  const hit = resolve(show.clips, app.playheadTicks);
  if (!hit) return d;
  const scene = show.scenes.find((s) => s.id === hit.clip.sceneID)!;
  const slots = scene.slots.map((s) => ({
    ...s,
    apexAdjust: { ...s.apexAdjust },
  }));
  const at = hit.local / hit.clip.durationTicks;
  for (const l of lanesOf(hit.clip)) {
    const s = slots.find((v) => v.slotID === l.slotID);
    if (!s) continue;
    if (isFX(l)) setFX(s, l, evaluate(l, at));
    else setValue(s, l.param as Param, evaluate(l, at));
  }
  return {
    ...d,
    play: { ...d.play, activeSlotIndex: scene.activeSlotIndex, slots },
  };
}
export function sourceTime(app: Studio, elapsed: number) {
  if (!app.isTimelinePreviewActive) return elapsed;
  const hit = resolve(app.doc.play.show.clips, app.playheadTicks);
  return hit ? (hit.clip.sourceStartTicks + hit.local) / 600 : elapsed;
}
export const tracks = new Map<string, HTMLAudioElement>();
let fraction = 0;
export function tick(app: Studio, dt: number) {
  const show = app.doc.play.show,
    end = total(show.clips);
  if (app.isPlaying && end) {
    fraction += dt * 600;
    app.playheadTicks += Math.floor(fraction);
    fraction %= 1;
    if (app.playheadTicks >= end) {
      if (app.isLooping) app.playheadTicks %= end;
      else {
        app.playheadTicks = end;
        app.isPlaying = false;
      }
    }
    app.refresh();
  } else {
    fraction = 0;
    app.isPlaying = false;
    app.playheadTicks = Math.min(app.playheadTicks, end);
  }
  // Playback crossing into another scene's clip, or a control that moved the
  // playhead directly, recalls that scene here rather than during a render.
  if (app.follow()) app.refresh();
  const track = show.apexAudioTrack;
  for (const [name, audio] of tracks) {
    if (
      !track ||
      name !== track.fileName ||
      !app.isPlaying ||
      app.playheadTicks / 600 >= track.durationSeconds
    ) {
      if (!audio.paused) audio.pause();
      continue;
    }
    audio.volume = clamp(track.volume);
    if (Math.abs(audio.currentTime - app.playheadTicks / 600) > 0.15)
      audio.currentTime = app.playheadTicks / 600;
    if (audio.paused && !audio.error)
      audio.play().catch(() => {
        app.isPlaying = false;
        app.toast("Audio unavailable · Play again");
      });
  }
}
