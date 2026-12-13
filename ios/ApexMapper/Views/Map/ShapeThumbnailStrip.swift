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
                    .fill(Color.black)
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

    var body: some View {
        HStack(spacing: ApexTheme.Space.s) {
            ScrollViewReader { proxy in
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: ApexTheme.Space.s) {
                        ForEach(Array(store.document.mapping.warpViews.enumerated()), id: \.element.warpID) { index, warp in
                            tile(warp: warp, index: index)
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
                tint: .white,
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

    private func tile(warp: WarpView, index: Int) -> some View {
        let isSelected = warp.warpID == store.selectedWarpID
        let useMiniMap = store.preferences.miniMapThumbnails
        return Button {
            store.selectWarp(isSelected ? nil : warp.warpID)
        } label: {
            ZStack {
                if useMiniMap {
                    miniMapGlyph(for: warp, isSelected: isSelected)
                        .frame(width: 38, height: 38)
                } else {
                    ShapeGlyph(
                        points: WarpMeshBuilder.outlinePolyline(for: warp, stepsPerSegment: 8),
                        isCircle: warp.kind == .sphere
                    )
                        .fill(.white.opacity(warp.isVisible ? (isSelected ? 1 : 0.65) : 0.15))
                        .frame(width: 34, height: 34)
                }
            }
            .frame(width: 48, height: 48)
            .background(
                isSelected ? ApexTheme.Palette.action.opacity(0.32) : Color.white.opacity(0.08),
                in: RoundedRectangle(cornerRadius: 8, style: .continuous)
            )
            .overlay {
                if !warp.isVisible { Image(systemName: "eye.slash").foregroundStyle(.white) }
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

    /// Lazy Lighting-style mini-map thumbnail showing all project shapes faintly with this shape highlighted solid white.
    private func miniMapGlyph(for warp: WarpView, isSelected: Bool) -> some View {
        let allWarps = store.document.mapping.warpViews
        // Compute a shared bounding box across all shapes (clamped to at least [0,1]) so off-canvas shapes still fit cleanly.
        let allPolys = allWarps.map { (warp: $0, poly: WarpMeshBuilder.outlinePolyline(for: $0, stepsPerSegment: 8)) }
        let allPts = allPolys.flatMap(\.poly)
        let minX = min(0.0, allPts.map(\.x).min() ?? 0.0)
        let maxX = max(1.0, allPts.map(\.x).max() ?? 1.0)
        let minY = min(0.0, allPts.map(\.y).min() ?? 0.0)
        let maxY = max(1.0, allPts.map(\.y).max() ?? 1.0)
        let spanX = max(maxX - minX, 1e-4)
        let spanY = max(maxY - minY, 1e-4)
        let span = max(spanX, spanY)
        let padX = (span - spanX) * 0.5
        let padY = (span - spanY) * 0.5

        return Canvas { ctx, size in
            for entry in allPolys {
                let path = normalizedPath(for: entry.warp, poly: entry.poly, minX: minX - padX, minY: minY - padY, span: span, in: size)
                if entry.warp.warpID == warp.warpID {
                    ctx.fill(path, with: .color(.white.opacity(entry.warp.isVisible ? (isSelected ? 0.95 : 0.72) : 0.18)))
                    ctx.stroke(path, with: .color(.white.opacity(0.95)), lineWidth: 1.0)
                } else {
                    ctx.stroke(path, with: .color(.white.opacity(0.24)), lineWidth: 0.75)
                }
            }
        }
    }

    private func normalizedPath(
        for warp: WarpView,
        poly: [NormalizedPoint],
        minX: Double,
        minY: Double,
        span: Double,
        in size: CGSize
    ) -> Path {
        guard poly.count >= 3 else { return Path() }
        if warp.kind == .sphere, let bb = warp.boundingBox {
            let rect = CGRect(
                x: CGFloat((bb.x - minX) / span) * size.width,
                y: CGFloat((bb.y - minY) / span) * size.height,
                width: CGFloat(bb.w / span) * size.width,
                height: CGFloat(bb.h / span) * size.height
            )
            return Path(ellipseIn: rect)
        }
        var path = Path()
        for (i, p) in poly.enumerated() {
            let pt = CGPoint(
                x: CGFloat((p.x - minX) / span) * size.width,
                y: CGFloat((p.y - minY) / span) * size.height
            )
            if i == 0 { path.move(to: pt) } else { path.addLine(to: pt) }
        }
        path.closeSubpath()
        return path
    }
}
