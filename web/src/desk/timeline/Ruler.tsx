// The timeline ruler: labelled time ticks on the shared axis, and the only
// scrubber. Pointer down seeks and drags; the keyboard steps by frame or second.
import {
  memo,
  useMemo,
  useRef,
  type KeyboardEvent,
  type PointerEvent,
} from "react";
import {
  metrics,
  pxToTicks,
  ticksToPx,
  type RulerProps,
  type TimeScale,
} from "../contracts";
import { label, majorStep, minorTicks, stepKey, timecode } from "./ticks";
import "./ruler.css";

/** Empty space after the end of the show so its last label stays readable. */
export const rulerTail = 240;

const Labels = memo(function Labels({
  scale,
  width,
}: {
  scale: TimeScale;
  width: number;
}) {
  const step = majorStep(scale);
  const gap = step * scale.pxPerSecond;
  const count = Math.floor(width / gap) + 1;
  return (
    <div className="dkRulerLabels" aria-hidden="true">
      {Array.from({ length: count }, (_, j) => (
        <span
          key={j}
          className="dkRulerLabel"
          style={{ left: j * gap }}
          data-seconds={+(j * step).toFixed(1)}
        >
          {label(j * step, step)}
        </span>
      ))}
    </div>
  );
});

export function Ruler({ scale, endTicks, playheadTicks, onSeek }: RulerProps) {
  const end = Math.max(0, Math.round(endTicks));
  const width = Math.ceil(ticksToPx(end, scale)) + rulerTail;
  const gap = majorStep(scale) * scale.pxPerSecond;
  const playhead = Math.min(end, Math.max(0, playheadTicks));
  const last = useRef<number | null>(null);

  const seek = (ticks: number) => {
    const next = Math.min(end, Math.max(0, Math.round(ticks)));
    if (next === last.current) return;
    last.current = next;
    onSeek(next);
  };
  const seekAt = (e: PointerEvent<HTMLDivElement>) => {
    const r = e.currentTarget.getBoundingClientRect();
    seek(pxToTicks(e.clientX - r.left, scale));
  };

  const ticks = useMemo(
    () => ({
      backgroundImage:
        "linear-gradient(to right, var(--dkRulerMajor) 1px, transparent 1px)," +
        "linear-gradient(to right, var(--dkRulerMinor) 1px, transparent 1px)",
      backgroundSize: `${gap}px 100%, ${gap / (minorTicks + 1)}px 6px`,
    }),
    [gap],
  );

  return (
    <div
      className="dkRuler"
      role="slider"
      tabIndex={0}
      aria-label="Playhead"
      aria-orientation="horizontal"
      aria-valuemin={0}
      aria-valuemax={end}
      aria-valuenow={Math.round(playhead)}
      aria-valuetext={timecode(playhead)}
      style={{ width, height: metrics.ruler, ...ticks }}
      onPointerDown={(e) => {
        if (e.button !== 0) return;
        e.preventDefault();
        e.currentTarget.focus({ preventScroll: true });
        e.currentTarget.setPointerCapture(e.pointerId);
        last.current = null;
        seekAt(e);
      }}
      onPointerMove={(e) => {
        if (e.currentTarget.hasPointerCapture(e.pointerId)) seekAt(e);
      }}
      onPointerUp={(e) => {
        if (e.currentTarget.hasPointerCapture(e.pointerId))
          e.currentTarget.releasePointerCapture(e.pointerId);
        last.current = null;
      }}
      onKeyDown={(e: KeyboardEvent<HTMLDivElement>) => {
        if (e.altKey || e.ctrlKey || e.metaKey) return;
        const next = stepKey(e.key, e.shiftKey, playhead, end);
        if (next == null) return;
        e.preventDefault();
        e.stopPropagation();
        last.current = null;
        seek(next);
      }}
    >
      <Labels scale={scale} width={width} />
      <div
        className="dkRulerEnd"
        aria-hidden="true"
        style={{ left: ticksToPx(end, scale) }}
      />
      <div
        className="dkRulerHead"
        aria-hidden="true"
        style={{ transform: `translateX(${ticksToPx(playhead, scale)}px)` }}
      />
    </div>
  );
}

/** The 1px playhead line the timeline lays across every row. */
export function Playhead({
  scale,
  playheadTicks,
  height,
}: {
  scale: TimeScale;
  playheadTicks: number;
  height: number;
}) {
  return (
    <div
      className="dkPlayhead"
      aria-hidden="true"
      data-ticks={Math.round(playheadTicks)}
      style={{
        height,
        transform: `translateX(${ticksToPx(Math.max(0, playheadTicks), scale)}px)`,
      }}
    />
  );
}
