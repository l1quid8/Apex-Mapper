import { total } from "../timeline";
import type { Studio } from "../store";

/** Everything the phone needs to draw itself, and nothing more. */
export type RemoteState = {
  rev: number;
  project: string;
  mode: string;
  warps: { id: string; name: string; visible: boolean; selected: boolean; corners: { x: number; y: number }[] }[];
  slots: { id: string; name: string; visible: boolean; opacity: number }[];
  activeSlot: number;
  scenes: { id: string; name: string; color: string }[];
  activeScene: string;
  playing: boolean;
  playhead: number;
  end: number;
  black: boolean;
  canUndo: boolean;
};

export function remoteState(app: Studio): RemoteState {
  const show = app.doc.play.show;
  return {
    rev: app.rev,
    project: app.doc.name,
    mode: app.mode,
    warps: app.warps.map((w, i) => ({
      id: w.warpID,
      name: w.apexFaceName || w.text || "Surface " + (i + 1),
      visible: w.isVisible,
      selected: w === app.selected,
      corners: w.points.map((p) => ({ x: p.x, y: p.y })),
    })),
    slots: app.doc.play.slots.map((s) => ({
      id: s.slotID,
      name: s.name,
      visible: s.isVisible,
      opacity: s.opacity,
    })),
    activeSlot: app.doc.play.activeSlotIndex,
    scenes: show.scenes.map((s) => ({ id: s.id, name: s.name, color: s.color })),
    activeScene: show.activeSceneID,
    playing: app.isPlaying,
    playhead: app.playheadTicks,
    end: total(show.clips),
    black: app.black,
    canUndo: app.canUndo,
  };
}
