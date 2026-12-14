import Foundation
import simd

/// An added contour vertex or cubic Bezier bend control point lying on one of a quad's 4 sides.
/// Side indices follow clockwise quad corner order:
/// `0 = Top (TL -> TR)`, `1 = Right (TR -> BR)`, `2 = Bottom (BR -> BL)`, `3 = Left (BL -> TL)`.
public struct WarpEdgeControlPoint: Identifiable, Equatable, Hashable, Sendable, Codable {
    public var id: String
    public var side: Int
    public var position: NormalizedPoint
    /// Curve tension in `[0, 1]`. `0` produces a sharp vertex (`Add Point`), `> 0` produces a smooth cubic Bezier arch (`Bend`).
    public var curve: Double
    /// Optional user-dragged incoming tangent offset relative to `position`.
    public var inHandleOffset: NormalizedPoint?
    /// Optional user-dragged outgoing tangent offset relative to `position`.
    public var outHandleOffset: NormalizedPoint?

    public init(
        id: String = UUID().uuidString,
        side: Int,
        position: NormalizedPoint,
        curve: Double = 0.0,
        inHandleOffset: NormalizedPoint? = nil,
        outHandleOffset: NormalizedPoint? = nil
    ) {
        self.id = id
        self.side = min(max(side, 0), 3)
        self.position = position
        self.curve = SlotAdjustParams.clamp(curve, 0.0...1.0)
        self.inHandleOffset = inHandleOffset
        self.outHandleOffset = outHandleOffset
    }

    public var isCurved: Bool {
        curve > 0.005 || inHandleOffset != nil || outHandleOffset != nil
    }

    /// Resolves absolute incoming and outgoing cubic Bezier tangent handles for this point given its neighboring anchors.
    public func resolvedHandles(
        prev: NormalizedPoint,
        next: NormalizedPoint
    ) -> (inHandle: NormalizedPoint, outHandle: NormalizedPoint) {
        let dx = next.x - prev.x
        let dy = next.y - prev.y
        let scale = 0.36 * SlotAdjustParams.clamp(curve, 0.0...1.0)
        let defaultIn = NormalizedPoint(x: position.x - dx * scale, y: position.y - dy * scale)
        let defaultOut = NormalizedPoint(x: position.x + dx * scale, y: position.y + dy * scale)

        let inPt = inHandleOffset.map { NormalizedPoint(x: position.x + $0.x, y: position.y + $0.y) } ?? defaultIn
        let outPt = outHandleOffset.map { NormalizedPoint(x: position.x + $0.x, y: position.y + $0.y) } ?? defaultOut
        return (inPt, outPt)
    }
}

/// Extended granular shape geometry persisted cleanly inside `WarpView.extraFields["apexShapeGeometry"]`.
public struct WarpShapeGeometry: Equatable, Hashable, Sendable, Codable {
    public var edgePoints: [WarpEdgeControlPoint]
    /// Per-corner rounded mask `[TL, TR, BR, BL]` matching Lazy Lighting's 2x2 Rounded corner selector.
    public var roundedCorners: [Bool]
    /// For `.sphere` circles: `true` puts the 4 handles at N/E/S/W of the ellipse instead of bounding corners.
    public var circleEdgesMode: Bool
    /// Quarter-turn UV rotation (`0...3`) for `Flip -> Rotate`.
    public var uvRotationQuarterTurns: Int
    /// Horizontal UV flip (`Flip -> Flip H`).
    public var uvFlipH: Bool
    /// Vertical UV flip (`Flip -> Flip V`).
    public var uvFlipV: Bool

    public static let `default` = WarpShapeGeometry()

    public init(
        edgePoints: [WarpEdgeControlPoint] = [],
        roundedCorners: [Bool] = [true, true, true, true],
        circleEdgesMode: Bool = false,
        uvRotationQuarterTurns: Int = 0,
        uvFlipH: Bool = false,
        uvFlipV: Bool = false
    ) {
        self.edgePoints = edgePoints
        self.roundedCorners = roundedCorners.count == 4 ? roundedCorners : [true, true, true, true]
        self.circleEdgesMode = circleEdgesMode
        self.uvRotationQuarterTurns = ((uvRotationQuarterTurns % 4) + 4) % 4
        self.uvFlipH = uvFlipH
        self.uvFlipV = uvFlipV
    }

