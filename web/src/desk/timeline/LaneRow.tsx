// One animated parameter on the shared time axis. Collapsed it is a thin row
// of keyframe diamonds; expanded it draws the curve with draggable handles.
// Presentational: every change is reported through the callbacks.
import {
  useRef,
  useState,
  type KeyboardEvent,
  type MouseEvent,
  type PointerEvent,
} from "react";
import { evaluate, laneName } from "../../timeline";
import { TICKS, metrics, ticksToPx, type LaneRowProps } from "../contracts";
import {
  dragKey,
  hitKey,
  keyPoint,
  nudgeKey,
  toCurve,
  type CurvePoint,
  type Point,
  type Size,
} from "./laneGeometry";
import "./lane-row.css";

/** Vertical inset of the expanded plot so handles at 0 and 1 stay visible. */
const PAD = 8;

type Drag = {
  id: string;
  pointerId: number;
  x: number;
  y: number;
  start: CurvePoint;
};

export function LaneRow(props: LaneRowProps) {
  const { clip, lane, clipStartPx, scale, expanded, selected, format } = props;
  const width = ticksToPx(clip.durationTicks, scale);
  const height = expanded ? metrics.curve : metrics.lane;
  // Collapsed rows hit-test against the centre line (zero-height plot).
  const size: Size = { width, height: expanded ? height - 2 * PAD : 0 };
  const top = expanded ? PAD : height / 2;
  const keys = lane.keyframes;
  const drag = useRef<Drag | null>(null);
  const [dragging, setDragging] = useState<string | null>(null);
  const name = laneName(lane);
  const label = name.charAt(0).toUpperCase() + name.slice(1);
  const seconds = (time: number) =>
    ((time * clip.durationTicks) / TICKS).toFixed(2) + " s";

  const local = (e: { clientX: number; clientY: number }, el: Element) => {
    const r = el.getBoundingClientRect();
    return { x: e.clientX - r.left, y: e.clientY - r.top - top } as Point;
  };

  function down(e: PointerEvent<HTMLDivElement>) {
    if (e.button !== 0) return;
    props.onSelect();
    const hit = hitKey(local(e, e.currentTarget), keys, size);
    if (!hit) return;
    e.preventDefault();
    e.currentTarget.setPointerCapture(e.pointerId);
    e.currentTarget
      .querySelector<SVGElement>(`[data-key="${CSS.escape(hit.id)}"]`)
      ?.focus({ preventScroll: true });
    drag.current = {
      id: hit.id,
      pointerId: e.pointerId,
      x: e.clientX,
      y: e.clientY,
      start: { time: hit.time, value: hit.value },
    };
    props.onGesture("begin");
    setDragging(hit.id);
  }
  function move(e: PointerEvent<HTMLDivElement>) {
    const d = drag.current;
    if (!d || d.pointerId !== e.pointerId) return;
    const next = dragKey(
      d.start,
      { dx: e.clientX - d.x, dy: e.clientY - d.y },
      size,
      e.shiftKey,
    );
    props.onMoveKey(d.id, next.time, next.value);
  }
  function up(e: PointerEvent<HTMLDivElement>) {
    const d = drag.current;
    if (!d || d.pointerId !== e.pointerId) return;
    drag.current = null;
    setDragging(null);
    props.onGesture("end");
  }
  function doubleClick(e: MouseEvent<HTMLDivElement>) {
    const p = local(e, e.currentTarget);
    if (hitKey(p, keys, size)) return;
    const at = toCurve(p, size);
    props.onAddKey(at.time, expanded ? at.value : evaluate(lane, at.time));
  }
  function keyDown(e: KeyboardEvent<SVGElement>, k: (typeof keys)[number]) {
    if (e.key === "Delete" || e.key === "Backspace") {
      e.preventDefault();
      e.stopPropagation();
      props.onDeleteKey(k.id);
      return;
    }
    const next = nudgeKey(k, e.key, e.shiftKey);
    if (!next) return;
    e.preventDefault();
    e.stopPropagation();
    props.onMoveKey(k.id, next.time, next.value);
  }

  const at = (k: CurvePoint) => {
    const p = keyPoint(k, size);
    return { x: p.x, y: p.y + top };
  };
  const curve =
    expanded && keys.length
      ? [
          { x: 0, y: at(keys[0]).y },
          ...keys.map(at),
          { x: width, y: at(keys[keys.length - 1]).y },
        ]
          .map((p) => p.x + "," + p.y)
          .join(" ")
      : "";
  const tipKey = dragging ? keys.find((k) => k.id === dragging) : undefined;

  return (
    <div
      className={"dkLaneRow" + (expanded ? " dkLaneExpanded" : "")}
      role="group"
      aria-label={label + " keyframes"}
      data-selected={selected}
      data-expanded={expanded}
      style={{ height, minWidth: clipStartPx + width }}
    >
      <div
        className="dkLaneClip"
        style={{ left: clipStartPx, width }}
        onPointerDown={down}
        onPointerMove={move}
        onPointerUp={up}
        onPointerCancel={up}
        onLostPointerCapture={up}
        onDoubleClick={doubleClick}
      >
        <svg width={width} height={height} className="dkLaneSvg">
          {expanded ? (
            <polyline className="dkLaneCurve" points={curve} />
          ) : (
            <line className="dkLaneBase" x1={0} x2={width} y1={top} y2={top} />
          )}
          {keys.map((k, i) => {
            const p = at(k);
            const common = {
              "data-key": k.id,
              className:
                "dkLaneKey" + (k.id === dragging ? " dkLaneKeyOn" : ""),
              role: "slider",
              tabIndex: 0,
              "aria-label": `Keyframe ${i + 1} of ${keys.length}, ${seconds(k.time)}, ${format(k.value)}`,
              "aria-valuemin": 0,
              "aria-valuemax": 1,
              "aria-valuenow": Math.round(k.value * 1000) / 1000,
              "aria-valuetext": format(k.value),
              onKeyDown: (e: KeyboardEvent<SVGElement>) => keyDown(e, k),
            };
            return expanded ? (
              <circle key={k.id} {...common} cx={p.x} cy={p.y} r={5} />
            ) : (
              <rect
                key={k.id}
                {...common}
                x={p.x - 4}
                y={p.y - 4}
                width={8}
                height={8}
                transform={`rotate(45 ${p.x} ${p.y})`}
              />
            );
          })}
        </svg>
        {tipKey && (
          <div
            className="dkLaneTip"
            role="tooltip"
            style={{
              left: at(tipKey).x,
              top: expanded ? at(tipKey).y : 0,
            }}
          >
            {seconds(tipKey.time)} · {format(tipKey.value)}
          </div>
        )}
      </div>
    </div>
  );
}
