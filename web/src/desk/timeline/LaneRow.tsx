// One animated target on the shared time axis: a single horizontal row whose
// clip pieces sit side by side, so a split cuts the curve at the playhead
// instead of stacking a second row underneath. Collapsed it is a thin row of
// keyframe diamonds; expanded it draws each piece's curve with draggable
// keyframes and a bend handle in the middle of every segment that is not flat.
// Presentational: every change is reported through the callbacks.
import {
  useRef,
  useState,
  type KeyboardEvent,
  type MouseEvent,
  type PointerEvent,
} from "react";
import type { Clip } from "../../document";
import { evaluate, sampleSegment, type AnyLane } from "../../timeline";
import { metrics, rowLimits, ticksToPx, type LaneRowProps } from "../contracts";
import {
  BEND_HALF,
  bendHandles,
  bendText,
  dragBend,
  dragKey,
  drawnX,
  hitBend,
  hitKey,
  hitSegment,
  keyHalf,
  keyPoint,
  nudgeBend,
  nudgeKey,
  toCurve,
  type BendHandle,
  type CurvePoint,
  type Point,
  type Size,
} from "./laneGeometry";
import { RowResizer } from "./RowResizer";
import "./lane-row.css";

/** Vertical inset of the expanded plot so handles at 0 and 1 stay visible. */
const PAD = 8;
/** Samples drawn per bent segment; straight ones are a single line. */
const SAMPLES = 24;
/** Half-sides of the collapsed keyframe and bend diamonds, drawn as before. */
const KEY_SQUARE = 4;
const BEND_SQUARE = 3.5;

type Piece = {
  /** The lane's id; the row holds one piece per clip that animates it. */
  id: string;
  clip: Clip;
  lane: AnyLane;
  clipStartPx: number;
  width: number;
  size: Size;
  top: number;
};

type Drag = {
  pieceID: string;
  id: string;
  pointerId: number;
  x: number;
  y: number;
} & (
  | { kind: "key"; start: CurvePoint }
  | { kind: "bend"; start: BendHandle; last: number }
);

/** Seconds text for a 0…1 time inside a clip. */
const seconds = (time: number, clip: Clip) =>
  ((time * clip.durationTicks) / 600).toFixed(2) + " s";