    public var hasCustomContour: Bool {
        !edgePoints.isEmpty
    }

    public var hasUVTransform: Bool {
        (uvRotationQuarterTurns % 4) != 0 || uvFlipH || uvFlipV
    }

    public var hasPartialRoundedCorners: Bool {
        roundedCorners.count == 4 && roundedCorners.contains(false)
    }

    public var isIdentity: Bool {
        edgePoints.isEmpty
            && !hasPartialRoundedCorners
            && !circleEdgesMode
            && !hasUVTransform
    }

    public func points(onSide side: Int) -> [WarpEdgeControlPoint] {
        edgePoints.filter { $0.side == side }
    }
}

public extension WarpView {
    private static let shapeGeometryKey = "apexShapeGeometry"

    /// Granular shape geometry (Add Point vertices, Bend curves/handles, per-corner Rounded mask, Flip/Rotate UV state).
    var shapeGeometry: WarpShapeGeometry {
        get {
            guard let raw = extraFields[Self.shapeGeometryKey],
                  let data = try? JSONEncoder().encode(raw),
                  let decoded = try? JSONDecoder().decode(WarpShapeGeometry.self, from: data) else {
                return .default
            }
            return decoded
        }
        set {
            if newValue.isIdentity {
                extraFields.removeValue(forKey: Self.shapeGeometryKey)
            } else if let data = try? JSONEncoder().encode(newValue),
                      let json = try? JSONDecoder().decode(JSONValue.self, from: data) {
                extraFields[Self.shapeGeometryKey] = json
            }
        }
    }

    /// True when the Metal renderer should use the subdivided Coons-patch mesh pipeline instead of a flat 4-corner homography.
    var needsMeshWarp: Bool {
        let g = shapeGeometry
        return g.hasCustomContour || g.hasUVTransform
    }
}

/// GPU-ready vertex emitted by `WarpMeshBuilder` for curved / multi-point shapes.
public struct WarpMeshVertex: Equatable, Sendable {
    public var position: SIMD2<Float>
    public var uv: SIMD2<Float>
    /// x = distance to the shape's outline in bounding-box units (drives border glow),
    /// y = 1 for planar cutout vertices, 0 for Coons/quad vertices whose glow and corner
    /// rounding come straight from `uv`. Layout matches `MeshWarpVertexIn` in ApexShaders.metal.
    public var shape: SIMD2<Float>

    public init(position: SIMD2<Float>, uv: SIMD2<Float>, shape: SIMD2<Float> = .zero) {
        self.position = position
        self.uv = uv
        self.shape = shape
    }
}

/// Midpoint candidate along a contour segment used for rendering `[+]` insertion buttons in `Add Point` and `Bend` modes.
public struct WarpSegmentMidpoint: Identifiable, Equatable, Sendable {
    public let id: String
    public let side: Int
    public let insertIndex: Int
    public let position: NormalizedPoint
    public let isCurvedSegment: Bool

    public init(side: Int, insertIndex: Int, position: NormalizedPoint, isCurvedSegment: Bool) {
        self.id = "seg-\(side)-\(insertIndex)"
        self.side = side
        self.insertIndex = insertIndex
        self.position = position
        self.isCurvedSegment = isCurvedSegment
    }
}

/// Pure-math Coons-patch & piecewise cubic Bezier builder shared by the Map editor, thumbnails, hit-testing, and Metal renderer.
public enum WarpMeshBuilder {

    // MARK: - Cubic Bezier Evaluation

    public static func evalCubic(
        p0: NormalizedPoint,
        p1: NormalizedPoint,
        p2: NormalizedPoint,
        p3: NormalizedPoint,
        t: Double
    ) -> NormalizedPoint {
        let u = 1.0 - t
        let u2 = u * u
        let t2 = t * t
        let w0 = u2 * u
        let w1 = 3.0 * u2 * t
        let w2 = 3.0 * u * t2
        let w3 = t2 * t
        return NormalizedPoint(
            x: w0 * p0.x + w1 * p1.x + w2 * p2.x + w3 * p3.x,
            y: w0 * p0.y + w1 * p1.y + w2 * p2.y + w3 * p3.y
        )
    }

