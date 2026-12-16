import test from "node:test";
import assert from "node:assert/strict";
import { Studio } from "../src/store";
import type { Clip, Lane } from "../src/document";
import { effects, dials } from "../src/catalog";
import { evaluate, fxLaneFor, laneFor, uid, value } from "../src/timeline";
import type { LaneTarget } from "../src/desk/contracts";
import {
  animated,
  bendKey,
  clipAt,
  deleteKey,
  findLane,
  keyAt,
  moveKey,
  neighbourKey,
  setAnimated,
  targetOf,
  toggleKey,
  writeKey,
} from "../src/desk/keys";

const near = (a: number, b: number, e = 1e-9) =>
  assert.ok(Math.abs(a - b) <= e, a + " ≉ " + b);

function lane(...pairs: [number, number][]): Lane {
  return {
    id: uid(),
    slotID: "s",
    param: "opacity",
    keyframes: pairs.map(([time, value]) => ({ id: uid(), time, value })),
  };
}
const times = (l: Lane) => l.keyframes.map((k) => k.time);

function studio() {
  const app = new Studio();
  app.schedule = () => {};
  app.toast = () => {};
  app.refresh = () => {};
  return app;
}
function clip(sceneID: string, durationTicks = 1800): Clip {
  return {
    id: uid(),
    sceneID,
    durationTicks,
    sourceStartTicks: 0,
    apexParamLanes: [],
  };
}
const opacity = (app: Studio): LaneTarget => ({
  slotID: app.slot.slotID,
  kind: "param",
  param: "opacity",
});

test("targetOf and findLane round-trip param and effect lanes", () => {
  const app = studio(),
    slot = app.slot,
    e = effects.find((x) => x.kind === "fx_kaleido")!,
    d = dials(e)[1];
  const c = clip("x"),
    p = laneFor(slot, "hue"),
    f = fxLaneFor(slot, e, d);
  c.apexParamLanes.push(p);
  c.apexFXLanes = [f];
  assert.deepEqual(targetOf(p), {
    slotID: slot.slotID,
    kind: "param",
    param: "hue",
  });
  assert.deepEqual(targetOf(f), {
    slotID: slot.slotID,
    kind: "fx",
    effect: "fx_kaleido",
    key: "slices",
  });
  assert.equal(findLane(c, targetOf(p)), p);
  assert.equal(findLane(c, targetOf(f)), f);
  assert.equal(
    findLane(c, { slotID: "other", kind: "param", param: "hue" }),
    undefined,
  );
  assert.equal(
    findLane(c, { ...targetOf(f), key: "intensity" } as LaneTarget),
    undefined,
  );
});

test("keyAt finds a keyframe within tolerance only", () => {
  const l = lane([0, 0], [0.5, 1], [1, 0]);
  assert.equal(keyAt(l, 0.502), l.keyframes[1]);
  assert.equal(keyAt(l, 0.49), undefined);
  assert.equal(keyAt(l, 0.49, 0.02), l.keyframes[1]);
  assert.equal(keyAt(l, 1), l.keyframes[2]);
});

test("writeKey updates a nearby keyframe or inserts in order, clamping the value", () => {
  const l = lane([0, 0], [1, 1]);
  writeKey(l, 0.5, 0.3);
  assert.deepEqual(times(l), [0, 0.5, 1]);
  writeKey(l, 0.25, 2);
  assert.deepEqual(times(l), [0, 0.25, 0.5, 1]);
  assert.equal(l.keyframes[1].value, 1);
  const id = l.keyframes[2].id;
  writeKey(l, 0.502, -1);
  assert.equal(l.keyframes.length, 4);
  assert.equal(l.keyframes[2].id, id);
  assert.equal(l.keyframes[2].value, 0);
  writeKey(l, 1, 0.7);
  assert.equal(l.keyframes.length, 4);
  assert.equal(l.keyframes[3].value, 0.7);
});

