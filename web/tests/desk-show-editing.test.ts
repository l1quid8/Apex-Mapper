import test from "node:test";
import assert from "node:assert/strict";
import { preset, type Clip, type Scene } from "../src/document";
import {
  fork,
  laneFor,
  presentation,
  setValue,
  split,
  tick,
} from "../src/timeline";
import { bendKey } from "../src/desk/keys";
import { Studio } from "../src/store";

const clip = (sceneID: string): Clip => ({
  id: crypto.randomUUID(),
  sceneID,
  durationTicks: 1800,
  sourceStartTicks: 0,
  apexParamLanes: [],
});

/** Two scenes, one clip each: [A 0…1800][B 1800…3600], opened in Show. */
function studio(desktop = true) {
  const app = new Studio();
  Object.defineProperty(app, "desktop", { value: desktop });
  app.schedule = () => {};
  app.toast = () => {};
  const doc = preset(),
    show = doc.play.show,
    a = show.scenes[0],
    b = fork(a);
  b.name = "Scene 2";
  show.scenes.push(b);
  show.clips = [clip(a.id), clip(b.id)];
  app.doc = doc;
  app.switchMode("Show");
  const scene = (s: Scene) =>
    app.doc.play.show.scenes.find((x) => x.id === s.id)!;
  return { app, a: () => scene(a), b: () => scene(b) };
}

test("togglePlay starts the preview, rewinds at the end and pauses", () => {
  const { app } = studio();
  app.isTimelinePreviewActive = false;
  app.playheadTicks = 900;
  app.togglePlay();
  assert.equal(app.isPlaying, true);
  assert.equal(app.isTimelinePreviewActive, true);
  assert.equal(app.playheadTicks, 900);
  app.togglePlay();
  assert.equal(app.isPlaying, false);
  app.playheadTicks = 3600;
  app.togglePlay();
  assert.equal(app.playheadTicks, 0);
  assert.equal(app.isPlaying, true);
  app.isPlaying = false;
  app.playheadTicks = 5000;
  app.togglePlay();
  assert.equal(app.playheadTicks, 0);
});

test("togglePlay does nothing with an empty timeline", () => {
  const { app } = studio();
  app.doc.play.show.clips = [];
  app.isTimelinePreviewActive = false;
  app.togglePlay();
  assert.equal(app.isPlaying, false);
  assert.equal(app.isTimelinePreviewActive, false);
});

test("seek clamps to the show, activates the preview and refreshes", () => {
  const { app } = studio();
  let refreshed = 0;
  app.refresh = () => refreshed++;
  app.isTimelinePreviewActive = false;
  app.seek(-50);
  assert.equal(app.playheadTicks, 0);
  assert.equal(app.isTimelinePreviewActive, true);
  app.seek(99999);
  assert.equal(app.playheadTicks, 3600);
  app.seek(1234.4);
  assert.equal(app.playheadTicks, 1234);
  assert.ok(refreshed >= 3);
});

test("desktop undo and redo keep the open inspector panel", () => {
  const { app } = studio();
  app.open("Tune");
  app.edit("Rename", () => (app.doc.name = "Renamed"));
  app.undo();
  assert.equal(app.panel, "Tune");
  app.redo();
  assert.equal(app.panel, "Tune");
  assert.equal(app.doc.name, "Renamed");
});

test("phone undo still closes the open panel", () => {
  const { app } = studio(false);
  app.switchMode("Deck");
  app.open("Tune");
  app.edit("Rename", () => (app.doc.name = "Renamed"));
  app.undo();
  assert.equal(app.panel, "");
});

test("in desktop Show the inspector slot is the scene under the playhead", () => {
  const { app, a, b } = studio();
  app.seek(2700);
  assert.equal(app.slot.slotID, b().slots[0].slotID);
  assert.equal(app.doc.play.show.activeSceneID, b().id);
  app.seek(300);
  assert.equal(app.slot.slotID, a().slots[0].slotID);
  assert.equal(app.doc.play.show.activeSceneID, a().id);
});

test("opening a tool in desktop Show targets the scene under the playhead", () => {
  const { app, b } = studio();
  app.playheadTicks = 2700;
  app.open("Tune");
  assert.equal(app.doc.play.show.activeSceneID, b().id);
  assert.equal(app.mode, "Show");
});

test("a slider edit in desktop Show changes that scene and keeps the preview live with curves", () => {
  const { app, a, b } = studio();
  app.seek(2700);
  app.open("Tune");
  const second = app.doc.play.show.clips[1];
  app.edit(
    "Animate opacity",
    () => {
      const lane = laneFor(app.slot, "opacity");
      lane.keyframes.forEach((k) => (k.value = 0.3));
      second.apexParamLanes.push(lane);
    },
    true,
  );
  app.begin();
  app.edit("brightness", () => setValue(app.slot, "brightness", 0.9));
  app.edit("brightness", () => setValue(app.slot, "brightness", 0.8));
  app.end();
  assert.equal(app.mode, "Show");
  assert.equal(app.panel, "Tune");
  assert.equal(app.isTimelinePreviewActive, true);
  assert.equal(b().slots[0].apexAdjust.brightness, 0.8);
  assert.equal(a().slots[0].apexAdjust.brightness, 0.5);
  const shown = presentation(app).play.slots[0];
  assert.equal(shown.apexAdjust.brightness, 0.8);
  assert.equal(shown.opacity, 0.3);
  // The drag is one undo step and leaves the preview and panel alone.
  app.undo();
  assert.equal(b().slots[0].apexAdjust.brightness, 0.5);
  assert.equal(app.panel, "Tune");
  assert.equal(app.mode, "Show");
});