    private struct SideNode {
        let position: NormalizedPoint
        let edgePoint: WarpEdgeControlPoint?
    }

    private static func sideNodes(
        side: Int,
        corners: [NormalizedPoint],
        geometry: WarpShapeGeometry
    ) -> [SideNode] {
        guard corners.count == 4 else { return [] }
        let s = ((side % 4) + 4) % 4
        let startCorner = corners[s]
        let endCorner = corners[(s + 1) % 4]
        var nodes: [SideNode] = [SideNode(position: startCorner, edgePoint: nil)]
        for ep in geometry.points(onSide: s) {
            nodes.append(SideNode(position: ep.position, edgePoint: ep))
        }
        nodes.append(SideNode(position: endCorner, edgePoint: nil))
        return nodes
    }

    private static func segmentControlPoints(
        nodes: [SideNode],
        segmentIndex: Int
    ) -> (p0: NormalizedPoint, p1: NormalizedPoint, p2: NormalizedPoint, p3: NormalizedPoint, isCurved: Bool) {
        let a = nodes[segmentIndex]
        let b = nodes[segmentIndex + 1]
        let p0 = a.position
        let p3 = b.position

        var outA: NormalizedPoint?
        if let epA = a.edgePoint, epA.isCurved {
            let prevPos = nodes[max(segmentIndex - 1, 0)].position
            let nextPos = b.position
            outA = epA.resolvedHandles(prev: prevPos, next: nextPos).outHandle
        }

        var inB: NormalizedPoint?
        if let epB = b.edgePoint, epB.isCurved {
            let prevPos = a.position
            let nextPos = nodes[min(segmentIndex + 2, nodes.count - 1)].position
            inB = epB.resolvedHandles(prev: prevPos, next: nextPos).inHandle
        }

        switch (outA, inB) {
        case let (h1?, h2?):
            return (p0, h1, h2, p3, true)
        case let (h1?, nil):
            let h2 = NormalizedPoint(x: p3.x + (h1.x - p3.x) * 0.35, y: p3.y + (h1.y - p3.y) * 0.35)
            return (p0, h1, h2, p3, true)
        case let (nil, h2?):
            let h1 = NormalizedPoint(x: p0.x + (h2.x - p0.x) * 0.35, y: p0.y + (h2.y - p0.y) * 0.35)
            return (p0, h1, h2, p3, true)
        case (nil, nil):
            let h1 = NormalizedPoint(x: p0.x + (p3.x - p0.x) / 3.0, y: p0.y + (p3.y - p0.y) / 3.0)
            let h2 = NormalizedPoint(x: p0.x + (p3.x - p0.x) * 2.0 / 3.0, y: p0.y + (p3.y - p0.y) * 2.0 / 3.0)
            return (p0, h1, h2, p3, false)
        }
    }

    /// Evaluates side `side` (`0=Top, 1=Right, 2=Bottom, 3=Left`) at parameter `t` in `[0, 1]`.
    public static func evaluateSide(
        _ side: Int,
        t: Double,
        corners: [NormalizedPoint],
        geometry: WarpShapeGeometry
    ) -> NormalizedPoint {
        let nodes = sideNodes(side: side, corners: corners, geometry: geometry)
        guard nodes.count >= 2 else { return corners.first ?? NormalizedPoint(x: 0.5, y: 0.5) }
        let segCount = nodes.count - 1
        let clamped = SlotAdjustParams.clamp(t, 0.0...1.0)
        let scaled = clamped * Double(segCount)
        let segIdx = min(Int(floor(scaled)), segCount - 1)
        let localT = clamped >= 1.0 ? 1.0 : (scaled - Double(segIdx))
        let cp = segmentControlPoints(nodes: nodes, segmentIndex: segIdx)
        return evalCubic(p0: cp.p0, p1: cp.p1, p2: cp.p2, p3: cp.p3, t: localT)
    }