test("moveKey keeps the end keyframes pinned and interior ones strictly between neighbours", () => {
  const l = lane([0, 0], [0.3, 0.5], [0.6, 0.5], [1, 1]);
  const [first, a, b, last] = l.keyframes;
  moveKey(l, first.id, 0.4, 0.9);
  assert.equal(first.time, 0);
  assert.equal(first.value, 0.9);
  moveKey(l, last.id, 0.2, -3);
  assert.equal(last.time, 1);
  assert.equal(last.value, 0);
  // Across the right neighbour: stops 0.001 short of it.
  moveKey(l, a.id, 0.9, 0.4);
  near(a.time, 0.599);
  assert.equal(a.value, 0.4);
  // Past the clip start: stops 0.001 after the first keyframe.
  moveKey(l, b.id, -5, 0.2);
  near(b.time, 0.6);
  moveKey(l, a.id, -5, 0.2);
  near(a.time, 0.001);
  moveKey(l, b.id, 7, 0.2);
  near(b.time, 0.999);
  assert.equal(l.keyframes.length, 4);
  assert.deepEqual(
    l.keyframes.map((k) => k.id),
    [first, a, b, last].map((k) => k.id),
  );
  for (let i = 1; i < 4; i++)
    assert.ok(l.keyframes[i].time > l.keyframes[i - 1].time);
  moveKey(l, "missing", 0.5, 0.5);
  assert.equal(l.keyframes.length, 4);
});

test("deleteKey removes interior keyframes only", () => {
  const l = lane([0, 0], [0.5, 1], [1, 0]);
  const [first, mid, last] = l.keyframes;
  assert.equal(deleteKey(l, first.id), false);
  assert.equal(deleteKey(l, last.id), false);
  assert.equal(deleteKey(l, "missing"), false);
  assert.equal(deleteKey(l, mid.id), true);
  assert.deepEqual(times(l), [0, 1]);
});

test("neighbourKey steps past the key under the playhead", () => {
  const l = lane([0, 0], [0.25, 1], [0.75, 1], [1, 0]);
  assert.equal(neighbourKey(l, 0.25, 1)?.time, 0.75);
  assert.equal(neighbourKey(l, 0.25, -1)?.time, 0);
  assert.equal(neighbourKey(l, 0.5, -1)?.time, 0.25);
  assert.equal(neighbourKey(l, 1, 1), undefined);
  assert.equal(neighbourKey(l, 0, -1), undefined);
});

test("clipAt only reports a clip that shows the active scene", () => {
  const app = studio(),
    show = app.doc.play.show,
    active = show.activeSceneID;
  assert.equal(clipAt(app), undefined);
  const a = clip(active, 1200),
    b = clip("elsewhere", 600);
  show.clips.push(a, b);
  app.playheadTicks = 300;
  assert.equal(clipAt(app)?.clip, a);
  near(clipAt(app)!.time, 0.25);
  app.playheadTicks = 1300;
  assert.equal(clipAt(app), undefined);
  app.playheadTicks = 5000;
  assert.equal(clipAt(app), undefined);
});

test("animated reads the curve under the playhead", () => {
  const app = studio(),
    show = app.doc.play.show,
    c = clip(show.activeSceneID, 1200);
  show.clips.push(c);
  const l = laneFor(app.slot, "opacity");
  l.keyframes[0].value = 0;
  l.keyframes[1].value = 1;
  c.apexParamLanes.push(l);
  app.playheadTicks = 300;
  // Outside the timeline preview the picture ignores curves, and so does this.
  assert.equal(animated(app, opacity(app)), undefined);
  app.isTimelinePreviewActive = true;
  const a = animated(app, opacity(app))!;
  assert.equal(a.lane, l);
  assert.equal(a.clip, c);
  near(a.time, 0.25);
  near(a.value, 0.25);
  assert.equal(
    animated(app, { slotID: app.slot.slotID, kind: "param", param: "hue" }),
    undefined,
  );
});

test("toggleKey appends a clip and a flat lane when the scene is not on the timeline", () => {
  const app = studio();
  app.slot.opacity = 0.6;
  toggleKey(app, app.slot, opacity(app), "Opacity");
  const clips = app.doc.play.show.clips;
  assert.equal(clips.length, 1);
  assert.equal(clips[0].sceneID, app.doc.play.show.activeSceneID);
  assert.equal(clips[0].durationTicks, 1800);
  const l = clips[0].apexParamLanes[0];
  assert.deepEqual(times(l), [0, 1]);
  assert.deepEqual(
    l.keyframes.map((k) => k.value),
    [0.6, 0.6],
  );
  assert.equal(app.undoStack.length, 1);
  assert.equal(app.undoStack[0].isTimelineEdit, true);
});

