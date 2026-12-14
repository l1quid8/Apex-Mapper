import { useEffect, useRef, useState, type ReactNode } from "react";
import {
  ChevronDown,
  Crosshair,
  Ellipsis,
  Expand,
  EyeOff,
  Magnet,
  Maximize,
  Move,
  Plus,
  Scan,
  X,
} from "lucide-react";
import { usePadKeys } from "./usePadKeys";
import { History, position, type Props } from "./controls";
import {
  add,
  bounded,
  center,
  mix,
  outline,
  project,
  pt,
  snap,
  sub,
  transform,
  valid,
  vertices,
  type Edge,
  type Point,
  type Warp,
} from "./geometry";

export type MapTarget = {
  mode: "Position" | "Warp" | "Mask";
  corner: number;
  side: number;
  edge?: string;
};
export const initialTarget: MapTarget = {
  mode: "Position",
  corner: 4,
  side: 0,
};
export function activeEdge(edges: Edge[], target: MapTarget) {
  return (
    edges.find((e) => e.id === target.edge && e.side === target.side) ??
    edges.find((e) => e.side === target.side)
  );
}
type Action = [string, () => void, ReactNode?];
type PadProps = Props & {
  target: MapTarget;
  choose: (target: MapTarget) => void;
  select: (surface: Warp) => void;
  detail: ReactNode;
  actions: Action[];
  shapes: Action[];
};
const sides = ["Top", "Right", "Bottom", "Left"];
const corners = ["Corner 1", "Corner 2", "Corner 3", "Corner 4", "Surface"];
const modes = ["Position", "Warp", "Mask"] as const;

function surfaceName(w: Warp, index: number) {
  if (
    typeof w.apexFaceName === "string" &&
    ["Top", "Left", "Right"].includes(w.apexFaceName)
  )
    return w.apexFaceName;
  if (w.kind === "sphere") return "Circle " + (index + 1);
  if (w.kind === "text") return "Text " + (index + 1);
  return "Face " + (index + 1);
}

