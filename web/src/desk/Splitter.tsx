// Drag handle on a dock's inner edge. Resizes by pointer (with capture) or
// keyboard; the parent owns the size and gets every change via onResize.
import { useEffect, useRef, useState } from "react";
import type { KeyboardEvent, PointerEvent } from "react";
import type { SplitterProps } from "./contracts";
import "./splitter.css";

const STEP = 16;
const BIG_STEP = 64;

type Drag = {
  pointerId: number;
  start: number;
  size: number;
  cursor: string;
  userSelect: string;
};

export function Splitter({
  dock,
  size,
  min,
  max,
  initial,
  label,
  onResize,
}: SplitterProps) {
  const vertical = dock !== "bottom";
  const [dragging, setDragging] = useState(false);
  const drag = useRef<Drag | null>(null);
  const latest = useRef({ size, onResize });
  latest.current = { size, onResize };

  const clamp = (n: number) => Math.round(Math.min(max, Math.max(min, n)));
  const set = (n: number) => {
    const next = clamp(n);
    if (next !== latest.current.size) latest.current.onResize(next);
  };
  // Pointer delta along the axis, signed so positive means the dock grows.
  const grow = (dx: number, dy: number) =>
    dock === "left" ? dx : dock === "right" ? -dx : -dy;

  const restore = () => {
    const d = drag.current;
    if (!d) return;
    drag.current = null;
    document.body.style.cursor = d.cursor;
    document.body.style.userSelect = d.userSelect;
    setDragging(false);
  };
  // Unmounting mid-drag must not leave the page stuck with a resize cursor.
  useEffect(() => restore, []);

  const onPointerDown = (e: PointerEvent<HTMLDivElement>) => {
    if (e.button !== 0 || drag.current) return;
    e.preventDefault();
    e.currentTarget.focus();
    e.currentTarget.setPointerCapture?.(e.pointerId);
    const body = document.body.style;
    drag.current = {
      pointerId: e.pointerId,
      start: vertical ? e.clientX : e.clientY,
      size,
      cursor: body.cursor,
      userSelect: body.userSelect,
    };
    body.cursor = vertical ? "col-resize" : "row-resize";
    body.userSelect = "none";
    setDragging(true);
  };
  const onPointerMove = (e: PointerEvent<HTMLDivElement>) => {
    const d = drag.current;
    if (!d || e.pointerId !== d.pointerId) return;
    const delta = (vertical ? e.clientX : e.clientY) - d.start;
    set(d.size + (vertical ? grow(delta, 0) : grow(0, delta)));
  };
  const onPointerEnd = (e: PointerEvent<HTMLDivElement>) => {
    const d = drag.current;
    if (!d) return;
    if (e.currentTarget.hasPointerCapture?.(d.pointerId))
      e.currentTarget.releasePointerCapture(d.pointerId);
    restore();
  };

  const onKeyDown = (e: KeyboardEvent<HTMLDivElement>) => {
    const step = e.shiftKey ? BIG_STEP : STEP;
    let next: number | null = null;
    switch (e.key) {
      case "ArrowLeft":
      case "ArrowRight":
        if (vertical)
          next = size + grow(e.key === "ArrowRight" ? step : -step, 0);
        break;
      case "ArrowUp":
      case "ArrowDown":
        if (!vertical)
          next = size + grow(0, e.key === "ArrowDown" ? step : -step);
        break;
      case "Home":
        next = min;
        break;
      case "End":
        next = max;
        break;
      case "Enter":
        next = initial;
        break;
    }
    if (next === null) return;
    e.preventDefault();
    set(next);
  };

  return (
    <div
      className="dkSplitter"
      data-splitter={dock}
      data-dragging={dragging ? "true" : undefined}
      role="separator"
      aria-orientation={vertical ? "vertical" : "horizontal"}
      aria-valuemin={min}
      aria-valuemax={max}
      aria-valuenow={clamp(size)}
      aria-label={label}
      tabIndex={0}
      onPointerDown={onPointerDown}
      onPointerMove={onPointerMove}
      onPointerUp={onPointerEnd}
      onPointerCancel={onPointerEnd}
      onLostPointerCapture={onPointerEnd}
      onDoubleClick={() => set(initial)}
      onKeyDown={onKeyDown}
    />
  );
}
