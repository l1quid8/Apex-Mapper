// Single source of truth for app-wide preferences shared between the desktop
// Settings dialog and the mobile/web Preferences panel so neither surface can
// drop a preference or drift on labels.
import type { preferences } from "./document";

export type Preferences = ReturnType<typeof preferences>;

export type BooleanPreferenceKey =
  | "showBorder"
  | "miniMapThumbnails"
  | "showProjectNameInTopBar"
  | "enableMaskMode"
  | "showShapeOutlineInCrop"
  | "muteImportedVideos"
  | "invertedLayerOrder"
  | "disableAppAnimations";

export const preferenceToggles: readonly {
  key: BooleanPreferenceKey;
  label: string;
}[] = [
  { key: "showBorder", label: "Outer border" },
  { key: "miniMapThumbnails", label: "Mini map thumbnails" },
  { key: "showProjectNameInTopBar", label: "Project name in HUD" },
  { key: "enableMaskMode", label: "Mask mode" },
  { key: "showShapeOutlineInCrop", label: "Crop outline" },
  { key: "muteImportedVideos", label: "Mute imported videos" },
  { key: "invertedLayerOrder", label: "Invert layer order" },
  { key: "disableAppAnimations", label: "Disable animations" },
];

export const frameRateOptions = [30, 60] as const;

export const frameRateNote =
  "60 fps costs roughly double the render work of 30 fps.";
