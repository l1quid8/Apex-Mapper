// One animated parameter on the shared time axis. Collapsed it is a thin row
// of keyframe diamonds; expanded it draws the curve with draggable keyframes
// and a bend handle in the middle of every segment that is not flat.
// Presentational: every change is reported through the callbacks.
import {
  useRef,
  useState,
  type KeyboardEvent,
  type MouseEvent,
  type PointerEvent,
} from "react";
import { evaluate, laneName, sampleSegment } from "../../timeline";
import { TICKS, metrics, ticksToPx, type LaneRowProps } from "../contracts";
import {
  bendHandles,
  bendText,
  dragBend,
  dragKey,
  hitBend,
  hitKey,
  hitSegment,
  keyPoint,
  nudgeBend,
  nudgeKey,
  toCurve,
  type BendHandle,
  type CurvePoint,
  type Point,
  type Size,
} from "./laneGeometry";
import "./lane-row.css";

/** Vertical inset of the expanded plot so handles at 0 and 1 stay visible. */
const PAD = 8;
/** Samples drawn per bent segment; straight ones are a single line. */
const SAMPLES = 24;

type Drag = {
  id: string;
  pointerId: number;
  x: number;
  y: number;
} & (
  | { kind: "key"; start: CurvePoint }
  | { kind: "bend"; start: BendHandle; last: number }
);

export function LaneRow(props: LaneRowProps) {
  const { clip, lane, clipStartPx, scale, expanded, selected, format } = props;
  const width = ticksToPx(clip.durationTicks, scale);
  const height = expanded ? metrics.curve : metrics.lane;
  // Collapsed rows hit-test against the centre line (zero-height plot).
  const size: Size = { width, height: expanded ? height - 2 * PAD : 0 };
  const top = expanded ? PAD : height / 2;
  const keys = lane.keyframes;
  const drag = useRef<Drag | null>(null);
  const [dragging, setDragging] = useState<{
    kind: "key" | "bend";
    id: string;
  } | null>(null);
  // True while Alt is held over a curve segment that Alt-drag would bend.
  const [altBend, setAltBend] = useState(false);
  const handles = expanded ? bendHandles(keys) : [];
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
    const p = local(e, e.currentTarget);
    // Keyframes win over bend handles; Alt grabs a segment anywhere on its line.
    const hit = hitKey(p, keys, size);
    const bend = hit
      ? null
      : (hitBend(p, handles, size) ??
        (e.altKey && expanded ? hitSegment(p, keys, size) : null));
    if (!hit && !bend) return;
    const id = (hit ?? bend)!.id;
    e.preventDefault();
    e.currentTarget.setPointerCapture(e.pointerId);
    const attr = hit ? "data-key" : "data-bend";
    e.currentTarget
      .querySelector<SVGElement>(`[${attr}="${CSS.escape(id)}"]`)
      ?.focus({ preventScroll: true });
    const at = { id, pointerId: e.pointerId, x: e.clientX, y: e.clientY };
    drag.current = hit
      ? { ...at, kind: "key", start: { time: hit.time, value: hit.value } }
      : { ...at, kind: "bend", start: bend!, last: bend!.bend };
    props.onGesture("begin");
    setDragging({ kind: hit ? "key" : "bend", id });
  }
  function move(e: PointerEvent<HTMLDivElement>) {
    const d = drag.current;
    if (!d) {
      if (expanded) {
        const p = local(e, e.currentTarget);
        setAltBend(
          e.altKey && !hitKey(p, keys, size) && !!hitSegment(p, keys, size),
        );
      }
      return;
    }
    if (d.pointerId !== e.pointerId) return;
    if (d.kind === "bend") {
      const bend = dragBend(d.start, e.clientY - d.y, size);
      if (bend === d.last) return;
      d.last = bend;
      props.onBendKey(d.id, bend);
      return;
    }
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
    // Double-clicking a bend handle straightens its segment.
    const h = hitBend(p, handles, size);
    if (h) {
      if (h.bend !== 0) props.onBendKey(h.id, 0);
      return;
    }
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
  function bendDown(e: KeyboardEvent<SVGElement>, h: BendHandle) {
    const next =
      e.key === "Delete" || e.key === "Backspace"
        ? 0
        : nudgeBend(h, e.key, e.shiftKey);
    if (next === null) return;
    e.preventDefault();
    e.stopPropagation();
    if (next !== h.bend) props.onBendKey(h.id, next);
  }

  const at = (k: CurvePoint) => {
    const p = keyPoint(k, size);
    return { x: p.x, y: p.y + top };
  };
  // Flat lead-in from the clip's start, each segment (sampled when bent), then
  // a flat lead-out to the clip's end.
  const line: Point[] = [];
  if (expanded && keys.length) {
    line.push({ x: 0, y: at(keys[0]).y }, at(keys[0]));
    for (let i = 0; i + 1 < keys.length; i++) {
      const count = keys[i].bend ? SAMPLES : 2;
      for (const s of sampleSegment(lane, i, count).slice(1)) line.push(at(s));
    }
    line.push({ x: width, y: at(keys[keys.length - 1]).y });
  }
  const curve = line.map((p) => p.x + "," + p.y).join(" ");
  const tipKey =
    dragging?.kind === "key"
      ? keys.find((k) => k.id === dragging.id)
      : undefined;
  const tipBend =
    dragging?.kind === "bend"
      ? handles.find((h) => h.id === dragging.id)
      : undefined;
  const segments = Math.max(0, keys.length - 1);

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
        data-alt-bend={altBend || undefined}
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
          {handles.map((h) => {
            const p = at(h);
            const on = dragging?.kind === "bend" && dragging.id === h.id;
            return (
              <rect
                key={"bend-" + h.id}
                data-bend={h.id}
                className={"dkLaneBend" + (on ? " dkLaneBendOn" : "")}
                role="slider"
                tabIndex={0}
                aria-label={`Bend, segment ${h.index + 1} of ${segments}`}
                aria-valuemin={-1}
                aria-valuemax={1}
                aria-valuenow={Math.round(h.bend * 100) / 100}
                aria-valuetext={bendText(h.bend)}
                onKeyDown={(e) => bendDown(e, h)}
                x={p.x - 3.5}
                y={p.y - 3.5}
                width={7}
                height={7}
                transform={`rotate(45 ${p.x} ${p.y})`}
              />
            );
          })}
          {keys.map((k, i) => {
            const p = at(k);
            const common = {
              "data-key": k.id,
              className:
                "dkLaneKey" +
                (dragging?.kind === "key" && k.id === dragging.id
                  ? " dkLaneKeyOn"
                  : ""),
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
        {tipBend && (
          <div
            className="dkLaneTip"
            role="tooltip"
            style={{ left: at(tipBend).x, top: at(tipBend).y }}
          >
            Bend {bendText(tipBend.bend)}
          </div>
        )}
      </div>
    </div>
  );
}