export function MapPad({
  app,
  target,
  choose,
  select,
  detail,
  actions,
  shapes,
}: PadProps) {
  const w = app.selected,
    slot = app.slot;
  const { mode, corner, side } = target;
  const [fine, precision] = useState(false);
  const [picker, pick] = useState("");
  useEffect(() => {
    pick("");
    if (
      (mode === "Warp" && w.kind === "sphere") ||
      (mode === "Mask" && !app.preferences.enableMaskMode)
    )
      choose(initialTarget);
  }, [target, app.panel, w.kind, mode, choose, app.preferences.enableMaskMode]);
  const [cursor, setCursor] = useState<Point | null>(null);
  const selected = useRef<HTMLButtonElement>(null);
  const drag = useRef<{
    id: number;
    start: Point;
    original: Warp;
    edgeId: string;
  } | null>(null);
  const edges = w.apexShapeGeometry.edgePoints;
  const { beginKeys, finishKeys } = usePadKeys(app);
  const edge = activeEdge(edges, target);
  const box = app.mapBox;
  const clipped =
    box &&
    w.isVisible &&
    vertices(w).some((p) => {
      const { x, y } = project(p, app.rect);
      return x < box.x || y < box.y || x > box.x + box.w || y > box.y + box.h;
    });
  const showFull = app.mapClose && !clipped;
  const bend = mode === "Warp" && w.kind !== "sphere";
  const edgeGrip = w.kind === "sphere" && w.apexShapeGeometry.circleEdgesMode;
  const point = bend
    ? (edge?.position ?? mix(w.points[side], w.points[(side + 1) % 4]))
    : corner === 4
      ? center(w)
      : edgeGrip
        ? mix(w.points[corner], w.points[(corner + 1) % 4])
        : w.points[corner];
  const masked = slot.maskWarpIDs.includes(w.warpID);
  const currentMask = masked ? (slot.maskInverse ? "Cutout" : "Inside") : "Off";
  const names = edgeGrip
    ? [...sides.map((s) => s + " edge"), "Surface"]
    : corners;
  useEffect(() => {
    selected.current?.scrollIntoView({ block: "nearest", inline: "nearest" });
  }, [w.warpID, app.panel]);
  useEffect(
    () => () => {
      if (drag.current) app.end();
    },
    [app],
  );

  // The finger can land anywhere. Always resolve from the initial geometry,
  // so a snap or a rejected self-intersection never accumulates drift.
  function move(original: Warp, delta: Point, edgeId: string, exact = false) {
    if (original.warpID !== app.selected.warpID || !w.isVisible) return;
    let v = structuredClone(original);
    const change = pt(delta.x / app.rect.w, delta.y / app.rect.h);
    const place = (p: Point) => {
      const q = add(p, change);
      return !exact && app.snapping
        ? snap(
            q,
            app.warps.filter((t) => t !== w),
            app.zoom,
            app.doc.mapping.canvasRect,
          ).p
        : q;
    };
    if (bend) {
      const list = v.apexShapeGeometry.edgePoints;
      let node = list.find((e) => e.id === edgeId && e.side === side);
      if (!node) {
        node = {
          id: edgeId,
          side,
          curve: 0.65,
          position: mix(v.points[side], v.points[(side + 1) % 4]),
        };
        list.push(node);
      }
      node.position = place(node.position);
    } else if (corner === 4) {
      v = transform(
        v,
        app.aspect,
        0,
        1,
        bounded(vertices(v), change, { x: -1.5, y: -1.5, w: 4, h: 4 }),
      );
    } else if (edgeGrip) {
      for (const i of [corner, (corner + 1) % 4])
        v.points[i] = add(v.points[i], change);
    } else v.points[corner] = place(v.points[corner]);
    if (valid(v))
      app.edit(
        bend ? "Bend edge" : corner === 4 ? "Move surface" : "Move pin",
        () => Object.assign(w, v),
      );
  }
  function finish(id: number) {
    if (drag.current?.id !== id) return;
    drag.current = null;
    setCursor(null);
    app.end();
  }
  const menu =
    app.panel === "Surface" ? actions : app.panel === "Forge" ? shapes : null;
  const title = bend ? sides[side] + " edge" : names[corner];
  const history = app.padHistory && (
    <span
      className={menu || detail || picker ? "mapStatus" : "padHint mapStatus"}
      role="status"
    >
      {app.padHistory}
    </span>
  );
  return (
    <div className="focusLayout mapLayout">
      <div className="focusScreen">
        <div className="mapImage" />
        <div className="focusActions">
          <History app={app} />
          <button className="focusFit" onClick={() => app.fitPad(!showFull)}>
            {showFull ? <Scan /> : <Maximize />}
            {showFull ? "Full frame" : "Fit surfaces"}
          </button>
          <button
            aria-label="Hide HUD"
            onClick={() => {
              app.black = true;
              app.refresh();
            }}
          >
            <Expand />
          </button>
        </div>
      </div>
      <div className="focusControls mapControls">
        <div className="mapStrip">
          <div className="mapFaces" role="group" aria-label="Surfaces">
            {app.warps.map((v, i) => {
              const path = outline(v);
              const xs = path.map((p) => p.x),
                ys = path.map((p) => p.y);
              const x = Math.min(...xs),
                y = Math.min(...ys);
              const label = surfaceName(v, i);
              return (
                <button
                  key={v.warpID}
                  ref={v === w ? selected : null}
                  aria-pressed={v === w}
                  onClick={() => {
                    select(v);
                    pick("");
                    app.open("");
                  }}
                >
                  {v.isVisible ? (
                    <svg
                      aria-hidden="true"
                      viewBox={[
                        x,
                        y,
                        Math.max(...xs) - x,
                        Math.max(...ys) - y,
                      ].join(" ")}
                    >
                      <polygon
                        fill="currentColor"
                        points={path.map((p) => p.x + "," + p.y).join(" ")}
                      />
                    </svg>
                  ) : (
                    <EyeOff />
                  )}
                  {label}
                </button>
              );
            })}
          </div>
          <button
            aria-label="Add surface"
            onClick={() => {
              pick("");
              app.open("Forge");
            }}
          >
            <Plus />
          </button>
        </div>
        {menu || detail ? (
          <section className="mapMenu">
            <div>
              <strong>
                {detail
                  ? app.panel
                  : app.panel === "Forge"
                    ? "Add surface"
                    : "Surface tools"}
              </strong>
              {history}
              <button aria-label="Close tools" onClick={() => app.open("")}>
                <X />
              </button>
            </div>
            {detail ? (
              <div className="mapDetail">{detail}</div>
            ) : (
              <div className="mapItems">
                {menu?.map(([name, run, icon]) => (
                  <button
                    key={name}
                    className={name === "Delete" ? "danger" : ""}
                    onClick={run}
                  >
                    {icon}
                    {name}
                  </button>
                ))}
              </div>
            )}
          </section>
        ) : (
          <>
            <div className="mapField">
              <div className="axisChoices">
                {modes.map((m) => (
                  <button
                    key={m}
                    disabled={
                      (m === "Warp" && w.kind === "sphere") ||
                      (m === "Mask" && !app.preferences.enableMaskMode)
                    }
                    aria-pressed={mode === m}
                    onClick={() => {
                      pick("");
                      choose({
                        ...target,
                        mode: m,
                        corner: m === "Mask" ? 4 : corner,
                      });
                    }}
                  >
                    {m}
                  </button>
                ))}
                <button
                  aria-label="More surface tools"
                  onClick={() => {
                    pick("");
                    app.open("Surface");
                  }}
                >
                  <Ellipsis />
                </button>
              </div>
              {mode === "Mask" ? (
                <div className="maskRow">
                  <span title={slot.name}>
                    {slot.name}
                    {slot.maskWarpIDs.length > 1
                      ? " · " + slot.maskWarpIDs.length + " faces"
                      : ""}
                  </span>
                  {["Off", "Inside", "Cutout"].map((name, i) => (
                    <button
                      key={name}
                      aria-pressed={currentMask === name}
                      onClick={() => {
                        if (currentMask === name) return;
                        app.edit("Mask · " + name, () => {
                          slot.maskWarpIDs = slot.maskWarpIDs.filter(
                            (id) => id !== w.warpID,
                          );
                          if (i) {
                            slot.maskWarpIDs.push(w.warpID);
                            slot.maskInverse = i === 2;
                          }
                        });
                      }}
                    >
                      {name}
                    </button>
                  ))}
                </div>
              ) : (
                <div className="mapRead">
                  <button
                    aria-expanded={!!picker}
                    onClick={() => pick(picker ? "" : "target")}
                  >
                    <Move />
                    {title}
                    <ChevronDown />
                  </button>
                  {picker && history ? (
                    history
                  ) : (
                    <output>
                      X {Math.round(point.x * app.output.x)}　Y{" "}
                      {Math.round(point.y * app.output.y)} px
                    </output>
                  )}
                </div>
              )}
              {picker ? (
                <div className="mapTargets">
                  {(bend ? sides : names).map((name, i) => (
                    <button
                      key={name}
                      aria-pressed={i === (bend ? side : corner)}
                      onClick={() => {
                        choose(
                          bend
                            ? { ...target, side: i, edge: undefined }
                            : { ...target, corner: i },
                        );
                        pick("");
                      }}
                    >
                      {name}
                    </button>
                  ))}
                </div>
              ) : (
                <div
                  className={"xyPlane mapPlane " + mode}
                  tabIndex={0}
                  role="group"
                  aria-label={title + " trackpad"}
                  aria-disabled={!w.isVisible}
                  onPointerDown={(e) => {
                    if (
                      !e.isPrimary ||
                      drag.current ||
                      !w.isVisible ||
                      e.button !== 0
                    )
                      return;
                    e.currentTarget.setPointerCapture(e.pointerId);
                    drag.current = {
                      id: e.pointerId,
                      start: position(e, app.frame),
                      original: structuredClone(w),
                      edgeId: edge?.id ?? crypto.randomUUID(),
                    };
                    app.begin();
                  }}
                  onPointerMove={(e) => {
                    const d = drag.current;
                    if (!d || e.pointerId !== d.id) return;
                    const delta = sub(position(e, app.frame), d.start);
                    if (!delta.x && !delta.y && !cursor) return;
                    setCursor(position(e, e.currentTarget));
                    move(
                      d.original,
                      fine ? pt(delta.x / 10, delta.y / 10) : delta,
                      d.edgeId,
                      fine,
                    );
                  }}
                  onPointerUp={(e) => finish(e.pointerId)}
                  onPointerCancel={(e) => finish(e.pointerId)}
                  onLostPointerCapture={(e) => finish(e.pointerId)}
                  onKeyDown={(e) => {
                    const d = (
                      {
                        ArrowUp: pt(0, -1),
                        ArrowDown: pt(0, 1),
                        ArrowLeft: pt(-1, 0),
                        ArrowRight: pt(1, 0),
                      } as Record<string, Point>
                    )[e.key];
                    if (
                      drag.current ||
                      e.metaKey ||
                      e.altKey ||
                      e.ctrlKey ||
                      !d ||
                      !w.isVisible
                    )
                      return;
                    e.preventDefault();
                    beginKeys();
                    move(
                      w,
                      pt(
                        (d.x * app.rect.w) / app.output.x,
                        (d.y * app.rect.h) / app.output.y,
                      ),
                      edge?.id ?? crypto.randomUUID(),
                      true,
                    );
                  }}
                  onBlur={finishKeys}
                >
                  <div
                    className="crossAxis"
                    style={{
                      left: cursor?.x ?? "50%",
                      top: cursor?.y ?? "50%",
                    }}
                  >
                    <span />
                  </div>
                  {history ||
                    (!cursor && (
                      <span className="padHint">
                        {!w.isVisible
                          ? "Hidden · Show in Layers"
                          : bend
                            ? "Drag to bend"
                            : mode === "Mask"
                              ? masked
                                ? "Move masked surface"
                                : "Move surface"
                              : corner === 4
                                ? "Drag to move"
                                : "Drag to adjust"}
                      </span>
                    ))}
                </div>
              )}
            </div>
            <div className="mapSwitches">
              <button
                aria-pressed={app.snapping}
                onClick={() => {
                  app.snapping = !app.snapping;
                  app.refresh();
                }}
              >
                <Magnet />
                Snap
              </button>
              {bend && edge && (
                <button onClick={() => app.open("Bend")}>Curve</button>
              )}
              <button aria-pressed={fine} onClick={() => precision(!fine)}>
                <Crosshair />
                Precision {fine ? "10:1" : ""}
              </button>
            </div>
          </>
        )}
      </div>
    </div>
  );
}
