import SwiftUI
import ApexCore

/// Adjust panel: source replace, opacity, border glow and direct crop editing for the active slot.
struct PlayAdjustPanel: View {
    @ObservedObject var store: ProjectStore
    let slot: VisualSlot
    var onOpenBrowser: () -> Void

    /// Tracks an in-flight opacity drag so the whole drag records a single undo entry.
    @State private var isEditingOpacity = false

    var body: some View {
        VStack(spacing: ApexTheme.Space.l) {
            sourceRow
            cropSection
            opacityRow
            glowRow
        }
    }

    // MARK: Source

    private var sourceRow: some View {
        HStack(spacing: ApexTheme.Space.m) {
            ZStack {
                RoundedRectangle(cornerRadius: ApexTheme.Radius.s, style: .continuous)
                    .fill(PlayStyle.sourceGradient(for: slot.input))
                Image(systemName: PlayStyle.sourceSymbol(for: slot.input))
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Color.white.opacity(0.9))
            }
            .frame(width: 48, height: 48)
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text(PlayStyle.sourceKindLabel(for: slot.input))
                    .font(ApexTheme.sectionLabelFont())
                    .foregroundStyle(ApexTheme.Palette.textSecondary)
                Text(PlayStyle.sourceTitle(for: slot.input))
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(ApexTheme.Palette.textPrimary)
                    .lineLimit(1)
            }
            .accessibilityElement(children: .combine)

            Spacer(minLength: 0)

