import { dials, effects } from "./catalog";
import {
  clamp,
  geometry,
  pt,
  template,
  unit,
  warp,
  corners,
  valid,
  type Warp,
  type Rect,
} from "./geometry";
export const defaults = {
  speed: 0.5,
  density: 0.5,
  glow: 0,
  hue: 0,
  saturation: 0.5,
  brightness: 0.5,
  fitMode: "Crop",
};
export function createSlot(
  name: string,
  input: string,
  selectedWarpIDs: string[] = [],
) {
  return {
    slotID: crypto.randomUUID(),
    name,
    input: { kind: "shader", name: input } as {
      kind: string;
      name: string;
      ext?: string;
    },
    cropRect: { ...unit },
    opacity: 1,
    selectedWarpIDs,
    maskWarpIDs: [] as string[],
    maskInverse: false,
    fillViewEnabled: false,
    borderGlowEnabled: false,
    fxStack: [] as {
      kind: string;
      params: Record<string, number>;
      isEnabled: boolean;
    }[],
    fxCropSplitIndex: 0,
    isVisible: true,
    isBankActive: false,
    videoCropUsesFittedCanvasCoordinates: true,
    apexAdjust: { ...defaults } as typeof defaults & { solidColorHex?: string },
    apexExplicitSelection: false,
  };
}
/** Light, Dark or follow the system. Only the editing interface follows this. */
export type Appearance = "system" | "light" | "dark";
export type Slot = ReturnType<typeof createSlot>;
export type Scene = {
  id: string;
  name: string;
  color: string;
  slots: Slot[];
  activeSlotIndex: number;
};
export type Lane = {
  id: string;
  slotID: string;
  param: string;
  /** `bend` (-1…1) bows the segment leaving the key; omitted when 0. Shared with iOS. */
  keyframes: { id: string; time: number; value: number; bend?: number }[];
};
// Effect curves live beside parameter curves so older builds, which reject
// unknown `param` values, never see them. Shared with iOS `EffectLaneRecord`.
export type FXLane = {
  id: string;
  slotID: string;
  effect: string;
  key: string;
  keyframes: Lane["keyframes"];
};
export type Clip = {
  id: string;
  sceneID: string;
  durationTicks: number;
  sourceStartTicks: number;
  apexParamLanes: Lane[];
  apexFXLanes?: FXLane[];
};
export type Project = {
  name: string;
  createdAt: string;
  updatedAt: string;
  lastMode: string;
  mapping: {
    canvasRect: Rect;
    projection: { aspect: string };
    warpViews: Warp[];
  };
  play: {
    slots: Slot[];
    activeSlotIndex: number;
    show: {
      version: number;
      activeSceneID: string;
      scenes: Scene[];
      clips: Clip[];
      apexAudioTrack?: {
        fileName: string;
        displayName: string;
        durationSeconds: number;
        volume: number;
      };
    };
  };
};
export const presets = ["Starter Cube", "Dual Panels", "Calibration Quad"];
export function preset(index = 0): Project {
  const warps =
    index === 0
      ? template("Cube", 16 / 9, 0.62)
      : index === 1
        ? [
            warp([
              pt(0.1, 0.22),
              pt(0.47, 0.28),
              pt(0.47, 0.76),
              pt(0.1, 0.82),
            ]),
            warp([
              pt(0.53, 0.28),
              pt(0.9, 0.22),
              pt(0.9, 0.82),
              pt(0.53, 0.76),
            ]),
          ]
        : [warp(corners({ x: 0.15, y: 0.15, w: 0.7, h: 0.7 }))];
  warps.forEach((w, i) => {
    w.kind = "quad";
    w.isSelected = i === 0;
  });
  const ids = warps.map((w) => w.warpID);
  const slots =
    index === 0
      ? [createSlot("Prism Surface", "discoTexture", ids)]
      : index === 1
        ? [
            createSlot("Left Flow", "flowGradient", [ids[0]]),
            createSlot("Right Prism", "discoTexture", [ids[1]]),
          ]
        : [createSlot("Calibration Grid", "calibrationGrid", ids)];
  slots.forEach((s) => (s.borderGlowEnabled = true));
  const now = new Date().toISOString(),
    id = crypto.randomUUID();
  return {
    name: presets[index],
    createdAt: now,
    updatedAt: now,
    lastMode: "mapping",
    mapping: {
      canvasRect: { ...unit },
      projection: { aspect: "16:9" },
      warpViews: warps,
    },
    play: {
      slots,
      activeSlotIndex: 0,
      show: {
        version: 1,
        activeSceneID: id,
        scenes: [
          {
            id,
            name: "Scene 1",
            color: "#8B5CF6",
            slots: structuredClone(slots),
            activeSlotIndex: 0,
          },
        ],
        clips: [],
      },
    },
  };
}
export const assigned = (s: Slot, w: Warp) =>
  s.selectedWarpIDs.includes(w.warpID) ||
  (!s.selectedWarpIDs.length && !s.apexExplicitSelection);
