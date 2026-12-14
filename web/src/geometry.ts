export type Point = { x: number; y: number };
export type Rect = Point & { w: number; h: number };
export type Edge = {
  id: string;
  side: number;
  position: Point;
  curve: number;
  inHandleOffset?: Point;
  outHandleOffset?: Point;
};
export type Warp = {
  warpID: string;
  apexFaceName?: string;
  kind: string;
  points: Point[];
  cornerRadius: number;
  isSphere: boolean;
  isVisible: boolean;
  isSelected: boolean;
  text?: string;
  apexShapeGeometry: ReturnType<typeof geometry>;
};
export const geometry = () => ({
  edgePoints: [] as Edge[],
  roundedCorners: [true, true, true, true],
  circleEdgesMode: false,
  uvRotationQuarterTurns: 0,
  uvFlipH: false,
  uvFlipV: false,
});
export const pt = (x: number, y: number) => ({ x, y }),
  add = (a: Point, b: Point) => pt(a.x + b.x, a.y + b.y),
  sub = (a: Point, b: Point) => pt(a.x - b.x, a.y - b.y),
  mul = (a: Point, t: number) => pt(a.x * t, a.y * t);
export const mix = (a: Point, b: Point, t = 0.5) =>
    add(mul(a, 1 - t), mul(b, t)),
  dist = (a: Point, b: Point) => Math.hypot(a.x - b.x, a.y - b.y);
export const clamp = (v: number, l = 0, h = 1) => Math.min(h, Math.max(l, v));
export const center = (w: Warp) => mul(w.points.reduce(add), 0.25);
export const project = (p: Point, r: Rect) =>
    pt(r.x + p.x * r.w, r.y + p.y * r.h),
  local = (p: Point, r: Rect) => pt((p.x - r.x) / r.w, (p.y - r.y) / r.h);