export function LaneRow(props: LaneRowProps) {
  const { entries, scale, expanded, selected, format, onResize } = props;
  const height = props.height ?? (expanded ? metrics.curve : metrics.lane);
  const top = expanded ? PAD : height / 2;
  const plot = expanded ? height - 2 * PAD : 0;
  const pieces: Piece[] = entries.map((entry) => {
    const width = ticksToPx(entry.clip.durationTicks, scale);
    return {
      id: entry.lane.id,
      clip: entry.clip,
      lane: entry.lane,
      clipStartPx: ticksToPx(entry.startTicks, scale),
      width,
      size: { width, height: plot },
      top,
    };
  });
  const drag = useRef<Drag | null>(null);
  const [dragging, setDragging] = useState<{
    pieceID: string;
    kind: "key" | "bend";
    id: string;
  } | null>(null);
  // Lane id while Alt is held over a curve segment that Alt-drag would bend.
  const [altBend, setAltBend] = useState<string | null>(null);
  const end = pieces.reduce((w, p) => Math.max(w, p.clipStartPx + p.width), 0);

  const local = (
    e: { clientX: number; clientY: number },
    piece: Piece,
    el: Element,
  ) => {
    const r = el.getBoundingClientRect();
    return {
      x: e.clientX - r.left,
      y: e.clientY - r.top - piece.top,
    } as Point;
  };

  function down(e: PointerEvent<HTMLDivElement>, piece: Piece) {
    if (e.button !== 0) return;
    props.onSelect(piece.lane);
    const p = local(e, piece, e.currentTarget);
    const keys = piece.lane.keyframes;
    const handles = expanded ? bendHandles(keys) : [];
    // Keyframes win over bend handles; Alt grabs a segment anywhere on its line.
    const hit = hitKey(p, keys, piece.size, 9, keyHalf(expanded));
    const bend = hit
      ? null
      : (hitBend(p, handles, piece.size) ??
        (e.altKey && expanded ? hitSegment(p, keys, piece.size) : null));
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
      ? {
          ...at,
          pieceID: piece.id,
          kind: "key",
          start: { time: hit.time, value: hit.value },
        }
      : {
          ...at,
          pieceID: piece.id,
          kind: "bend",
          start: bend!,
          last: bend!.bend,
        };
    props.onGesture("begin");
    setDragging({ pieceID: piece.id, kind: hit ? "key" : "bend", id });
  }
  function move(e: PointerEvent<HTMLDivElement>, piece: Piece) {
    const d = drag.current;
    if (!d) {
      if (expanded) {
        const p = local(e, piece, e.currentTarget);
        const keys = piece.lane.keyframes;
        const bendable =
          e.altKey &&
          !hitKey(p, keys, piece.size, 9, keyHalf(expanded)) &&
          hitSegment(p, keys, piece.size);
        setAltBend(bendable ? piece.id : null);
      }
      return;
    }
    if (d.pointerId !== e.pointerId || d.pieceID !== piece.id) return;
    if (d.kind === "bend") {
      const bend = dragBend(d.start, e.clientY - d.y, piece.size);
      if (bend === d.last) return;
      d.last = bend;
      props.onBendKey(piece.lane, d.id, bend);
      return;
    }
    const next = dragKey(
      d.start,
      { dx: e.clientX - d.x, dy: e.clientY - d.y },
      piece.size,
      e.shiftKey,
    );
    props.onMoveKey(piece.lane, d.id, next.time, next.value);
  }
  function up(e: PointerEvent<HTMLDivElement>) {
    const d = drag.current;
    if (!d || d.pointerId !== e.pointerId) return;
    drag.current = null;
    setDragging(null);
    props.onGesture("end");
  }
  function doubleClick(e: MouseEvent<HTMLDivElement>, piece: Piece) {
    const p = local(e, piece, e.currentTarget);
    const keys = piece.lane.keyframes;
    if (hitKey(p, keys, piece.size, 9, keyHalf(expanded))) return;
    // Double-clicking a bend handle straightens its segment. A collapsed row
    // draws no handles, so it only ever adds keys.
    const h = expanded ? hitBend(p, bendHandles(keys), piece.size) : null;
    if (h) {
      if (h.bend !== 0) props.onBendKey(piece.lane, h.id, 0);
      return;
    }
    const at = toCurve(p, piece.size);
    props.onAddKey(
      piece.lane,
      at.time,
      expanded ? at.value : evaluate(piece.lane, at.time),
    );
  }
  function keyDown(e: KeyboardEvent<SVGElement>, piece: Piece, id: string) {
    const k = piece.lane.keyframes.find((x) => x.id === id);
    if (!k) return;
    if (e.key === "Delete" || e.key === "Backspace") {
      e.preventDefault();
      e.stopPropagation();
      props.onDeleteKey(piece.lane, k.id);
      return;
    }
    const next = nudgeKey(k, e.key, e.shiftKey);
    if (!next) return;
    e.preventDefault();
    e.stopPropagation();
    props.onMoveKey(piece.lane, k.id, next.time, next.value);
  }
  function bendDown(e: KeyboardEvent<SVGElement>, piece: Piece, h: BendHandle) {
    const next =
      e.key === "Delete" || e.key === "Backspace"
        ? 0
        : nudgeBend(h, e.key, e.shiftKey);
    if (next === null) return;
    e.preventDefault();
    e.stopPropagation();
    if (next !== h.bend) props.onBendKey(piece.lane, h.id, next);
  }

  /**
   * Drawn position of a mark: its curve point, pulled inside the piece so the
   * mark never overhangs the seam into the piece next door.
   */
  const drawn = (piece: Piece, k: CurvePoint, half: number) => {
    const p = keyPoint(k, piece.size);
    return {
      x: drawnX(p.x, piece.width, half),
      y: p.y + piece.top,
    };
  };
  const keyDrawn = (piece: Piece, k: CurvePoint) =>
    drawn(piece, k, keyHalf(expanded));
  const handleDrawn = (piece: Piece, h: CurvePoint) =>
    drawn(piece, h, BEND_HALF);

  // The curve runs edge to edge: a flat lead-in from x = 0, every true curve
  // point (sampled when bent, unclamped so the seam stays exact), then a flat
  // lead-out to x = width. Only the marks are pulled inside; the line is not,
  // so two halves of a split meet at the playhead with no gap and no jog.
  const line = (piece: Piece): Point[] => {
    const keys = piece.lane.keyframes;
    if (!expanded || !keys.length || piece.width <= 0) return [];
    const y = (p: CurvePoint) => keyPoint(p, piece.size).y + piece.top;
    const out: Point[] = [{ x: 0, y: y(keys[0]) }];
    if (keys[0].time > 0)
      out.push({ x: keys[0].time * piece.width, y: y(keys[0]) });
    for (let i = 0; i + 1 < keys.length; i++) {
      const count = keys[i].bend ? SAMPLES : 2;
      for (const s of sampleSegment(piece.lane, i, count).slice(1))
        out.push({ x: Math.min(piece.width, s.time * piece.width), y: y(s) });
    }
    const end = { x: piece.width, y: y(keys[keys.length - 1]) };
    const tail = out[out.length - 1];
    if (tail.x >= piece.width) tail.y = end.y;
    else out.push(end);
    return out;
  };

  return (
    <div
      className="dkLaneRow"
      role="group"
      aria-label={props.label + " keyframes"}
      data-selected={selected}
      data-expanded={expanded}
      style={{ height, width: "100%", minWidth: end }}
    >
      {pieces.map((piece) => {
        const keys = piece.lane.keyframes;
        const handles = expanded ? bendHandles(keys) : [];
        const segments = Math.max(0, keys.length - 1);
        const held = dragging?.pieceID === piece.id;
        const tipKey =
          held && dragging?.kind === "key"
            ? keys.find((k) => k.id === dragging.id)
            : undefined;
        const tipBend =
          held && dragging?.kind === "bend"
            ? handles.find((h) => h.id === dragging.id)
            : undefined;
        return (
          <div
            key={piece.id}
            className="dkLaneClip"
            data-alt-bend={altBend === piece.id || undefined}
            style={{ left: piece.clipStartPx, width: piece.width }}
            onPointerDown={(e) => down(e, piece)}
            onPointerMove={(e) => move(e, piece)}
            onPointerUp={up}
            onPointerCancel={up}
            onLostPointerCapture={up}
            onDoubleClick={(e) => doubleClick(e, piece)}
          >
            <svg width={piece.width} height={height} className="dkLaneSvg">
              {expanded ? (
                <polyline
                  className="dkLaneCurve"
                  points={line(piece)
                    .map((p) => p.x + "," + p.y)
                    .join(" ")}
                />
              ) : (
                <line
                  className="dkLaneBase"
                  x1={0}
                  x2={piece.width}
                  y1={top}
                  y2={top}
                />
              )}
              {handles.map((h) => {
                const p = handleDrawn(piece, h);
                const on =
                  held && dragging?.kind === "bend" && dragging.id === h.id;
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
                    onKeyDown={(e) => bendDown(e, piece, h)}
                    x={p.x - BEND_SQUARE}
                    y={p.y - BEND_SQUARE}
                    width={BEND_SQUARE * 2}
                    height={BEND_SQUARE * 2}
                    transform={`rotate(45 ${p.x} ${p.y})`}
                  />
                );
              })}
              {keys.map((k, i) => {
                const p = keyDrawn(piece, k);
                const common = {
                  "data-key": k.id,
                  className:
                    "dkLaneKey" +
                    (held && dragging?.kind === "key" && k.id === dragging.id
                      ? " dkLaneKeyOn"
                      : ""),
                  role: "slider",
                  tabIndex: 0,
                  "aria-label": `Keyframe ${i + 1} of ${keys.length}, ${seconds(k.time, piece.clip)}, ${format(k.value)}`,
                  "aria-valuemin": 0,
                  "aria-valuemax": 1,
                  "aria-valuenow": Math.round(k.value * 1000) / 1000,
                  "aria-valuetext": format(k.value),
                  onKeyDown: (e: KeyboardEvent<SVGElement>) =>
                    keyDown(e, piece, k.id),
                };
                return expanded ? (
                  <circle key={k.id} {...common} cx={p.x} cy={p.y} r={5} />
                ) : (
                  <rect
                    key={k.id}
                    {...common}
                    x={p.x - KEY_SQUARE}
                    y={p.y - KEY_SQUARE}
                    width={KEY_SQUARE * 2}
                    height={KEY_SQUARE * 2}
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
                  left: keyDrawn(piece, tipKey).x,
                  top: expanded ? keyDrawn(piece, tipKey).y : 0,
                }}
              >
                {seconds(tipKey.time, piece.clip)} · {format(tipKey.value)}
              </div>
            )}
            {tipBend && (
              <div
                className="dkLaneTip"
                role="tooltip"
                style={{
                  left: handleDrawn(piece, tipBend).x,
                  top: handleDrawn(piece, tipBend).y,
                }}
              >
                Bend {bendText(tipBend.bend)}
              </div>
            )}
          </div>
        );
      })}
      {onResize && (
        <RowResizer
          height={height}
          min={rowLimits.lane.min}
          max={rowLimits.lane.max}
          initial={expanded ? rowLimits.lane.expanded : rowLimits.lane.min}
          label={"Resize " + props.label + " row"}
          onResize={onResize}
        />
      )}
    </div>
  );
}
