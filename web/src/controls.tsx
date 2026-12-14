import { useRef, useEffect, type ReactNode, type PointerEvent } from "react";
import {
  X,
  ArrowLeft,
  ArrowUp,
  ArrowDown,
  ArrowRight,
  Undo2,
  Redo2,
} from "lucide-react";
import {
  bounded,
  clamp,
  pt,
  transform,
  valid,
  vertices,
  type Point,
} from "./geometry";
import type { Studio } from "./store";
export type Props = { app: Studio };
export function History({ app }: Props) {
  return (
    <>
      <button aria-label="Undo" disabled={!app.canUndo} onClick={app.undo}>
        <Undo2 />
      </button>
      <button aria-label="Redo" disabled={!app.canRedo} onClick={app.redo}>
        <Redo2 />
      </button>
    </>
  );
}

export function position(
  e: { clientX: number; clientY: number },
  frame: HTMLElement,
) {
  const r = frame.getBoundingClientRect();
  return pt(
    ((e.clientX - r.x) * frame.clientWidth) / r.width,
    ((e.clientY - r.y) * frame.clientHeight) / r.height,
  );
}
export function Pod({
  app,
  title,
  children,
  at,
  className = "",
}: Props & {
  title: string;
  children: ReactNode;
  at?: Point;
  className?: string;
}) {
  return (
    <section
      className={"glass pod " + className}
      style={
        at
          ? {
              left: clamp(
                at.x,
                Math.min(164, app.frame.clientWidth / 2),
                Math.max(
                  app.frame.clientWidth - 164,
                  app.frame.clientWidth / 2,
                ),
              ),
              top: clamp(
                at.y,
                Math.min(145, app.frame.clientHeight / 2),
                Math.max(
                  app.frame.clientHeight - 145,
                  app.frame.clientHeight / 2,
                ),
              ),
            }
          : undefined
      }
    >
      <header className="row">
        <strong>{title}</strong>
        <button aria-label="Close" onClick={() => app.open("")}>
          <X />
        </button>
      </header>
      {children}
    </section>
  );
}
export function Halo({
  app,
  items,
  at,
  title,
}: Props & {
  items: [string, () => void, ReactNode?][];
  at: Point;
  title: string;
}) {
  const r = Math.min(
    111,
    app.frame.clientWidth / 2 - 43,
    app.frame.clientHeight / 2 - 35,
  );
  return (
    <section
      className="halo"
      style={{
        left: clamp(at.x, r + 42, app.frame.clientWidth - r - 42),
        top: clamp(at.y, r + 30, app.frame.clientHeight - r - 30),
        width: r * 2,
        height: r * 2,
      }}
    >
      <button className="hub" aria-label="Close" onClick={() => app.open("")}>
        <X size={16} />
        {title}
      </button>
      {items.map(([label, run, icon], i) => {
        const a = (i * Math.PI * 2) / items.length;
        return (
          <button
            key={label}
            className={"glass " + (label === "Delete" ? "danger" : "")}
            style={{ left: r + r * Math.sin(a), top: r - r * Math.cos(a) }}
            onClick={run}
          >
            {icon}
            {label}
          </button>
        );
      })}
    </section>
  );
}
export function nudge(app: Studio, delta: Point, whole = false) {
  const list = whole ? app.warps : [app.selected],
    target = whole ? 4 : app.precision;
  const d = bounded(
    target === 4 ? list.flatMap(vertices) : [list[0].points[target]],
    pt(delta.x / app.output.x, delta.y / app.output.y),
    app.doc.mapping.canvasRect,
  );
  const next = list.map((w) => {
    if (target === 4) return transform(w, app.aspect, 0, 1, d);
    const v = structuredClone(w);
    v.points[target].x += d.x;
    v.points[target].y += d.y;
    return v;
  });
  if (next.every(valid))
    app.edit(
      (whole ? "Mapping" : "10:1 trackpad") +
        " · " +
        delta.x +
        ", " +
        delta.y +
        " px",
      () => list.forEach((w, i) => Object.assign(w, next[i])),
    );
}
export function Ticks({ app, whole = false }: Props & { whole?: boolean }) {
  const timer = useRef(0);
  function stop() {
    clearTimeout(timer.current);
    app.end();
  }
  useEffect(() => {
    window.addEventListener("blur", stop);
    return () => {
      window.removeEventListener("blur", stop);
      stop();
    };
  }, []);
  function hold(e: PointerEvent<HTMLButtonElement>, d: Point) {
    e.currentTarget.setPointerCapture(e.pointerId);
    app.begin();
    const repeat = (delay: number) => {
      nudge(app, d, whole);
      timer.current = window.setTimeout(() => repeat(50), delay);
    };
    repeat(380);
  }
  const step = whole ? app.step : 1;
  return (
    <div className="row ticks">
      {[ArrowLeft, ArrowUp, ArrowDown, ArrowRight].map((Icon, i) => {
        const d = [pt(-step, 0), pt(0, -step), pt(0, step), pt(step, 0)][i];
        return (
          <button
            key={i}
            aria-label={"Nudge " + ["left", "up", "down", "right"][i]}
            onPointerDown={(e) => hold(e, d)}
            onLostPointerCapture={stop}
            onPointerCancel={stop}
            onPointerUp={stop}
            onClick={(e) => {
              if (!e.detail) nudge(app, d, whole);
            }}
          >
            <Icon />
          </button>
        );
      })}
      {whole && (
        <button
          disabled={!app.canUndo}
          onClick={app.undo}
          aria-label="Undo nudge"
        >
          <Undo2 />
        </button>
      )}
    </div>
  );
}
