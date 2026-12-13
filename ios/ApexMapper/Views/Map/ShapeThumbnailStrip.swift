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

/// Anchored horizontal strip of every shape plus the violet add button.
struct ShapeThumbnailStrip: View {
    @ObservedObject var store: ProjectStore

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

            ApexIconButton(
                systemImage: "plus",
                accessibilityLabel: "Add quad",
                tint: .white,
                fill: ApexTheme.Palette.action,
                size: 52
            ) {
                store.addQuad()
            }
        }
        .padding(.horizontal, ApexTheme.Space.m)
        .padding(.vertical, ApexTheme.Space.s)
    }

    private func tile(warp: WarpView, index: Int) -> some View {
        let isSelected = warp.warpID == store.selectedWarpID
        let color = ApexTheme.quadColor(index: index)
        return Button {
            store.selectWarp(warp.warpID)
        } label: {
            VStack(spacing: 3) {
                QuadThumbnail(
                    points: warp.points,
                    color: color,
                    isVisible: warp.isVisible,
                    canvasAspect: store.effectiveCanvasAspectRatio
                )
                .frame(width: 58, height: 34)
                HStack(spacing: 3) {
                    if !warp.isVisible {
                        Image(systemName: "eye.slash")
                            .font(.system(size: 8, weight: .bold))
                    }
                    Text("Q\(index + 1)")
                        .font(ApexTheme.numberFont(10))
                }
                .foregroundStyle(isSelected ? ApexTheme.Palette.textPrimary : ApexTheme.Palette.textSecondary)
            }
            .padding(5)
            .frame(minWidth: ApexTheme.minTarget, minHeight: ApexTheme.minTarget)
            .background(ApexTheme.Palette.raised, in: RoundedRectangle(cornerRadius: ApexTheme.Radius.s, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: ApexTheme.Radius.s, style: .continuous)
                    .stroke(isSelected ? Color.white : ApexTheme.Palette.hairline, lineWidth: isSelected ? 2 : 1)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(ApexPressStyle())
        .accessibilityLabel("Quad \(index + 1)")
        .accessibilityValue(warp.isVisible ? "Visible" : "Hidden")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
