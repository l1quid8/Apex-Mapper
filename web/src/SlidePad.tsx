import { useRef, type PointerEvent } from "react";
import type { Props } from "./controls";
import type { FX } from "./catalog";
import { usePadKeys } from "./usePadKeys";
import {
  slideLabel,
  slideNudge,
  slidePuckPercent,
  slideSpeeds,
} from "./slidePadMath";
import "./slide-pad.css";

type SlidePadProps = {
  app: Props["app"];
  item: FX;
};

export function SlidePad({ app, item }: SlidePadProps) {
  const active = useRef<number | null>(null);
  const lastTap = useRef<{ time: number; x: number; y: number }>({
    time: 0,
    x: 0,
    y: 0,
  });
  const { beginKeys, finishKeys } = usePadKeys(app);

  const speedX = Number.isFinite(item.params.speed) ? item.params.speed : 0.25;
  const speedY = Number.isFinite(item.params.speedY) ? item.params.speedY : 0;
  const label = slideLabel(speedX, speedY);
  const stopped = Math.abs(speedX) < 0.005 && Math.abs(speedY) < 0.005;
  const { leftPct, topPct } = slidePuckPercent(speedX, speedY);

  const apply = (nextX: number, nextY: number, title = "FX slide") => {
    const curX = item.params.speed;
    const curY = item.params.speedY;
    const xSame = curX !== undefined && Math.abs(curX - nextX) <= 1e-6;
    const ySame = Math.abs((curY ?? 0) - nextY) <= 1e-6;
    if (xSame && ySame) return;

    app.edit(title, () => {
      item.params.speed = nextX;
      if (nextY !== 0 || "speedY" in item.params) {
        item.params.speedY = nextY;
      }
    });
  };

  const stop = () => {
    if (Math.abs(speedX) <= 1e-6 && Math.abs(speedY) <= 1e-6) return;
    finishKeys();
    app.begin();
    apply(0, 0, "Stop slide");
    app.end();
  };

  const point = (e: PointerEvent<HTMLDivElement>) => {
    if (active.current !== e.pointerId) return;
    const r = e.currentTarget.getBoundingClientRect();
    const scale = e.currentTarget.offsetWidth
      ? r.width / e.currentTarget.offsetWidth
      : 1;
    const inset = 14 * scale;
    const next = slideSpeeds(
      e.clientX - r.left,
      e.clientY - r.top,
      r.width,
      r.height,
      inset,
    );
    apply(next.speedX, next.speedY);
  };

  const end = (e: PointerEvent<HTMLDivElement>) => {
    if (active.current !== e.pointerId) return;
    active.current = null;
    if (e.currentTarget.hasPointerCapture(e.pointerId)) {
      e.currentTarget.releasePointerCapture(e.pointerId);
    }
    app.end();
  };

  return (
    <div className="slidePad">
      <div className="slidePadHead">
        <span>Direction</span>
        <output className={stopped ? "stopped" : ""}>{label}</output>
      </div>
      <div
        className={"slidePadPlane" + (stopped ? " stopped" : "")}
        tabIndex={0}
        role="group"
        aria-label="Slide direction. Drag or use arrow keys to adjust. Double-click to stop."
        aria-valuetext={label}
        onPointerDown={(e) => {
          if (!e.isPrimary || e.button !== 0 || active.current !== null) return;
          finishKeys();
          const now = Date.now();
          const dt = now - lastTap.current.time;
          const dist = Math.hypot(
            e.clientX - lastTap.current.x,
            e.clientY - lastTap.current.y,
          );
          lastTap.current = { time: now, x: e.clientX, y: e.clientY };
          if (e.pointerType === "touch" && dt < 300 && dist < 28) {
            lastTap.current.time = 0;
            stop();
            return;
          }
          active.current = e.pointerId;
          e.currentTarget.setPointerCapture(e.pointerId);
          app.begin();
          point(e);
        }}
        onPointerMove={point}
        onPointerUp={end}
        onPointerCancel={end}
        onLostPointerCapture={end}
        onDoubleClick={stop}
        onBlur={finishKeys}
        onKeyDown={(e) => {
          if (active.current !== null || e.metaKey || e.ctrlKey || e.altKey)
            return;
          if (e.key === "0" || e.key === "Backspace" || e.key === "Delete") {
            e.preventDefault();
            stop();
            return;
          }
          const dx =
            Number(e.key === "ArrowRight") - Number(e.key === "ArrowLeft");
          const dy =
            Number(e.key === "ArrowUp") - Number(e.key === "ArrowDown");
          if (dx || dy) {
            e.preventDefault();
            beginKeys();
            const next = slideNudge(speedX, speedY, dx * 0.05, dy * 0.05);
            apply(next.speedX, next.speedY);
          }
        }}
      >
        <div className="slidePadInset">
          <svg
            className="slidePadVector"
            viewBox="0 0 100 100"
            preserveAspectRatio="none"
            aria-hidden="true"
          >
            <line x1="50" y1="0" x2="50" y2="100" className="axis" />
            <line x1="0" y1="50" x2="100" y2="50" className="axis" />
            {!stopped && (
              <line
                x1="50"
                y1="50"
                x2={leftPct}
                y2={topPct}
                className="vec"
              />
            )}
          </svg>
          <span className="slidePadCenter" aria-hidden="true" />
          <span
            className="slidePadPuck"
            style={{ left: leftPct + "%", top: topPct + "%" }}
            aria-hidden="true"
          />
        </div>
        <span className="slidePadHint" aria-hidden="true">
          Double-tap to stop
        </span>
      </div>
    </div>
  );
}
