// Drag handle on the bottom edge of a timeline row. Resizes the row by
// pointer (with capture) or keyboard; the parent owns the height and gets
// every change via onResize. Dragging down grows the row.
import {
  useEffect,
  useRef,
  useState,
  type KeyboardEvent,
  type PointerEvent,
} from "react";
import "./row-resizer.css";

const STEP = 8;
const BIG_STEP = 32;

export type RowResizerProps = {
  height: number;
  min: number;
  max: number;
  /** Height restored by double-click or Enter. */
  initial: number;
  label: string;
  onResize: (height: number) => void;
};

type Drag = {
  pointerId: number;
  startY: number;
  height: number;
  cursor: string;
  userSelect: string;
};

export function RowResizer({
  height,
  min,
  max,
  initial,
  label,
  onResize,
}: RowResizerProps) {
  const [dragging, setDragging] = useState(false);
  const drag = useRef<Drag | null>(null);
  const latest = useRef({ height, onResize });
  latest.current = { height, onResize };

  const clamp = (n: number) => Math.round(Math.min(max, Math.max(min, n)));
  const set = (n: number) => {
    const next = clamp(n);
    if (next !== latest.current.height) latest.current.onResize(next);
  };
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
    e.stopPropagation();
    e.currentTarget.focus();
    e.currentTarget.setPointerCapture?.(e.pointerId);
    const body = document.body.style;
    drag.current = {
      pointerId: e.pointerId,
      startY: e.clientY,
      height,
      cursor: body.cursor,
      userSelect: body.userSelect,
    };
    body.cursor = "row-resize";
    body.userSelect = "none";
    setDragging(true);
  };
  const onPointerMove = (e: PointerEvent<HTMLDivElement>) => {
    const d = drag.current;
    if (!d || e.pointerId !== d.pointerId) return;
    set(d.height + (e.clientY - d.startY));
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
      case "ArrowDown":
        next = height + step;
        break;
      case "ArrowUp":
        next = height - step;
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
    e.stopPropagation();
    set(next);
  };

  return (
    <div
      className="dkRowResizer"
      role="separator"
      aria-orientation="horizontal"
      aria-valuemin={min}
      aria-valuemax={max}
      aria-valuenow={clamp(height)}
      aria-label={label}
      tabIndex={0}
      data-dragging={dragging ? "true" : undefined}
      onPointerDown={onPointerDown}
      onPointerMove={onPointerMove}
      onPointerUp={onPointerEnd}
      onPointerCancel={onPointerEnd}
      onLostPointerCapture={onPointerEnd}
      onDoubleClick={(e) => {
        e.stopPropagation();
        set(initial);
      }}
      onKeyDown={onKeyDown}
    />
  );
}
