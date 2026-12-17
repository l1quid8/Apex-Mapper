// Renderer side of the phone remote. The main process owns pairing and
// ordering; this module turns an accepted command into one studio edit so the
// remote and the desk share a single document, undo stack and clock.
import { total } from "../timeline";
import type { Studio } from "../store";
import type { Warp } from "../geometry";

/** Gesture keys the desk has open, so each remote gesture is one undo step. */
const open = new Set<string>();

const label = (w: Warp | undefined, fallback: string) =>
  (w && (w.apexFaceName || w.text)) || fallback;

function warpByID(app: Studio, warpID: string) {
  return app.warps.find((w) => w.warpID === warpID);
}

function selectWarp(app: Studio, warpID: string) {
  const warp = warpByID(app, warpID);
  if (!warp) return;
  if (app.selected === warp && app.mode === "Stage") return;
  app.edit("Remote select", () => {
    for (const w of app.warps) w.isSelected = w === warp;
    app.switchMode("Stage");
  });
}

function begin(app: Studio, gid: string) {
  if (open.has(gid)) return;
  open.add(gid);
  app.begin();
}

function end(app: Studio, gid: string) {
  if (!open.delete(gid)) return;
  app.end();
}

type Corner = {
  t: "gesture";
  gid: string;
  kind: "corner";
  warpID: string;
  index: number;
  x: number;
  y: number;
  ending: boolean;
};
type Nudge = Omit<Corner, "kind" | "x" | "y"> & {
  kind: "nudge";
  dx: number;
  dy: number;
};
type Action = {
  t: "action";
  aid: string;
  kind: string;
  id?: string;
  index?: number;
  value?: number;
  on?: boolean;
  how?: string;
  ticks?: number;
};
export type RemoteCommand = Corner | Nudge | Action;

function corner(app: Studio, c: Corner) {
  const warp = warpByID(app, c.warpID);
  if (!warp || !warp.points[c.index]) return;
  begin(app, c.gid);
  const next = { x: c.x, y: c.y };
  const changed =
    Math.abs(warp.points[c.index].x - next.x) > 1e-6 ||
    Math.abs(warp.points[c.index].y - next.y) > 1e-6;
  // One edit per frame of movement keeps undo cheap and the picture live.
  if (changed) app.edit("Remote " + label(warp, "corner"), () => {
    warp.points[c.index] = next;
  });
  if (c.ending) end(app, c.gid);
}

function nudge(app: Studio, c: Nudge) {
  const warp = warpByID(app, c.warpID);
  if (!warp || !warp.points[c.index]) return;
  begin(app, c.gid);
  const step = { x: c.dx / app.output.x, y: c.dy / app.output.y };
  if (step.x || step.y) {
    app.edit("Remote nudge", () => {
      warp.points[c.index].x += step.x;
      warp.points[c.index].y += step.y;
    });
  }
  if (c.ending) end(app, c.gid);
}

function slots(app: Studio) {
  return app.doc.play.slots;
}

function action(app: Studio, a: Action) {
  switch (a.kind) {
    case "select-warp":
      return selectWarp(app, a.id!);
    case "slot-select": {
      const index = slots(app).findIndex((s) => s.slotID === a.id);
      if (index >= 0 && index !== app.doc.play.activeSlotIndex)
        app.edit("Remote slot", () => (app.doc.play.activeSlotIndex = index));
      return;
    }
    case "slot-opacity": {
      const slot = slots(app)[a.index ?? -1];
      if (!slot) return;
      const value = Math.min(1, Math.max(0, a.value ?? 1));
      app.edit("Remote opacity", () => (slot.opacity = value));
      return;
    }
    case "slot-visibility": {
      const slot = slots(app)[a.index ?? -1];
      if (!slot) return;
      app.edit("Remote visibility", () => (slot.isVisible = !!a.on));
      return;
    }
    case "recall-scene": {
      const scene = app.doc.play.show.scenes.find((s) => s.id === a.id);
      if (!scene) return;
      app.edit("Remote recall " + scene.name, () => {
        app.doc.play.slots = structuredClone(scene.slots);
        app.doc.play.activeSlotIndex = scene.activeSlotIndex;
        app.doc.play.show.activeSceneID = scene.id;
      });
      return;
    }
    case "transport": {
      const end = total(app.doc.play.show.clips);
      if (a.how === "play") {
        app.isTimelinePreviewActive = true;
        app.playheadTicks = end && app.playheadTicks >= end ? 0 : app.playheadTicks;
        app.isPlaying = true;
        app.follow();
      } else if (a.how === "pause") app.isPlaying = false;
      else if (a.how === "restart") {
        app.isTimelinePreviewActive = true;
        app.playheadTicks = 0;
        app.isPlaying = true;
        app.follow();
      } else if (a.how === "seek") {
        app.seek(a.ticks ?? 0);
        return;
      }
      app.refresh();
      return;
    }
    case "undo":
      return app.undo();
  }
}

/** Applies one command and returns the document revision it produced. */
export function applyRemote(app: Studio, cmd: RemoteCommand): number {
  if (cmd.t === "gesture") {
    if (cmd.kind === "corner") corner(app, cmd);
    else nudge(app, cmd);
  } else action(app, cmd);
  return app.rev;
}