test("toggleKey adds a lane with a key at the playhead, then toggles that key", () => {
  const app = studio(),
    show = app.doc.play.show,
    c = clip(show.activeSceneID, 1800);
  show.clips.push(c);
  app.playheadTicks = 900;
  app.slot.opacity = 0.4;
  toggleKey(app, app.slot, opacity(app), "Opacity");
  const l = c.apexParamLanes[0];
  assert.deepEqual(times(l), [0, 0.5, 1]);
  assert.ok(l.keyframes.every((k) => k.value === 0.4));
  assert.equal(app.undoStack.length, 1);
  // A key sits under the playhead: toggling removes it.
  toggleKey(app, app.slot, opacity(app), "Opacity");
  assert.deepEqual(times(l), [0, 1]);
  // No key: toggling writes the current curve value there.
  l.keyframes[1].value = 0;
  app.playheadTicks = 450;
  toggleKey(app, app.slot, opacity(app), "Opacity");
  assert.deepEqual(times(l), [0, 0.25, 1]);
  near(l.keyframes[1].value, 0.3);
  // End keyframes cannot be removed.
  app.playheadTicks = 0;
  toggleKey(app, app.slot, opacity(app), "Opacity");
  assert.deepEqual(times(l), [0, 0.25, 1]);
  assert.equal(app.doc.play.show.clips.length, 1);
});

test("toggleKey creates effect lanes from the slot's dial value", () => {
  const app = studio(),
    show = app.doc.play.show,
    c = clip(show.activeSceneID, 1800);
  show.clips.push(c);
  app.slot.fxStack = [
    {
      kind: "fx_kaleido",
      isEnabled: true,
      params: { intensity: 1, slices: 33 },
    },
  ];
  toggleKey(
    app,
    app.slot,
    {
      slotID: app.slot.slotID,
      kind: "fx",
      effect: "fx_kaleido",
      key: "slices",
    },
    "Kaleidoscope Slices",
  );
  const l = c.apexFXLanes![0];
  assert.equal(l.effect, "fx_kaleido");
  assert.equal(l.key, "slices");
  near(l.keyframes[0].value, 0.5);
});

test("setAnimated writes a key at the playhead when animated", () => {
  const app = studio(),
    show = app.doc.play.show,
    c = clip(show.activeSceneID, 1800);
  show.clips.push(c);
  app.slot.opacity = 0.5;
  const l = laneFor(app.slot, "opacity");
  c.apexParamLanes.push(l);
  app.playheadTicks = 600;
  app.isTimelinePreviewActive = true;
  setAnimated(app, app.slot, opacity(app), 0.9, "Opacity");
  assert.equal(l.keyframes.length, 3);
  near(l.keyframes[1].time, 1 / 3);
  assert.equal(l.keyframes[1].value, 0.9);
  assert.equal(app.slot.opacity, 0.5);
  assert.equal(app.undoStack.at(-1)!.isTimelineEdit, true);
  // Moving the slider again at the same playhead updates the same key.
  setAnimated(app, app.slot, opacity(app), 0.7, "Opacity");
  assert.equal(l.keyframes.length, 3);
  assert.equal(l.keyframes[1].value, 0.7);
});

test("setAnimated with the playhead outside any clip of the scene changes the base value only", () => {
  const app = studio(),
    show = app.doc.play.show,
    c = clip(show.activeSceneID, 1200),
    other = clip("elsewhere", 1200);
  show.clips.push(c, other);
  const l = laneFor(app.slot, "speed");
  c.apexParamLanes.push(l);
  const before = structuredClone(l);
  app.playheadTicks = 1800;
  const t: LaneTarget = {
    slotID: app.slot.slotID,
    kind: "param",
    param: "speed",
  };
  setAnimated(app, app.slot, t, 0.75, "Speed");
  assert.deepEqual(l, before);
  near(value(app.slot, "speed"), 0.75);
  near(app.slot.apexAdjust.speed, 0.5);
  // The base edit is an ordinary edit, synced into the active scene.
  const scene = show.scenes.find((s) => s.id === show.activeSceneID)!;
  near(scene.slots[scene.activeSlotIndex].apexAdjust.speed, 0.5);
});

test("setAnimated falls through to the effect's own parameter when not animated", () => {
  const app = studio();
  app.slot.fxStack = [
    {
      kind: "fx_kaleido",
      isEnabled: true,
      params: { intensity: 1, slices: 6 },
    },
  ];
  setAnimated(
    app,
    app.slot,
    {
      slotID: app.slot.slotID,
      kind: "fx",
      effect: "fx_kaleido",
      key: "slices",
    },
    (33 - 2) / 62,
    "Kaleidoscope Slices",
  );
  assert.equal(app.slot.fxStack[0].params.slices, 33);
  setAnimated(
    app,
    app.slot,
    {
      slotID: app.slot.slotID,
      kind: "fx",
      effect: "fx_kaleido",
      key: "intensity",
    },
    0.25,
    "Kaleidoscope Intensity",
  );
  assert.equal(app.slot.fxStack[0].params.intensity, 0.25);
  assert.equal(app.doc.play.show.clips.length, 0);
});

