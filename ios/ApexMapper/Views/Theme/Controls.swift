import SwiftUI

// Apex Studio control kit. Shared by every Views lane; keep these signatures stable.
// Every control keeps a 44 pt hit target, reads colours from ApexTheme and never uses
// stock .bordered / .segmented / Toggle styling.

// MARK: - ApexButton

/// Text (and optional icon) button. `.primary` violet, `.quiet` raised charcoal,
/// `.destructive` red, `.inverse` white (used for the Play entry button).
struct ApexButton: View {
    enum Style {
        case primary
        case quiet
        case destructive
        case inverse
    }

    let title: String
    var systemImage: String?
    var style: Style = .primary
    var isEnabled: Bool = true
    let action: () -> Void

    init(
        _ title: String,
        systemImage: String? = nil,
        style: Style = .primary,
        isEnabled: Bool = true,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.systemImage = systemImage
        self.style = style
        self.isEnabled = isEnabled
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: ApexTheme.Space.s - 2) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .font(.system(size: 13, weight: .bold))
                }
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                    .lineLimit(1)
            }
            .padding(.horizontal, ApexTheme.Space.l)
            .frame(minHeight: ApexTheme.minTarget)
            .foregroundStyle(foreground)
            .background(background, in: RoundedRectangle(cornerRadius: ApexTheme.Radius.m, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: ApexTheme.Radius.m, style: .continuous)
                    .stroke(style == .quiet ? ApexTheme.Palette.hairline : .clear, lineWidth: 1)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(ApexPressStyle())
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1 : 0.4)
    }

    private var foreground: Color {
        switch style {
        case .primary: return ApexTheme.Palette.onAction
        case .destructive: return ApexTheme.Palette.stageInk
        case .quiet: return ApexTheme.Palette.textPrimary
        case .inverse: return ApexTheme.Palette.onInverse
        }
    }

    private var background: Color {
        switch style {
        case .primary: return ApexTheme.Palette.action
        case .quiet: return ApexTheme.Palette.raised
        case .destructive: return ApexTheme.Palette.destructive
        case .inverse: return ApexTheme.Palette.inverseFill
        }
    }
}

// MARK: - ApexIconButton

/// Square raised icon control (44 pt). `isActive` paints it mint; `tint` overrides the icon colour;
/// `fill` overrides the resting background (e.g. violet for an add action).
struct ApexIconButton: View {
    let systemImage: String
    let accessibilityLabel: String
    var isActive: Bool = false
    var isEnabled: Bool = true
    var tint: Color? = nil
    var fill: Color? = nil
    var size: CGFloat = ApexTheme.minTarget
    let action: () -> Void

    init(
        systemImage: String,
        accessibilityLabel: String,
        isActive: Bool = false,
        isEnabled: Bool = true,
        tint: Color? = nil,
        fill: Color? = nil,
        size: CGFloat = ApexTheme.minTarget,
        action: @escaping () -> Void
    ) {
        self.systemImage = systemImage
        self.accessibilityLabel = accessibilityLabel
        self.isActive = isActive
        self.isEnabled = isEnabled
        self.tint = tint
        self.fill = fill
        self.size = max(size, ApexTheme.minTarget)
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(isActive ? ApexTheme.Palette.darkInk : (tint ?? ApexTheme.Palette.textPrimary))
                .frame(width: size, height: size)
                .background(
                    isActive ? ApexTheme.Palette.activeTab : (fill ?? ApexTheme.Palette.raised),
                    in: RoundedRectangle(cornerRadius: ApexTheme.Radius.s + 2, style: .continuous)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: ApexTheme.Radius.s + 2, style: .continuous)
                        .stroke(ApexTheme.Palette.hairline, lineWidth: 1)
                )
                .contentShape(Rectangle())
        }
        .buttonStyle(ApexPressStyle())
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1 : 0.35)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityAddTraits(isActive ? .isSelected : [])
    }
}

// MARK: - ApexChip

/// Capsule chip with a 44 pt hit area. Selected chips fill with `tint` (mint by default).
struct ApexChip: View {
    let title: String
    var systemImage: String?
    var isSelected: Bool = false
    var tint: Color = ApexTheme.Palette.activeTab
    let action: () -> Void