test("edits in desktop Show keep playback running", () => {
  const { app } = studio();
  app.seek(2700);
  app.togglePlay();
  app.edit("brightness", () => setValue(app.slot, "brightness", 0.7));
  assert.equal(app.isPlaying, true);
  assert.equal(app.isTimelinePreviewActive, true);
});

test("recalling another scene in desktop Show leaves the timeline preview", () => {
  const { app, a } = studio();
  app.seek(2700);
  void app.slot;
  app.edit("Recall Scene 1", () => {
    const p = app.doc.play;
    p.slots = structuredClone(a().slots);
    p.activeSlotIndex = a().activeSlotIndex;
    p.show.activeSceneID = a().id;
  });
  assert.equal(app.isTimelinePreviewActive, false);
  assert.equal(app.mode, "Show");
  // The recalled scene stays the one being edited until the playhead moves.
  assert.equal(app.slot.slotID, a().slots[0].slotID);
  app.edit("brightness", () => setValue(app.slot, "brightness", 0.6));
  assert.equal(a().slots[0].apexAdjust.brightness, 0.6);
});

test("an edit that lands before the bank follows a clip boundary keeps the preview live", () => {
  // Playback crossed into B but nothing has read `app.slot` yet, so a slider
  // still holding Scene 1's slot edits it; that must not stop the show.
  const { app, a, b } = studio();
  app.seek(300);
  const stale = app.slot;
  app.togglePlay();
  app.playheadTicks = 2700;
  app.edit("brightness", () => setValue(stale, "brightness", 0.65));
  assert.equal(app.isPlaying, true);
  assert.equal(app.isTimelinePreviewActive, true);
  assert.equal(a().slots[0].apexAdjust.brightness, 0.65);
  assert.equal(b().slots[0].apexAdjust.brightness, 0.5);
  // The next frame's tick recalls the scene now under the playhead.
  assert.equal(app.follow(), true);
  assert.equal(app.slot.slotID, b().slots[0].slotID);
});

test("reading app.slot never changes the document", () => {
  const { app, a } = studio();
  app.seek(300);
  app.playheadTicks = 2700;
  const before = JSON.stringify(app.doc);
  void app.slot;
  assert.equal(JSON.stringify(app.doc), before);
  assert.equal(app.doc.play.show.activeSceneID, a().id);
});

test("seek, play and the frame tick recall the scene under the playhead", () => {
  const { app, a, b } = studio();
  app.seek(2700);
  assert.equal(app.doc.play.show.activeSceneID, b().id);
  app.seek(300);
  assert.equal(app.doc.play.show.activeSceneID, a().id);
  app.playheadTicks = 2700;
  tick(app, 0);
  assert.equal(app.doc.play.show.activeSceneID, b().id);
  assert.equal(app.undoStack.length, 0);
});

test("scrubbing in desktop Deck follows the playhead and keeps the preview on an edit", () => {
  const { app, b } = studio();
  app.switchMode("Deck");
  app.seek(2700);
  assert.equal(app.editsShow, true);
  assert.equal(app.slot.slotID, b().slots[0].slotID);
  app.edit("brightness", () => setValue(app.slot, "brightness", 0.7));
  assert.equal(app.isTimelinePreviewActive, true);
  assert.equal(b().slots[0].apexAdjust.brightness, 0.7);
});

test("a mapping edit in Stage still leaves the timeline preview", () => {
  const { app } = studio();
  app.switchMode("Stage");
  app.seek(2700);
  assert.equal(app.editsShow, false);
  app.edit("nudge", () => (app.doc.play.slots[0].opacity = 0.3));
  assert.equal(app.isTimelinePreviewActive, false);
});

test("the phone keeps editing the active scene and stops the Show preview", () => {
  const { app, a, b } = studio(false);
  app.playheadTicks = 2700;
  assert.equal(app.slot.slotID, a().slots[0].slotID);
  app.edit("brightness", () => setValue(app.slot, "brightness", 0.9));
  assert.equal(app.isTimelinePreviewActive, false);
  assert.equal(a().slots[0].apexAdjust.brightness, 0.9);
  assert.equal(b().slots[0].apexAdjust.brightness, 0.5);
});

test("desktop Deck edits the recalled scene and ignores the playhead", () => {
  const { app, a } = studio();
  app.switchMode("Deck");
  app.playheadTicks = 2700;
  assert.equal(app.slot.slotID, a().slots[0].slotID);
  assert.equal(app.doc.play.show.activeSceneID, a().id);
});

test("the Show preview follows a bent curve, also after splitting and undo", () => {
  const { app } = studio();
  const first = app.doc.play.show.clips[0];
  app.edit(
    "Animate opacity",
    () => {
      const lane = laneFor(app.slot, "opacity");
      lane.keyframes[0].value = 0;
      lane.keyframes[1].value = 1;
      bendKey(lane, lane.keyframes[0].id, 0.5);
      first.apexParamLanes.push(lane);
    },
    true,
  );
  app.seek(900);
  const opacity = () => presentation(app).play.slots[0].opacity;
  assert.ok(Math.abs(opacity() - 0.725) < 1e-9);
  app.edit(
    "Split",
    () => {
      const show = app.doc.play.show;
      show.clips.splice(1, 0, split(show.clips[0], 600)!);
    },
    true,
  );
  assert.ok(Math.abs(opacity() - 0.725) < 1e-9);
  app.undo();
  assert.equal(app.doc.play.show.clips.length, 2);
  assert.equal(
    app.doc.play.show.clips[0].apexParamLanes[0].keyframes[0].bend,
    0.5,
  );
  assert.ok(Math.abs(opacity() - 0.725) < 1e-9);
});