test("outside the timeline preview an animated slider edits the base value", () => {
  // The Deck preview ignores curves, so a slider there must not write keys.
  const app = studio(),
    show = app.doc.play.show,
    c = clip(show.activeSceneID, 1800);
  show.clips.push(c);
  app.slot.opacity = 0.5;
  const l = laneFor(app.slot, "opacity");
  c.apexParamLanes.push(l);
  app.playheadTicks = 600;
  app.isTimelinePreviewActive = false;
  setAnimated(app, app.slot, opacity(app), 0.9, "Opacity");
  assert.equal(l.keyframes.length, 2);
  assert.equal(app.slot.opacity, 0.9);
});

test("toggleKey over the scene's clip turns the desktop timeline preview on", () => {
  const app = studio();
  Object.defineProperty(app, "desktop", { value: true });
  const show = app.doc.play.show,
    c = clip(show.activeSceneID, 1800);
  show.clips.push(c);
  app.mode = "Deck";
  app.playheadTicks = 600;
  app.isTimelinePreviewActive = false;
  toggleKey(app, app.slot, opacity(app), "Opacity");
  assert.equal(app.isTimelinePreviewActive, true);
  assert.ok(animated(app, opacity(app)));
});

test("toggleKey leaves a scene recalled away from the playhead on screen", () => {
  const app = studio();
  Object.defineProperty(app, "desktop", { value: true });
  const show = app.doc.play.show;
  show.clips.push(clip("another-scene", 1800), clip(show.activeSceneID, 1800));
  app.mode = "Deck";
  app.playheadTicks = 600;
  app.isTimelinePreviewActive = false;
  toggleKey(app, app.slot, opacity(app), "Opacity");
  assert.equal(app.isTimelinePreviewActive, false);
});

test("bendKey sets, clamps and clears the bend of a segment", () => {
  const l = lane([0, 0], [0.5, 1], [1, 0]);
  const [a, m, z] = l.keyframes;
  assert.equal(bendKey(l, a.id, 0.4), true);
  assert.equal(a.bend, 0.4);
  assert.equal(bendKey(l, m.id, -3), true);
  assert.equal(m.bend, -1);
  assert.equal(bendKey(l, a.id, 0), true);
  assert.ok(!("bend" in a));
  assert.equal(bendKey(l, m.id, NaN), true);
  assert.ok(!("bend" in m));
  assert.equal(bendKey(l, z.id, 0.5), false);
  assert.equal(bendKey(l, "nope", 0.5), false);
  assert.ok(!("bend" in z));
});

test("writeKey on a bent segment refits at the curve value and keeps the bend otherwise", () => {
  const original = lane([0, 0], [1, 1]);
  bendKey(original, original.keyframes[0].id, 0.5);
  const l = structuredClone(original);
  writeKey(l, 0.4, evaluate(original, 0.4));
  assert.deepEqual(times(l), [0, 0.4, 1]);
  near(l.keyframes[1].value, evaluate(original, 0.4));
  near(evaluate(l, 0.2), evaluate(original, 0.2));
  near(evaluate(l, 0.7), evaluate(original, 0.7));
  assert.ok(l.keyframes[0].bend! > 0 && l.keyframes[1].bend! > 0);
  // An explicit different value: the earlier key keeps its bend, the new key is straight.
  const e = structuredClone(original);
  writeKey(e, 0.4, 0.1);
  assert.equal(e.keyframes[0].bend, 0.5);
  assert.ok(!("bend" in e.keyframes[1]));
  // Straight segments stay straight.
  const s = lane([0, 0], [1, 1]);
  writeKey(s, 0.4, 0.4);
  assert.ok(s.keyframes.every((k) => !("bend" in k)));
});

test("toggleKey on a bent curve keeps its shape", () => {
  const app = studio(),
    show = app.doc.play.show,
    c = clip(show.activeSceneID, 1800);
  show.clips.push(c);
  app.playheadTicks = 900;
  toggleKey(app, app.slot, opacity(app), "Opacity");
  const l = c.apexParamLanes[0];
  toggleKey(app, app.slot, opacity(app), "Opacity");
  l.keyframes[0].value = 0;
  l.keyframes[1].value = 1;
  bendKey(l, l.keyframes[0].id, -0.6);
  const original = structuredClone(l);
  app.playheadTicks = 1260;
  toggleKey(app, app.slot, opacity(app), "Opacity");
  assert.deepEqual(times(l), [0, 0.7, 1]);
  near(evaluate(l, 0.35), evaluate(original, 0.35));
  near(evaluate(l, 0.85), evaluate(original, 0.85));
});