export function fitted(width: number, height: number, aspect: number): Rect {
  const w = Math.min(width, height * aspect),
    h = w / aspect;
  return { x: (width - w) / 2, y: (height - h) / 2, w, h };
}
export const unit = { x: 0, y: 0, w: 1, h: 1 };
export const corners = ({ x, y, w, h }: Rect) => [
  pt(x, y),
  pt(x + w, y),
  pt(x + w, y + h),
  pt(x, y + h),
];
export function warp(points: Point[], kind = "quad"): Warp {
  return {
    warpID: crypto.randomUUID(),
    points: structuredClone(points),
    kind,
    isVisible: true,
    isSelected: false,
    isSphere: false,
    cornerRadius: 0,
    apexShapeGeometry: geometry(),
  };
}
export function template(name: string, aspect: number, height = 0.44) {
  const e = Math.min(height / 2, aspect / Math.sqrt(3)),
    d = (e * Math.sqrt(3)) / 2 / aspect;
  const p = (x: number, y: number) => pt(0.5 + x * d, 0.5 + y * e);
  if (name === "Cube")
    return [
      [p(0, -1), p(1, -0.5), p(0, 0), p(-1, -0.5)],
      [p(-1, -0.5), p(0, 0), p(0, 1), p(-1, 0.5)],
      [p(0, 0), p(1, -0.5), p(1, 0.5), p(0, 1)],
    ].map((face) => warp(face, "cube"));
  if (name === "Box") {
    const [a, b, c, f] = corners({ x: 0.33, y: 0.3, w: 0.34, h: 0.4 });
    return [
      warp([a, b, c, f]),
      warp([pt(0.12, 0.1), a, f, pt(0.12, 0.9)]),
      warp([b, pt(0.88, 0.1), pt(0.88, 0.9), c]),
    ];
  }
  const h = Math.min(0.48, 0.8 * aspect),
    w =
      name === "Text"
        ? 0.55
        : Math.min(name === "Outline" ? 0.44 : 0.8, h / aspect);
  const shape = warp(
    corners({ x: (1 - w) / 2, y: (1 - h) / 2, w, h }),
    name === "Circle"
      ? "sphere"
      : name === "Outline"
        ? "polygon"
        : name.toLowerCase() === "text"
          ? "text"
          : "quad",
  );
  if (name === "Text")
    Object.assign(shape, { text: "APEX", cornerRadius: 0.04 });
  return [shape];
}
export function nodes(w: Warp, side: number) {
  const edges = w.apexShapeGeometry.edgePoints.filter((e) => e.side === side);
  const ps = [
    w.points[side],
    ...edges.map((e) => e.position),
    w.points[(side + 1) % 4],
  ];
  return ps.map((p, i) => {
    const edge = edges[i - 1];
    if (
      !edge ||
      (edge.curve <= 0.005 && !edge.inHandleOffset && !edge.outHandleOffset)
    )
      return { p, edge };
    const tangent = mul(sub(ps[i + 1], ps[i - 1]), 0.36 * edge.curve);
    return {
      p,
      edge,
      incoming: add(p, edge.inHandleOffset ?? mul(tangent, -1)),
      outgoing: add(p, edge.outHandleOffset ?? tangent),
    };
  });
}
export function sideAt(ns: ReturnType<typeof nodes>, t: number) {
  const f = clamp(t) * (ns.length - 1),
    i = Math.min(ns.length - 2, Math.floor(f)),
    s = f - i,
    a = ns[i],
    b = ns[i + 1];
  if (!a.outgoing && !b.incoming) return mix(a.p, b.p, s);
  const c = a.outgoing ?? mix(a.p, b.incoming!, 0.35),
    d = b.incoming ?? mix(b.p, c, 0.35);
  const mid = mix(c, d, s);
  return mix(mix(mix(a.p, c, s), mid, s), mix(mid, mix(d, b.p, s), s), s);
}
const cross = (a: Point, b: Point) => a.x * b.y - a.y * b.x;
// Homogeneous denominator at each corner. WebGL's perspective interpolation
// recovers the inverse projective map without subdividing a straight quad.
export function weights([a, b, c, d]: Point[]) {
  const r = sub(b, c),
    s = sub(d, c),
    t = add(sub(a, b), sub(c, d)),
    det = cross(r, s);
  const g = cross(t, s) / det,
    h = cross(r, t) / det;
  return [1, 1 + g, 1 + g + h, 1 + h];
}
export function surface(w: Warp) {
  const [a, b, c, d] = w.points,
    ns = w.points.map((_, i) => nodes(w, i));
  if (
    !w.apexShapeGeometry.edgePoints.length &&
    !w.apexShapeGeometry.uvRotationQuarterTurns &&
    !w.apexShapeGeometry.uvFlipH &&
    !w.apexShapeGeometry.uvFlipV
  ) {
    const q = weights(w.points);
    return (u: number, v: number) =>
      mul(
        add(add(mul(a, 1 - u - v), mul(b, u * q[1])), mul(d, v * q[3])),
        1 / (1 - u - v + u * q[1] + v * q[3]),
      );
  }
  return (u: number, v: number) =>
    sub(
      add(
        mix(sideAt(ns[0], u), sideAt(ns[2], 1 - u), v),
        mix(sideAt(ns[3], 1 - v), sideAt(ns[1], v), u),
      ),
      mix(mix(a, b, u), mix(d, c, u), v),
    );
}
export function outline(w: Warp) {
  const at = surface(w);
  if (w.kind === "sphere")
    return Array.from({ length: 96 }, (_, i) =>
      at(
        0.5 + 0.5 * Math.cos((i * Math.PI) / 48),
        0.5 + 0.5 * Math.sin((i * Math.PI) / 48),
      ),
    );
  if (!w.cornerRadius)
    return w.points.flatMap((_, i) => {
      const ns = nodes(w, i);
      return ns.length === 2
        ? [w.points[i]]
        : Array.from({ length: 14 * (ns.length - 1) }, (_, k) =>
            sideAt(ns, k / (14 * (ns.length - 1))),
          );
    });
  const uv = corners(unit);
  return uv.flatMap((a, i) => {
    const r = w.apexShapeGeometry.roundedCorners[i] ? w.cornerRadius : 0;
    const o = mix(a, pt(0.5, 0.5), r * 2),
      t = Math.PI * (1 + i / 2);
    return [
      ...Array.from({ length: 10 }, (_, j) =>
        at(
          o.x + r * Math.cos(t + (j * Math.PI) / 18),
          o.y + r * Math.sin(t + (j * Math.PI) / 18),
        ),
      ),
      ...Array.from({ length: 24 }, (_, j) => {
        const p = mix(
          a,
          uv[(i + 1) % 4],
          r +
            ((1 -
              r -
              (w.apexShapeGeometry.roundedCorners[(i + 1) % 4]
                ? w.cornerRadius
                : 0)) *
              j) /
              24,
        );
        return at(p.x, p.y);
      }),
    ];
  });
}
export function inside(p: Point, ps: Point[]) {
  let hit = false;
  ps.forEach((a, i) => {
    const b = ps[(i + 1) % ps.length];
    if (
      a.y > p.y !== b.y > p.y &&
      p.x < ((b.x - a.x) * (p.y - a.y)) / (b.y - a.y) + a.x
    )
      hit = !hit;
  });
  return hit;
}
export function valid(w: Warp) {
  if (
    !vertices(w).every(
      (p) =>
        Number.isFinite(p.x) &&
        Number.isFinite(p.y) &&
        p.x >= -1.5 &&
        p.x <= 2.5 &&
        p.y >= -1.5 &&
        p.y <= 2.5,
    )
  )
    return false;
  const custom = w.apexShapeGeometry.edgePoints.length,
    ps = custom ? outline(w) : w.points;
  if (
    Math.abs(
      ps.reduce((s, a, i) => s + cross(a, ps[(i + 1) % ps.length]), 0),
    ) <= 2e-5
  )
    return false;
  if (custom) return true;
  const signs = ps.map((a, i) =>
    cross(sub(ps[(i + 1) % 4], a), sub(ps[(i + 2) % 4], a)),
  );
  return signs.every((x) => x > 1e-8) || signs.every((x) => x < -1e-8);
}
export const vertices = (w: Warp) => [
  ...w.points,
  ...w.apexShapeGeometry.edgePoints.map((e) => e.position),
];
export function transform(
  w: Warp,
  aspect: number,
  angle = 0,
  scale = 1,
  offset = pt(0, 0),
) {
  const o = center(w),
    cos = Math.cos(angle),
    sin = Math.sin(angle);
  const shortest = Math.min(
    ...w.points.map((a, i) => dist(a, w.points[(i + 1) % 4])),
  );
  const k = scale === 1 ? 1 : clamp(scale, Math.max(0.1, 0.015 / shortest), 8);
  const vector = (p: Point) =>
    mul(
      pt(p.x * cos - (p.y * sin) / aspect, p.x * aspect * sin + p.y * cos),
      k,
    );
  const move = (p: Point) => add(add(o, offset), vector(sub(p, o)));
  const out = structuredClone(w);
  out.points = w.points.map(move);
  for (const e of out.apexShapeGeometry.edgePoints) {
    e.position = move(e.position);
    if (e.inHandleOffset) e.inHandleOffset = vector(e.inHandleOffset);
    if (e.outHandleOffset) e.outHandleOffset = vector(e.outHandleOffset);
  }
  return out;
}
export function bounded(ps: Point[], delta: Point, r = unit) {
  const axis = (key: "x" | "y", size: number) => {
    const vs = ps.map((p) => p[key]);
    return clamp(
      delta[key],
      Math.min(0, r[key] - Math.min(...vs)),
      Math.max(0, r[key] + size - Math.max(...vs)),
    );
  };
  return pt(axis("x", r.w), axis("y", r.h));
}
export function snap(p: Point, others: Warp[], zoom: number, r = unit) {
  const threshold = 0.018 / Math.max(1, zoom);
  const near = others
    .filter((w) => w.isVisible)
    .flatMap(vertices)
    .filter((a) => dist(a, p) < threshold)
    .sort((a, b) => dist(a, p) - dist(b, p))[0];
  if (near) return { p: { ...near }, x: near.x, y: near.y, peer: true };
  const x = [r.x, r.x + r.w / 2, r.x + r.w].find(
    (v) => Math.abs(v - p.x) < threshold,
  );
  const y = [r.y, r.y + r.h / 2, r.y + r.h].find(
    (v) => Math.abs(v - p.y) < threshold,
  );
  return { p: pt(x ?? p.x, y ?? p.y), x, y, peer: false };
}
