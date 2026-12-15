// Horizontal viewport of the one-axis timeline: zoom limits, fit, zoom around
// the cursor, playhead following and the persisted scale. The pure helpers at
// the top need no DOM so they run under `tsx --test`.
import {
  useCallback,
  useEffect,
  useLayoutEffect,
  useRef,
  useState,
  type RefObject,
} from "react";
import { ticksToPx, TICKS, zoomLimits, type TimeScale } from "../contracts";

/* ── Pure ─────────────────────────────────────────────────────────────── */

export const SCALE_KEY = "mapper.timeline.scale";

/** Clamps to `zoomLimits`; anything non-finite becomes `zoomLimits.initial`. */
export function clampScale(s: TimeScale | number): TimeScale {
  const pps = typeof s === "number" ? s : s?.pxPerSecond;
  if (typeof pps !== "number" || !Number.isFinite(pps))
    return { pxPerSecond: zoomLimits.initial };
  return {
    pxPerSecond: Math.min(zoomLimits.max, Math.max(zoomLimits.min, pps)),
  };
}

/** The scale that shows `endTicks` inside `viewportPx` less `padPx`. */
export function fitScale(
  endTicks: number,
  viewportPx: number,
  padPx = 48,
): TimeScale {
  const seconds = endTicks / TICKS;
  if (!(seconds > 0)) return clampScale(zoomLimits.initial);
  const room = Math.max(
    0,
    (Number.isFinite(viewportPx) ? viewportPx : 0) - padPx,
  );
  return clampScale(room / seconds);
}

/**
 * Multiplies the scale by `factor` (then clamps) and returns the scrollLeft
 * that keeps the time under `anchorPx` (px from the viewport's left edge)
 * under it.
 */
export function zoomAround(
  scale: TimeScale,
  factor: number,
  anchorPx: number,
  scrollLeft: number,
): { scale: TimeScale; scrollLeft: number } {
  const from = clampScale(scale);
  if (!Number.isFinite(factor) || factor <= 0)
    return { scale: from, scrollLeft };
  const to = clampScale(from.pxPerSecond * factor);
  const seconds = (scrollLeft + anchorPx) / from.pxPerSecond;
  return {
    scale: to,
    scrollLeft: Math.max(0, seconds * to.pxPerSecond - anchorPx),
  };
}

/**
 * New scrollLeft that keeps a playing playhead in view: once it passes the
 * right margin the view pages forward so the playhead sits at the left
 * margin; once it passes the left margin (a loop, a seek back) the view
 * scrolls back the same way. Otherwise scrollLeft is returned unchanged.
 */
export function follow(
  playheadPx: number,
  scrollLeft: number,
  viewportPx: number,
  margin = 64,
): number {
  const right = scrollLeft + viewportPx - margin;
  const left = scrollLeft + margin;
  if (playheadPx > right || playheadPx < left)
    return Math.max(0, playheadPx - margin);
  return scrollLeft;
}

/** Ctrl/⌘+wheel or trackpad pinch delta → zoom factor (up = in). */
export function wheelFactor(deltaY: number, deltaMode = 0): number {
  const px =
    deltaMode === 1 ? deltaY * 16 : deltaMode === 2 ? deltaY * 400 : deltaY;
  const capped = Math.max(-100, Math.min(100, px));
  return Math.exp(-capped * 0.004);
}

/** Zoom slider position, 0…1000 on a log axis between `zoomLimits`. */
const SLIDER = 1000;
const span = Math.log(zoomLimits.max / zoomLimits.min);
export function scaleToSlider(s: TimeScale): number {
  return Math.round(
    (Math.log(clampScale(s).pxPerSecond / zoomLimits.min) / span) * SLIDER,
  );
}
export function sliderToScale(v: number): TimeScale {
  if (!Number.isFinite(v)) return clampScale(NaN);
  // Pin the ends exactly; exp(log(x)) is not always x in floating point.
  if (v <= 0) return { pxPerSecond: zoomLimits.min };
  if (v >= SLIDER) return { pxPerSecond: zoomLimits.max };
  return clampScale(zoomLimits.min * Math.exp((v / SLIDER) * span));
}

/** Zoom factor of one press on the zoom-in/out buttons. */
export const ZOOM_STEP = Math.SQRT2;

type ScaleStorage = Pick<Storage, "getItem" | "setItem">;
const browserStorage = (): ScaleStorage | undefined => {
  try {
    return globalThis.localStorage;
  } catch {
    return undefined;
  }
};

/** Reads the saved scale; junk, absence or a storage error → initial. */
export function loadScale(
  storage: ScaleStorage | undefined = browserStorage(),
): TimeScale {
  try {
    const raw = storage?.getItem(SCALE_KEY);
    if (raw == null || raw.trim() === "") return clampScale(NaN);
    return clampScale(Number(raw));
  } catch {
    return clampScale(NaN);
  }
}

