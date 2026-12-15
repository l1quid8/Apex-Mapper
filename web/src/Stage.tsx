import { useRef, useState, useEffect, type PointerEvent } from "react";
import {
  ArrowUp,
  ArrowDown,
  Box,
  Boxes,
  Circle,
  Copy,
  Crosshair,
  Eye,
  EyeOff,
  FlipHorizontal,
  Layers,
  Magnet,
  Maximize,
  Pin,
  Plus,
  Radius,
  RotateCw,
  Square,
  Trash2,
  Type,
  VectorSquare,
  PenTool,
  Image as Photo,
} from "lucide-react";
import {
  add,
  bounded,
  center,
  clamp,
  dist,
  inside,
  local,
  mix,
  mul,
  nodes,
  outline,
  project,
  pt,
  snap,
  sub,
  template,
  transform,
  valid,
  vertices,
  type Edge,
  type Point,
  type Warp,
} from "./geometry";
import { MapPad, initialTarget, activeEdge } from "./MapPad";
import { removeWarp } from "./document";
import { Halo, Pod, position, Ticks, nudge, type Props } from "./controls";
type Drag = {
  origin: Point;
  old: Warp;
  kind: string;
  index: number;
  moved: boolean;
  offset: Point;
  timeout: number;
  press: boolean;
};
const nearest = (p: Point, a: Point, b: Point) => {
  const v = sub(b, a),
    t = sub(p, a);
  return mix(
    a,
    b,
    clamp((v.x * t.x + v.y * t.y) / (v.x * v.x + v.y * v.y || 1)),
  );
};
function miniBox(w: Warp) {
  const all = outline(w),
    xs = all.map((a) => a.x * 100),
    ys = all.map((a) => a.y * 100);
  const x = Math.min(...xs),
    y = Math.min(...ys);
  return [x, y, Math.max(...xs) - x, Math.max(...ys) - y].join(" ");
}
export function Stage({ app }: Props) {
  const [targetPad, choose] = useState(initialTarget);
  const [anchor, at] = useState(pt(0, 0)),
    [side, setSide] = useState(0),
    [edgeID, setEdge] = useState(""),
    [handles, setHandles] = useState(!app.mapPad),
    [dragging, show] = useState(""),
    [guide, setGuide] = useState<ReturnType<typeof snap> | null>(null);
  const drag = useRef<Drag | null>(null),
    fingers = useRef(new Map<number, Point>()),
    pair = useRef<{
      a: Point;
      b: Point;
      z: number;
      offset: Point;
      on: boolean;
    } | null>(null),
    last = useRef({ t: -Infinity, p: pt(0, 0) }),
    layer = useRef(-1);
  useEffect(
    () => () => {
      if (drag.current) clearTimeout(drag.current.timeout);
    },
    [],
  );
  const w = app.selected,
    r = app.rect,
    g = w.apexShapeGeometry,
    edges = g.edgePoints,
    edge = app.mapPad
      ? activeEdge(edges, targetPad)
      : (edges.find((e) => e.id === edgeID) ?? edges.at(-1));
  const px = (p: Point) => project(p, r),
    uv = (p: Point) => local(p, r);
  const pins = w.points.map((p, i) =>
    px(
      w.kind === "sphere" && g.circleEdgesMode
        ? mix(p, w.points[(i + 1) % 4])
        : p,
    ),
  );
  const sides = w.points.map((p, i) => mix(p, w.points[(i + 1) % 4]));
  const xs = w.points.map((p) => px(p).x),
    ys = w.points.map((p) => px(p).y);
  const viewport = app.mapPad ? app.mapBox : null;
  const right = viewport ? viewport.x + viewport.w : app.frame.clientWidth;
  const bottom = viewport ? viewport.y + viewport.h : app.frame.clientHeight;
  const tools = [0, 1].map((i) =>
    pt(
      clamp(Math.max(...xs) + 38, (viewport?.x ?? 0) + 26, right - 26),
      clamp(
        i ? Math.max(...ys) + 14 : Math.min(...ys) - 14,
        (viewport?.y ?? 0) + 26,
        bottom - 26,
      ),
    ),
  );
  const clip = viewport
    ? `inset(${viewport.y}px ${app.frame.clientWidth - right}px ${app.frame.clientHeight - bottom}px ${viewport.x}px)`
    : undefined;
  const select = (v: Warp) => {
    if (app.mapPad) {
      choose({
        ...initialTarget,
        mode: targetPad.mode === "Mask" ? "Mask" : "Position",
      });
      app.schedule();
    }
    app.warps.forEach((t) => (t.isSelected = t === v));
    app.refresh();
  };
  // Every surface create path (Forge, templates, Duplicate) ends here.
  const addShapes = (list: Warp[]) => {
    if (!app.requestShapeCapacity(list.length)) return;
    app.edit("Added " + list[0].kind, () => {
      app.warps.push(...list);
      select(list.at(-1)!);
      if (app.slot.selectedWarpIDs.length || app.slot.apexExplicitSelection)
        app.slot.selectedWarpIDs.push(...list.map((v) => v.warpID));
      app.open("");
      if (app.mapPad) app.fitPad();
    });
  };
  const duplicate = () => {
    let v = transform(
      w,
      app.aspect,
      0,
      1,
      bounded(vertices(w), pt(0.05, 0.05), app.doc.mapping.canvasRect),
    );
    if (dist(center(w), center(v)) < 0.001)
      v = transform(w, app.aspect, 0, 0.9);
    v.warpID = crypto.randomUUID();
    if (app.mapPad) delete v.apexFaceName;
    v.apexShapeGeometry.edgePoints.forEach((e) => (e.id = crypto.randomUUID()));
    addShapes([v]);
  };
  function insert(i: number, p: Point, curve: number) {
    const e = { side: i, position: p, id: crypto.randomUUID(), curve };
    const ns = nodes(w, i);
    if (ns.some((n) => dist(n.p, p) < 0.00001)) {
      const widest = ns
        .slice(1)
        .map((n, k) => ({ p: mix(n.p, ns[k].p), d: dist(n.p, ns[k].p) }))
        .sort((a, b) => b.d - a.d)[0];
      e.position = p = widest.p;
    }
    const seg = ns
      .slice(0, -1)
      .map((n, j) => ({ j, d: dist(p, nearest(p, n.p, ns[j + 1].p)) }))
      .sort((a, b) => a.d - b.d)[0].j;
    const before = edges.indexOf(ns[seg + 1].edge);
    app.edit(curve ? "Bend" : "Add point", () =>
      edges.splice(before < 0 ? edges.length : before, 0, e),
    );
    if (app.mapPad)
      choose({ ...initialTarget, mode: "Warp", side: i, edge: e.id });
    setEdge(e.id);
    setSide(i);
    return edges.indexOf(e);
  }
  function remove(e: Edge) {
    app.edit("Delete point", () => edges.splice(edges.indexOf(e), 1));
    app.open("");
  }
  function apply(v: Warp, kind: string) {
    if (valid(v)) app.edit(kind, () => Object.assign(app.selected, v));
  }
  function start(e: PointerEvent<SVGSVGElement>) {
    if (e.button === 2 || (app.mapPad && !e.isPrimary && !fingers.current.size))
      return;
    const p = position(e, app.frame),
      map = fingers.current;
    e.currentTarget.setPointerCapture(e.pointerId);
    map.set(e.pointerId, p);
    if (map.size === 2) {
      if (drag.current) {
        clearTimeout(drag.current.timeout);
        drag.current.old = structuredClone(app.selected);
      }
      const [a, b] = [...map.values()];
      pair.current = {
        a,
        b,
        z: app.zoom,
        offset: app.offset,
        on:
          inside(uv(a), outline(app.selected)) &&
          inside(uv(b), outline(app.selected)),
      };
      return;
    }
    if (map.size !== 1) return;
    const d: Drag = (drag.current = {
      origin: p,
      old: structuredClone(w),
      kind: "empty",
      index: -1,
      offset: app.offset,
      moved: false,
      timeout: 0,
      press: false,
    });
    app.begin();
    if (app.panel === "Precision") {
      d.kind = "precision";
      return;
    }
    if (app.panel && app.panel !== "Layers") {
      app.open("");
      d.kind = "dismiss";
      return;
    }
    if (e.button === 1 || e.shiftKey || e.currentTarget.closest(".space")) {
      d.kind = "pan";
      return;
    }
    if (w.isVisible) {
      for (let s = 0; s < 4; s++)
        for (const n of nodes(w, s))
          if (n.edge) {
            for (const [key, a] of [
              ["inHandleOffset", n.incoming],
              ["outHandleOffset", n.outgoing],
              ["point", n.p],
            ] as const)
              if (a && dist(p, px(a)) < 22) {
                // Short tangents share a touch target with their bend point.
                if (
                  app.mapPad &&
                  key !== "point" &&
                  dist(p, px(n.p)) <= dist(p, px(a))
                )
                  continue;
                d.kind = key;
                d.index = edges.indexOf(n.edge);
                setEdge(n.edge.id);
                if (app.mapPad)
                  choose({
                    ...initialTarget,
                    mode: "Warp",
                    side: s,
                    edge: n.edge.id,
                  });
                return;
              }
          }
      if (handles) {
        d.index = tools.findIndex((a) => dist(a, p) < 22);
        if (d.index >= 0) {
          d.kind = d.index ? "scale" : "rotate";
          return;
        }
      }
      d.index = pins.findIndex(
        (a) =>
          dist(a, p) <
          Math.max(22, app.preferences.deviceMappingStyle.pinSize / 2),
      );
      if (d.index >= 0) {
        d.kind = "corner";
        if (app.mapPad) choose({ ...initialTarget, corner: d.index });
        return;
      }
    }
    const targets = [
      w,
      ...[...app.warps].reverse().filter((v) => v !== w),
    ].filter((v) => v.isVisible);
    for (const v of targets) {
      const i =
        v.kind === "sphere"
          ? -1
          : v.points.findIndex((a, j) => {
              const b = v.points[(j + 1) % 4],
                q = nearest(p, px(a), px(b));
              return (
                dist(p, q) < 16 &&
                Math.min(dist(p, px(a)), dist(p, px(b))) > 24 &&
                !v.apexShapeGeometry.edgePoints.some((ep) => ep.side === j)
              );
            });
      if (i >= 0 || inside(uv(p), outline(v))) {
        if (v !== w) {
          select(v);
          d.old = structuredClone(v);
          d.kind = "select";
          d.timeout = window.setTimeout(() => {
            if (!d.moved) {
              d.press = true;
              at(p);
              app.open("Surface");
              d.kind = "dismiss";
            }
          }, 450);
          return;
        }
        d.index = i;
        if (app.mapPad)
          choose(
            i >= 0
              ? { ...initialTarget, mode: "Warp", side: i }
              : {
                  ...initialTarget,
                  mode: targetPad.mode === "Mask" ? "Mask" : "Position",
                },
          );
        d.kind = i >= 0 ? "edge" : "body";
        if (i >= 0) {
          setSide(i);
          if (
            e.timeStamp - last.current.t < 420 &&
            dist(p, last.current.p) < 20
          ) {
            insert(
              i,
              uv(nearest(p, px(w.points[i]), px(w.points[(i + 1) % 4]))),
              0,
            );
            d.kind = "dismiss";
            last.current.t = -Infinity;
            return;
          }
        }
        break;
      }
    }
    d.timeout = window.setTimeout(() => {
      if (d.moved || drag.current !== d) return;
      d.press = true;
      at(p);
      if (d.kind === "edge") {
        d.index = insert(d.index, sides[d.index], 0.65);
        d.kind = "point";
        d.old = structuredClone(w);
        d.origin = px(edges[d.index].position);
      } else {
        app.open(d.kind === "empty" ? "Forge" : "Surface");
        d.kind = "dismiss";
      }
    }, 450);
  }
  function move(e: PointerEvent<SVGSVGElement>) {
    const d = drag.current,
      map = fingers.current;
    if (!d || !map.has(e.pointerId)) return;
    const p = position(e, app.frame),
      delta = sub(p, d.origin),
      v = structuredClone(d.old),
      i = d.index;
    map.set(e.pointerId, p);
    const pair0 = pair.current;
    if (pair0 && map.size === 2) {
      const [a, b] = [...map.values()],
        k = dist(a, b) / Math.max(1, dist(pair0.a, pair0.b)),
        angle = (u: Point, v: Point) => Math.atan2(v.y - u.y, v.x - u.x),
        rotation = angle(a, b) - angle(pair0.a, pair0.b);
      if (pair0.on) {
        if (Math.abs(1 - k) > 0.02 || Math.abs(rotation) > 0.035)
          apply(transform(v, app.aspect, rotation, k), "Pinch & twist");
      } else {
        app.zoom = clamp(pair0.z * k, app.mapPad ? Math.min(pair0.z, 1) : 1, 5);
        if (app.mapPad) app.mapClose = false;
        app.offset = add(pair0.offset, sub(mix(a, b), mix(pair0.a, pair0.b)));
        app.layout();
        app.refresh();
      }
      return;
    }
    if (pair0 || (!d.moved && dist(d.origin, p) < 4) || d.kind === "dismiss")
      return;
    d.moved = true;
    clearTimeout(d.timeout);
    const change = pt(delta.x / r.w, delta.y / r.h);
    if (d.kind === "precision") {
      const step = pt(Math.trunc(delta.x / 10), Math.trunc(delta.y / 10));
      if (step.x || step.y) {
        nudge(app, step);
        d.origin = add(d.origin, mul(step, 10));
      }
      return;
    }
    if (d.kind === "empty" || d.kind === "pan") {
      if (d.origin.x < 22 && delta.x > 30) {
        app.pinned = delta.x > 130;
        app.open("Layers");
        return;
      }
      if (app.mapPad) app.mapClose = false;
      app.offset = add(d.offset, delta);
      app.layout();
      app.refresh();
      return;
    }
    const origin = px(center(v));
    show(d.kind + "  " + uv(p).x.toFixed(3) + "  " + uv(p).y.toFixed(3));
    if (["scale", "rotate"].includes(d.kind)) {
      const a = sub(p, origin),
        b = sub(d.origin, origin);
      apply(
        transform(
          v,
          app.aspect,
          d.kind === "rotate" ? Math.atan2(a.y, a.x) - Math.atan2(b.y, b.x) : 0,
          d.kind === "scale"
            ? dist(p, origin) / Math.max(1, dist(d.origin, origin))
            : 1,
        ),
        d.kind,
      );
      return;
    }
    if (d.kind === "body" || d.kind === "select") {
      apply(
        transform(
          v,
          app.aspect,
          0,
          1,
          bounded(vertices(v), change, { x: -1.5, y: -1.5, w: 4, h: 4 }),
        ),
        "Move shape",
      );
      return;
    }
    if (
      d.kind === "edge" ||
      (d.kind === "corner" &&
        v.kind === "sphere" &&
        v.apexShapeGeometry.circleEdgesMode)
    ) {
      for (const j of [i, (i + 1) % 4]) v.points[j] = add(v.points[j], change);
    } else if (d.kind === "point" || d.kind === "corner") {
      const q = add(
        d.kind === "corner"
          ? v.points[i]
          : v.apexShapeGeometry.edgePoints[i].position,
        change,
      );
      const target = app.snapping
        ? snap(
            q,
            app.warps.filter((t) => t.warpID !== v.warpID),
            app.zoom,
            app.doc.mapping.canvasRect,
          )
        : null;
      setGuide(target);
      if (d.kind === "point")
        v.apexShapeGeometry.edgePoints[i].position = target?.p ?? q;
      else v.points[i] = target?.p ?? q;
    } else {
      const ep = v.apexShapeGeometry.edgePoints[i],
        offset = sub(uv(p), ep.position);
      ep.inHandleOffset = mul(offset, d.kind === "inHandleOffset" ? 1 : -1);
      ep.outHandleOffset = mul(ep.inHandleOffset, -1);
      const ns = nodes(v, ep.side),
        j = ns.findIndex((n) => n.edge === ep);
      ep.curve = clamp(
        dist(ep.position, uv(p)) / (0.36 * dist(ns[j - 1].p, ns[j + 1].p) || 1),
      );
    }
    apply(v, d.kind);
  }
  function finish(e: PointerEvent<SVGSVGElement>) {
    const d = drag.current,
      map = fingers.current;
    map.delete(e.pointerId);
    if (!d) return;
    clearTimeout(d.timeout);
    if (map.size) return;
    const p = position(e, app.frame);
    if (!pair.current && e.type === "pointerup") {
      if (!d.moved && !d.press) {
        at(p);
        if ((!app.mapPad && d.kind === "body") || d.kind === "point")
          app.open(d.kind === "body" ? "Surface" : "Bend");
        if (d.kind === "edge") last.current = { t: e.timeStamp, p };
        if (d.kind === "empty") app.open("");
      } else if (
        !app.mapPad &&
        d.kind === "point" &&
        dist(p, pt(app.frame.clientWidth / 2, app.frame.clientHeight - 60)) <
          40 &&
        edges[d.index]
      )
        remove(edges[d.index]);
    }
    app.end();
    pair.current = null;
    drag.current = null;
    show("");
    setGuide(null);
  }
  const panel = app.panel;
  const buttons: [string, () => void, React.ReactNode?][] = [
    ...((w.kind === "sphere"
      ? [
          [
            w.isSphere ? "Circle" : "Sphere",
            () => app.edit("Sphere", () => (w.isSphere = !w.isSphere)),
            <Circle />,
          ],
          [
            g.circleEdgesMode ? "Corners" : "Edges",
            () =>
              app.edit(
                "Handles",
                () => (g.circleEdgesMode = !g.circleEdgesMode),
              ),
            <Maximize />,
          ],
        ]
      : [
          ["Round", () => app.open("Round"), <Radius />],
          [
            "Bend",
            () => {
              if (app.mapPad) choose({ ...targetPad, mode: "Warp" });
              app.open("Bend");
            },
            <PenTool />,
          ],
          ["Add point", () => app.open("Add point"), <Plus />],
        ]) as [string, () => void, React.ReactNode][]),
    ["Flip / UV", () => app.open("UV"), <FlipHorizontal />],
    ["Duplicate", duplicate, <Copy />],
    ["Precision", () => app.open("Precision"), <Crosshair />],
    [
      "Delete",
      () => {
        if (app.warps.length <= 1) {
          app.toast("Keep one surface");
          return;
        }
        app.edit("Delete surface", () => removeWarp(app.doc, w));
        if (app.mapPad) {
          choose(initialTarget);
          app.fitPad();
        }
        app.open("");
      },
      <Trash2 />,
    ],
  ];
  const shapes: typeof buttons = [
    ...["Square", "Circle", "Text", "Outline", "Cube", "Box"].map(
      (name, i): [string, () => void, React.ReactNode] => [
        name,
        () => addShapes(template(name, app.aspect)),
        [
          <Square />,
          <Circle />,
          <Type />,
          <VectorSquare />,
          <Box />,
          <Boxes />,
        ][i],
      ],
    ),
    ["Wall", () => app.open("Wall"), <Photo />],
  ];
  const target = app.precision === 4 ? center(w) : w.points[app.precision];
  const reOrder = (from: number, to: number) =>
    app.edit("Reorder surfaces", () =>
      app.warps.splice(to, 0, app.warps.splice(from, 1)[0]),
    );
  const detail = ["Bend", "Round", "UV", "Add point"].includes(panel) ? (
    <>
      {panel === "Round" ? (
        <>
          <button
            onClick={() =>
              app.edit(
                "Toggle round",
                () => (w.cornerRadius = w.cornerRadius ? 0 : 0.18),
              )
            }
          >
            Radius {Math.round(w.cornerRadius * 200)}%
          </button>
          <input
            aria-label="Corner radius"
            type="range"
            min={0}
            max={0.5}
            step={0.005}
            value={w.cornerRadius}
            onPointerDown={app.begin}
            onChange={(e) =>
              app.edit("Radius", () => (w.cornerRadius = +e.target.value))
            }
          />
          <div className="row">
            {g.roundedCorners.map((on, i) => (
              <button
                key={i}
                className={on ? "on" : ""}
                onClick={() =>
                  app.edit("Corner", () => {
                    g.roundedCorners[i] = !on;
                    if (!on && w.cornerRadius < 0.01) w.cornerRadius = 0.14;
                  })
                }
              >
                {["TL", "TR", "BR", "BL"][i]}
              </button>
            ))}
          </div>
        </>
      ) : panel === "UV" ? (
        <div className="row">
          <button
            onClick={() =>
              app.edit(
                "Rotate UV",
                () =>
                  (g.uvRotationQuarterTurns =
                    (g.uvRotationQuarterTurns + 1) % 4),
              )
            }
          >
            {90 * g.uvRotationQuarterTurns}° <RotateCw />
          </button>
          {(["uvFlipH", "uvFlipV"] as const).map((k) => (
            <button
              key={k}
              className={g[k] ? "on" : ""}
              onClick={() => app.edit(k, () => (g[k] = !g[k]))}
            >
              Flip {k.at(-1)}
            </button>
          ))}
        </div>
      ) : (
        <>
          <div className="row">
            {["Top", "Right", "Base", "Left"].map((s, i) => (
              <button
                key={i}
                className={
                  (app.mapPad ? targetPad.side : side) === i ? "on" : ""
                }
                onClick={() => {
                  insert(i, sides[i], panel === "Bend" ? 0.65 : 0);
                  app.open("");
                }}
              >
                + {s}
              </button>
            ))}
          </div>
          {edge && (
            <>
              <label>
                Curve {Math.round(edge.curve * 100)}%
                <input
                  type="range"
                  min={0}
                  max={1}
                  step={0.01}
                  value={edge.curve}
                  onPointerDown={app.begin}
                  onChange={(e) =>
                    app.edit("Curve", () => {
                      edge.curve = +e.target.value;
                      delete edge.inHandleOffset;
                      delete edge.outHandleOffset;
                    })
                  }
                />
              </label>
              <button className="danger" onClick={() => remove(edge)}>
                Delete point
              </button>
            </>
          )}
        </>
      )}
    </>
  ) : null;
  return (
    <>
      <svg
        className="drawing"
        style={{ clipPath: clip }}
        onPointerDown={start}
        onPointerMove={move}
        onPointerUp={finish}
        onPointerCancel={finish}
        onContextMenu={(e) => {
          e.preventDefault();
          const a = position(e, app.frame);
          at(a);
          const v = app.hit(a.x, a.y);
          if (v) select(v);
          app.open(v ? "Surface" : "Forge");
        }}
        onWheel={(e) => {
          if (app.mapPad) app.mapClose = false;
          app.zoom = clamp(
            app.zoom * Math.exp(-e.deltaY * 0.002),
            app.mapPad ? Math.min(app.zoom, 1) : 1,
            5,
          );
          app.layout();
          app.refresh();
        }}
      >
        <rect
          x={r.x + 1}
          y={r.y + 1}
          width={Math.max(1, r.w - 2)}
          height={Math.max(1, r.h - 2)}
          stroke="#b8d3f444"
          strokeDasharray="4 7"
          fill="none"
        />
        {app.mapPad &&
          app.warps
            .filter((v) => v !== w && v.isVisible)
            .map((v) => (
              <polygon
                key={v.warpID}
                points={outline(v)
                  .map(px)
                  .map((p) => p.x + "," + p.y)
                  .join(" ")}
                fill="none"
                stroke="#ffffff90"
                strokeWidth="1.5"
              />
            ))}
        {w.isVisible && (
          <>
            <polygon
              points={outline(w)
                .map(px)
                .map((p) => p.x + "," + p.y)
                .join(" ")}
              fill="none"
              stroke="var(--volt)"
              strokeWidth="2"
            />
            {app.mapPad &&
              targetPad.mode === "Warp" &&
              w.kind !== "sphere" &&
              (() => {
                const p = px(edge?.position ?? sides[targetPad.side]);
                return (
                  <circle
                    cx={p.x}
                    cy={p.y}
                    r="13"
                    fill="#00161eaa"
                    stroke="var(--cyan)"
                    strokeWidth="3"
                  />
                );
              })()}
            {pins.map((p, i) => {
              const size = app.preferences.deviceMappingStyle.pinSize / 2;
              return (
                <g key={i} transform={"translate(" + p.x + " " + p.y + ")"}>
                  {app.mapPad &&
                    targetPad.mode !== "Warp" &&
                    targetPad.corner === i && (
                      <circle
                        r={size + 4}
                        fill="none"
                        stroke="var(--cyan)"
                        strokeWidth="3"
                      />
                    )}
                  <circle r={size * 0.78} fill="#06080cce" />
                  <path
                    d={[-1, 1]
                      .flatMap((x) =>
                        [-1, 1].map(
                          (y) =>
                            "M" +
                            x * size +
                            " " +
                            y * size * 0.44 +
                            "V" +
                            y * size +
                            "H" +
                            x * size * 0.44,
                        ),
                      )
                      .join(" ")}
                    stroke="var(--volt)"
                    strokeWidth={2}
                    fill="none"
                  />
                  <circle
                    r={
                      app.warps.some(
                        (t) =>
                          t !== w &&
                          t.isVisible &&
                          vertices(t).some((a) => dist(a, uv(p)) < 0.008),
                      )
                        ? 5
                        : 2
                    }
                    fill="var(--volt)"
                  />
                </g>
              );
            })}
            {w.points.flatMap((_, i) =>
              nodes(w, i)
                .filter((n) => n.edge)
                .map((n) => (
                  <g key={n.edge.id}>
                    {[n.incoming, n.outgoing].map(
                      (h, k) =>
                        h && (
                          <g key={k}>
                            <line
                              x1={px(n.p).x}
                              y1={px(n.p).y}
                              x2={px(h).x}
                              y2={px(h).y}
                              stroke="var(--cyan)"
                            />
                            <circle
                              cx={px(h).x}
                              cy={px(h).y}
                              r="7"
                              fill="var(--cyan)"
                            />
                          </g>
                        ),
                    )}
                    <circle
                      cx={px(n.p).x}
                      cy={px(n.p).y}
                      r={9}
                      stroke="#080a0e"
                      fill="var(--volt)"
                    />
                  </g>
                )),
            )}
            {handles &&
              tools.map((p, i) => (
                <g
                  key={i}
                  transform={"translate(" + (p.x - 12) + " " + (p.y - 12) + ")"}
                  stroke="white"
                >
                  {i ? <Maximize /> : <RotateCw />}
                </g>
              ))}
          </>
        )}
        {guide?.x != null && (
          <line
            x1={px(guide.p).x}
            x2={px(guide.p).x}
            y2="100%"
            stroke="var(--cyan)"
            strokeDasharray="5 4"
          />
        )}
        {guide?.y != null && (
          <line
            y1={px(guide.p).y}
            y2={px(guide.p).y}
            x2="100%"
            stroke="var(--cyan)"
            strokeDasharray="5 4"
          />
        )}
      </svg>
      {dragging && <output className="coordinates glass">{dragging}</output>}
      {!app.mapPad && dragging.startsWith("point") && (
        <div className="trash">
          <Trash2 />
        </div>
      )}
      {!panel && !app.mapPad && (
        <>
          <div className="glass stageRail">
            <button
              title="Layers"
              data-label={app.focus ? "Layers" : undefined}
              style={{ touchAction: "none" }}
              onPointerDown={(e) => {
                e.currentTarget.setPointerCapture(e.pointerId);
                layer.current = e.clientX;
              }}
              onPointerUp={(e) => {
                if (e.clientX - layer.current > 30) {
                  app.pinned = e.clientX - layer.current > 130;
                  app.open("Layers");
                }
              }}
              onClick={() => app.open("Layers")}
            >
              <Layers />
            </button>
            <button
              title="Shape Forge"
              data-label={app.focus ? "Add" : undefined}
              onClick={() => app.open("Forge")}
            >
              <Plus />
            </button>
            <button
              title="Surface tools"
              data-label={app.focus ? "Edit" : undefined}
              onClick={() => app.open("Surface")}
            >
              <PenTool />
            </button>
            <button
              title="Snap"
              data-label={app.focus ? "Snap" : undefined}
              className={app.snapping ? "on" : ""}
              onClick={() => {
                app.snapping = !app.snapping;
                app.refresh();
              }}
            >
              <Magnet />
            </button>
            <button
              title="Rotate and scale handles"
              data-label={app.focus ? "Rotate" : undefined}
              className={handles ? "on" : ""}
              onClick={() => setHandles(!handles)}
            >
              <RotateCw />
            </button>
          </div>
          <button
            title="Quick zoom"
            className="glass zoom"
            onClick={() => {
              app.zoom = app.zoom === 1 ? 2 : 1;
              app.layout();
              app.refresh();
            }}
          >
            {Number(app.zoom.toFixed(1))}×
          </button>
        </>
      )}
      {app.showsMapPad && (
        <MapPad
          detail={detail}
          app={app}
          target={targetPad}
          choose={choose}
          select={select}
          shapes={shapes.filter(([name]) => name !== "Wall")}
          actions={[
            ["Layers", () => app.open("Layers"), <Layers />],
            ["Wall", () => app.open("Wall"), <Photo />],
            [
              handles ? "Hide grips" : "Rotate / scale",
              () => {
                setHandles(!handles);
                app.open("");
              },
              <RotateCw />,
            ],
            ...buttons.filter(([name]) => name !== "Precision"),
          ]}
        />
      )}
      {!app.mapPad && panel === "Forge" && (
        <Halo
          app={app}
          at={
            anchor.x
              ? anchor
              : pt(app.frame.clientWidth / 2, app.frame.clientHeight / 2)
          }
          title="Forge"
          items={shapes}
        />
      )}
      {!app.mapPad && panel === "Surface" && (
        <Halo
          app={app}
          at={anchor.x ? anchor : px(center(w))}
          title="Surface"
          items={buttons}
        />
      )}
      {!app.mapPad && detail && (
        <Pod
          app={app}
          at={add(
            px(center(w)),
            pt(0, px(center(w)).y > app.frame.clientHeight / 2 ? -150 : 150),
          )}
          title={panel}
        >
          {detail}
        </Pod>
      )}
      {panel === "Precision" && (
        <Pod app={app} title="10:1 trackpad" className="precision">
          <div className="row">
            {["TL", "TR", "BR", "BL", "All"].map((s, i) => (
              <button
                key={i}
                className={i === app.precision ? "on" : ""}
                onClick={() => {
                  app.precision = i;
                  app.refresh();
                }}
              >
                {s}
              </button>
            ))}
          </div>
          <code>
            {(target.x * app.output.x).toFixed(1)},{" "}
            {(target.y * app.output.y).toFixed(1)} px · {app.output.x}×
            {app.output.y}
          </code>
          <Ticks app={app} />
        </Pod>
      )}
      {(panel === "Layers" || (app.pinned && !panel)) && (
        <section className="glass layers">
          <div className="row">
            <strong>Surfaces</strong>
            <button
              title="Pin"
              className={app.pinned ? "on" : ""}
              onClick={() => {
                app.pinned = !app.pinned;
                app.refresh();
              }}
            >
              <Pin />
            </button>
            <button
              onClick={() => {
                app.pinned = false;
                app.open("");
              }}
            >
              Done
            </button>
          </div>
          {(app.preferences.invertedLayerOrder
            ? [...app.warps].reverse()
            : app.warps
          ).map((v) => {
            const i = app.warps.indexOf(v);
            return (
              <div className="row" key={v.warpID} data-layer={i}>
                <button
                  className={v === w ? "on" : ""}
                  style={{ touchAction: "none" }}
                  onPointerDown={(e) => {
                    e.currentTarget.setPointerCapture(e.pointerId);
                    layer.current = i;
                  }}
                  onPointerUp={(e) => {
                    const dest = document
                      .elementFromPoint(e.clientX, e.clientY)
                      ?.closest<HTMLElement>("[data-layer]")?.dataset.layer;
                    if (dest != null && +dest !== layer.current) {
                      reOrder(layer.current, +dest);
                      layer.current = -1;
                    }
                  }}
                  onClick={(e) => {
                    if (e.detail && layer.current === -1) return;
                    select(v);
                    if (!app.pinned) app.open("");
                  }}
                >
                  <svg
                    width="46"
                    height="32"
                    viewBox={
                      app.preferences.miniMapThumbnails
                        ? "0 0 100 100"
                        : miniBox(v)
                    }
                  >
                    {(app.preferences.miniMapThumbnails ? app.warps : [v]).map(
                      (t) => (
                        <polygon
                          key={t.warpID}
                          points={outline(t)
                            .map((p) => p.x * 100 + "," + p.y * 100)
                            .join(" ")}
                          fill={v === t ? "currentColor" : "#7897"}
                        />
                      ),
                    )}
                  </svg>
                  {v.kind}
                </button>
                <button
                  title="Visibility"
                  onClick={() =>
                    app.edit("Visibility", () => (v.isVisible = !v.isVisible))
                  }
                >
                  {v.isVisible ? <Eye /> : <EyeOff />}
                </button>
                <button
                  title="Earlier"
                  disabled={!i}
                  onClick={() => reOrder(i, i - 1)}
                >
                  <ArrowUp />
                </button>
                <button
                  title="Later"
                  disabled={i === app.warps.length - 1}
                  onClick={() => reOrder(i, i + 1)}
                >
                  <ArrowDown />
                </button>
              </div>
            );
          })}
        </section>
      )}
    </>
  );
}
