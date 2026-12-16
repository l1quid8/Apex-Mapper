import SwiftUI
import ApexCore
import ApexRender

/// Clean fullscreen projection output rendered on an external HDMI / AirPlay display scene.
///
/// - In **Play** / **Timeline** mode (Show mode): renders pure fullscreen Metal visuals on `#000000`
///   black with zero editor chrome (or the calibration test pattern when `showsTestPattern` is on).
/// - In **Map** mode: overlays the `externalMappingStyle` surface pattern (Fill / Grid / Checkerboard
///   + borders) aligned inside the exact letterboxed projection viewport so corners can be aligned
///   directly on the physical wall.
struct ExternalProjectionView: View {
    @ObservedObject var store: ProjectStore

    var showsExternalMappingOverlay: Bool {
        store.editorMode == .mapping && !store.isTimelinePreviewActive && !store.showsTestPattern
    }

    /// What the projector's Metal view draws. A free projector in Map mode shows only the calibration
    /// pattern over black, so its slots are dropped.
    var renderedDocument: MappingDocument {
        var rendered = store.presentationDocument
        if showsExternalMappingOverlay && store.suppressesProjectorContentWhileMapping {
            rendered.play.slots = []
        }
        return rendered
    }

    /// The projector feed carries the free-tier watermark when it applies.
    var watermark: WatermarkStyle {
        store.projectorWatermark
    }

    var body: some View {
        GeometryReader { geo in
            let orientation = store.preferences.projectorOrientation
            let isRotated90 = orientation == .verticalLeft || orientation == .verticalRight
            let stageSize = isRotated90
                ? CGSize(width: geo.size.height, height: geo.size.width)
                : geo.size

            projectionStage(size: stageSize)
                .frame(width: stageSize.width, height: stageSize.height)
                .rotationEffect(rotationAngle(for: orientation))
                .position(x: geo.size.width / 2, y: geo.size.height / 2)
        }
        .background(ApexTheme.Palette.stage)
        .ignoresSafeArea()
        .statusBarHidden(true)
    }

    private func projectionStage(size: CGSize) -> some View {
        ZStack {
            ApexMetalView(
                document: renderedDocument,
                selectedWarpID: nil,
                mode: .externalOutput,
                videoPool: store.videoPool,
                showsTestPattern: store.showsTestPattern,
                renderClock: store.renderClock,
                syncVideoPool: false,
                watermark: watermark
            )

            if showsExternalMappingOverlay {
                externalMappingOverlay(in: size)
            }
        }
        .background(ApexTheme.Palette.stage)
    }

