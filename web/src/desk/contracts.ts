// Shared contracts for the desktop workspace v2 (customizable docks and the
// one-axis timeline). Every module in web/src/desk codes against these names.
// Plan: docs/superpowers/plans/2026-12-15-desktop-workspace-v2.md
import type { HTMLAttributes, ReactNode } from "react";
import type { Clip } from "../document";
import type { Studio } from "../store";
import type { AnyLane } from "../timeline";
import type { WaveOverlay } from "./timeline/waveOverlay";

/* ── Layout ───────────────────────────────────────────────────────────── */

export const panelIds = [
  "media",
  "surfaces",
  "scenes",
  "mixer",
  "tune",
  "crop",
  "fx",
  "timeline",
] as const;
export type PanelId = (typeof panelIds)[number];
export const dockIds = ["left", "right", "bottom"] as const;
export type DockId = (typeof dockIds)[number];

export const panelTitles: Record<PanelId, string> = {
  media: "Media",
  surfaces: "Surfaces",
  scenes: "Scenes",
  mixer: "Mixer",
  tune: "Tune",
  crop: "Crop",
  fx: "FX",
  timeline: "Timeline",
};

/** The timeline needs width, so it only docks at the bottom. */
export const allowedDocks: Record<PanelId, readonly DockId[]> = {
  media: dockIds,
  surfaces: dockIds,
  scenes: dockIds,
  mixer: dockIds,
  tune: dockIds,
  crop: dockIds,
  fx: dockIds,
  timeline: ["bottom"],
};

/** Dock sizes in CSS px: width for left/right, height for bottom. */
export const dockLimits: Record<
  DockId,
  { min: number; max: number; initial: number }
> = {
  left: { min: 200, max: 520, initial: 288 },
  right: { min: 260, max: 560, initial: 320 },
  bottom: { min: 92, max: 720, initial: 280 },
};
/** The preview never shrinks below this, whatever the docks ask for. */
export const minPreview = { width: 360, height: 220 };

export type DockState = {
  size: number;
  collapsed: boolean;
  tabs: PanelId[];
  active: PanelId | null;
};
export type Layout = { name: string; docks: Record<DockId, DockState> };
/** Persisted under LAYOUT_KEY. `saved` holds the person's own layouts. */
export type LayoutStore = { version: 1; current: Layout; saved: Layout[] };
export const LAYOUT_KEY = "mapper.layout.v1";
export const presetNames = ["Standard", "Edit", "Perform", "Mapping"] as const;

export type LayoutAction =
  | { type: "resize"; dock: DockId; size: number }
  | { type: "collapse"; dock: DockId; collapsed: boolean }
  | { type: "activate"; dock: DockId; panel: PanelId }
  | { type: "move"; panel: PanelId; to: DockId; index?: number }
  | { type: "apply"; name: string }
  | { type: "save"; name: string }
  | { type: "rename"; from: string; to: string }
  | { type: "delete"; name: string }
  | { type: "reset" };
export type LayoutDispatch = (action: LayoutAction) => void;

export type SplitterProps = {
  /** "left"/"right" drag horizontally; "bottom" drags vertically. */
  dock: DockId;
  size: number;
  min: number;
  max: number;
  /** Size restored by double-click or Enter. */
  initial: number;
  label: string;
  onResize: (size: number) => void;
};

export type DockProps = {
  dock: DockId;
  state: DockState;
  dispatch: LayoutDispatch;
  /** Body of the active panel. Inactive panels are not mounted. */
  render: (panel: PanelId) => ReactNode;
  /** Extra attributes for each tab button; the tab-drag hook supplies these. */
  tabProps?: (panel: PanelId) => HTMLAttributes<HTMLElement>;
};
// DOM contract for docks: the dock root carries data-dock="<DockId>" and
// each tab button carries data-panel="<PanelId>" and role="tab".

export type LayoutMenuProps = { store: LayoutStore; dispatch: LayoutDispatch };

/* ── Timeline ─────────────────────────────────────────────────────────── */

export const TICKS = 600; // ticks per second, as in the project file
export type TimeScale = { pxPerSecond: number };
export const zoomLimits = { min: 8, max: 480, initial: 72 };
export const ticksToPx = (ticks: number, s: TimeScale) =>
  (ticks / TICKS) * s.pxPerSecond;
