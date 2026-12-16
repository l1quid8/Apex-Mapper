import SwiftUI
import ApexCore
import ApexRender

/// Fit tab matching Lazy Lighting's `Fit`: live Metal visual source preview with draggable 4-corner white ring
/// crop handles, `Crop | Aspect | Uniform` segmented mode bar, `Fit` reset button, and optional Mask/Cutout controls.
struct PlayFitPanel: View {
    @ObservedObject var store: ProjectStore
    let slot: VisualSlot

    @State private var baseline: NormalizedRect?

    private static let minSize = 0.06
    private static let aspect: CGFloat = 16.0 / 9.0

    var body: some View {
        let crop = slot.cropRect.clampedCrop()
        let mode = slot.adjustParams.fitMode

        VStack(spacing: 16) {
            liveCropStage(crop: crop, mode: mode)
            modeAndResetRow(crop: crop, mode: mode)

            if store.preferences.enableMaskMode {
                maskModeSection
            }
        }
    }

    // MARK: - Live Crop Stage

    private func liveCropStage(crop: NormalizedRect, mode: SlotFitMode) -> some View {
        GeometryReader { geo in
            let size = geo.size
            let r = CGRect(
                x: crop.x * size.width,
                y: crop.y * size.height,
                width: crop.w * size.width,
                height: crop.h * size.height
            )

            ZStack(alignment: .topLeading) {
                // Live rendered Metal source preview!
                ApexMetalView(
                    document: store.presentationDocument,
                    selectedWarpID: nil,
                    mode: .sourcePreview,
                    videoPool: store.videoPool,
                    showsTestPattern: false,
                    renderClock: store.renderClock,
                    syncVideoPool: false,
                    watermark: store.previewWatermark
                )
                .frame(width: size.width, height: size.height)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .allowsHitTesting(false)

                // Dim outside crop
                Path { p in
                    p.addRect(CGRect(origin: .zero, size: size))
                    p.addRect(r)
                }
                .fill(ApexTheme.Palette.shade(0.55), style: FillStyle(eoFill: true))
                .allowsHitTesting(false)

                // Optional shape outline overlay inside crop. Planar cutouts (sharp Add Point
                // polygons) are stretched edge to edge because the renderer maps the whole crop
                // onto their bounding box; quads and Bend shapes pin crop corners to quad corners
                // instead, so they keep the proportional outline.
                if store.preferences.showShapeOutlineInCrop,
                   let outlineWarp = store.selectedWarp ?? store.document.mapping.warpViews.first {
                    ShapeGlyph(
                        warp: outlineWarp,
                        canvasAspect: store.effectiveCanvasAspectRatio,
                        stretchesToFill: WarpMeshBuilder.usesPlanarCutout(outlineWarp)
                    )
                        .stroke(ApexTheme.Palette.stageWash(0.45), style: StrokeStyle(lineWidth: 1.2, dash: [4, 3]))
                        .frame(width: r.width, height: r.height)
                        .offset(x: r.minX, y: r.minY)
                        .allowsHitTesting(false)
                }

                // Crop rectangle body (pan crop)
                Rectangle()
                    .fill(ApexTheme.Palette.stageWash(0.001))
                    .overlay(Rectangle().stroke(ApexTheme.Palette.stageInk, lineWidth: 2))
                    .frame(width: r.width, height: r.height)
                    .offset(x: r.minX, y: r.minY)
                    .gesture(dragGesture(handle: .body, crop: crop, mode: mode, size: size))

                // 4 Lazy Lighting-style white ring corner handles
                cornerRing(.topLeft, at: CGPoint(x: r.minX, y: r.minY), crop: crop, mode: mode, size: size)
                cornerRing(.topRight, at: CGPoint(x: r.maxX, y: r.minY), crop: crop, mode: mode, size: size)
                cornerRing(.bottomRight, at: CGPoint(x: r.maxX, y: r.maxY), crop: crop, mode: mode, size: size)
                cornerRing(.bottomLeft, at: CGPoint(x: r.minX, y: r.maxY), crop: crop, mode: mode, size: size)
            }
        }
        .aspectRatio(Self.aspect, contentMode: .fit)
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Live crop preview")
        .accessibilityValue("x \(pct(crop.x)), y \(pct(crop.y)), width \(pct(crop.w)), height \(pct(crop.h))")
    }

    private func cornerRing(
        _ handle: PlayCropEditor.Handle,
        at point: CGPoint,
        crop: NormalizedRect,
        mode: SlotFitMode,
        size: CGSize
    ) -> some View {
        Circle()
            .stroke(ApexTheme.Palette.stageInk, lineWidth: 2.2)
            .background(Circle().fill(ApexTheme.Palette.shade(0.15)))
            .frame(width: 30, height: 30)
            .shadow(color: ApexTheme.Palette.shade(0.75), radius: 2)
            .frame(width: 44, height: 44)
            .contentShape(Circle())
            .position(point)
            .gesture(dragGesture(handle: handle, crop: crop, mode: mode, size: size))
    }

    private func dragGesture(
        handle: PlayCropEditor.Handle,
        crop: NormalizedRect,
        mode: SlotFitMode,
        size: CGSize
    ) -> some Gesture {
        DragGesture(minimumDistance: 1)
            .onChanged { value in
                guard size.width > 0, size.height > 0 else { return }
                let isFirst = baseline == nil
                let base = baseline ?? crop
                if isFirst { baseline = crop }
                let dx = Double(value.translation.width / size.width)
                let dy = Double(value.translation.height / size.height)
                let next = Self.resize(base: base, handle: handle, dx: dx, dy: dy, mode: mode)
                store.setActiveSlotCrop(next, recordUndo: isFirst)
            }
            .onEnded { _ in baseline = nil }
    }

