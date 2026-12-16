import test from "node:test";
import assert from "node:assert/strict";
import {
  dist,
  pt,
  template,
  transform,
  valid,
  warp,
  weights,
  snap,
  surface,
  unit,
  corners,
  vertices,
  bounded,
} from "../src/geometry";
import { assigned, preset, parse, removeWarp } from "../src/document";
import {
  evaluate,
  fork,
  laneFor,
  resolve,
  split,
  total,
  setValue,
  value,
  presentation,
  tick,
  params,
  fxLaneFor,
  fxValue,
  laneName,
  BEND_RANGE,
  shape,
  bendThrough,
  sampleSegment,
} from "../src/timeline";
import { Studio } from "../src/store";
import {
  dials,
  effects,
  fxUniforms,
  groups,
  moveFX,
  names,
} from "../src/catalog";
const near = (a: number, b: number) =>
  assert.ok(Math.abs(a - b) < 1e-7, a + " differs from " + b);
test("projective quad, Coons seams and transformations", () => {
  const [a, b, c] = template("Cube", 16 / 9);
  assert.deepEqual(a.points[2], b.points[1]);
  assert.deepEqual(c.points[0], b.points[1]);
  const v = preset(1).mapping.warpViews[0];
  assert.notEqual(weights(v.points)[2], 1);
  for (const [i, p] of corners(unit).entries())
    near(dist(surface(v)(p.x, p.y), v.points[i]), 0);
  const q = warp(corners(unit));
  q.apexShapeGeometry.edgePoints.push({
    side: 0,
    position: pt(0.5, 0.2),
    curve: 0.65,
    id: "edge",
    outHandleOffset: pt(0.1, 0),
    inHandleOffset: pt(-0.1, 0),
  });
  near(surface(q)(0.5, 0).y, 0.2);
  near(surface(q)(0.5, 0.5).y, 0.6);
  const rotated = transform(q, 2, Math.PI / 2);
  near(rotated.apexShapeGeometry.edgePoints[0].outHandleOffset!.y, 0.2);
  assert.ok(valid(q));
  assert.equal(valid(warp([pt(0, 0), pt(1, 0), pt(0, 1), pt(1, 1)])), false);
  assert.deepEqual(bounded(vertices(q), pt(1, -1)), pt(0, 0));
  assert.ok(snap(pt(0.006, 0.006), [q], 1).peer);
  assert.ok(!snap(pt(0.006, 0.006), [q], 5).peer);
});
test("legacy migration and extension fields including nested scenes survive a round trip", () => {
  for (let i = 0; i < 3; i++) {
    const doc = preset(i),
      p = doc.play;
    for (const record of [
      doc,
      doc.mapping,
      doc.mapping.projection,
      doc.mapping.warpViews[0],
      p,
      p.slots[0],
      p.slots[0].input,
      p.show,
      p.show.scenes[0],
    ])
      Object.assign(record, { extension: [null, 1, { test: true }] });
    assert.deepEqual(parse(JSON.stringify(doc)), doc);
    assert.equal(
      parse(JSON.stringify({ ...doc, play: { ...p, show: undefined } })).play
        .show.scenes.length,
      1,
    );
  }
  const d = preset();
  d.play.show.activeSceneID = "invalid";
  assert.throws(() => parse(JSON.stringify(d)));
  assert.throws(() => parse("{"));
});
test("explicit none survives deletion and every scene loses the deleted mask", () => {
  const d = preset(),
    [w, b] = d.mapping.warpViews;
  for (const s of [d.play.slots[0], d.play.show.scenes[0].slots[0]]) {
    s.selectedWarpIDs = [];
    assert.ok(assigned(s, b));
    s.selectedWarpIDs = [w.warpID];
    s.maskWarpIDs = [w.warpID];
  }
  removeWarp(d, w);
  for (const s of [d.play.slots[0], d.play.show.scenes[0].slots[0]]) {
    assert.ok(!assigned(s, b));
    assert.deepEqual(s.maskWarpIDs, []);
  }
  removeWarp(d, b);
  removeWarp(d, d.mapping.warpViews[0]);
  assert.equal(d.mapping.warpViews.length, 1);
});
test("3/2/3 show is half open, splits at 2.4s, preserves automation and forks slot references", () => {
  const doc = preset(),
    scene = doc.play.show.scenes[0],
    slot = scene.slots[0];
  const clips = [1800, 1200, 1800].map((durationTicks, i) => ({
    id: String(i),
    sceneID: scene.id,
    durationTicks,
    sourceStartTicks: 10,
    apexParamLanes: [laneFor(slot, "opacity"), laneFor(slot, "hue")],
  }));
  doc.play.show.clips = clips;
  for (const param of params) {
    setValue(slot, param, 0.27);
    near(value(slot, param), 0.27);
  }
  const l = clips[0].apexParamLanes[0];
  l.keyframes[0].value = 0;
  assert.equal(resolve(clips, 1800)?.index, 1);
  assert.equal(resolve(clips, 4800)?.index, 2);
  assert.equal(split(clips[0], 59), undefined);
  const right = split(clips[0], 1440)!;
  clips.splice(1, 0, right);
  assert.equal(total(clips), 4800);
  assert.equal(right.sourceStartTicks, 1450);
  near(evaluate(l, 1), 0.8);
  near(evaluate(right.apexParamLanes[0], 0), 0.8);
  const copy = fork(scene, right);
  assert.equal(copy.slots[0].slotID, right.apexParamLanes[0].slotID);
  assert.notEqual(copy.slots[0].slotID, slot.slotID);
  doc.play.show.scenes.push(copy);
  const app = {
    doc,
    isTimelinePreviewActive: true,
    isPlaying: true,
    isLooping: false,
    playheadTicks: 900,
    refresh: () => {},
    follow: () => false,
  } as Studio;
  near(presentation(app).play.slots[0].opacity, 0.5);
  near(slot.opacity, 0.27);
  tick(app, 7);
  assert.equal(app.playheadTicks, 4800);
  assert.equal(app.isPlaying, false);
  app.isPlaying = true;
  app.isLooping = true;
  tick(app, 0.1);
  assert.equal(app.playheadTicks, 60);
});
test("catalog and crop gate ordering", () => {
  assert.equal(new Set(names).size, 49);
  assert.equal(Object.keys(groups).length, 11);
  const s = preset().play.slots[0];
  s.fxStack = effects.map((e) => ({
    kind: e.kind,
    params: {},
    isEnabled: true,
  }));
  assert.equal(new Set(s.fxStack.map((item) => fxUniforms(item)[0])).size, 12);
  s.fxCropSplitIndex = 2;
  moveFX(s, 0, 2, false);
  assert.equal(s.fxCropSplitIndex, 1);
  assert.equal(s.fxStack[2].kind, "fx_tile");
  moveFX(s, 2, 0, true);
  assert.equal(s.fxCropSplitIndex, 2);
});
test("undo groups cap at 30 and branch edits clear redo", () => {
  const app = new Studio();
  app.schedule = () => {};
  app.toast = () => {};
  app.begin();
  for (let i = 0; i < 40; i++)
    app.edit("Drag", () => (app.slot.opacity = i / 100));
  app.end();
  assert.equal(app.undoStack.length, 1);
  app.undo();
  assert.equal(app.slot.opacity, 1);
  app.redo();
  near(app.slot.opacity, 0.39);
  for (let i = 0; i < 40; i++)
    app.edit("Rename", () => (app.doc.name = String(i)));
  assert.equal(app.undoStack.length, 30);
  app.undo();
  app.edit("Rename", () => (app.doc.name = "New"));
  assert.equal(app.canRedo, false);
});