export function saveScale(
  s: TimeScale,
  storage: ScaleStorage | undefined = browserStorage(),
): void {
  try {
    storage?.setItem(SCALE_KEY, String(clampScale(s).pxPerSecond));
  } catch {
    /* private mode or full storage: the scale just is not remembered */
  }
}

/* ── Hook ─────────────────────────────────────────────────────────────── */

/**
 * Owns the timeline scale for the horizontally scrolling element `ref`.
 * Ctrl/⌘+wheel and trackpad pinch (which Chromium reports as ctrl+wheel)
 * zoom around the cursor through a non-passive listener the hook attaches
 * itself; plain wheel scrolls natively. While `playing`, the view follows
 * the playhead. `setScale` keeps the playhead fixed when it is in view,
 * otherwise the centre of the view. `onWheel` is the same handler the hook
 * already attaches — bind it only to another element (e.g. a ruler outside
 * the scroller), never to `ref`'s element.
 */
export function useViewport(
  ref: RefObject<HTMLElement | null>,
  endTicks: number,
  playheadTicks: number,
  playing: boolean,
): {
  scale: TimeScale;
  setScale: (s: TimeScale) => void;
  fit: () => void;
  onWheel: (e: WheelEvent) => void;
} {
  const [scale, setState] = useState<TimeScale>(() => loadScale());
  // Latest values for handlers that outlive a render.
  const live = useRef({ scale, endTicks, playheadTicks });
  live.current.endTicks = endTicks;
  live.current.playheadTicks = playheadTicks;
  // scrollLeft to apply once the content has been laid out at the new scale.
  const pending = useRef<number | null>(null);

  const apply = useCallback(
    (next: { scale: TimeScale; scrollLeft: number }) => {
      const el = ref.current;
      if (next.scale.pxPerSecond === live.current.scale.pxPerSecond) {
        if (el) el.scrollLeft = next.scrollLeft;
        return;
      }
      live.current.scale = next.scale;
      pending.current = next.scrollLeft;
      setState(next.scale);
    },
    [ref],
  );

  const onWheel = useCallback(
    (e: WheelEvent) => {
      if (!(e.ctrlKey || e.metaKey)) return;
      const el = ref.current;
      if (!el) return;
      e.preventDefault();
      const delta =
        Math.abs(e.deltaY) >= Math.abs(e.deltaX) ? e.deltaY : e.deltaX;
      const anchor =
        e.clientX - el.getBoundingClientRect().left - el.clientLeft;
      apply(
        zoomAround(
          live.current.scale,
          wheelFactor(delta, e.deltaMode),
          anchor,
          pending.current ?? el.scrollLeft,
        ),
      );
    },
    [ref, apply],
  );

  // Attach the non-passive wheel listener to whatever element ref holds now.
  const attached = useRef<HTMLElement | null>(null);
  useEffect(() => {
    const el = ref.current;
    if (el === attached.current) return;
    attached.current?.removeEventListener("wheel", onWheel);
    el?.addEventListener("wheel", onWheel, { passive: false });
    attached.current = el;
  });
  useEffect(
    () => () => {
      attached.current?.removeEventListener("wheel", onWheel);
      attached.current = null;
    },
    [onWheel],
  );

  useLayoutEffect(() => {
    const el = ref.current;
    if (el && pending.current != null) el.scrollLeft = pending.current;
    pending.current = null;
    saveScale(scale);
  }, [scale, ref]);

  useLayoutEffect(() => {
    const el = ref.current;
    if (!playing || !el) return;
    const next = follow(
      ticksToPx(playheadTicks, scale),
      el.scrollLeft,
      el.clientWidth,
    );
    if (Math.abs(next - el.scrollLeft) >= 1) el.scrollLeft = next;
  }, [ref, playing, playheadTicks, scale]);

  const setScale = useCallback(
    (s: TimeScale) => {
      const el = ref.current;
      const from = live.current.scale;
      const to = clampScale(s);
      const scrollLeft = pending.current ?? el?.scrollLeft ?? 0;
      const width = el?.clientWidth ?? 0;
      const head = ticksToPx(live.current.playheadTicks, from) - scrollLeft;
      const anchor = head >= 0 && head <= width ? head : width / 2;
      apply(
        zoomAround(from, to.pxPerSecond / from.pxPerSecond, anchor, scrollLeft),
      );
    },
    [ref, apply],
  );

  const fit = useCallback(() => {
    const el = ref.current;
    apply({
      scale: fitScale(live.current.endTicks, el?.clientWidth ?? 0),
      scrollLeft: 0,
    });
  }, [ref, apply]);

  return { scale, setScale, fit, onWheel };
}
