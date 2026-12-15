import test from "node:test";
import assert from "node:assert/strict";
import { Studio } from "../src/store";
import { fork, laneFor, total, uid } from "../src/timeline";
import type { Clip } from "../src/document";
import {
  clipActions,
  deleteClip,
  duplicateClip,
  makeUnique,
  moveClip,
  openScene,
  splitAtPlayhead,
} from "../src/desk/timeline/clipActions";

// Two scenes; clips A (scene 1, 1800), B (scene 2, 1200), C (scene 1, 600).
function studio() {
  const app = new Studio();
  app.schedule = () => {};
  app.toast = () => {};
  const show = app.doc.play.show;
  const one = show.scenes[0];
  const two = fork(one);
  two.name = "Scene 2";
  show.scenes.push(two);
  const clip = (id: string, sceneID: string, durationTicks: number): Clip => ({
    id,
    sceneID,
    durationTicks,
    sourceStartTicks: 0,
    apexParamLanes: [],
  });
  show.clips.push(
    clip("A", one.id, 1800),
    clip("B", two.id, 1200),
    clip("C", one.id, 600),
  );
  const a = show.clips[0];
  a.apexParamLanes.push(laneFor(one.slots[0], "opacity"));
  a.apexParamLanes[0].keyframes[1].value = 0;
  // Undo rewrites lastMode from the current mode; start them in agreement.
  app.doc.lastMode = app.mode === "Stage" ? "mapping" : "play";
  app.undoStack = [];
  app.redoStack = [];
  return app;
}
const ids = (app: Studio) => app.doc.play.show.clips.map((c) => c.id);
const item = (app: Studio, clipID: string, id: string) => {
  const found = clipActions(app, clipID).find((i) => i.id === id);
  assert.ok(found && !("separator" in found), "no item " + id);
  return found;
};
/** Runs `fn` and asserts it added exactly one timeline undo step that undo reverses. */
function oneStep(app: Studio, fn: () => void) {
  const before = JSON.stringify(app.doc);
  const depth = app.undoStack.length;
  fn();
  assert.equal(app.undoStack.length, depth + 1, "exactly one undo step");
  assert.equal(app.undoStack.at(-1)!.isTimelineEdit, true);
  assert.notEqual(JSON.stringify(app.doc), before);
  app.undo();
  const { updatedAt: _a, ...now } = app.doc;
  const { updatedAt: _b, ...then } = JSON.parse(before);
  assert.deepEqual(JSON.parse(JSON.stringify(now)), then);
  app.redo();
}

test("the menu lists the clip actions in order with shortcuts", () => {
  const app = studio();
  const items = clipActions(app, "B");
  assert.deepEqual(
    items.map((i) => ("separator" in i ? "-" : i.label)),
    [
      "Split at playhead",
      "Duplicate",
      "Delete",
      "-",
      "Open scene",
      "Make unique",
      "-",
      "Move left",
      "Move right",
    ],
  );
  const by = (id: string) => item(app, "B", id);
  assert.equal(by("split").shortcut, "S");
  assert.equal(by("duplicate").shortcut, "⌘D");
  assert.equal(by("delete").shortcut, "⌫");
  assert.equal(by("delete").danger, true);
  assert.equal(new Set(items.map((i) => i.id)).size, items.length);
  assert.deepEqual(clipActions(app, "missing"), []);
});

test("split needs the playhead at least 60 ticks inside the clip", () => {
  const app = studio();
  for (const [ticks, enabled] of [
    [0, false],
    [1800 + 59, false],
    [1800 + 60, true],
    [1800 + 700, true],
    [3000 - 60, true],
    [3000 - 59, false],
    [3100, false],
  ] as const) {
    app.playheadTicks = ticks;
    assert.equal(!item(app, "B", "split").disabled, enabled, "at " + ticks);
    if (!enabled) {
      const depth = app.undoStack.length;
      assert.equal(splitAtPlayhead(app, "B"), null);
      assert.equal(app.undoStack.length, depth);
    }
  }
  app.playheadTicks = 2300;
  let right: string | null = null;
  oneStep(app, () => (right = splitAtPlayhead(app, "B")));
  const clips = app.doc.play.show.clips;
  assert.deepEqual(ids(app), ["A", "B", right, "C"]);
  assert.equal(clips[1].durationTicks, 500);
  assert.equal(clips[2].durationTicks, 700);
  assert.equal(clips[2].sourceStartTicks, 500);
  assert.equal(clips[2].sceneID, clips[1].sceneID);
  assert.equal(total(clips), 3600);
  assert.equal(app.playheadTicks, 2300);
});

test("split keeps the curve value at the cut on both halves", () => {
  const app = studio();
  app.playheadTicks = 900;
  app.isPlaying = true;
  item(app, "A", "split").run();
  assert.equal(app.isPlaying, false);
  const [a, right] = app.doc.play.show.clips;
  assert.equal(a.apexParamLanes[0].keyframes.at(-1)!.value, 0.5);
  assert.equal(right.apexParamLanes[0].keyframes[0].value, 0.5);
});

