import test from "node:test";
import assert from "node:assert/strict";
import { Studio } from "../src/store";
import { connectRemote, RemoteEditor, type MapperRemote } from "../src/remote";

function session() {
  const app = new Studio();
  app.schedule = app.toast = app.layout = () => {};
  const editor = new RemoteEditor(app);
  const first = editor.snapshot();
  const move = {
    type: "move",
    surface: first.surface,
    corner: 0,
    x: 0.52,
    y: 0.18,
    seq: 0,
    gesture: "drag",
    revision: first.revision,
  };
  const send = (type: string, args: Record<string, unknown> = {}) => {
    const { revision, layer, active: scene, surface } = editor.snapshot();
    editor.apply({ type, revision, layer, scene, surface, ...args });
  };
  return { app, editor, move, send };
}
test("newest corner position wins, final commits once, stale packets cannot reopen", () => {
  const { app, editor, move, send } = session();
  const original = structuredClone(app.selected.points);
  editor.apply(move);
  editor.apply({ ...move, seq: 3, x: 0.53 });
  assert.throws(() => editor.apply({ ...move, seq: 1 }), /Stale/);
  editor.apply({ ...move, seq: 4, x: 0.54, final: true });
  assert.equal(app.selected.points[0].x, 0.54);
  assert.equal(app.undoStack.length, 1);
  assert.equal(app.grouping, false);
  assert.throws(() => editor.apply(move), /changed/);
  send("undo");
  assert.deepEqual(app.selected.points, original);
});
test("desktop takes its own undo group, cancelling in-flight remote changes", () => {
  const { app, editor, move } = session();
  editor.apply(move);
  app.begin();
  app.edit("Desktop", () => (app.selected.points[0].x = 0.51));
  assert.throws(
    () => editor.apply({ ...move, seq: 1, final: true }),
    /changed/,
  );
  assert.equal(app.selected.points[0].x, 0.51);
  app.end();
  assert.equal(app.undoStack.length, 2);
  app.undo();
  assert.equal(app.selected.points[0].x, 0.52);
});
test("disconnect and inactivity preserve last valid move without stopping playback", () => {
  for (const end of ["cancel", "timeout"]) {
    const { app, editor, move } = session();
    editor.apply(move);
    app.isPlaying = true;
    if (end === "cancel") editor.apply({ type: "cancel" });
    else editor.expire(performance.now() + 2000);
    assert.equal(app.grouping, false);
    assert.equal(app.isPlaying, true);
    assert.throws(() => editor.apply({ ...move, seq: 2, final: true }));
    assert.equal(app.selected.points[0].x, move.x);
  }
});
test("pixel step uses fitted output and input validation rejects invalid targets", () => {
  const { app, send } = session();
  const x = app.selected.points[0].x;
  send("nudge", { corner: 0, x: 1, y: 0 });
  assert.equal(app.selected.points[0].x, x + 1 / app.output.x);
  assert.throws(() => send("nudge", { corner: 0, x: 5, y: 0 }));
  assert.throws(() => send("nudge", { corner: 0, x: NaN, y: 0 }));
  assert.throws(() => send("surface", { surface: "bogus" }));
  assert.throws(() => send("source", { name: "unknown", kind: "video" }));
  assert.throws(() => send("replace"));
  assert.equal(app.undoStack.length, 1);
});
test("remote source, mask, XY and FX use the active desktop bank", () => {
  const { app, editor, send } = session();
  const { sources, effects } = editor.snapshot();
  send("mask");
  assert.deepEqual(app.slot.maskWarpIDs, [app.selected.warpID]);
  send("source", sources[1]);
  assert.equal(app.slot.input.name, sources[1].name);
  send("xy", { pair: 1, x: 0.25, y: 0.6, seq: 0, gesture: "pad", final: true });
  assert.equal(app.slot.apexAdjust.speed, -0.5);
  send("fx", { effect: effects[0].kind });
  send("intensity", {
    effect: effects[0].kind,
    amount: 0.38,
    gesture: "fx",
    seq: 0,
    final: true,
  });
  assert.equal(app.slot.fxStack[0].params.intensity, 0.38);
  assert.deepEqual(app.doc.play.show.scenes[0].slots[0], app.slot);
});
test("scene recall, clip edits, seek, playback and transitions use the desktop clock", () => {
  const { app, editor, send } = session();
  const scene = editor.snapshot().active;
  send("append", { id: scene });
  const clip = editor.snapshot().clips[0];
  send("clip", { id: clip.id, sceneID: scene, ticks: 2400 });
  send("seek", { ticks: 600 });
  send("playing", { on: true });
  send("playing", { on: true });
  assert.equal(app.isPlaying, true);
  assert.equal(editor.snapshot().duration, 2400);
  assert.equal(editor.snapshot().ticks, 600);
  send("recall", { id: scene, transition: "Fade" });
  assert.equal(app.isPlaying, false);
  assert.equal(app.isTimelinePreviewActive, false);
  assert.equal(app.current().play.slots.length, 2);
  assert.equal(app.doc.play.slots.length, 1);
});