    static func resize(
        base: NormalizedRect,
        handle: PlayCropEditor.Handle,
        dx: Double,
        dy: Double,
        mode: SlotFitMode
    ) -> NormalizedRect {
        if handle == .body {
            return PlayCropEditor.resize(base, handle: .body, dx: dx, dy: dy)
        }
        switch mode {
        case .crop:
            return PlayCropEditor.resize(base, handle: handle, dx: dx, dy: dy)
        case .aspect:
            let aspectRatio = max(base.w / max(base.h, 1e-4), 0.1)
            let raw = PlayCropEditor.resize(base, handle: handle, dx: dx, dy: dy)
            var w = raw.w
            var h = w / aspectRatio
            if h > 1.0 { h = 1.0; w = h * aspectRatio }
            if w > 1.0 { w = 1.0; h = w / aspectRatio }
            let x = (handle == .topLeft || handle == .bottomLeft) ? max(0, base.maxX - w) : base.minX
            let y = (handle == .topLeft || handle == .topRight) ? max(0, base.maxY - h) : base.minY
            return NormalizedRect(x: x, y: y, w: w, h: h).clampedCrop(minSize: minSize)
        case .uniform:
            let delta = (abs(dx) > abs(dy)) ? dx : dy
            let signX: Double = (handle == .topLeft || handle == .bottomLeft) ? -1 : 1
            let scaleDelta = delta * signX * 2.0
            let newW = min(max(base.w + scaleDelta, minSize), 1.0)
            let ratio = newW / max(base.w, 1e-4)
            let newH = min(max(base.h * ratio, minSize), 1.0)
            let newX = min(max(base.midX - newW * 0.5, 0), 1.0 - newW)
            let newY = min(max(base.midY - newH * 0.5, 0), 1.0 - newH)
            return NormalizedRect(x: newX, y: newY, w: newW, h: newH).clampedCrop(minSize: minSize)
        }
    }

    // MARK: - Segmented Mode Bar + Fit Reset

    private func modeAndResetRow(crop: NormalizedRect, mode: SlotFitMode) -> some View {
        HStack(spacing: 10) {
            HStack(spacing: 0) {
                modeSegment(.crop, icon: "crop", active: mode == .crop)
                modeSegment(.aspect, icon: "square.resize.up", active: mode == .aspect)
                modeSegment(.uniform, icon: "square.resize", active: mode == .uniform)
            }
            .background(ApexTheme.Palette.raised, in: RoundedRectangle(cornerRadius: 10, style: .continuous))

            Button {
                store.applyCropPreset(.full)
            } label: {
                HStack(spacing: 5) {
                    Image(systemName: "rectangle.expand.diagonal")
                        .font(.system(size: 13, weight: .semibold))
                    Text("Fit")
                        .font(.system(size: 13, weight: .semibold))
                }
                .foregroundStyle(ApexTheme.Palette.ink)
                .padding(.horizontal, 14)
                .frame(height: 44)
                .background(ApexTheme.Palette.raised, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
            .buttonStyle(ApexPressStyle())
            .opacity(crop.isUnitCrop ? 0.55 : 1.0)
            .accessibilityLabel("Fit")
        }
    }

    private func modeSegment(_ mode: SlotFitMode, icon: String, active: Bool) -> some View {
        Button {
            store.setActiveSlotFitMode(mode)
        } label: {
            HStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 13, weight: .medium))
                Text(mode.rawValue)
                    .font(.system(size: 13, weight: .semibold))
                    .lineLimit(1)
            }
            .foregroundStyle(active ? ApexTheme.Palette.onAction : ApexTheme.Palette.textSecondary)
            .frame(maxWidth: .infinity, minHeight: 44)
            .background(active ? ApexTheme.Palette.action : Color.clear, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(mode.rawValue)
        .accessibilityAddTraits(active ? .isSelected : [])
    }

    // MARK: - Mask & Cutout Controls (when Enable Mask Mode is ON)

    private var maskModeSection: some View {
        let warps = store.document.mapping.warpViews
        let masked = Set(slot.maskWarpIDs)
        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("MASK & CUTOUT")
                    .font(ApexTheme.sectionLabelFont())
                    .foregroundStyle(ApexTheme.Palette.textSecondary)
                Spacer()
                Button {
                    store.toggleActiveSlotMaskInverse()
                } label: {
                    Text(slot.maskInverse ? "Mode: Cutout" : "Mode: Mask")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(ApexTheme.Palette.onAction)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(ApexTheme.Palette.action, in: Capsule())
                }
                .buttonStyle(.plain)
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(Array(warps.enumerated()), id: \.element.warpID) { idx, warp in
                        let isMasked = masked.contains(warp.warpID)
                        Button {
                            store.toggleMaskWarpInActiveSlot(warp.warpID)
                        } label: {
                            ShapeGlyph(warp: warp, canvasAspect: store.effectiveCanvasAspectRatio)
                                .fill(isMasked ? ApexTheme.Palette.activeTab : ApexTheme.Palette.ink(0.45))
                                .frame(width: 24, height: 24)
                                .frame(width: 42, height: 42)
                                .background(
                                    isMasked ? ApexTheme.Palette.activeTab.opacity(0.22) : ApexTheme.Palette.raised,
                                    in: RoundedRectangle(cornerRadius: 8)
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(isMasked ? ApexTheme.Palette.activeTab : Color.clear, lineWidth: 1.5)
                                )
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Mask shape \(idx + 1)")
                    }
                }
            }
        }
        .padding(12)
        .background(ApexTheme.Palette.panel, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private func pct(_ v: Double) -> String { "\(Int((v * 100).rounded())) percent" }
}