test("duplicate inserts a fresh copy right after the clip", () => {
  const app = studio();
  let copy: string | null = null;
  oneStep(app, () => (copy = duplicateClip(app, "A")));
  assert.ok(copy);
  assert.deepEqual(ids(app), ["A", copy, "B", "C"]);
  const [a, b] = app.doc.play.show.clips;
  assert.equal(b.sceneID, a.sceneID);
  assert.equal(b.durationTicks, a.durationTicks);
  assert.notEqual(b.apexParamLanes[0].id, a.apexParamLanes[0].id);
  for (const [i, k] of b.apexParamLanes[0].keyframes.entries()) {
    assert.notEqual(k.id, a.apexParamLanes[0].keyframes[i].id);
    assert.equal(k.value, a.apexParamLanes[0].keyframes[i].value);
  }
  assert.equal(duplicateClip(app, "missing"), null);
  assert.equal(item(app, "A", "duplicate").disabled, undefined);
});

test("delete removes the clip and pulls the playhead back inside the show", () => {
  const app = studio();
  app.playheadTicks = 3500;
  oneStep(app, () => assert.equal(deleteClip(app, "C"), true));
  assert.deepEqual(ids(app), ["A", "B"]);
  assert.equal(app.playheadTicks, 3000);
  item(app, "A", "delete").run();
  item(app, "B", "delete").run();
  assert.deepEqual(ids(app), []);
  assert.equal(app.playheadTicks, 0);
  assert.equal(app.doc.play.show.scenes.length, 2);
  assert.equal(deleteClip(app, "A"), false);
});

test("the last remaining clip can be deleted", () => {
  const app = studio();
  app.doc.play.show.clips.splice(1);
  assert.equal(item(app, "A", "delete").disabled, undefined);
  oneStep(app, () => deleteClip(app, "A"));
  assert.deepEqual(ids(app), []);
});

test("make unique forks the scene for this clip only", () => {
  const app = studio();
  const show = app.doc.play.show;
  assert.equal(item(app, "B", "unique").disabled, true);
  assert.equal(makeUnique(app, "B"), null);
  assert.equal(app.undoStack.length, 0);
  assert.equal(item(app, "A", "unique").disabled, false);
  const shared = show.clips[0].sceneID;
  let scene: string | null = null;
  oneStep(app, () => (scene = makeUnique(app, "A")));
  const [a, , c] = app.doc.play.show.clips;
  assert.equal(a.sceneID, scene);
  assert.equal(c.sceneID, shared);
  const copy = app.doc.play.show.scenes.at(-1)!;
  assert.equal(copy.id, scene);
  assert.equal(copy.name, "Scene 1 (Unique)");
  // Curves follow the clip onto the forked slots.
  assert.ok(copy.slots.some((s) => s.slotID === a.apexParamLanes[0].slotID));
  assert.equal(item(app, "A", "unique").disabled, true);
  assert.equal(item(app, "C", "unique").disabled, true);
});

test("move left and right reorder by one and stop at the ends", () => {
  const app = studio();
  assert.equal(item(app, "A", "left").disabled, true);
  assert.equal(item(app, "A", "right").disabled, false);
  assert.equal(item(app, "C", "right").disabled, true);
  assert.equal(moveClip(app, "A", -1), false);
  assert.equal(moveClip(app, "C", 1), false);
  assert.equal(app.undoStack.length, 0);
  oneStep(app, () => moveClip(app, "A", 1));
  assert.deepEqual(ids(app), ["B", "A", "C"]);
  item(app, "C", "left").run();
  assert.deepEqual(ids(app), ["B", "C", "A"]);
  assert.equal(app.undoStack.length, 2);
});

test("open scene recalls the clip's scene and remembers the playhead", () => {
  const app = studio();
  const show = app.doc.play.show;
  app.switchMode("Show");
  app.playheadTicks = 2400;
  assert.equal(item(app, "B", "open").disabled, undefined);
  const two = show.scenes[1];
  oneStep(app, () => assert.equal(openScene(app, "B"), true));
  assert.equal(app.doc.play.show.activeSceneID, two.id);
  assert.deepEqual(app.doc.play.slots, two.slots);
  assert.equal(app.mode, "Deck");
  assert.equal(app.editingReturnTicks, 2400);
  assert.equal(app.playheadTicks, 2400);
  assert.equal(app.undoStack.at(-1)!.label, "Recall Scene 2");
  assert.equal(openScene(app, "missing"), false);
});

test("an unknown clip changes nothing", () => {
  const app = studio();
  const before = JSON.stringify(app.doc);
  splitAtPlayhead(app, uid());
  moveClip(app, uid(), 1);
  makeUnique(app, uid());
  assert.equal(JSON.stringify(app.doc), before);
  assert.equal(app.undoStack.length, 0);
});