    /// Bilinearly blended Coons patch over `(u, v) in [0, 1]^2` interpolating all 4 curved/multi-point sides smoothly.
    public static func evaluateCoonsPatch(
        u: Double,
        v: Double,
        corners: [NormalizedPoint],
        geometry: WarpShapeGeometry
    ) -> NormalizedPoint {
        guard corners.count == 4 else { return NormalizedPoint(x: 0.5, y: 0.5) }
        let p00 = corners[0] // TL
        let p10 = corners[1] // TR
        let p11 = corners[2] // BR
        let p01 = corners[3] // BL

        let cTop = evaluateSide(0, t: u, corners: corners, geometry: geometry)
        let cRight = evaluateSide(1, t: v, corners: corners, geometry: geometry)
        let cBottom = evaluateSide(2, t: 1.0 - u, corners: corners, geometry: geometry)
        let cLeft = evaluateSide(3, t: 1.0 - v, corners: corners, geometry: geometry)

        let iu = 1.0 - u
        let iv = 1.0 - v

        let bx = iu * iv * p00.x + u * iv * p10.x + iu * v * p01.x + u * v * p11.x
        let by = iu * iv * p00.y + u * iv * p10.y + iu * v * p01.y + u * v * p11.y

        return NormalizedPoint(
            x: iv * cTop.x + v * cBottom.x + iu * cLeft.x + u * cRight.x - bx,
            y: iv * cTop.y + v * cBottom.y + iu * cLeft.y + u * cRight.y - by
        )
    }

    /// Evaluates the closed contour polyline for outline rendering, thumbnails, and hit-testing.
    public static func outlinePolyline(
        for warp: WarpView,
        stepsPerSegment: Int = 14
    ) -> [NormalizedPoint] {
        guard warp.points.count == 4 else { return warp.points }
        let g = warp.shapeGeometry
        if !g.hasCustomContour {
            return warp.points
        }
        let steps = max(2, stepsPerSegment)
        var result: [NormalizedPoint] = []
        for side in 0..<4 {
            let nodes = sideNodes(side: side, corners: warp.points, geometry: g)
            let segCount = max(nodes.count - 1, 1)
            for seg in 0..<segCount {
                let cp = segmentControlPoints(nodes: nodes, segmentIndex: seg)
                let segSteps = cp.isCurved ? steps : 1
                for s in 0..<segSteps {
                    let t = Double(s) / Double(segSteps)
                    result.append(evalCubic(p0: cp.p0, p1: cp.p1, p2: cp.p2, p3: cp.p3, t: t))
                }
            }
        }
        return result
    }

    /// Returns segment midpoints for `[+]` point-insertion badges in `Add Point` and `Bend` modes.
    public static func segmentMidpoints(for warp: WarpView) -> [WarpSegmentMidpoint] {
        guard warp.points.count == 4 else { return [] }
        let g = warp.shapeGeometry
        var out: [WarpSegmentMidpoint] = []
        for side in 0..<4 {
            let nodes = sideNodes(side: side, corners: warp.points, geometry: g)
            let segCount = max(nodes.count - 1, 0)
            for seg in 0..<segCount {
                let cp = segmentControlPoints(nodes: nodes, segmentIndex: seg)
                let mid = evalCubic(p0: cp.p0, p1: cp.p1, p2: cp.p2, p3: cp.p3, t: 0.5)
                out.append(WarpSegmentMidpoint(
                    side: side,
                    insertIndex: seg,
                    position: mid,
                    isCurvedSegment: cp.isCurved
                ))
            }
        }
        return out
    }

    /// Resolves the neighboring anchor points `(prev, next)` for an edge control point on its side.
    public static func neighbors(
        for pointID: String,
        in warp: WarpView
    ) -> (prev: NormalizedPoint, next: NormalizedPoint)? {
        guard warp.points.count == 4 else { return nil }
        let g = warp.shapeGeometry
        guard let ep = g.edgePoints.first(where: { $0.id == pointID }) else { return nil }
        let nodes = sideNodes(side: ep.side, corners: warp.points, geometry: g)
        guard let idx = nodes.firstIndex(where: { $0.edgePoint?.id == pointID }),
              idx > 0, idx + 1 < nodes.count else { return nil }
        return (nodes[idx - 1].position, nodes[idx + 1].position)
    }