export function removeWarp(doc: Project, w: Warp) {
  const warps = doc.mapping.warpViews;
  if (warps.length === 1 || !warps.includes(w)) return;
  warps.splice(warps.indexOf(w), 1);
  if (w.isSelected) warps[0].isSelected = true;
  for (const bank of [doc.play, ...doc.play.show.scenes])
    for (const slot of bank.slots) {
      if (slot.selectedWarpIDs.includes(w.warpID)) {
        slot.selectedWarpIDs = slot.selectedWarpIDs.filter(
          (id) => id !== w.warpID,
        );
        if (!slot.selectedWarpIDs.length) slot.apexExplicitSelection = true;
      }
      slot.maskWarpIDs = slot.maskWarpIDs.filter((id) => id !== w.warpID);
    }
}
function check(ok: unknown, message: string): asserts ok {
  if (!ok) throw Error(message);
}
function unique(items: any[], field: string) {
  check(
    Array.isArray(items) &&
      items.every((item) => typeof item[field] === "string" && item[field]) &&
      new Set(items.map((item) => item[field])).size === items.length,
    "Invalid or duplicate " + field,
  );
}
/** A bad bend never rejects a curve: non-numbers and anything under 1e-6 (as on iOS) go, the rest clamp to -1…1. */
function sanitizeBend(k: Lane["keyframes"][number]) {
  if (!("bend" in k)) return;
  if (
    typeof k.bend !== "number" ||
    !Number.isFinite(k.bend) ||
    Math.abs(k.bend) < 1e-6
  )
    delete k.bend;
  else k.bend = clamp(k.bend, -1, 1);
}
function bank(b: Project["play"] | Scene) {
  unique(b.slots, "slotID");
  check(b.slots.length, "Each scene needs a visual");
  check(
    b.activeSlotIndex == null || Number.isInteger(b.activeSlotIndex),
    "Invalid active slot",
  );
  b.activeSlotIndex = clamp(
    Math.trunc(b.activeSlotIndex || 0),
    0,
    b.slots.length - 1,
  );
  b.slots = b.slots.map((raw) => {
    check(
      typeof raw.input?.name === "string" && typeof raw.input.kind === "string",
      "Invalid input",
    );
    const s = {
      ...createSlot(raw.input.name, raw.input.name),
      ...raw,
      apexAdjust: { ...defaults, ...raw.apexAdjust },
    };
    check(
      typeof s.name === "string" &&
        Array.isArray(s.selectedWarpIDs) &&
        Array.isArray(s.maskWarpIDs) &&
        Array.isArray(s.fxStack),
      "Invalid slot",
    );
    check(
      [
        s.maskInverse,
        s.fillViewEnabled,
        s.borderGlowEnabled,
        s.isVisible,
        s.isBankActive,
        s.videoCropUsesFittedCanvasCoordinates,
        s.apexExplicitSelection,
      ].every((v) => typeof v === "boolean") &&
        [...s.selectedWarpIDs, ...s.maskWarpIDs].every(
          (v) => typeof v === "string",
        ),
      "Invalid slot routing",
    );
    check(Number.isInteger(s.fxCropSplitIndex), "Invalid FX gate");
    s.fxCropSplitIndex = clamp(
      Math.trunc(s.fxCropSplitIndex || 0),
      0,
      s.fxStack.length,
    );
    s.fxStack = s.fxStack.map((item: any) => {
      if (typeof item === "string")
        return { kind: item, isEnabled: true, params: {} };
      check(
        item && typeof item === "object" && !Array.isArray(item),
        "Invalid effect",
      );
      const { type, enabled, ...fields } = item;
      const kind = item.kind ?? type ?? item.name ?? item.id;
      const isEnabled = item.isEnabled ?? enabled ?? true;
      check(typeof isEnabled === "boolean", "Invalid effect state");
      check(typeof kind === "string", "Invalid effect");
      check(
        item.params == null ||
          (typeof item.params === "object" &&
            !Array.isArray(item.params) &&
            Object.values(item.params).every(Number.isFinite)),
        "Invalid effect parameters",
      );
      return {
        ...fields,
        kind,
        isEnabled,
        params: item.params ?? {},
      };
    });
    check(
      ["Crop", "Aspect", "Uniform"].includes(s.apexAdjust.fitMode),
      "Invalid fit mode",
    );
    if (s.input.kind === "shader" && s.input.name.startsWith("solid:"))
      check(/^solid:#[0-9a-f]{6}$/i.test(s.input.name), "Invalid solid color");
    for (const [k, v] of Object.entries(s.apexAdjust)) {
      if (k in defaults && k !== "fitMode") {
        check(Number.isFinite(v), "Invalid " + k);
        Object.assign(s.apexAdjust, {
          [k]: clamp(Number(v), k === "speed" ? -1 : 0),
        });
      }
    }
    check(Number.isFinite(s.opacity), "Invalid opacity");
    s.opacity = clamp(s.opacity);
    const r = s.cropRect;
    check([r.x, r.y, r.w, r.h].every(Number.isFinite), "Invalid crop");
    r.w = clamp(r.w, 0.05);
    r.h = clamp(r.h, 0.05);
    r.x = clamp(r.x, 0, 1 - r.w);
    r.y = clamp(r.y, 0, 1 - r.h);
    return s;
  });
}
const finitePoint = (p: { x: number; y: number }) =>
  Number.isFinite(p?.x) && Number.isFinite(p?.y);
export function parse(text: string, previous?: Project): Project {
  const doc = JSON.parse(text) as Project,
    m = doc.mapping,
    p = doc.play;
  check(
    m && p && m.warpViews?.length,
    "Expected mapping and play sections with at least one shape",
  );
  doc.name ??= "Imported";
  doc.createdAt ??= new Date().toISOString();
  doc.updatedAt ??= doc.createdAt;
  doc.lastMode ??= "mapping";
  check(typeof doc.name === "string", "Invalid project name");
  m.canvasRect ??= { ...unit };
  m.projection ??= { aspect: "16:9" };
  m.projection.aspect ??= "16:9";
  check(
    ["16:9", "4:3", "1:1", "display"].includes(m.projection.aspect),
    "Invalid projection aspect",
  );
  const r = m.canvasRect;
  check(
    [r.x, r.y, r.w, r.h].every(Number.isFinite) && r.w > 0 && r.h > 0,
    "Invalid canvas",
  );
  unique(m.warpViews, "warpID");
  m.warpViews = m.warpViews.map((raw) => {
    const w = {
      ...warp([]),
      ...raw,
      apexShapeGeometry: { ...geometry(), ...raw.apexShapeGeometry },
    };
    const g = w.apexShapeGeometry;
    check(
      [
        w.isVisible,
        w.isSphere,
        w.isSelected,
        g.circleEdgesMode,
        g.uvFlipH,
        g.uvFlipV,
      ].every((v) => typeof v === "boolean"),
      "Invalid surface flags",
    );
    check(
      typeof w.kind === "string" &&
        Array.isArray(w.points) &&
        w.points.length === 4 &&
        w.points.every(finitePoint) &&
        Array.isArray(g.roundedCorners) &&
        g.roundedCorners.length === 4 &&
        g.roundedCorners.every((v) => typeof v === "boolean") &&
        Number.isFinite(w.cornerRadius),
      "Invalid shape",
    );
    unique(g.edgePoints, "id");
    check(
      g.edgePoints.every(
        (e) =>
          [0, 1, 2, 3].includes(e.side) &&
          Number.isFinite(e.curve) &&
          finitePoint(e.position) &&
          [e.inHandleOffset, e.outHandleOffset].every(
            (a) => !a || (Number.isFinite(a.x) && Number.isFinite(a.y)),
          ),
      ),
      "Invalid edge",
    );
    w.cornerRadius = clamp(w.cornerRadius, 0, 0.5);
    g.edgePoints.forEach((e) => (e.curve = clamp(e.curve)));
    check([0, 1, 2, 3].includes(g.uvRotationQuarterTurns), "Invalid rotation");
    check(valid(w), "Invalid warp geometry");
    return w;
  });
  if (!m.warpViews.some((w) => w.isSelected)) m.warpViews[0].isSelected = true;
  bank(p);
  if (!p.show) {
    const id = crypto.randomUUID();
    p.show = {
      version: 1,
      activeSceneID: id,
      scenes: [
        {
          id,
          name: "Scene 1",
          color: "#8B5CF6",
          slots: structuredClone(p.slots),
          activeSlotIndex: p.activeSlotIndex,
        },
      ],
      clips: [],
    };
  }
  const show = p.show;
  if (show.apexAudioTrack) {
    const a = show.apexAudioTrack;
    check(
      typeof a.fileName === "string" &&
        typeof a.displayName === "string" &&
        Number.isFinite(a.durationSeconds) &&
        a.durationSeconds >= 0 &&
        Number.isFinite(a.volume),
      "Invalid audio track",
    );
    a.volume = clamp(a.volume);
  }
  show.version ??= 1;
  show.clips ??= [];
  check(show.version === 1, "Unsupported show version");
  unique(show.scenes, "id");
  unique(show.clips, "id");
  check(
    show.scenes.some((s) => s.id === show.activeSceneID),
    "Unknown active scene",
  );
  for (const scene of show.scenes) {
    bank(scene);
    check(typeof scene.name === "string", "Invalid scene name");
    scene.color ??= "#8B5CF6";
    check(typeof scene.color === "string", "Invalid scene color");
  }
  let ticks = 0;
  for (const c of show.clips) {
    c.sourceStartTicks ??= 0;
    c.apexParamLanes ??= [];
    check(
      show.scenes.some((s) => s.id === c.sceneID) &&
        Number.isSafeInteger(c.durationTicks) &&
        c.durationTicks >= 60 &&
        Number.isSafeInteger(c.sourceStartTicks) &&
        c.sourceStartTicks >= 0,
      "Invalid scene clip",
    );
    ticks += c.durationTicks;
    check(
      Number.isSafeInteger(ticks) &&
        Number.isSafeInteger(c.durationTicks + c.sourceStartTicks),
      "Timeline too long",
    );
    // Effect lanes from newer builds may name effects or dials this build lacks;
    // drop those (and malformed ones) instead of rejecting the whole show.
    c.apexFXLanes = (Array.isArray(c.apexFXLanes) ? c.apexFXLanes : []).filter(
      (l) => {
        const e = effects.find((x) => x.kind === l?.effect);
        if (
          !e ||
          !dials(e).some((d) => d.key === l.key) ||
          typeof l.id !== "string" ||
          typeof l.slotID !== "string" ||
          !Array.isArray(l.keyframes) ||
          !l.keyframes.length ||
          new Set(l.keyframes.map((f) => f?.id)).size !== l.keyframes.length ||
          !l.keyframes.every(
            (f) =>
              typeof f?.id === "string" &&
              clamp(f.time) === f.time &&
              clamp(f.value) === f.value,
          )
        )
          return false;
        l.keyframes.sort((a, b) => a.time - b.time);
        l.keyframes.forEach(sanitizeBend);
        return true;
      },
    );
    if (!c.apexFXLanes.length) delete c.apexFXLanes;
    unique([...c.apexParamLanes, ...(c.apexFXLanes ?? [])], "id");
    for (const lane of c.apexParamLanes) {
      check(
        [
          "opacity",
          "speed",
          "density",
          "glow",
          "hue",
          "saturation",
          "brightness",
        ].includes(lane.param),
        "Invalid automation parameter",
      );
      unique(lane.keyframes, "id");
      lane.keyframes.sort((a, b) => a.time - b.time);
      check(
        lane.keyframes.length &&
          lane.keyframes.every(
            (f) => clamp(f.time) === f.time && clamp(f.value) === f.value,
          ),
        "Invalid automation curve",
      );
      lane.keyframes.forEach(sanitizeBend);
    }
  }
  // Native file loads take the active scene as authoritative. The inspector
  // also allows edits directly on the live bank when the scene is unchanged.
  const active = show.scenes.find((s) => s.id === show.activeSceneID)!;
  const old = previous?.play.show.scenes.find(
    (s) => s.id === show.activeSceneID,
  );
  if (
    previous &&
    previous.play.show.activeSceneID === show.activeSceneID &&
    old &&
    old.activeSlotIndex === active.activeSlotIndex &&
    JSON.stringify(old.slots) === JSON.stringify(active.slots)
  )
    syncBank(doc);
  else copyBank(active, p);
  return doc;
}
// Copy edited native fields. Extensions on the two bank records are independent.
const nativeSlotKeys = new Set(Object.keys(createSlot("", "")));
export function syncBank(doc: Project) {
  const p = doc.play,
    active = p.show.scenes.find((s) => s.id === p.show.activeSceneID)!;
  copyBank(p, active);
}
function copyBank(
  p: Pick<Scene, "slots" | "activeSlotIndex">,
  active: Pick<Scene, "slots" | "activeSlotIndex">,
) {
  active.slots = p.slots.map((s) => {
    const old = active.slots.find((v) => v.slotID === s.slotID);
    const next = structuredClone(s);
    if (!old) return next;
    const keys = nativeSlotKeys;
    const merged = {
      ...old,
      ...Object.fromEntries(
        Object.entries(next).filter(([key]) => keys.has(key)),
      ),
    };
    const input = {
      ...old.input,
      kind: next.input.kind,
      name: next.input.name,
    };
    if (next.input.ext === undefined) delete input.ext;
    else input.ext = next.input.ext;
    return { ...merged, input };
  });
  active.activeSlotIndex = p.activeSlotIndex;
}
export const style = (external = false) => ({
  pinSize: external ? 32 : 36,
  pattern: "Checkerboard",
  primaryColorHex: "#12465D",
  secondaryColorHex: "#1987A4",
  borderColorHex: external ? "#FFFFFF" : "#82EBFF",
  opacity: 1,
  checkerboardSections: 6,
});
export const preferences = () => ({
  showBorder: false,
  miniMapThumbnails: true,
  disableAppAnimations: false,
  showProjectNameInTopBar: false,
  projectorOrientation: "Default",
  enableMaskMode: false,
  showShapeOutlineInCrop: true,
  muteImportedVideos: false,
  invertedLayerOrder: false,
  targetFPS: 60,
  outputResolution: "1080p",
  deviceMappingStyle: style(),
  externalMappingStyle: style(true),
  /** `#RRGGBB`, or null for Laser Volt. */
  accentHex: null as string | null,
  /** Light, Dark or System for the editing interface. Dark by default, so nothing changes until chosen. */
  appearance: "dark" as Appearance,
});