    private func externalMappingOverlay(in size: CGSize) -> some View {
        let fitted = ProjectionGeometry.fittedRect(
            in: size,
            aspectRatio: store.projectionSettings.aspect.ratio
        )
        let style = store.projectorMappingStyle
        let primaryColor = Color(studioHex: ApexTheme.mappingHex(style.primaryColorHex))
        let secondaryColor = Color(studioHex: ApexTheme.mappingHex(style.secondaryColorHex))
        let borderColor = Color(studioHex: style.borderColorHex)
        let warps = store.document.mapping.warpViews
        let selectedID = store.selectedWarpID
        let showFrameBorder = store.preferences.showBorder

        return Canvas { ctx, _ in
            guard fitted.width >= 1, fitted.height >= 1 else { return }

            func project(_ point: NormalizedPoint) -> CGPoint {
                CGPoint(
                    x: fitted.minX + CGFloat(point.x) * fitted.width,
                    y: fitted.minY + CGFloat(point.y) * fitted.height
                )
            }

            ctx.clip(to: Path(fitted))

            for warp in warps where warp.isVisible && warp.points.count == 4 {
                let isSelected = warp.warpID == selectedID
                let geom = warp.shapeGeometry
                let shapePath = Path { path in
                    if warp.kind == .sphere, let bb = warp.boundingBox {
                        let tl = project(NormalizedPoint(x: bb.minX, y: bb.minY))
                        let br = project(NormalizedPoint(x: bb.maxX, y: bb.maxY))
                        path.addEllipse(
                            in: CGRect(
                                x: min(tl.x, br.x),
                                y: min(tl.y, br.y),
                                width: abs(br.x - tl.x),
                                height: abs(br.y - tl.y)
                            )
                        )
                    } else {
                        let contour = WarpMeshBuilder.outlinePolyline(for: warp, stepsPerSegment: 16).map(project)
                        guard let first = contour.first else { return }
                        path.move(to: first)
                        for pt in contour.dropFirst() {
                            path.addLine(to: pt)
                        }
                        path.closeSubpath()
                    }
                }

                ctx.drawLayer { shapeCtx in
                    shapeCtx.clip(to: shapePath)
                    let n = max(2, style.checkerboardSections)

                    switch style.pattern {
                    case .fill:
                        shapeCtx.fill(shapePath, with: .color(primaryColor.opacity(style.opacity * 0.90)))

                    case .grid:
                        shapeCtx.fill(shapePath, with: .color(primaryColor.opacity(style.opacity * 0.65)))
                        var grid = Path()
                        let samples = max(n * 2, 16)
                        for i in 1..<n {
                            let frac = Double(i) / Double(n)
                            for s in 0...samples {
                                let t = Double(s) / Double(samples)
                                let pV = project(
                                    WarpMeshBuilder.evaluateCoonsPatch(u: frac, v: t, corners: warp.points, geometry: geom)
                                )
                                if s == 0 { grid.move(to: pV) } else { grid.addLine(to: pV) }
                            }
                            for s in 0...samples {
                                let t = Double(s) / Double(samples)
                                let pH = project(
                                    WarpMeshBuilder.evaluateCoonsPatch(u: t, v: frac, corners: warp.points, geometry: geom)
                                )
                                if s == 0 { grid.move(to: pH) } else { grid.addLine(to: pH) }
                            }
                        }
                        shapeCtx.stroke(grid, with: .color(secondaryColor.opacity(style.opacity)), lineWidth: 1.5)

                    case .checkerboard:
                        let sub = geom.hasCustomContour ? 2 : 1
                        let total = n * sub
                        for r in 0..<total {
                            let v0 = Double(r) / Double(total)
                            let v1 = Double(r + 1) / Double(total)
                            let checkR = r / sub
                            for c in 0..<total {
                                let u0 = Double(c) / Double(total)
                                let u1 = Double(c + 1) / Double(total)
                                let checkC = c / sub
                                let p00 = project(WarpMeshBuilder.evaluateCoonsPatch(u: u0, v: v0, corners: warp.points, geometry: geom))
                                let p10 = project(WarpMeshBuilder.evaluateCoonsPatch(u: u1, v: v0, corners: warp.points, geometry: geom))
                                let p11 = project(WarpMeshBuilder.evaluateCoonsPatch(u: u1, v: v1, corners: warp.points, geometry: geom))
                                let p01 = project(WarpMeshBuilder.evaluateCoonsPatch(u: u0, v: v1, corners: warp.points, geometry: geom))
                                var cell = Path()
                                cell.move(to: p00)
                                cell.addLine(to: p10)
                                cell.addLine(to: p11)
                                cell.addLine(to: p01)
                                cell.closeSubpath()
                                let fillColor = (checkR + checkC).isMultiple(of: 2) ? primaryColor : secondaryColor
                                shapeCtx.fill(cell, with: .color(fillColor.opacity(style.opacity * 0.92)))
                            }
                        }
                    }
                }

                ctx.stroke(
                    shapePath,
                    with: .color(borderColor.opacity(isSelected ? 1.0 : 0.60)),
                    lineWidth: isSelected ? 3.0 : 1.5
                )
            }

            if showFrameBorder {
                ctx.stroke(
                    Path(fitted.insetBy(dx: 1.5, dy: 1.5)),
                    with: .color(ApexTheme.Palette.stageInk),
                    lineWidth: 3.0
                )
            }
        }
        .allowsHitTesting(false)
    }

    private func rotationAngle(for orientation: ProjectorOrientation) -> Angle {
        switch orientation {
        case .default: return .degrees(0)
        case .verticalLeft: return .degrees(-90)
        case .verticalRight: return .degrees(90)
        case .upsideDown: return .degrees(180)
        }
    }
}