    init(
        _ title: String,
        systemImage: String? = nil,
        isSelected: Bool = false,
        tint: Color = ApexTheme.Palette.activeTab,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.systemImage = systemImage
        self.isSelected = isSelected
        self.tint = tint
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .font(.system(size: 11, weight: .bold))
                }
                Text(title)
                    .font(.system(size: 13, weight: .semibold).monospacedDigit())
                    .lineLimit(1)
            }
            .padding(.horizontal, ApexTheme.Space.m)
            .frame(height: 32)
            .foregroundStyle(isSelected ? ApexTheme.Palette.darkInk : ApexTheme.Palette.textPrimary)
            .background(isSelected ? tint : ApexTheme.Palette.raised, in: Capsule())
            .overlay(Capsule().stroke(isSelected ? .clear : ApexTheme.Palette.hairline, lineWidth: 1))
            .frame(minHeight: ApexTheme.minTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(ApexPressStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

// MARK: - ApexSegmented

/// Custom segmented control: raised track, mint active segment, monospaced digits.
struct ApexSegmented<Value: Hashable>: View {
    @Binding var selection: Value
    let options: [Value]
    let title: (Value) -> String
    var accessibilityPrefix: String?

    init(
        selection: Binding<Value>,
        options: [Value],
        accessibilityPrefix: String? = nil,
        title: @escaping (Value) -> String
    ) {
        self._selection = selection
        self.options = options
        self.accessibilityPrefix = accessibilityPrefix
        self.title = title
    }

    var body: some View {
        HStack(spacing: 2) {
            ForEach(options, id: \.self) { option in
                let isSelected = option == selection
                Button {
                    selection = option
                } label: {
                    Text(title(option))
                        .font(.system(size: 13, weight: .semibold).monospacedDigit())
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .frame(maxWidth: .infinity, minHeight: ApexTheme.minTarget - 4)
                        .foregroundStyle(isSelected ? ApexTheme.Palette.darkInk : ApexTheme.Palette.textSecondary)
                        .background(
                            isSelected ? ApexTheme.Palette.activeTab : .clear,
                            in: RoundedRectangle(cornerRadius: ApexTheme.Radius.s, style: .continuous)
                        )
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(accessibilityPrefix.map { "\($0) \(title(option))" } ?? title(option))
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(2)
        .background(ApexTheme.Palette.raised, in: RoundedRectangle(cornerRadius: ApexTheme.Radius.s + 2, style: .continuous))
        .animation(.easeOut(duration: 0.15), value: selection)
    }
}

// MARK: - ApexSectionLabel

/// Small uppercase tracked heading for panel sections.
struct ApexSectionLabel: View {
    let text: String

    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text.uppercased())
            .font(ApexTheme.sectionLabelFont())
            .tracking(0.8)
            .foregroundStyle(ApexTheme.Palette.textSecondary)
            .accessibilityAddTraits(.isHeader)
    }
}

// MARK: - ApexSlider

/// Labelled custom slider with a violet fill, white thumb and monospaced value readout.
/// `onEditingChanged(true)` fires once when a drag begins and `(false)` when it ends, so the
/// caller can open a single undo entry per gesture.
struct ApexSlider: View {
    let label: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    var step: Double?
    var format: (Double) -> String
    var onEditingChanged: (Bool) -> Void

    @State private var isDragging = false

    init(
        _ label: String,
        value: Binding<Double>,
        in range: ClosedRange<Double> = 0...1,
        step: Double? = nil,
        format: @escaping (Double) -> String = { "\(Int(($0 * 100).rounded()))%" },
        onEditingChanged: @escaping (Bool) -> Void = { _ in }
    ) {
        self.label = label
        self._value = value
        self.range = range
        self.step = step
        self.format = format
        self.onEditingChanged = onEditingChanged
    }

    var body: some View {
        VStack(alignment: .leading, spacing: ApexTheme.Space.xs) {
            HStack {
                Text(label)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(ApexTheme.Palette.textPrimary)
                Spacer(minLength: ApexTheme.Space.s)
                Text(format(value))
                    .font(ApexTheme.numberFont())
                    .foregroundStyle(ApexTheme.Palette.textSecondary)
            }
            GeometryReader { geo in
                let width = max(geo.size.width, 1)
                let fraction = fractionFor(value)
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(ApexTheme.Palette.raised)
                        .frame(height: 6)
                    Capsule()
                        .fill(ApexTheme.Palette.action)
                        .frame(width: max(6, width * fraction), height: 6)
                    Circle()
                        .fill(ApexTheme.Palette.stageInk)
                        .frame(width: isDragging ? 24 : 20, height: isDragging ? 24 : 20)
                        .shadow(color: ApexTheme.Palette.shade(0.4), radius: 3, y: 1)
                        .offset(x: min(max(0, width * fraction - 10), width - 20))
                }
                .frame(maxHeight: .infinity)
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { drag in
                            if !isDragging {
                                isDragging = true
                                onEditingChanged(true)
                            }
                            value = valueFor(fraction: drag.location.x / width)
                        }
                        .onEnded { _ in
                            isDragging = false
                            onEditingChanged(false)
                        }
                )
            }
            .frame(height: ApexTheme.minTarget)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
        .accessibilityValue(format(value))
        .accessibilityAdjustableAction { direction in
            let increment = step ?? (range.upperBound - range.lowerBound) / 20
            switch direction {
            case .increment: value = clamp(value + increment)
            case .decrement: value = clamp(value - increment)
            @unknown default: break
            }
        }
    }

    private func fractionFor(_ v: Double) -> CGFloat {
        let span = range.upperBound - range.lowerBound
        guard span > 0 else { return 0 }
        return CGFloat((clamp(v) - range.lowerBound) / span)
    }

    private func valueFor(fraction: CGFloat) -> Double {
        let f = Double(min(max(fraction, 0), 1))
        var raw = range.lowerBound + f * (range.upperBound - range.lowerBound)
        if let step, step > 0 {
            raw = (raw / step).rounded() * step
        }
        return clamp(raw)
    }

    private func clamp(_ v: Double) -> Double {
        min(max(v, range.lowerBound), range.upperBound)
    }
}

// MARK: - Panel surface

extension View {
    /// Charcoal rounded panel with a hairline border, used for inspector and sheet sections.
    func apexPanel(padding: CGFloat = ApexTheme.Space.m + 2) -> some View {
        self
            .padding(padding)
            .background(ApexTheme.Palette.panel, in: RoundedRectangle(cornerRadius: ApexTheme.Radius.l, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: ApexTheme.Radius.l, style: .continuous)
                    .stroke(ApexTheme.Palette.hairline, lineWidth: 1)
            )
    }
}

/// Shared press feedback: slight dim and scale while touched.
struct ApexPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.75 : 1)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeOut(duration: 0.1), value: configuration.isPressed)
    }
}

#if DEBUG
#Preview("Apex controls") {
    struct Demo: View {
        @State var seg = "16:9"
        @State var level = 0.6
        var body: some View {
            VStack(alignment: .leading, spacing: 16) {
                ApexSectionLabel("Controls")
                HStack {
                    ApexButton("Add", systemImage: "plus") {}
                    ApexButton("Cancel", style: .quiet) {}
                    ApexButton("Delete", style: .destructive) {}
                }
                ApexButton("Play", systemImage: "play.fill", style: .inverse) {}
                HStack {
                    ApexIconButton(systemImage: "arrow.uturn.backward", accessibilityLabel: "Undo") {}
                    ApexIconButton(systemImage: "grid", accessibilityLabel: "Grid", isActive: true) {}
                    ApexChip("Quad 1", isSelected: true) {}
                    ApexChip("Quad 2") {}
                }
                ApexSegmented(selection: $seg, options: ["16:9", "4:3", "1:1"]) { $0 }
                ApexSlider("Opacity", value: $level)
            }
            .apexPanel()
            .padding()
            .background(ApexTheme.Palette.base)
        }
    }
    return Demo()
}
#endif