export const pxToTicks = (px: number, s: TimeScale) =>
  Math.round((px / s.pxPerSecond) * TICKS);

/** Row heights and the fixed header column, in CSS px. */
export const metrics = {
  header: 176,
  ruler: 24,
  clip: 44,
  lane: 26,
  curve: 120,
  audio: 32,
} as const;

/** Height limits of the timeline's drag-resizable rows, in CSS px. */
export const rowLimits = {
  lane: { min: metrics.lane, max: 480, expanded: metrics.curve },
  audio: { min: metrics.audio, max: 480, initial: metrics.audio },
} as const;

/** What a slider animates. `effect` and `key` are catalog ids. */
export type LaneTarget = { slotID: string } & (
  { kind: "param"; param: string } | { kind: "fx"; effect: string; key: string }
);

export type Selection = { clipID: string | null; laneID: string | null };

export type RulerProps = {
  scale: TimeScale;
  endTicks: number;
  playheadTicks: number;
  onSeek: (ticks: number) => void;
};

export type ClipTrackProps = {
  app: Studio;
  scale: TimeScale;
  selectedID: string | null;
  onSelect: (clipID: string | null) => void;
  /** Right-click or the menu key on a clip, in client coordinates. */
  onMenu: (clipID: string, x: number, y: number) => void;
};

/**
 * One automation row: every clip that animates the same target, in order.
 * The pieces sit side by side on the shared axis so a split cuts the curve at
 * the playhead instead of stacking a second row underneath.
 */
export type LaneRowProps = {
  entries: { clip: Clip; lane: AnyLane; startTicks: number }[];
  /** The row's header text, shared by every piece. */
  label: string;
  scale: TimeScale;
  expanded: boolean;
  /** Draws at this height instead of the collapsed/expanded defaults. */
  height?: number;
  /** When given, a resize handle on the row's bottom edge reports new heights. */
  onResize?: (height: number) => void;
  selected: boolean;
  /** Formats a normalized 0…1 curve value in the parameter's own units. */
  format: (value: number) => string;
  /** `time` is 0…1 of the lane's clip; `value` is 0…1. */
  onAddKey: (lane: AnyLane, time: number, value: number) => void;
  onMoveKey: (
    lane: AnyLane,
    keyID: string,
    time: number,
    value: number,
  ) => void;
  onDeleteKey: (lane: AnyLane, keyID: string) => void;
  /**
   * Sets the bend (-1…1, 0 = straight) of the segment that starts at
   * `keyID`. A handle drag reports many of these inside one gesture.
   */
  onBendKey: (lane: AnyLane, keyID: string, bend: number) => void;
  /** Called on pointer down and up so a drag is one undo step. */
  onGesture: (phase: "begin" | "end") => void;
  onSelect: (lane: AnyLane) => void;
};

export type LaneHeaderProps = {
  label: string;
  /** Current value under the playhead, already formatted. */
  readout: string;
  expanded: boolean;
  selected: boolean;
  /** True when a keyframe sits under the playhead. */
  keyed: boolean;
  onToggleExpand: () => void;
  onToggleKey: () => void;
  onPrevKey: () => void;
  onNextKey: () => void;
  onRemove: () => void;
  onSelect: () => void;
};

export type MenuItem =
  | {
      id: string;
      label: string;
      shortcut?: string;
      disabled?: boolean;
      danger?: boolean;
      run: () => void;
    }
  | { id: string; separator: true };
export type ContextMenuProps = {
  items: MenuItem[];
  x: number;
  y: number;
  label: string;
  onClose: () => void;
};

export type AudioRowProps = {
  app: Studio;
  scale: TimeScale;
  /** Draws at this height instead of the default audio row height. */
  height?: number;
  /** When given, a resize handle on the row's bottom edge reports new heights. */
  onResize?: (height: number) => void;
  /** Curve drawn over the waveform when the person turns the overlay on. */
  overlay?: WaveOverlay | null;
};
export type TransportProps = { app: Studio };
export type ZoomBarProps = {
  scale: TimeScale;
  onScale: (scale: TimeScale) => void;
  onFit: () => void;
};