    /// Applies `uvFlipH`, `uvFlipV`, and `uvRotationQuarterTurns` to a unit UV coordinate.
    public static func transformUV(_ uv: SIMD2<Float>, geometry: WarpShapeGeometry) -> SIMD2<Float> {
        var x = geometry.uvFlipH ? (1.0 - uv.x) : uv.x
        var y = geometry.uvFlipV ? (1.0 - uv.y) : uv.y
        switch ((geometry.uvRotationQuarterTurns % 4) + 4) % 4 {
        case 1:
            let nx = y
            let ny = 1.0 - x
            x = nx; y = ny
        case 2:
            x = 1.0 - x
            y = 1.0 - y
        case 3:
            let nx = 1.0 - y
            let ny = x
            x = nx; y = ny
        default:
            break
        }
        return SIMD2<Float>(x, y)
    }

    /// Builds the GPU triangle mesh for a mesh-warped shape.
    ///
    /// Sharp `Add Point` polygons render as a planar cutout: the outline is ear-clipped and each
    /// vertex samples the source at its position inside the shape's bounding box, so the crop
    /// fills the box and the polygon cuts it out without pinching. Curved `Bend` shapes, plain
    /// quads with only a UV flip/rotate, and self-intersecting outlines keep the subdivided
    /// Coons patch (`subdivisions^2 * 6` vertices).
    public static func buildTriangleMesh(
        for warp: WarpView,
        subdivisions: Int = 20
    ) -> [WarpMeshVertex] {
        guard warp.points.count == 4 else { return [] }
        if let planar = planarCutoutMesh(for: warp) {
            return planar
        }
        return coonsTriangleMesh(for: warp, subdivisions: subdivisions)
    }

    /// True when `warp` renders as a planar cutout, i.e. the renderer maps the whole crop rect
    /// onto the outline's bounding box rather than pinning crop corners to the quad corners.
    public static func usesPlanarCutout(_ warp: WarpView) -> Bool {
        planarCutoutOutline(for: warp) != nil
    }

    /// Simple, non-degenerate outline plus its ear-clip triangulation, or `nil` when the shape
    /// should use the Coons patch.
    private static func planarCutoutOutline(
        for warp: WarpView
    ) -> (polygon: [SIMD2<Double>], triangles: [(Int, Int, Int)])? {
        guard warp.points.count == 4, warp.kind != .sphere else { return nil }
        let g = warp.shapeGeometry
        guard g.hasCustomContour, !g.edgePoints.contains(where: \.isCurved) else { return nil }

        var polygon: [SIMD2<Double>] = []
        for side in 0..<4 {
            let nodes = sideNodes(side: side, corners: warp.points, geometry: g)
            for node in nodes.dropLast() {
                polygon.append(SIMD2(node.position.x, node.position.y))
            }
        }
        polygon = simplifiedPolygon(polygon)
        guard polygon.count >= 3, !polygonSelfIntersects(polygon) else { return nil }
        let minP = polygon.reduce(polygon[0]) { simd_min($0, $1) }
        let maxP = polygon.reduce(polygon[0]) { simd_max($0, $1) }
        let size = maxP - minP
        guard size.x > 1e-9, size.y > 1e-9 else { return nil }
        guard let triangles = earClipTriangulate(polygon) else { return nil }
        return (polygon, triangles)
    }

