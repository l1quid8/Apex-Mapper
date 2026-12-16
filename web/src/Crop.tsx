import { createPortal } from "react-dom";
import { useRef, type PointerEvent } from "react";
import { X } from "lucide-react";
import {
  clamp,
  corners,
  dist,
  local,
  outline,
  project,
  pt,
  sub,
  unit,
  type Point,
  type Rect,
} from "./geometry";
import { position, type Props } from "./controls";
const presets: Record<string, Rect> = {
  Full: unit,
  Center: { x: 0.25, y: 0.25, w: 0.5, h: 0.5 },
  "16:9": { x: 0, y: 0.21875, w: 1, h: 0.5625 },
  Left: { x: 0, y: 0, w: 0.5, h: 1 },
  Right: { x: 0.5, y: 0, w: 0.5, h: 1 },
  Fit: unit,
};
export function Crop({ app, onClose }: Props & { onClose?: () => void }) {
  const s = app.slot,
    r = app.rect,
    c = s.cropRect,
    points = corners(c).map((p) => project(p, r));
  const drag = useRef({ old: c, start: pt(0, 0), index: -1, length: 0 }),
    contacts = useRef(new Map<number, Point>());
  function down(e: PointerEvent<SVGSVGElement>) {
    const p = position(e, app.frame);
    contacts.current.set(e.pointerId, p);
    e.currentTarget.setPointerCapture(e.pointerId);
    app.begin();
    const [a, b] = [...contacts.current.values()];
    drag.current = {
      old: { ...c },
      start: p,
      index: points.findIndex((q) => dist(q, p) <= 22),
      length: b ? dist(a, b) : 0,
    };
  }
  function move(e: PointerEvent<SVGSVGElement>) {
    if (!contacts.current.has(e.pointerId)) return;
    const p = position(e, app.frame),
      { old, start, index, length } = drag.current;
    contacts.current.set(e.pointerId, p);
    const [a, b] = [...contacts.current.values()],
      d = sub(p, start),
      q = local(p, r);
    let { x, y, w, h } = old;
    if (length && b) {
      const k = dist(a, b) / length;
      w = clamp(w * k, 0.06);
      h = clamp(h * k, 0.06);
      x += (old.w - w) / 2;
      y += (old.h - h) / 2;
    } else if (length) return;
    else if (index === -1) {
      x += d.x / r.w;
      y += d.y / r.h;
    } else {
      if (index === 0 || index === 3) {
        x = clamp(q.x, 0, old.x + w - 0.06);
        w += old.x - x;
      } else w = clamp(q.x - x, 0.06, 1 - x);
      if (index <= 1) {
        y = clamp(q.y, 0, old.y + h - 0.06);
        h += old.y - y;
      } else h = clamp(q.y - y, 0.06, 1 - y);
    }
    app.edit(
      "Crop",
      () =>
        (s.cropRect = { x: clamp(x, 0, 1 - w), y: clamp(y, 0, 1 - h), w, h }),
    );
  }
  const drawing = (
    <svg
      className="drawing cropBox"
      onPointerDown={down}
      onPointerMove={move}
      onLostPointerCapture={(e) => contacts.current.delete(e.pointerId)}
    >
      <path
        d={
          "M0 0H10000V10000H0Z M" +
          points.map((p) => p.x + " " + p.y).join("L") +
          "Z"
        }
        fillRule="evenodd"
        fill="#000"
        opacity=".55"
      />
      {app.preferences.showShapeOutlineInCrop && (
        <polygon
          points={outline(app.selected)
            .map((v) => project(v, r))
            .map((p) => p.x + "," + p.y)
            .join(" ")}
          fill="none"
          stroke="white"
          strokeDasharray="6 4"
        />
      )}
      <polygon
        points={points.map((p) => p.x + "," + p.y).join(" ")}
        stroke="var(--volt)"
        fill="none"
        strokeWidth="2"
      />
      {points.map((q, i) => (
        <rect
          key={i}
          x={q.x - 8}
          y={q.y - 8}
          width={16}
          height={16}
          fill="var(--volt)"
        />
      ))}
    </svg>
  );
  // The desktop dock keeps this panel mounted across workspaces, and restores
  // it before the preview frame exists. The crop box goes over the preview
  // only while the preview shows the crop view (see `render`): never over the
  // Stage handles, a hidden HUD, or another tool's view.
  const overlay = !app.desktop
    ? drawing
    : app.frame && !app.black && app.panel === "Crop" && app.mode !== "Stage"
      ? createPortal(drawing, app.frame)
      : null;
  return (
    <>
      {overlay}
      <div className="glass cropMenu">
        <div className="row">
          {["Crop", "Aspect", "Uniform"].map((k) => (
            <button
              key={k}
              className={s.apexAdjust.fitMode === k ? "on" : ""}
              onClick={() =>
                app.edit("Fit mode", () => (s.apexAdjust.fitMode = k))
              }
            >
              {k}
            </button>
          ))}
          <button
            aria-label="Close crop"
            onClick={() => (onClose ? onClose() : app.open(""))}
          >
            <X />
          </button>
        </div>
        <div className="row scroll">
          {Object.entries(presets).map(([k, v]) => (
            <button
              key={k}
              onClick={() =>
                app.edit("Crop " + k, () => {
                  s.cropRect = { ...v };
                  if (k === "Fit") s.apexAdjust.fitMode = "Crop";
                })
              }
            >
              {k}
            </button>
          ))}
        </div>
      </div>
    </>
  );
}