test("bridge coalesces continuous controls but always applies the start and release", () => {
  const previousRAF = globalThis.requestAnimationFrame;
  const previousCancel = globalThis.cancelAnimationFrame;
  let frame: FrameRequestCallback | undefined;
  globalThis.requestAnimationFrame = (cb) => {
    frame = cb;
    return 1;
  };
  globalThis.cancelAnimationFrame = () => {
    frame = undefined;
  };
  try {
    for (const type of ["move", "xy", "opacity", "intensity", "seek"]) {
      const { app, editor, send } = session();
      const { active: scene, layer, surface, effects } = editor.snapshot();
      const effect = effects[0].kind;
      if (type === "intensity") send("fx", { effect });
      if (type === "seek") send("append", { id: scene });
      const read = () => {
        switch (type) {
          case "move":
            return app.selected.points[0].x;
          case "xy":
            return app.slot.apexAdjust.saturation;
          case "opacity":
            return app.slot.opacity;
          case "intensity":
            return app.slot.fxStack[0].params.intensity;
          default:
            return app.playheadTicks / 1000;
        }
      };
      let receive!: Parameters<MapperRemote["onCommand"]>[0];
      const acks: [string, boolean, string?][] = [];
      const offline = {
        enabled: false,
        name: "",
        address: "",
        fingerprint: "",
        devices: [],
      };
      const stop = connectRemote(app, {
        status: async () => offline,
        manage: async () => offline,
        onCommand: (cb) => {
          receive = cb;
          return () => {};
        },
        onStatus: () => () => {},
        publish: () => {},
        ack: (id, ok, error) => acks.push([id, ok, error]),
      });
      function emit(seq: number, value: number, final = false) {
        receive({
          id: String(seq),
          command: {
            type,
            revision: 1,
            surface,
            corner: 0,
            layer,
            scene,
            pair: 0,
            effect,
            gesture: "drag",
            seq,
            final,
            x: value,
            y: type === "move" ? 0.18 : value,
            amount: value,
            ticks: value * 1000,
          },
        });
      }
      emit(0, 0.51);
      assert.equal(read(), 0.51, type);
      emit(1, 0.52);
      emit(2, 0.53);
      assert.equal(read(), 0.51, type);
      frame!(0);
      assert.equal(read(), 0.53, type);
      emit(3, 0.54);
      emit(4, 0.55, true);
      frame!(0);
      assert.equal(read(), 0.55, type);
      assert.equal(app.grouping, false);
      assert.deepEqual(
        acks,
        Array.from({ length: 5 }, (_, i) => [String(i), true, undefined]),
        type,
      );
      stop?.();
    }
  } finally {
    globalThis.requestAnimationFrame = previousRAF;
    globalThis.cancelAnimationFrame = previousCancel;
  }
});