    /// Ear-clipped planar cutout for sharp multi-point polygons, or `nil` when the shape should use the Coons patch.
    ///
    /// Each ear is subdivided so every vertex can carry its distance to the outline in `shape.x`;
    /// ear-clip vertices all sit on the outline, so without interior vertices the border glow
    /// would have nothing to interpolate. Sampling is unaffected because the planar UV is linear
    /// in position.
    public static func planarCutoutMesh(for warp: WarpView) -> [WarpMeshVertex]? {
        guard let (polygon, triangles) = planarCutoutOutline(for: warp) else { return nil }
        let g = warp.shapeGeometry
        let minP = polygon.reduce(polygon[0]) { simd_min($0, $1) }
        let maxP = polygon.reduce(polygon[0]) { simd_max($0, $1) }
        let size = maxP - minP
        // Work in bounding-box units so the glow width matches the Coons path's UV-space width.
        let local = polygon.map { ($0 - minP) / size }

        func outlineDistance(_ q: SIMD2<Double>) -> Double {
            var best = Double.greatestFiniteMagnitude
            for i in local.indices {
                let a = local[i], b = local[(i + 1) % local.count]
                let ab = b - a
                let t = min(max(simd_dot(q - a, ab) / max(simd_length_squared(ab), 1e-18), 0), 1)
                best = min(best, simd_distance(q, a + ab * t))
            }
            return best
        }
        func vertex(_ q: SIMD2<Double>) -> WarpMeshVertex {
            let p = minP + q * size
            return WarpMeshVertex(
                position: SIMD2<Float>(Float(p.x), Float(p.y)),
                uv: transformUV(SIMD2<Float>(Float(q.x), Float(q.y)), geometry: g),
                shape: SIMD2<Float>(Float(outlineDistance(q)), 1)
            )
        }

        // Glow falls off over ~0.1 box units, so keep sub-triangles well under that.
        let maxCellSize = 0.04
        var verts: [WarpMeshVertex] = []
        for (ia, ib, ic) in triangles {
            let a = local[ia], b = local[ib], c = local[ic]
            let longest = max(simd_distance(a, b), simd_distance(b, c), simd_distance(c, a))
            let n = min(max(Int((longest / maxCellSize).rounded(.up)), 1), 24)
            // Barycentric grid: point(i, j) = a + (b - a) * i/n + (c - a) * j/n for i + j <= n.
            var grid: [[WarpMeshVertex]] = []
            for i in 0...n {
                var row: [WarpMeshVertex] = []
                for j in 0...(n - i) {
                    let q = a + (b - a) * (Double(i) / Double(n)) + (c - a) * (Double(j) / Double(n))
                    row.append(vertex(q))
                }
                grid.append(row)
            }
            for i in 0..<n {
                for j in 0..<(n - i) {
                    verts += [grid[i][j], grid[i + 1][j], grid[i][j + 1]]
                    if j + 1 < n - i {
                        verts += [grid[i + 1][j], grid[i + 1][j + 1], grid[i][j + 1]]
                    }
                }
            }
        }
        return verts
    }

    private static func cross(_ o: SIMD2<Double>, _ a: SIMD2<Double>, _ b: SIMD2<Double>) -> Double {
        (a.x - o.x) * (b.y - o.y) - (a.y - o.y) * (b.x - o.x)
    }

    /// Drops repeated and collinear vertices, which never change the filled shape but stall ear clipping.
    static func simplifiedPolygon(_ input: [SIMD2<Double>]) -> [SIMD2<Double>] {
        var poly: [SIMD2<Double>] = []
        for p in input where poly.last.map({ simd_distance($0, p) > 1e-9 }) ?? true {
            poly.append(p)
        }
        if poly.count > 1, simd_distance(poly[0], poly[poly.count - 1]) <= 1e-9 {
            poly.removeLast()
        }
        var changed = true
        while changed, poly.count >= 3 {
            changed = false
            for i in poly.indices {
                let prev = poly[(i + poly.count - 1) % poly.count]
                let next = poly[(i + 1) % poly.count]
                let span = max(simd_distance(prev, next), 1e-12)
                if abs(cross(prev, poly[i], next)) / span <= 1e-9 {
                    poly.remove(at: i)
                    changed = true
                    break
                }
            }
        }
        return poly
    }