test("abandon restores the document and undo/redo history", () => {
  const app = new Studio();
  app.schedule = () => {};
  app.toast = () => {};
  app.edit("First", () => (app.doc.name = "A"));
  app.edit("Second", () => (app.doc.name = "B"));
  app.undo();
  assert.equal(app.doc.name, "A");
  assert.equal(app.undoStack.length, 1);
  assert.equal(app.canRedo, true);
  // Abandoning before any edit keeps earlier undo/redo history intact.
  app.begin();
  app.abandon();
  assert.equal(app.undoStack.length, 1);
  assert.equal(app.canRedo, true);
  // Abandoning after grouped edits restores the doc, redo stack and event.
  const eventBefore = app.event;
  app.begin();
  app.edit("Drag", () => (app.slot.opacity = 0.5));
  app.edit("Drag", () => (app.slot.opacity = 0.25));
  assert.equal(app.undoStack.length, 2);
  app.abandon();
  assert.equal(app.undoStack.length, 1);
  assert.equal(app.slot.opacity, 1);
  assert.equal(app.canRedo, true);
  assert.equal(app.event, eventBefore);
  // At the 30-entry undo cap, abandoning restores the entry that was shifted off.
  app.redo();
  for (let i = 0; i < 30; i++)
    app.edit("Rename", () => (app.doc.name = "N" + i));
  assert.equal(app.undoStack.length, 30);
  const oldest = app.undoStack[0].doc.name;
  app.begin();
  app.edit("Drag", () => (app.slot.opacity = 0.4));
  app.abandon();
  assert.equal(app.undoStack.length, 30);
  assert.equal(app.undoStack[0].doc.name, oldest);
  assert.equal(app.slot.opacity, 1);
});