test("full-suite remote document, warp, preview toggles, and previewSink lifecycle", () => {
  const { app, editor, send } = session();
  const initial = editor.snapshot();
  assert.equal(initial.document.name, app.doc.name);
  assert.equal(initial.showBorder, false);
  assert.equal(initial.grid, false);

  // Warp command updates curves/flags on desktop in a single undo group.
  const curved = structuredClone(app.selected);
  curved.cornerRadius = 0.2;
  curved.apexShapeGeometry.uvFlipH = true;
  curved.apexShapeGeometry.edgePoints.push({
    id: "edge-1",
    side: 0,
    position: { x: 0.5, y: 0.2 },
    curve: 0.6,
  });
  send("warp", {
    warp: curved,
    gesture: "bend-1",
    seq: 0,
    final: false,
  });
  curved.apexShapeGeometry.edgePoints[0].curve = 0.85;
  send("warp", {
    warp: curved,
    gesture: "bend-1",
    seq: 1,
    final: true,
  });
  assert.equal(app.selected.cornerRadius, 0.2);
  assert.equal(app.selected.apexShapeGeometry.uvFlipH, true);
  assert.equal(app.selected.apexShapeGeometry.edgePoints[0].curve, 0.85);
  assert.equal(app.undoStack.length, 1);

  // Document command adds a surface, creates a scene/clip, and sets editingReturnTicks.
  const nextDoc = structuredClone(editor.snapshot().document);
  const newWarp = structuredClone(nextDoc.mapping.warpViews[0]);
  newWarp.warpID = "added-quad-1";
  newWarp.isSelected = true;
  nextDoc.mapping.warpViews.forEach((w) => (w.isSelected = false));
  nextDoc.mapping.warpViews.push(newWarp);
  nextDoc.name = "Stage Show";
  send("document", {
    doc: nextDoc,
    selectedWarpID: "added-quad-1",
    label: "Add shape",
  });
  assert.equal(app.doc.name, "Stage Show");
  assert.equal(app.warps.length, 4);
  assert.equal(app.selected.warpID, "added-quad-1");

  // Over-cap shape additions are rejected without triggering the desktop paywall modal.
  const overCapDoc = structuredClone(editor.snapshot().document);
  for (let i = 0; i < 6; i++) {
    const extra = structuredClone(overCapDoc.mapping.warpViews[0]);
    extra.warpID = `over-cap-${i}`;
    extra.isSelected = false;
    overCapDoc.mapping.warpViews.push(extra);
  }
  assert.equal(app.paywallReason, null);
  assert.throws(
    () => send("document", { doc: overCapDoc }),
    /Shape limit reached on desktop/,
  );
  assert.equal(app.paywallReason, null);

  // Document command rejects injected unapproved media inputs.
  const badMediaDoc = structuredClone(editor.snapshot().document);
  badMediaDoc.play.slots[0].input = { kind: "video", name: "evil-local.mp4" };
  badMediaDoc.play.show.scenes[0].slots[0].input = {
    kind: "video",
    name: "evil-local.mp4",
  };
  assert.throws(() => send("document", { doc: badMediaDoc }), /Source unavailable/);

  // Border, test pattern, and timelinePreview toggles.
  send("showBorder", { on: true });
  assert.equal(app.preferences.showBorder, true);
  send("testPattern", { on: true });
  assert.equal(app.grid, true);
  send("append", { id: editor.snapshot().active });
  send("timelinePreview", { active: true });
  assert.equal(app.isTimelinePreviewActive, true);
  send("timelinePreview", { active: false });
  assert.equal(app.isTimelinePreviewActive, false);

  // connectRemote attaches renderer.previewSink only while a phone is online.
  let onStatusCb!: (s: any) => void;
  const publishedFrames: [number, number, number][] = [];
  const renderer: { previewSink?: (b: Uint8Array, w: number, h: number) => void } = {};
  const offline = {
    enabled: true,
    name: "Mac",
    address: "127.0.0.1:45844",
    fingerprint: "a".repeat(64),
    devices: [],
  };
  const stop = connectRemote(
    app,
    {
      status: async () => offline,
      manage: async () => offline,
      onCommand: () => () => {},
      onStatus: (cb) => {
        onStatusCb = cb;
        return () => {};
      },
      publish: () => {},
      publishFrame: (bytes, width, height) =>
        publishedFrames.push([bytes.length, width, height]),
      ack: () => {},
    },
    renderer,
  );
  onStatusCb(offline);
  assert.equal(renderer.previewSink, undefined);
  onStatusCb({
    ...offline,
    devices: [{ id: "p1", name: "iPhone", online: true, controlling: true }],
  });
  const activeSink = renderer.previewSink as
    | ((b: Uint8Array, w: number, h: number) => void)
    | undefined;
  assert.ok(activeSink);
  activeSink(new Uint8Array([1, 2, 3]), 640, 360);
  assert.deepEqual(publishedFrames, [[3, 640, 360]]);
  onStatusCb(offline);
  assert.equal(renderer.previewSink, undefined);
  stop?.();
});