    /// True when two non-adjacent edges of the closed polygon touch or cross.
    static func polygonSelfIntersects(_ poly: [SIMD2<Double>]) -> Bool {
        let n = poly.count
        guard n >= 4 else { return false }
        func onSegment(_ p: SIMD2<Double>, _ a: SIMD2<Double>, _ b: SIMD2<Double>) -> Bool {
            p.x >= min(a.x, b.x) - 1e-12 && p.x <= max(a.x, b.x) + 1e-12
                && p.y >= min(a.y, b.y) - 1e-12 && p.y <= max(a.y, b.y) + 1e-12
        }
        func intersects(_ a: SIMD2<Double>, _ b: SIMD2<Double>, _ c: SIMD2<Double>, _ d: SIMD2<Double>) -> Bool {
            let d1 = cross(c, d, a), d2 = cross(c, d, b)
            let d3 = cross(a, b, c), d4 = cross(a, b, d)
            if ((d1 > 0 && d2 < 0) || (d1 < 0 && d2 > 0)) && ((d3 > 0 && d4 < 0) || (d3 < 0 && d4 > 0)) {
                return true
            }
            return (d1 == 0 && onSegment(a, c, d)) || (d2 == 0 && onSegment(b, c, d))
                || (d3 == 0 && onSegment(c, a, b)) || (d4 == 0 && onSegment(d, a, b))
        }
        for i in 0..<n {
            for j in (i + 1)..<n {
                if j == i + 1 || (i == 0 && j == n - 1) { continue }
                if intersects(poly[i], poly[(i + 1) % n], poly[j], poly[(j + 1) % n]) {
                    return true
                }
            }
        }
        return false
    }

    /// Ear-clipping triangulation of a simple polygon in either winding. Returns `nil` if no ear can be found.
    static func earClipTriangulate(_ poly: [SIMD2<Double>]) -> [(Int, Int, Int)]? {
        guard poly.count >= 3 else { return nil }
        var area = 0.0
        for i in poly.indices {
            let a = poly[i], b = poly[(i + 1) % poly.count]
            area += a.x * b.y - b.x * a.y
        }
        guard abs(area) > 1e-12 else { return nil }
        let orientation: Double = area > 0 ? 1 : -1

        var remaining = Array(poly.indices)
        var triangles: [(Int, Int, Int)] = []
        while remaining.count > 3 {
            var clipped = false
            for k in remaining.indices {
                let ia = remaining[(k + remaining.count - 1) % remaining.count]
                let ib = remaining[k]
                let ic = remaining[(k + 1) % remaining.count]
                let a = poly[ia], b = poly[ib], c = poly[ic]
                guard cross(a, b, c) * orientation > 1e-14 else { continue }
                let blocked = remaining.contains { idx in
                    guard idx != ia, idx != ib, idx != ic else { return false }
                    let p = poly[idx]
                    return cross(a, b, p) * orientation >= 0
                        && cross(b, c, p) * orientation >= 0
                        && cross(c, a, p) * orientation >= 0
                }
                guard !blocked else { continue }
                triangles.append((ia, ib, ic))
                remaining.remove(at: k)
                clipped = true
                break
            }
            if !clipped { return nil }
        }
        triangles.append((remaining[0], remaining[1], remaining[2]))
        return triangles
    }

    /// Subdivided Coons-patch triangle mesh used for curved shapes and as the polygon fallback.
    public static func coonsTriangleMesh(
        for warp: WarpView,
        subdivisions: Int = 20
    ) -> [WarpMeshVertex] {
        guard warp.points.count == 4 else { return [] }
        let n = max(2, subdivisions)
        let g = warp.shapeGeometry

        var grid: [[WarpMeshVertex]] = []
        grid.reserveCapacity(n + 1)
        for row in 0...n {
            let v = Double(row) / Double(n)
            var rowVerts: [WarpMeshVertex] = []
            rowVerts.reserveCapacity(n + 1)
            for col in 0...n {
                let u = Double(col) / Double(n)
                let pt = evaluateCoonsPatch(u: u, v: v, corners: warp.points, geometry: g)
                let uv = transformUV(SIMD2<Float>(Float(u), Float(v)), geometry: g)
                rowVerts.append(WarpMeshVertex(
                    position: SIMD2<Float>(Float(pt.x), Float(pt.y)),
                    uv: uv
                ))
            }
            grid.append(rowVerts)
        }

        var triangles: [WarpMeshVertex] = []
        triangles.reserveCapacity(n * n * 6)
        for r in 0..<n {
            for c in 0..<n {
                let v00 = grid[r][c]
                let v10 = grid[r][c + 1]
                let v01 = grid[r + 1][c]
                let v11 = grid[r + 1][c + 1]
                triangles.append(v00)
                triangles.append(v10)
                triangles.append(v11)
                triangles.append(v00)
                triangles.append(v11)
                triangles.append(v01)
            }
        }
        return triangles
    }