test("invalid FX, fit, color and geometry fail before rendering", () => {
  for (const corrupt of [
    (s: any) => (s.fxStack = [{ kind: "fx_zoom", params: { zoom: "bad" } }]),
    (s: any) => (s.fxStack = [{ type: "invert", enabled: "false" }]),
    (s: any) => (s.apexAdjust.fitMode = "Stretch"),
    (s: any) => (s.input.name = "solid:#ZZZZZZ"),
  ]) {
    const d = preset();
    corrupt(d.play.slots[0]);
    assert.throws(() => parse(JSON.stringify(d)), /Invalid/);
  }
  const d = preset();
  Object.assign(d.mapping.warpViews[0].points, { 0: null });
  assert.throws(() => parse(JSON.stringify(d)), /Invalid shape/);
});

test("file loads follow the active scene, inspector edits can flow either way", () => {
  const d = preset();
  const raw = structuredClone(d);
  const active = raw.play.show.scenes[0].slots[0];
  active.input.name = "fireworks";
  Object.assign(active, {
    fxStack: [{ type: "kaleidoscope", enabled: false }],
    custom: "scene",
  });
  Object.assign(raw.play.slots[0], { custom: "live" });
  for (const base of [undefined, d]) {
    const result = parse(JSON.stringify(raw), base);
    assert.equal(result.play.slots[0].input.name, "fireworks");
    assert.deepEqual(result.play.slots[0].fxStack, [
      { kind: "kaleidoscope", isEnabled: false, params: {} },
    ]);
    assert.equal(Reflect.get(result.play.slots[0], "custom"), "live");
    assert.equal(
      Reflect.get(result.play.show.scenes[0].slots[0], "custom"),
      "scene",
    );
    const edited = structuredClone(result);
    edited.play.slots[0].input.name = "warpStars";
    assert.equal(
      parse(JSON.stringify(edited), result).play.show.scenes[0].slots[0].input
        .name,
      "warpStars",
    );
  }
});
test("project loads stay outside timeline undo and explicit mode changes clear return ticks", () => {
  const app = new Studio();
  app.schedule = () => {};
  app.toast = () => {};
  app.replace(preset(1), "Load project");
  assert.equal(app.undoStack.at(-1)?.isTimelineEdit, false);
  app.editingReturnTicks = 900;
  app.switchMode("Show");
  assert.equal(app.editingReturnTicks, null);
  assert.equal(app.canUndo, false);
});
test("effect curves drive intensity and dials, survive split and load, and skip unknown effects", () => {
  const doc = preset(),
    scene = doc.play.show.scenes[0],
    slot = scene.slots[0],
    kaleido = effects.find((e) => e.kind === "fx_kaleido")!;
  slot.fxStack = [
    {
      kind: "fx_kaleido",
      isEnabled: true,
      params: { intensity: 1, slices: 6 },
    },
  ];
  const [intensity, slices] = dials(kaleido);
  near(fxValue(slot, kaleido, slices), 4 / 62);
  const up = fxLaneFor(slot, kaleido, intensity);
  // Up, down, up: the same tap-to-add points as parameter curves.
  up.keyframes = [0, 0.25, 0.5, 0.75, 1].map((time, i) => ({
    id: String(i),
    time,
    value: i % 2 ? 1 : 0,
  }));
  const dial = fxLaneFor(slot, kaleido, slices);
  dial.keyframes = [
    { id: "a", time: 0, value: 0 },
    { id: "b", time: 1, value: 1 },
  ];
  const clip = {
    id: "c",
    sceneID: scene.id,
    durationTicks: 2400,
    sourceStartTicks: 0,
    apexParamLanes: [],
    apexFXLanes: [up, dial],
  };
  doc.play.show.clips = [clip];
  const app = {
    doc,
    isTimelinePreviewActive: true,
    playheadTicks: 0,
  } as unknown as Studio;
  const fxAt = (ticks: number) => {
    app.playheadTicks = ticks;
    return presentation(app).play.slots[0].fxStack[0];
  };
  assert.equal(fxAt(0).isEnabled, false);
  near(fxAt(600).params.intensity, 1);
  near(fxAt(900).params.intensity, 0.5);
  near(fxAt(1200).params.slices, 33);
  assert.equal(fxAt(1200).isEnabled, false);
  near(fxUniforms(fxAt(1800))[1], 2 + 62 * 0.75);
  // Playback never mutates the scene itself.
  assert.equal(slot.fxStack[0].params.slices, 6);
  assert.equal(laneName(dial), "Kaleidoscope Slices");
  assert.equal(laneName(up), "Kaleidoscope");
  // A curve supplies an effect the scene lacks, on the rendered copy only, so
  // deleting the curve leaves nothing behind.
  slot.fxStack = [];
  const supplied = fxAt(600);
  assert.equal(supplied.kind, "fx_kaleido");
  near(supplied.params.intensity, 1);
  assert.equal(slot.fxStack.length, 0);
  clip.apexFXLanes = [];
  assert.equal(presentation(app).play.slots[0].fxStack.length, 0);
  clip.apexFXLanes = [up, dial];
  slot.fxStack = [
    {
      kind: "fx_kaleido",
      isEnabled: true,
      params: { intensity: 1, slices: 6 },
    },
  ];

  const right = split(clip, 1200)!;
  assert.equal(right.apexFXLanes!.length, 2);
  near(evaluate(right.apexFXLanes![1], 0), 0.5);
  assert.notEqual(right.apexFXLanes![0].id, up.id);
  assert.equal(
    fork(scene, right).slots[0].slotID,
    right.apexFXLanes![0].slotID,
  );

  doc.play.show.clips = [clip];
  const saved = JSON.parse(JSON.stringify(doc));
  saved.play.show.clips[0].apexFXLanes.push(
    {
      id: "x",
      slotID: slot.slotID,
      effect: "fx_future",
      key: "intensity",
      keyframes: [{ id: "k", time: 0, value: 1 }],
    },
    {
      id: "y",
      slotID: slot.slotID,
      effect: "fx_kaleido",
      key: "warp",
      keyframes: [{ id: "k", time: 0, value: 1 }],
    },
  );
  const loaded = parse(JSON.stringify(saved));
  assert.deepEqual(
    loaded.play.show.clips[0].apexFXLanes!.map((l) => l.key),
    ["intensity", "slices"],
  );
  assert.ok(
    loaded.play.show.clips[0].apexParamLanes.every((l) => !("effect" in l)),
  );
});