            Button(action: onOpenBrowser) {
                PlayChipLabel(title: "Replace", systemImage: "arrow.triangle.2.circlepath", tint: ApexTheme.Palette.action)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Replace Source")
        }
        .padding(ApexTheme.Space.s)
        .background(ApexTheme.Palette.panel, in: RoundedRectangle(cornerRadius: ApexTheme.Radius.m, style: .continuous))
    }

    // MARK: Crop

    private var cropSection: some View {
        let crop = slot.cropRect.clampedCrop()
        return VStack(spacing: ApexTheme.Space.s) {
            HStack {
                PlaySectionLabel(text: "Crop")
                Button {
                    store.applyCropPreset(.full)
                } label: {
                    PlayChipLabel(title: "Reset", systemImage: "arrow.counterclockwise")
                }
                .buttonStyle(.plain)
                .disabled(crop.isUnitCrop)
                .opacity(crop.isUnitCrop ? 0.4 : 1)
                .accessibilityLabel("Reset Crop")
            }

            PlayCropEditor(store: store, input: slot.input, crop: crop)

            HStack(spacing: ApexTheme.Space.m) {
                cropReadout("X", crop.x)
                cropReadout("Y", crop.y)
                cropReadout("W", crop.w)
                cropReadout("H", crop.h)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: ApexTheme.Space.s) {
                    ForEach(NormalizedRect.CropPreset.allCases) { preset in
                        let isMatch = Self.matches(crop, preset.rect)
                        Button {
                            store.applyCropPreset(preset)
                        } label: {
                            PlayChipLabel(title: preset.rawValue, isActive: isMatch)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Crop preset \(preset.rawValue)")
                        .accessibilityAddTraits(isMatch ? .isSelected : [])
                    }
                }
            }
        }
    }

    private func cropReadout(_ label: String, _ value: Double) -> some View {
        HStack(spacing: 4) {
            Text(label)
                .font(ApexTheme.sectionLabelFont())
                .foregroundStyle(ApexTheme.Palette.textTertiary)
            Text("\(Int((value * 100).rounded()))%")
                .font(ApexTheme.numberFont(12))
                .foregroundStyle(ApexTheme.Palette.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    private static func matches(_ a: NormalizedRect, _ b: NormalizedRect) -> Bool {
        abs(a.x - b.x) < 0.01 && abs(a.y - b.y) < 0.01 && abs(a.w - b.w) < 0.01 && abs(a.h - b.h) < 0.01
    }

    // MARK: Opacity / Glow

    private var opacityRow: some View {
        VStack(spacing: ApexTheme.Space.xs) {
            HStack {
                PlaySectionLabel(text: "Opacity")
                Text("\(Int((slot.opacity * 100).rounded()))%")
                    .font(ApexTheme.numberFont(13))
                    .foregroundStyle(ApexTheme.Palette.textPrimary)
            }
            Slider(
                value: Binding(
                    get: { slot.opacity },
                    set: { store.setActiveSlotOpacity($0) }
                ),
                in: 0.0...1.0,
                onEditingChanged: { editing in
                    if editing && !isEditingOpacity {
                        store.pushUndoSnapshot()
                    }
                    isEditingOpacity = editing
                }
            )
            .tint(ApexTheme.Palette.action)
            .frame(minHeight: ApexTheme.minTarget)
            .accessibilityLabel("Opacity")
            .accessibilityValue("\(Int((slot.opacity * 100).rounded())) percent")
        }
    }

    private var glowRow: some View {
        Toggle(isOn: Binding(
            get: { slot.borderGlowEnabled },
            set: { newValue in
                if newValue != slot.borderGlowEnabled { store.toggleActiveSlotBorderGlow() }
            }
        )) {
            Label("Border Glow", systemImage: "sparkles")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(ApexTheme.Palette.textPrimary)
        }
        .tint(ApexTheme.Palette.action)
        .frame(minHeight: ApexTheme.minTarget)
        .padding(.horizontal, ApexTheme.Space.m)
        .background(ApexTheme.Palette.panel, in: RoundedRectangle(cornerRadius: ApexTheme.Radius.m, style: .continuous))
        .accessibilityLabel("Border Glow")
    }
}

// MARK: - Direct crop editor

/// Source tile with a draggable crop rectangle. Edges, corners and the body can be dragged;
/// each drag records exactly one undo snapshot (first change uses `recordUndo: true`).
struct PlayCropEditor: View {
    enum Handle: Hashable, CaseIterable {
        case topLeft, top, topRight, right, bottomRight, bottom, bottomLeft, left, body
    }

    @ObservedObject var store: ProjectStore
    let input: VisualInput
    let crop: NormalizedRect

    @State private var baseline: NormalizedRect?

    private static let minSize = 0.05
    private static let tileAspect: CGFloat = 16.0 / 9.0

    var body: some View {
        GeometryReader { geo in
            let size = geo.size
            let r = CGRect(
                x: crop.x * size.width, y: crop.y * size.height,
                width: crop.w * size.width, height: crop.h * size.height
            )
            ZStack(alignment: .topLeading) {
                // Source stand-in
                RoundedRectangle(cornerRadius: ApexTheme.Radius.s, style: .continuous)
                    .fill(PlayStyle.sourceGradient(for: input))
                Image(systemName: PlayStyle.sourceSymbol(for: input))
                    .font(.system(size: 34, weight: .semibold))
                    .foregroundStyle(Color.white.opacity(0.35))
                    .frame(width: size.width, height: size.height)

                // Dim everything outside the crop
                Path { p in
                    p.addRect(CGRect(origin: .zero, size: size))
                    p.addRect(r)
                }
                .fill(Color.black.opacity(0.6), style: FillStyle(eoFill: true))
                .allowsHitTesting(false)

                // Crop body (move)
                Rectangle()
                    .fill(Color.white.opacity(0.001))
                    .overlay(Rectangle().stroke(Color.white, lineWidth: 2))
                    .overlay(thirds)
                    .frame(width: r.width, height: r.height)
                    .offset(x: r.minX, y: r.minY)
                    .gesture(drag(.body, size: size))

                ForEach(Handle.allCases.filter { $0 != .body }, id: \.self) { handle in
                    handleView(handle)
                        .frame(width: ApexTheme.minTarget, height: ApexTheme.minTarget)
                        .contentShape(Rectangle())
                        .position(position(of: handle, in: r))
                        .gesture(drag(handle, size: size))
                }
            }
        }
        .aspectRatio(Self.tileAspect, contentMode: .fit)
        .padding(ApexTheme.Space.l)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Crop rectangle")
        .accessibilityValue(
            "x \(pct(crop.x)), y \(pct(crop.y)), width \(pct(crop.w)), height \(pct(crop.h))"
        )
        .accessibilityHint("Drag edges or corners to crop. Use the presets below for exact crops.")
    }

    private func pct(_ v: Double) -> String { "\(Int((v * 100).rounded())) percent" }

    private var thirds: some View {
        GeometryReader { g in
            Path { p in
                for i in 1...2 {
                    let x = g.size.width * CGFloat(i) / 3
                    let y = g.size.height * CGFloat(i) / 3
                    p.move(to: CGPoint(x: x, y: 0)); p.addLine(to: CGPoint(x: x, y: g.size.height))
                    p.move(to: CGPoint(x: 0, y: y)); p.addLine(to: CGPoint(x: g.size.width, y: y))
                }
            }
            .stroke(Color.white.opacity(0.25), lineWidth: 0.5)
        }
        .allowsHitTesting(false)
    }

    @ViewBuilder
    private func handleView(_ handle: Handle) -> some View {
        switch handle {
        case .topLeft, .topRight, .bottomRight, .bottomLeft:
            RoundedRectangle(cornerRadius: 3)
                .fill(Color.white)
                .frame(width: 16, height: 16)
                .shadow(color: .black.opacity(0.5), radius: 2)
        case .top, .bottom:
            Capsule().fill(Color.white).frame(width: 24, height: 6)
                .shadow(color: .black.opacity(0.5), radius: 2)
        case .left, .right:
            Capsule().fill(Color.white).frame(width: 6, height: 24)
                .shadow(color: .black.opacity(0.5), radius: 2)
        case .body:
            EmptyView()
        }
    }

    private func position(of handle: Handle, in r: CGRect) -> CGPoint {
        switch handle {
        case .topLeft: return CGPoint(x: r.minX, y: r.minY)
        case .top: return CGPoint(x: r.midX, y: r.minY)
        case .topRight: return CGPoint(x: r.maxX, y: r.minY)
        case .right: return CGPoint(x: r.maxX, y: r.midY)
        case .bottomRight: return CGPoint(x: r.maxX, y: r.maxY)
        case .bottom: return CGPoint(x: r.midX, y: r.maxY)
        case .bottomLeft: return CGPoint(x: r.minX, y: r.maxY)
        case .left: return CGPoint(x: r.minX, y: r.midY)
        case .body: return CGPoint(x: r.midX, y: r.midY)
        }
    }

    private func drag(_ handle: Handle, size: CGSize) -> some Gesture {
        DragGesture(minimumDistance: 1)
            .onChanged { value in
                guard size.width > 0, size.height > 0 else { return }
                let isFirst = baseline == nil
                let base = baseline ?? crop
                if isFirst { baseline = crop }
                let dx = Double(value.translation.width / size.width)
                let dy = Double(value.translation.height / size.height)
                let next = Self.resize(base, handle: handle, dx: dx, dy: dy)
                store.setActiveSlotCrop(next, recordUndo: isFirst)
            }
            .onEnded { _ in baseline = nil }
    }

    /// Moves the dragged edges of `base` by `(dx, dy)` while the opposite edges stay pinned.
    static func resize(_ base: NormalizedRect, handle: Handle, dx: Double, dy: Double) -> NormalizedRect {
        var minX = base.minX, maxX = base.maxX, minY = base.minY, maxY = base.maxY

        if handle == .body {
            let x = min(max(base.x + dx, 0), 1 - base.w)
            let y = min(max(base.y + dy, 0), 1 - base.h)
            return NormalizedRect(x: x, y: y, w: base.w, h: base.h)
        }

        let movesLeft = [.topLeft, .left, .bottomLeft].contains(handle)
        let movesRight = [.topRight, .right, .bottomRight].contains(handle)
        let movesTop = [.topLeft, .top, .topRight].contains(handle)
        let movesBottom = [.bottomLeft, .bottom, .bottomRight].contains(handle)

        if movesLeft { minX = min(max(base.minX + dx, 0), base.maxX - minSize) }
        if movesRight { maxX = max(min(base.maxX + dx, 1), base.minX + minSize) }
        if movesTop { minY = min(max(base.minY + dy, 0), base.maxY - minSize) }
        if movesBottom { maxY = max(min(base.maxY + dy, 1), base.minY + minSize) }

        return NormalizedRect(x: minX, y: minY, w: maxX - minX, h: maxY - minY)
    }
}
