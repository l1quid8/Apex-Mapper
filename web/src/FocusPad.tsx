import { useEffect, useRef, type PointerEvent } from "react";
import { ArrowUp, ArrowRight, Palette, Waves, Sun } from "lucide-react";
import type { Props } from "./controls";
import { value, setValue } from "./timeline";
import "./focus-pad.css";
const pairs = [
  ["Color", "hue", "saturation", Palette],
  ["Motion", "speed", "density", Waves],
  ["Light", "brightness", "glow", Sun],
] as const;
export function FocusPad({ app }: Props) {
  const pair = app.focusPair;
  const active = useRef<number | null>(null);
  const keyTimer = useRef<number | undefined>(undefined);
  const finishKeys = () => {
    if (keyTimer.current === undefined) return;
    clearTimeout(keyTimer.current);
    keyTimer.current = undefined;
    app.end();
  };
  useEffect(() => {
    // Close a keyboard burst before another control starts its pointer group.
    window.addEventListener("pointerdown", finishKeys, true);
    return () => {
      window.removeEventListener("pointerdown", finishKeys, true);
      finishKeys();
    };
  }, [app]);
  const [mode, horizontal, vertical] = pairs[pair],
    slot = app.slot;
  const x = value(slot, horizontal),
    y = value(slot, vertical);
  const displayX =
    horizontal === "hue"
      ? Math.round(x * 360) + "°"
      : Math.round(slot.apexAdjust[horizontal] * 100) + "%";
  const displayY = Math.round(y * 100) + "%";
  const update = (a: number, b: number) =>
    app.edit(mode, () => {
      setValue(slot, horizontal, a);
      setValue(slot, vertical, b);
    });
  const point = (e: PointerEvent<HTMLDivElement>) => {
    if (active.current !== e.pointerId) return;
    const r = e.currentTarget.getBoundingClientRect();
    // The plane has a 15px safe inset, scaled with the device simulator.
    const inset = (15 * r.width) / e.currentTarget.offsetWidth;
    update(
      (e.clientX - r.left - inset) / (r.width - 2 * inset),
      1 - (e.clientY - r.top - inset) / (r.height - 2 * inset),
    );
  };
  const end = (e: PointerEvent<HTMLDivElement>) => {
    if (active.current === e.pointerId) {
      active.current = null;
      app.end();
    }
  };
  return (
    <div className="xyInstrument">
      <div className="axisChoices" role="group" aria-label="Control pair">
        {pairs.map(([label, , , Icon], i) => (
          <button
            key={label}
            aria-pressed={pair === i}
            onClick={() => {
              if (active.current === null) {
                app.focusPair = i;
                app.refresh();
              }
            }}
          >
            <Icon />
            {label}
          </button>
        ))}
      </div>
      <div className="axisReadout">
        <span>
          <ArrowRight />
          {horizontal} <output>{displayX}</output>
        </span>
        <span>
          <ArrowUp />
          {vertical} <output>{displayY}</output>
        </span>
      </div>
      <div
        className={"xyPlane " + mode}
        tabIndex={0}
        role="group"
        aria-label={
          horizontal +
          " horizontally, " +
          vertical +
          " vertically. Use arrow keys to adjust."
        }
        onPointerDown={(e) => {
          if (!e.isPrimary || e.button !== 0 || active.current !== null) return;
          active.current = e.pointerId;
          e.currentTarget.setPointerCapture(e.pointerId);
          app.begin();
          point(e);
        }}
        onPointerMove={point}
        onPointerUp={end}
        onPointerCancel={end}
        onLostPointerCapture={end}
        onBlur={finishKeys}
        onKeyDown={(e) => {
          if (active.current !== null || e.metaKey || e.ctrlKey || e.altKey)
            return;
          const step = e.shiftKey ? 0.1 : 0.01;
          const dx =
              Number(e.key === "ArrowRight") - Number(e.key === "ArrowLeft"),
            dy = Number(e.key === "ArrowUp") - Number(e.key === "ArrowDown");
          if (dx || dy) {
            e.preventDefault();
            app.begin();
            clearTimeout(keyTimer.current);
            keyTimer.current = window.setTimeout(finishKeys, 500);
            update(x + step * dx, y + step * dy);
          }
        }}
      >
        {pair === 1 && (
          <svg
            className="motionScope"
            width="100%"
            height="100%"
            viewBox="0 0 320 140"
            preserveAspectRatio="none"
            aria-hidden="true"
          >
            {Array.from({ length: 14 }, (_, i) => (
              <path
                key={i}
                d={
                  "M-5 " +
                  i * 10 +
                  " Q70 " +
                  (145 - i * 11) +
                  " 155 " +
                  (i * 8 + 10) +
                  " T325 " +
                  (i * 10 + 8)
                }
              />
            ))}
          </svg>
        )}
        <div className="axisInset">
          <div
            className="crossAxis"
            style={{ left: x * 100 + "%", top: (1 - y) * 100 + "%" }}
          >
            <span />
          </div>
        </div>
      </div>
    </div>
  );
}