const bent = (bend: number, from = 0, to = 1) => ({
  id: "l",
  slotID: "s",
  param: "opacity",
  keyframes: [
    { id: "a", time: 0, value: from, bend },
    { id: "b", time: 1, value: to },
  ],
});
test("bends follow the shared reference vectors", () => {
  const close = (a: number, b: number) =>
    assert.ok(Math.abs(a - b) <= 1e-4, a + " differs from " + b);
  assert.equal(BEND_RANGE, 0.45);
  near(evaluate(bent(0.5), 0.5), 0.725);
  close(evaluate(bent(0.5), 0.25), 0.41481);
  near(evaluate(bent(-1), 0.5), 0.05);
  near(evaluate(bent(1), 0.5), 0.95);
  near(evaluate(bent(0.5, 1, 0), 0.5), 0.275);
  for (const t of [0, 0.1, 0.25, 0.5, 0.9, 1])
    assert.equal(evaluate(bent(0), t), t);
  assert.equal(shape(0.3), 0.3);
  assert.equal(shape(0.3, NaN), 0.3);
  near(shape(0.5, 5), 0.95);
  for (const b of [-1, -0.4, 0.3, 1]) {
    assert.equal(shape(0, b), 0);
    assert.equal(shape(1, b), 1);
  }
  // Before the first and after the last keyframe the curve holds.
  const l = bent(0.5);
  l.keyframes = l.keyframes.map((k) => ({ ...k, time: 0.2 + k.time * 0.6 }));
  assert.equal(evaluate(l, 0), 0);
  assert.equal(evaluate(l, 1), 1);
});
test("bendThrough inverts the half-time value", () => {
  for (const b of [-1, -0.5, 0, 0.25, 1]) {
    near(bendThrough(0, 1, evaluate(bent(b), 0.5)), b);
    near(bendThrough(0.8, 0.2, evaluate(bent(b, 0.8, 0.2), 0.5)), b);
  }
  assert.equal(bendThrough(0.4, 0.4, 0.9), 0);
  assert.equal(bendThrough(0, 1, 2), 1);
  assert.equal(bendThrough(0, 1, -2), -1);
});
test("sampleSegment walks one segment end to end", () => {
  const l = bent(0.5);
  const pts = sampleSegment(l, 0, 5);
  assert.equal(pts.length, 5);
  assert.deepEqual(pts[0], { time: 0, value: 0 });
  assert.deepEqual(pts[4], { time: 1, value: 1 });
  near(pts[2].value, 0.725);
  pts.forEach((p) => near(p.value, evaluate(l, p.time)));
  assert.equal(sampleSegment(l, 0, 1).length, 2);
  assert.deepEqual(sampleSegment(l, 1, 5), []);
  assert.deepEqual(sampleSegment(l, -1, 5), []);
});
test("split refits a bent segment and keeps straight curves straight", () => {
  const doc = preset(),
    slot = doc.play.show.scenes[0].slots[0];
  const lane = laneFor(slot, "opacity");
  lane.keyframes = [
    { id: "a", time: 0, value: 0, bend: 0.5 },
    { id: "m", time: 0.6, value: 1, bend: -0.7 },
    { id: "z", time: 1, value: 0.2 },
  ];
  const straight = laneFor(slot, "hue");
  straight.keyframes[1].value = 1 - straight.keyframes[0].value;
  const original = structuredClone(lane);
  const clip = {
    id: "c",
    sceneID: doc.play.show.scenes[0].id,
    durationTicks: 1800,
    sourceStartTicks: 0,
    apexParamLanes: [lane, straight],
  };
  const right = split(clip, 540)!;
  const [l, r] = [lane, right.apexParamLanes[0]];
  // Left 0…0.3, right 0.3…1 of the original.
  near(l.keyframes[1].value, evaluate(original, 0.3));
  near(r.keyframes[0].value, evaluate(original, 0.3));
  near(evaluate(l, 0.5), evaluate(original, 0.15));
  const rt = (t: number) => (t - 0.3) / 0.7;
  near(evaluate(r, rt(0.45)), evaluate(original, 0.45));
  // The untouched key keeps its bend.
  assert.equal(r.keyframes[1].bend, -0.7);
  assert.ok(!("bend" in r.keyframes[2]));
  assert.ok(!("bend" in l.keyframes[1]));
  assert.ok(right.apexParamLanes[1].keyframes.every((k) => !("bend" in k)));
  assert.ok(straight.keyframes.every((k) => !("bend" in k)));
  // A cut exactly on a key hands its bend to the right half.
  lane.keyframes = [
    { id: "a", time: 0, value: 0, bend: 0.2 },
    { id: "m", time: 0.5, value: 1, bend: 0.4 },
    { id: "z", time: 1, value: 0 },
  ];
  clip.durationTicks = 1800;
  const half = split(clip, 900)!.apexParamLanes[0];
  assert.equal(half.keyframes[0].bend, 0.4);
  assert.equal(lane.keyframes[0].bend, 0.2);
  assert.ok(!("bend" in lane.keyframes[1]));
});
test("parse keeps good bends, clamps big ones and drops bad ones", () => {
  const doc = preset(),
    scene = doc.play.show.scenes[0],
    slot = scene.slots[0];
  const lane = laneFor(slot, "opacity");
  lane.keyframes = [0, 0.2, 0.4, 0.6, 0.8, 1].map((time) => ({
    id: String(time),
    time,
    value: time,
  }));
  const fx = fxLaneFor(slot, effects[0], dials(effects[0])[0]);
  doc.play.show.clips = [
    {
      id: "c",
      sceneID: scene.id,
      durationTicks: 1800,
      sourceStartTicks: 0,
      apexParamLanes: [lane, laneFor(slot, "hue")],
      apexFXLanes: [fx],
    },
  ];
  const saved = JSON.parse(JSON.stringify(doc));
  const ks = saved.play.show.clips[0].apexParamLanes[0].keyframes;
  [-0.3, 2, "x", null, 0, 1e-7].forEach((b, i) => (ks[i].bend = b));
  saved.play.show.clips[0].apexFXLanes[0].keyframes[0].bend = -9;
  saved.play.show.clips[0].apexFXLanes[0].keyframes[1].bend = {};
  const loaded = parse(JSON.stringify(saved)).play.show.clips[0];
  assert.deepEqual(
    loaded.apexParamLanes[0].keyframes.map((k) => k.bend),
    [-0.3, 1, undefined, undefined, undefined, undefined],
  );
  assert.ok(
    loaded.apexParamLanes[0].keyframes.slice(2).every((k) => !("bend" in k)),
  );
  assert.deepEqual(
    loaded.apexFXLanes![0].keyframes.map((k) => k.bend),
    [-1, undefined],
  );
  assert.ok(!("bend" in loaded.apexFXLanes![0].keyframes[1]));
  // Straight curves save exactly as before.
  assert.ok(!JSON.stringify(loaded.apexParamLanes[1]).includes("bend"));
});
