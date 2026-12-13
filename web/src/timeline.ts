import type { Clip, Lane, Project, Scene, Slot } from "./document";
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
export function evaluate(l: Lane, t: number) {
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
  clip.apexParamLanes.forEach((l, i) => {
    const boundary = evaluate(l, ratio),
      r = right.apexParamLanes[i];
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
      for (const l of clip.apexParamLanes)
        if (l.slotID === s.slotID) l.slotID = id;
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
  for (const l of hit.clip.apexParamLanes) {
    const s = slots.find((v) => v.slotID === l.slotID);
    if (s)
      setValue(
        s,
        l.param as Param,
        evaluate(l, hit.local / hit.clip.durationTicks),
      );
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
