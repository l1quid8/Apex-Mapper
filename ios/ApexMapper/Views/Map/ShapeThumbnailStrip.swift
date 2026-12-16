import SwiftUI
import ApexCore

/// Mini outline of a quad's real corner points inside a canvas-aspect frame.
struct QuadThumbnail: View {
    let points: [NormalizedPoint]
    let color: Color
    let isVisible: Bool
    let canvasAspect: Double

    var body: some View {
        GeometryReader { geo in
            let box = fitted(in: geo.size)
            ZStack(alignment: .topLeading) {
                Rectangle()
                    .fill(ApexTheme.Palette.stage)
                    .frame(width: box.width, height: box.height)
                    .offset(x: box.minX, y: box.minY)
                Path { path in
                    let pts = points.map {
                        CGPoint(x: box.minX + CGFloat($0.x) * box.width, y: box.minY + CGFloat($0.y) * box.height)
                    }
                    guard let first = pts.first else { return }
                    path.move(to: first)
                    pts.dropFirst().forEach { path.addLine(to: $0) }
                    path.closeSubpath()
                }
                .fill(color.opacity(isVisible ? 0.22 : 0.06))
                Path { path in
                    let pts = points.map {
                        CGPoint(x: box.minX + CGFloat($0.x) * box.width, y: box.minY + CGFloat($0.y) * box.height)
                    }
                    guard let first = pts.first else { return }
                    path.move(to: first)
                    pts.dropFirst().forEach { path.addLine(to: $0) }
                    path.closeSubpath()
                }
                .stroke(color.opacity(isVisible ? 1 : 0.5), style: StrokeStyle(lineWidth: 1.5, dash: isVisible ? [] : [3, 3]))
            }
        }
        .accessibilityHidden(true)
    }

    private func fitted(in size: CGSize) -> CGRect {
        let aspect = CGFloat(max(canvasAspect, 0.01))
        var w = size.width
        var h = w / aspect
        if h > size.height {
            h = size.height
            w = h * aspect
        }
        return CGRect(x: (size.width - w) / 2, y: (size.height - h) / 2, width: w, height: h)
    }
}

/// Anchored horizontal strip of every shape plus the violet `+` button (opens Add Shape sheet).
struct ShapeThumbnailStrip: View {
    @ObservedObject var store: ProjectStore
    var onTapAdd: (() -> Void)? = nil

    private static let miniSize: CGFloat = 38

    var body: some View {
        let miniPaths = store.preferences.miniMapThumbnails ? makeMiniPaths() : nil
        HStack(spacing: ApexTheme.Space.s) {
            ScrollViewReader { proxy in
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: ApexTheme.Space.s) {
                        ForEach(Array(store.document.mapping.warpViews.enumerated()), id: \.element.warpID) { index, warp in
                            tile(warp: warp, index: index, miniPaths: miniPaths)
                                .id(warp.warpID)
                        }
                    }
                    .padding(.vertical, 2)
                }
                .onChange(of: store.selectedWarpID) { _, id in
                    guard let id else { return }
                    withAnimation(.easeInOut(duration: 0.2)) { proxy.scrollTo(id, anchor: .center) }
                }
            }

            Rectangle()
                .fill(ApexTheme.Palette.hairline)
                .frame(width: 1, height: 46)
                .padding(.trailing, 2)

