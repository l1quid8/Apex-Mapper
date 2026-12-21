// Curve overlay for the timeline audio card: projects a parameter or effect
// lane's curve onto the waveform's time axis so it can be read against the
// song. Pure helpers here; the canvas drawing lives in AudioRow.
import { clamp } from "../../geometry";
import { evaluate, type AnyLane } from "../../timeline";

/** localStorage key remembering whether the curve overlay is switched on. */
export const OVERLAY_KEY = "mapper.timeline.waveOverlay.v1";

type OverlayStorage = Pick<Storage, "getItem" | "setItem">;
const browserStorage = (): OverlayStorage | undefined => {
  try {
    return globalThis.localStorage;
  } catch {
    return undefined;
  }
};

/** Reads the saved overlay setting; absence, junk or a storage error → off. */
export function loadWaveOverlay(
  storage: OverlayStorage | undefined = browserStorage(),
): boolean {
  try {
    return storage?.getItem(OVERLAY_KEY) === "1";
  } catch {
    return false;
  }
}

export function saveWaveOverlay(
  on: boolean,
  storage: OverlayStorage | undefined = browserStorage(),
): void {
  try {
    storage?.setItem(OVERLAY_KEY, on ? "1" : "0");
  } catch {
    /* private mode or full storage: the setting just is not remembered */
  }
}

/** One lane piece on the shared axis: its curve plus where its clip starts. */
export type OverlayEntry = {
  lane: AnyLane;
  startTicks: number;
  durationTicks: number;
};

export type WaveOverlay = {
  /** Which curve is drawn, shown in the audio card's tag. */
  label: string;
  entries: readonly OverlayEntry[];
};

/**
 * Stable text key of what the overlay draws, so an unchanged curve never
 * forces the canvas to redraw on every timeline render (the playhead updates
 * one per frame while playing).
 */
export function overlaySignature(
  overlay: WaveOverlay | null | undefined,
): string {
  if (!overlay) return "";
  return overlay.entries
    .map((e) =>
      [
        e.lane.id,
        e.startTicks,
        e.durationTicks,
        ...e.lane.keyframes.map((k) => `${k.time},${k.value},${k.bend ?? 0}`),
      ].join(":"),
    )
    .join("|");
}

export type CurvePoint = { x: number; y: number };

/**
 * The curve's points across [fromPx, toPx] of the bar for a piece that starts
 * at `startPx` and is `widthPx` wide. x is relative to `fromPx`, so a canvas
 * positioned at `fromPx` can draw the points as they come. Values map 0 to the
 * bottom and 1 to the top with `pad` px inset so the line never touches the
 * card's edge; times before the first or after the last key stay flat, as on
 * the lane row. One sample per `stepPx` keeps the curve smooth at full zoom,
 * and only the visible slice is sampled so a long show stays cheap.
 */
export function visibleCurvePoints(
  lane: AnyLane,
  startPx: number,
  widthPx: number,
  fromPx: number,
  toPx: number,
  height: number,
  pad: number,
  stepPx = 1,
): CurvePoint[] {
  if (
    !lane.keyframes.length ||
    !(widthPx > 0) ||
    !Number.isFinite(startPx) ||
    !(toPx >= fromPx)
  )
    return [];
  const left = Math.max(fromPx, startPx),
    right = Math.min(toPx, startPx + widthPx);
  if (right < left) return [];
  const plot = Math.max(0, height - 2 * pad),
    yAt = (xPx: number) => {
      const time = clamp((xPx - startPx) / widthPx),
        value = clamp(evaluate(lane, time));
      return pad + (1 - value) * plot;
    };
  if (right === left) return [{ x: left - fromPx, y: yAt(left) }];
  const step = Math.max(0.25, Number.isFinite(stepPx) ? stepPx : 1),
    count = Math.max(1, Math.ceil((right - left) / step));
  const points: CurvePoint[] = [];
  for (let i = 0; i <= count; i++) {
    const xPx = left + ((right - left) * i) / count;
    points.push({ x: xPx - fromPx, y: yAt(xPx) });
  }
  return points;
}