    /// Accurate point-in-shape test supporting quads, bent Coons shapes, multi-point polygons, and circles.
    public static func hitTest(point: NormalizedPoint, warp: WarpView) -> Bool {
        guard warp.points.count >= 3 else { return false }
        if warp.kind == .sphere, let bb = warp.boundingBox, bb.w > 1e-6, bb.h > 1e-6 {
            let nx = (point.x - bb.midX) / (bb.w * 0.5)
            let ny = (point.y - bb.midY) / (bb.h * 0.5)
            return nx * nx + ny * ny <= 1.0
        }
        let poly = outlinePolyline(for: warp, stepsPerSegment: 10)
        return pointInPolygon(point, polygon: poly)
    }

    public static func pointInPolygon(_ p: NormalizedPoint, polygon: [NormalizedPoint]) -> Bool {
        guard polygon.count >= 3 else { return false }
        var inside = false
        var j = polygon.count - 1
        for i in 0..<polygon.count {
            let pi = polygon[i]
            let pj = polygon[j]
            let crossesY = (pi.y > p.y) != (pj.y > p.y)
            if crossesY {
                let xIntersect = (pj.x - pi.x) * (p.y - pi.y) / ((pj.y - pi.y) + 1e-12) + pi.x
                if p.x < xIntersect {
                    inside.toggle()
                }
            }
            j = i
        }
        return inside
    }

    /// Distance from `point` to line segment `(a, b)` in normalized coordinates, along with closest parameter `t` in `[0, 1]`.
    public static func distanceToSegment(
        point: NormalizedPoint,
        a: NormalizedPoint,
        b: NormalizedPoint
    ) -> (distance: Double, t: Double) {
        let abx = b.x - a.x
        let aby = b.y - a.y
        let len2 = abx * abx + aby * aby
        guard len2 > 1e-12 else { return (point.distance(to: a), 0) }
        let t = min(max(((point.x - a.x) * abx + (point.y - a.y) * aby) / len2, 0), 1)
        let proj = NormalizedPoint(x: a.x + abx * t, y: a.y + aby * t)
        return (point.distance(to: proj), t)
    }

    /// Applies an affine/point transform to all 4 corners, all edge control points, and their custom Bezier tangent offsets.
    public static func transformedWarp(
        _ warp: WarpView,
        transform: (NormalizedPoint) -> NormalizedPoint
    ) -> WarpView {
        var copy = warp
        copy.points = warp.points.map(transform)
        var geom = warp.shapeGeometry
        if !geom.edgePoints.isEmpty {
            geom.edgePoints = geom.edgePoints.map { ep in
                var next = ep
                let newPos = transform(ep.position)
                next.position = newPos
                if let inOff = ep.inHandleOffset {
                    let newIn = transform(NormalizedPoint(x: ep.position.x + inOff.x, y: ep.position.y + inOff.y))
                    next.inHandleOffset = NormalizedPoint(x: newIn.x - newPos.x, y: newIn.y - newPos.y)
                }
                if let outOff = ep.outHandleOffset {
                    let newOut = transform(NormalizedPoint(x: ep.position.x + outOff.x, y: ep.position.y + outOff.y))
                    next.outHandleOffset = NormalizedPoint(x: newOut.x - newPos.x, y: newOut.y - newPos.y)
                }
                return next
            }
            copy.shapeGeometry = geom
        }
        return copy
    }

    /// Returns all control points (corners + edge points) for computing centroid / bounding box / handles.
    public static func allControlPoints(of warp: WarpView) -> [NormalizedPoint] {
        warp.points + warp.shapeGeometry.edgePoints.map(\.position)
    }
}