            ApexIconButton(
                systemImage: "plus",
                accessibilityLabel: "Add shape",
                tint: ApexTheme.Palette.onAction,
                fill: ApexTheme.Palette.action,
                size: 46
            ) {
                if let onTapAdd {
                    onTapAdd()
                } else {
                    store.addQuad()
                }
            }
        }
        .padding(.horizontal, ApexTheme.Space.m)
        .padding(.vertical, ApexTheme.Space.s)
    }

    private func tile(warp: WarpView, index: Int, miniPaths: [Path]?) -> some View {
        let isSelected = warp.warpID == store.selectedWarpID
        return Button {
            store.selectWarp(isSelected ? nil : warp.warpID)
        } label: {
            ZStack {
                if let miniPaths {
                    miniMapGlyph(for: warp, isSelected: isSelected, paths: miniPaths)
                        .frame(width: Self.miniSize, height: Self.miniSize)
                } else {
                    ShapeGlyph(warp: warp, canvasAspect: store.effectiveCanvasAspectRatio)
                        .fill(ApexTheme.Palette.ink(warp.isVisible ? (isSelected ? 1 : 0.65) : 0.15))
                        .frame(width: 34, height: 34)
                }
            }
            .frame(width: 48, height: 48)
            .background(
                isSelected ? ApexTheme.Palette.action.opacity(0.32) : ApexTheme.Palette.wash(0.08),
                in: RoundedRectangle(cornerRadius: 8, style: .continuous)
            )
            .overlay {
                if !warp.isVisible { Image(systemName: "eye.slash").foregroundStyle(ApexTheme.Palette.ink) }
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .stroke(isSelected ? ApexTheme.Palette.action : Color.clear, lineWidth: 2)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(ApexPressStyle())
        .accessibilityLabel("Quad \(index + 1)")
        .accessibilityValue(warp.isVisible ? "Visible" : "Hidden")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    /// Every tile uses the same fit, including contours dragged outside the canvas.
    private func makeMiniPaths() -> [Path] {
        let allWarps = store.document.mapping.warpViews
        let shapes = allWarps.map { ShapeGlyph(warp: $0, canvasAspect: store.effectiveCanvasAspectRatio) }
        let bounds = shapes.reduce(CGRect(x: 0, y: 0, width: 1, height: 1)) {
            $0.union($1.outline.boundingRect)
        }
        let tile = CGRect(x: 0, y: 0, width: Self.miniSize, height: Self.miniSize)
        return shapes.map { $0.path(in: tile, bounds: bounds) }
    }

    private func miniMapGlyph(for warp: WarpView, isSelected: Bool, paths: [Path]) -> some View {
        let allWarps = store.document.mapping.warpViews
        return Canvas { ctx, _ in
            for (item, path) in zip(allWarps, paths) {
                if item.warpID == warp.warpID {
                    ctx.fill(path, with: .color(ApexTheme.Palette.ink(item.isVisible ? (isSelected ? 0.95 : 0.72) : 0.18)))
                    ctx.stroke(path, with: .color(ApexTheme.Palette.ink(0.95)), lineWidth: 1.0)
                } else {
                    ctx.stroke(path, with: .color(ApexTheme.Palette.ink(0.24)), lineWidth: 0.75)
                }
            }
        }
    }
}

/// Fit one outline or a shared mini-map in projector space. A normalized X unit
/// spans the full canvas width, while a Y unit spans only the canvas height.
///
/// `stretchesToFill` instead maps the outline's bounding box onto the whole rect, matching how the
/// renderer lays the crop rect over a planar cutout (used by the Play Fit crop overlay).
struct ShapeGlyph: Shape {
    let outline: Path
    let canvasAspect: Double
    var stretchesToFill = false

    init(warp: WarpView, canvasAspect: Double, stretchesToFill: Bool = false) {
        self.canvasAspect = canvasAspect
        self.stretchesToFill = stretchesToFill
        if warp.kind == .sphere, let box = warp.boundingBox {
            outline = Path(ellipseIn: CGRect(x: box.x, y: box.y, width: box.w, height: box.h))
        } else {
            let points = WarpMeshBuilder.outlinePolyline(for: warp, stepsPerSegment: 10)
            outline = Path { path in
                guard points.count >= 3 else { return }
                path.addLines(points.map { CGPoint(x: $0.x, y: $0.y) })
                path.closeSubpath()
            }
        }
    }

    func path(in rect: CGRect) -> Path {
        path(in: rect, bounds: outline.boundingRect)
    }

    func path(in rect: CGRect, bounds: CGRect) -> Path {
        guard !bounds.isEmpty, !rect.isEmpty, canvasAspect > 0, canvasAspect.isFinite else { return Path() }
        if stretchesToFill {
            return outline.applying(CGAffineTransform(translationX: rect.minX, y: rect.minY)
                .scaledBy(x: rect.width / bounds.width, y: rect.height / bounds.height)
                .translatedBy(x: -bounds.minX, y: -bounds.minY))
        }
        let scale = min(rect.width / (bounds.width * canvasAspect), rect.height / bounds.height)
        return outline.applying(CGAffineTransform(translationX: rect.midX, y: rect.midY)
            .scaledBy(x: scale * canvasAspect, y: scale)
            .translatedBy(x: -bounds.midX, y: -bounds.midY))
    }
}
