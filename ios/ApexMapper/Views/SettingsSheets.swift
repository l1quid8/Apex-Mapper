import SwiftUI
import ApexCore

/// Project Settings popover matching Lazy Lighting's gear-icon menu on both Map and Play top bars.
struct ProjectSettingsPopover: View {
    @ObservedObject var store: ProjectStore
    var onOpenProjector: () -> Void
    var onOpenMappingDesign: () -> Void
    var onOpenGeneralSettings: () -> Void
    var onRename: () -> Void
    var onDismiss: () -> Void

    var body: some View {
        VStack(spacing: 12) {
            // Projector status row
            Button {
                onDismiss()
                onOpenProjector()
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: store.isExternalDisplayConnected ? "cable.connector" : "cable.connector.slash")
                        .font(.system(size: 18))
                        .foregroundStyle(store.isExternalDisplayConnected ? ApexTheme.Palette.live : ApexTheme.Palette.textSecondary)
                    Text(store.isExternalDisplayConnected ? "Projector Connected" : "Projector Not Connected")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(ApexTheme.Palette.textPrimary)
                    Spacer(minLength: 6)
                    ZStack {
                        Circle()
                            .stroke(ApexTheme.Palette.wash(0.28), lineWidth: 1.5)
                            .frame(width: 22, height: 22)
                        Circle()
                            .fill(store.isExternalDisplayConnected ? ApexTheme.Palette.live : ApexTheme.Palette.ink)
                            .frame(width: 11, height: 11)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(ApexTheme.Palette.wash(0.06), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(ApexTheme.Palette.wash(0.14), lineWidth: 1)
                )
            }
            .buttonStyle(.plain)

            toggleRow("Show Border", isOn: $store.preferences.showBorder)
            toggleRow("Snap Corners", isOn: $store.isSnappingEnabled)
            toggleRow("Mini-map Thumbnails", isOn: $store.preferences.miniMapThumbnails)

            actionRow("Mapping Style", systemImage: "squareshape.controlhandles.on.squareshape.controlhandles", prominent: false) {
                onDismiss()
                onOpenMappingDesign()
            }
            actionRow("General Settings", systemImage: "slider.horizontal.3", prominent: true) {
                onDismiss()
                onOpenGeneralSettings()
            }
            actionRow("Rename", systemImage: "pencil", prominent: false) {
                onDismiss()
                onRename()
            }
        }
        .padding(16)
        .frame(width: 296)
        .background(ApexTheme.Palette.raised, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(ApexTheme.Palette.wash(0.12), lineWidth: 1)
        )
        .shadow(color: ApexTheme.Palette.shade(0.55), radius: 18, y: 10)
    }

    private func toggleRow(_ title: String, isOn: Binding<Bool>) -> some View {
        Toggle(isOn: isOn) {
            Text(title)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(ApexTheme.Palette.textPrimary)
        }
        .tint(ApexTheme.Palette.action)
        .padding(.horizontal, 4)
    }

    private func actionRow(_ title: String, systemImage: String, prominent: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: systemImage)
                    .font(.system(size: 15, weight: .medium))
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
            }
            .foregroundStyle(prominent ? ApexTheme.Palette.onAction : ApexTheme.Palette.ink)
            .frame(maxWidth: .infinity, minHeight: 44)
            .background(
                prominent ? ApexTheme.Palette.action : ApexTheme.Palette.wash(0.10),
                in: RoundedRectangle(cornerRadius: 12, style: .continuous)
            )
        }
        .buttonStyle(ApexPressStyle())
    }
}

// MARK: - Mapping Design Sheet

/// Customizes Device & External mapping appearance (Fill / Grid / Checkerboard, colors, pin size, opacity, sections).
struct MappingDesignSheet: View {
    @ObservedObject var store: ProjectStore
    @Environment(\.dismiss) private var dismiss
    @State private var editingExternal = false

    private var styleBinding: Binding<MappingSurfaceStyle> {
        editingExternal ? $store.preferences.externalMappingStyle : $store.preferences.deviceMappingStyle
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    previewCard
                    surfacePicker
                    if !editingExternal {
                        pinSizeCard
                    }
                    patternPicker
                    colorRow("Primary Color", hex: Binding(
                        get: { styleBinding.wrappedValue.primaryColorHex },
                        set: { styleBinding.wrappedValue.primaryColorHex = $0 }
                    ))
                    colorRow("Secondary Color", hex: Binding(
                        get: { styleBinding.wrappedValue.secondaryColorHex },
                        set: { styleBinding.wrappedValue.secondaryColorHex = $0 }
                    ))
                    colorRow(editingExternal ? "Border Color" : "Border and Pin Color", remapsDefaults: false, hex: Binding(
                        get: { styleBinding.wrappedValue.borderColorHex },
                        set: { styleBinding.wrappedValue.borderColorHex = $0 }
                    ))
                    if !editingExternal {
                        opacityCard
                    }
                    sectionsCard
                    Button {
                        if editingExternal {
                            store.preferences.externalMappingStyle = .externalDefault
                        } else {
                            store.preferences.deviceMappingStyle = .deviceDefault
                        }
                    } label: {
                        Text("Restore to Defaults")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(ApexTheme.Palette.ink)
                            .frame(maxWidth: .infinity, minHeight: 48)
                            .background(ApexTheme.Palette.panel, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                    .buttonStyle(ApexPressStyle())
                }
                .padding(16)
            }
            .background(ApexTheme.Palette.base.ignoresSafeArea())
            .navigationTitle("Mapping Design")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "checkmark")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundStyle(ApexTheme.Palette.onInverse)
                            .frame(width: 34, height: 34)
                            .background(ApexTheme.Palette.inverseFill, in: Circle())
                    }
                    .accessibilityLabel("Done")
                }
            }
        }
    }

    private var previewCard: some View {
        let style = styleBinding.wrappedValue
        let primary = Color(studioHex: ApexTheme.mappingHex(style.primaryColorHex))
        let secondary = Color(studioHex: ApexTheme.mappingHex(style.secondaryColorHex))
        let border = Color(studioHex: style.borderColorHex)
        return ZStack {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(ApexTheme.Palette.panel)
            ZStack {
                MappingPatternShapeFill(
                    style: style,
                    primary: primary,
                    secondary: secondary,
                    border: border
                )
                .frame(width: 112, height: 112)
                .opacity(style.opacity)
                Rectangle()
                    .stroke(border, lineWidth: 1.8)
                    .frame(width: 112, height: 112)
                if !editingExternal {
                    let pin = CGFloat(style.pinSize)
                    ForEach([(0, 0), (1, 0), (1, 1), (0, 1)], id: \.0) { corner in
                        Circle()
                            .stroke(border, lineWidth: 2)
                            .frame(width: pin, height: pin)
                            .offset(
                                x: corner.0 == 0 ? -56 : 56,
                                y: corner.1 == 0 ? -56 : 56
                            )
                    }
                }
            }
        }
        .frame(height: 156)
    }

    private var surfacePicker: some View {
        HStack(spacing: 4) {
            surfaceButton("Device", systemImage: "iphone", selected: !editingExternal) {
                editingExternal = false
            }
            surfaceButton("External", systemImage: "videoprojector.fill", selected: editingExternal) {
                editingExternal = true
            }
        }
        .padding(4)
        .background(ApexTheme.Palette.panel, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private func surfaceButton(_ title: String, systemImage: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(selected ? ApexTheme.Palette.onAction : ApexTheme.Palette.textSecondary)
                .frame(maxWidth: .infinity, minHeight: 40)
                .background(selected ? ApexTheme.Palette.action : Color.clear, in: RoundedRectangle(cornerRadius: 9, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var pinSizeCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("Pin Size")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(ApexTheme.Palette.textSecondary)
                Spacer()
                Text("\(Int(styleBinding.wrappedValue.pinSize.rounded()))")
                    .font(ApexTheme.numberFont(13))
                    .foregroundStyle(ApexTheme.Palette.textPrimary)
            }
            Slider(value: styleBinding.pinSize, in: 20...56, step: 1)
                .tint(ApexTheme.Palette.action)
        }
    }

    private var patternPicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Pattern")
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(ApexTheme.Palette.textSecondary)
            HStack(spacing: 4) {
                ForEach(MappingFillPattern.allCases) { pat in
                    let isOn = styleBinding.wrappedValue.pattern == pat
                    Button {
                        styleBinding.wrappedValue.pattern = pat
                    } label: {
                        Text(pat.rawValue)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(isOn ? ApexTheme.Palette.onAction : ApexTheme.Palette.textSecondary)
                            .frame(maxWidth: .infinity, minHeight: 42)
                            .background(isOn ? ApexTheme.Palette.action : Color.clear, in: RoundedRectangle(cornerRadius: 9, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(4)
            .background(ApexTheme.Palette.panel, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
    }

    /// `remapsDefaults` mirrors how the canvas draws the colour: primary and secondary go through
    /// `ApexTheme.mappingHex`, the border is drawn exactly as stored.
    private func colorRow(_ title: String, remapsDefaults: Bool = true, hex: Binding<String>) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(ApexTheme.Palette.textPrimary)
            Spacer()
            ColorPicker("", selection: Binding(
                get: { Color(studioHex: remapsDefaults ? ApexTheme.mappingHex(hex.wrappedValue) : hex.wrappedValue) },
                set: { hex.wrappedValue = $0.studioHexString }
            ), supportsOpacity: false)
            .labelsHidden()
        }
        .padding(.horizontal, 16)
        .frame(minHeight: 52)
        .background(ApexTheme.Palette.panel, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private var opacityCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("Opacity")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(ApexTheme.Palette.textPrimary)
                Spacer()
                Text("\(Int((styleBinding.wrappedValue.opacity * 100).rounded()))%")
                    .font(ApexTheme.numberFont(14))
                    .foregroundStyle(ApexTheme.Palette.textSecondary)
            }
            Slider(value: styleBinding.opacity, in: 0.1...1.0)
                .tint(ApexTheme.Palette.action)
        }
    }

    private var sectionsCard: some View {
        let label = styleBinding.wrappedValue.pattern == .grid ? "Grid Sections" : "Checkerboard Sections"
        return HStack {
            Text(label)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(ApexTheme.Palette.textPrimary)
            Spacer()
            Button {
                styleBinding.wrappedValue.checkerboardSections = max(2, styleBinding.wrappedValue.checkerboardSections - 1)
            } label: {
                Image(systemName: "minus")
                    .frame(width: 36, height: 36)
                    .background(ApexTheme.Palette.panel, in: RoundedRectangle(cornerRadius: 8))
            }
            .buttonStyle(.plain)
            Text("\(styleBinding.wrappedValue.checkerboardSections)")
                .font(ApexTheme.numberFont(15))
                .frame(width: 34)
            Button {
                styleBinding.wrappedValue.checkerboardSections = min(16, styleBinding.wrappedValue.checkerboardSections + 1)
            } label: {
                Image(systemName: "plus")
                    .frame(width: 36, height: 36)
                    .background(ApexTheme.Palette.panel, in: RoundedRectangle(cornerRadius: 8))
            }
            .buttonStyle(.plain)
        }
    }
}

/// Renders Fill, Grid, or Checkerboard pattern cleanly in SwiftUI Canvas.
struct MappingPatternShapeFill: View {
    let style: MappingSurfaceStyle
    let primary: Color
    let secondary: Color
    let border: Color

    var body: some View {
        Canvas { ctx, size in
            let rect = CGRect(origin: .zero, size: size)
            switch style.pattern {
            case .fill:
                ctx.fill(Path(rect), with: .color(primary))
            case .grid:
                ctx.fill(Path(rect), with: .color(primary))
                let n = max(2, style.checkerboardSections)
                let dx = size.width / CGFloat(n)
                let dy = size.height / CGFloat(n)
                var path = Path()
                for i in 1..<n {
                    let x = CGFloat(i) * dx
                    let y = CGFloat(i) * dy
                    path.move(to: CGPoint(x: x, y: 0))
                    path.addLine(to: CGPoint(x: x, y: size.height))
                    path.move(to: CGPoint(x: 0, y: y))
                    path.addLine(to: CGPoint(x: size.width, y: y))
                }
                ctx.stroke(path, with: .color(secondary), lineWidth: 1)
            case .checkerboard:
                let n = max(2, style.checkerboardSections)
                let cellW = size.width / CGFloat(n)
                let cellH = size.height / CGFloat(n)
                for r in 0..<n {
                    for c in 0..<n {
                        let cell = CGRect(x: CGFloat(c) * cellW, y: CGFloat(r) * cellH, width: cellW + 0.5, height: cellH + 0.5)
                        let color = (r + c).isMultiple(of: 2) ? primary : secondary
                        ctx.fill(Path(cell), with: .color(color))
                    }
                }
            }
        }
    }
}

// MARK: - General Settings Sheet

/// Studio preferences sheet matching Lazy Lighting's General Settings (Orientation, Visual toggles, Output FPS/Res).
struct GeneralSettingsSheet: View {
    @ObservedObject var store: ProjectStore
    @ObservedObject var entitlements: EntitlementStore = .shared
    @Environment(\.dismiss) private var dismiss
    /// The paywall sheet lives on the root view, so this sheet closes first and asks for it on the way out.
    @State private var openPaywallOnClose = false
    @State private var showRemoteConnections = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("INTERFACE")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(ApexTheme.Palette.textSecondary)
                        Text("Switch between the new Focus interface and Classic v1.0 anytime without losing your project.")
                            .font(.caption)
                            .foregroundStyle(ApexTheme.Palette.textSecondary)
                        HStack(spacing: 4) {
                            ForEach(InterfaceStyle.allCases) { style in
                                let isOn = store.preferences.interfaceStyle == style
                                Button {
                                    store.setInterfaceStyle(style)
                                } label: {
                                    Text(style == .focus ? "New (Focus)" : "Classic (v1.0)")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundStyle(isOn ? ApexTheme.Palette.onAction : ApexTheme.Palette.textSecondary)
                                        .frame(maxWidth: .infinity, minHeight: 42)
                                        .background(
                                            isOn ? ApexTheme.Palette.action : Color.clear,
                                            in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        )
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel(style == .focus ? "New Focus interface" : "Classic v1.0 interface")
                                .accessibilityAddTraits(isOn ? .isSelected : [])
                            }
                        }
                        .padding(4)
                        .background(ApexTheme.Palette.panel, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }

                    appearanceSection

                    accentSection

                    remoteSection

                    VStack(spacing: 0) {
                        settingToggle(
                            "Disable App Animations",
                            subtitle: "App animations can cause visuals to lag or drop frames.",
                            isOn: $store.preferences.disableAppAnimations
                        )
                        Divider().overlay(ApexTheme.Palette.hairline)
                        settingToggle(
                            "Show project name",
                            subtitle: "Shows the project's name next to the settings icon in the top bar.",
                            isOn: $store.preferences.showProjectNameInTopBar
                        )
                    }
                    .background(ApexTheme.Palette.panel, in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                    VStack(alignment: .leading, spacing: 8) {
                        Text("PROJECTOR ORIENTATION")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(ApexTheme.Palette.textSecondary)
                        HStack(spacing: 4) {
                            ForEach(ProjectorOrientation.allCases) { orient in
                                let isOn = store.preferences.projectorOrientation == orient
                                Button {
                                    store.preferences.projectorOrientation = orient
                                } label: {
                                    Image(systemName: orient.symbolName)
                                        .font(.system(size: 18, weight: .medium))
                                        .foregroundStyle(isOn ? ApexTheme.Palette.onAction : ApexTheme.Palette.textSecondary)
                                        .frame(maxWidth: .infinity, minHeight: 44)
                                        .background(
                                            isOn ? ApexTheme.Palette.action : Color.clear,
                                            in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        )
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel(orient.rawValue)
                            }
                        }
                        .padding(4)
                        .background(ApexTheme.Palette.panel, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("VISUAL")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(ApexTheme.Palette.textSecondary)
                        VStack(spacing: 0) {
                            settingToggle(
                                "Enable Mask Mode",
                                subtitle: "Shows Mask and Cutout controls in the Fit tab.",
                                isOn: $store.preferences.enableMaskMode
                            )
                            Divider().overlay(ApexTheme.Palette.hairline)
                            settingToggle(
                                "Show shape outline in crop view",
                                subtitle: "Shows the most recently selected shape outline in Fit.",
                                isOn: $store.preferences.showShapeOutlineInCrop
                            )
                            Divider().overlay(ApexTheme.Palette.hairline)
                            settingToggle(
                                "Mute Imported Videos",
                                subtitle: "Turns off audio for videos you import into Play.",
                                isOn: $store.preferences.muteImportedVideos
                            )
                            Divider().overlay(ApexTheme.Palette.hairline)
                            settingToggle(
                                "Inverted layer order",
                                subtitle: "New layers appear at the left or top of lists instead of the end.",
                                isOn: $store.preferences.invertedLayerOrder
                            )
                        }
                        .background(ApexTheme.Palette.panel, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("OUTPUT")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(ApexTheme.Palette.textSecondary)
                        Text("Lower values reduce render load and can prevent drops.")
                            .font(.caption)
                            .foregroundStyle(ApexTheme.Palette.textSecondary)

                        VStack(alignment: .leading, spacing: 14) {
                            Text("FPS")
                                .font(.system(size: 15, weight: .semibold))
                            HStack(spacing: 4) {
                                ForEach([30, 60], id: \.self) { fps in
                                    let isOn = store.preferences.targetFPS == fps
                                    Button {
                                        store.preferences.targetFPS = fps
                                    } label: {
                                        Text("\(fps)")
                                            .font(.system(size: 14, weight: .semibold))
                                            .foregroundStyle(isOn ? ApexTheme.Palette.onAction : ApexTheme.Palette.textSecondary)
                                            .frame(maxWidth: .infinity, minHeight: 38)
                                            .background(isOn ? ApexTheme.Palette.action : Color.clear, in: Capsule())
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(3)
                            .background(ApexTheme.Palette.base, in: Capsule())

                            Text("Resolution")
                                .font(.system(size: 15, weight: .semibold))
                            HStack(spacing: 4) {
                                ForEach(OutputResolutionPreset.allCases) { preset in
                                    let isOn = store.preferences.outputResolution == preset
                                    Button {
                                        store.preferences.outputResolution = preset
                                    } label: {
                                        Text(preset.rawValue)
                                            .font(.system(size: 13, weight: .semibold))
                                            .foregroundStyle(isOn ? ApexTheme.Palette.onAction : ApexTheme.Palette.textSecondary)
                                            .frame(maxWidth: .infinity, minHeight: 38)
                                            .background(isOn ? ApexTheme.Palette.action : Color.clear, in: Capsule())
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(3)
                            .background(ApexTheme.Palette.base, in: Capsule())
                        }
                        .padding(14)
                        .background(ApexTheme.Palette.panel, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }

                    unlockSection

                    #if DEBUG
                    paywallDebugSection
                    #endif

                    BrandFooter()
                }
                .padding(16)
            }
            .background(ApexTheme.Palette.base.ignoresSafeArea())
            .navigationTitle("General Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(ApexTheme.Palette.ink)
                            .frame(width: 34, height: 34)
                            .background(ApexTheme.Palette.raised, in: Circle())
                    }
                    .accessibilityLabel("Close")
                }
            }
        }
        .sheet(isPresented: $showRemoteConnections) {
            RemoteConnectionsSheet()
        }
        .onDisappear {
            if openPaywallOnClose {
                openPaywallOnClose = false
                store.paywallReason = .manual
            }
        }
    }

    // MARK: Remote connections

    /// Nested under General Settings, never on the brand mark's top level. Pairing and machine
    /// management live here; the chevron under Play is only the quick swap.
    private var remoteSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("REMOTE CONNECTIONS")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(ApexTheme.Palette.textSecondary)
            Text("Control a desktop project over the local network. Your iPhone project stays separate.")
                .font(.caption)
                .foregroundStyle(ApexTheme.Palette.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            Button { showRemoteConnections = true } label: {
                HStack(spacing: 12) {
                    Image(systemName: "radio")
                        .font(.system(size: 16, weight: .semibold))
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Remote Connections")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(ApexTheme.Palette.textPrimary)
                        Text(remoteSummary)
                            .font(.system(size: 13))
                            .foregroundStyle(ApexTheme.Palette.textSecondary)
                    }
                    Spacer(minLength: 8)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(ApexTheme.Palette.textSecondary)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(ApexTheme.Palette.panel, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .buttonStyle(.plain)
            .accessibilityHint("Scan a QR code or enter a pairing code")
        }
    }

    private var remoteSummary: String {
        let count = RemoteSession.shared.machines.count
        if count == 0 { return "Scan a QR code to pair" }
        return count == 1 ? "1 paired machine" : "\(count) paired machines"
    }

    // MARK: Appearance

    private var appearanceSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("APPEARANCE")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(ApexTheme.Palette.textSecondary)
            Text("Light or Dark for the editing screens. The stage, canvas and projector output stay dark.")
                .font(.caption)
                .foregroundStyle(ApexTheme.Palette.textSecondary)
            HStack(spacing: 4) {
                ForEach(Appearance.allCases) { option in
                    let isOn = store.preferences.appearance == option
                    Button {
                        store.preferences.appearance = option
                    } label: {
                        Text(option.rawValue)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(isOn ? ApexTheme.Palette.onAction : ApexTheme.Palette.textSecondary)
                            .frame(maxWidth: .infinity, minHeight: 42)
                            .background(
                                isOn ? ApexTheme.Palette.action : Color.clear,
                                in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                            )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(option.rawValue) appearance")
                    .accessibilityAddTraits(isOn ? .isSelected : [])
                }
            }
            .padding(4)
            .background(ApexTheme.Palette.panel, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
    }

    // MARK: Accent

    private var accentSection: some View {
        let current = store.preferences.accentHex
        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("ACCENT COLOR")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(ApexTheme.Palette.textSecondary)
                Spacer()
                if current != nil {
                    Button("Reset") { store.preferences.accentHex = nil }
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(ApexTheme.Palette.textSecondary)
                        .accessibilityLabel("Reset accent color to default")
                }
            }
            Text("Buttons, selection and edit handles across the app.")
                .font(.caption)
                .foregroundStyle(ApexTheme.Palette.textSecondary)
            HStack(spacing: 10) {
                ForEach(AccentColor.presets, id: \.self) { hex in
                    let isOn = current == hex
                    Button {
                        store.preferences.accentHex = hex
                    } label: {
                        Circle()
                            .fill(Color(studioHex: hex))
                            .frame(width: 28, height: 28)
                            .overlay(Circle().stroke(ApexTheme.Palette.wash(isOn ? 0.95 : 0.12), lineWidth: isOn ? 2.5 : 1).padding(isOn ? -4 : 0))
                            .frame(maxWidth: .infinity, minHeight: ApexTheme.minTarget)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Accent \(hex)")
                    .accessibilityAddTraits(isOn ? .isSelected : [])
                }
                ColorPicker("Custom accent color", selection: Binding(
                    get: { ApexTheme.accent },
                    set: { store.preferences.accentHex = $0.studioHexString }
                ), supportsOpacity: false)
                .labelsHidden()
                .frame(minWidth: ApexTheme.minTarget, minHeight: ApexTheme.minTarget)
            }
            .padding(.horizontal, 8)
            .background(ApexTheme.Palette.panel, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
    }

    // MARK: Unlock

    private var unlockSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("APEX MAPPER")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(ApexTheme.Palette.textSecondary)
            VStack(spacing: 0) {
                if store.entitlement == .unlocked {
                    HStack(spacing: 12) {
                        Text("Apex Mapper Unlocked")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(ApexTheme.Palette.textPrimary)
                        Spacer(minLength: 8)
                        Image(systemName: "checkmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(ApexTheme.Palette.accentOnSurface)
                    }
                    .padding(16)
                    .accessibilityElement(children: .combine)
                } else {
                    unlockRow("Unlock Apex Mapper", detail: AnyView(MeterStatusLine(meter: store.outputMeter))) {
                        openPaywallOnClose = true
                        dismiss()
                    }
                    Divider().overlay(ApexTheme.Palette.hairline)
                    unlockRow("Restore Purchase", detail: nil) {
                        Task { await entitlements.restore() }
                    }
                    if case .failed(let message) = entitlements.purchaseState {
                        Text(message)
                            .font(.system(size: 13))
                            .foregroundStyle(ApexTheme.Palette.destructive)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 16)
                            .padding(.bottom, 12)
                    }
                }
            }
            .background(ApexTheme.Palette.panel, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
    }

    private func unlockRow(_ title: String, detail: AnyView?, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(ApexTheme.Palette.textPrimary)
                    if let detail {
                        detail
                            .font(ApexTheme.numberFont(13))
                            .foregroundStyle(ApexTheme.Palette.textSecondary)
                    }
                }
                Spacer(minLength: 8)
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(ApexTheme.Palette.textTertiary)
            }
            .padding(16)
            .frame(minHeight: ApexTheme.minTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    #if DEBUG
    private var paywallDebugSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("PAYWALL (DEBUG)")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(ApexTheme.Palette.textSecondary)
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 8) {
                    ApexButton("Reset meter", style: .quiet) { store.outputMeter.debugReset() }
                    ApexButton("Set usage to 9:50", style: .quiet) {
                        store.outputMeter.debugSetUsed(FreeTier.outputAllowance - 10)
                    }
                }
                ApexButton("End lock", style: .quiet) { store.outputMeter.debugExpireLock() }
                Text(debugStateText)
                    .font(.system(size: 12, design: .monospaced))
                    .foregroundStyle(ApexTheme.Palette.textSecondary)
                    .textSelection(.enabled)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(ApexTheme.Palette.panel, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
    }

    private var debugStateText: String {
        let state = store.outputMeter.state
        let lock = state.lock.map { "started \($0.startedWall.formatted()) uptime \(Int($0.startedUptime)) boot \($0.bootID)" } ?? "none"
        return [
            "entitlement: \(store.entitlement.rawValue) (store kit: \(entitlements.entitlement.rawValue))",
            "status: \(store.outputMeter.status)",
            "used: \(Int(state.usedSeconds)) s of \(Int(FreeTier.outputAllowance)) s",
            "lock: \(lock)",
            "tamper events: \(state.tamperEvents)",
            "output live: \(store.isOutputLive)",
            "shapes: \(store.document.mapping.warpViews.count), over cap: \(store.isProjectOverCap)",
            "watermark: \(store.isWatermarkActive)",
        ].joined(separator: "\n")
    }
    #endif

    private func settingToggle(_ title: String, subtitle: String, isOn: Binding<Bool>) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(ApexTheme.Palette.textPrimary)
                Text(subtitle)
                    .font(.system(size: 13))
                    .foregroundStyle(ApexTheme.Palette.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 8)
            Toggle("", isOn: isOn)
                .labelsHidden()
                .tint(ApexTheme.Palette.action)
        }
        .padding(16)
    }
}

// MARK: - Hex Color Helpers

extension Color {
    init(studioHex: String) {
        let digits = studioHex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        guard digits.count == 6, let value = UInt32(digits, radix: 16) else {
            self = ApexTheme.Palette.action
            return
        }
        self = Color(
            red: Double((value >> 16) & 0xFF) / 255.0,
            green: Double((value >> 8) & 0xFF) / 255.0,
            blue: Double(value & 0xFF) / 255.0
        )
    }

    var studioHexString: String {
        #if canImport(UIKit)
        var r: CGFloat = 0
        var g: CGFloat = 0
        var b: CGFloat = 0
        var a: CGFloat = 0
        UIColor(self).getRed(&r, green: &g, blue: &b, alpha: &a)
        return String(format: "#%02X%02X%02X", Int((r * 255).rounded()), Int((g * 255).rounded()), Int((b * 255).rounded()))
        #else
        return "#6454EC"
        #endif
    }
}

/// The free-projection countdown, observed on the meter so only this line redraws every second.
private struct MeterStatusLine: View {
    @ObservedObject var meter: OutputMeter

    var body: some View {
        switch meter.status {
        case .allowance(let remaining):
            Text("Free projection left: \(PaywallBanner.clock(remaining))")
        case .locked(_, let until):
            Text("Watermark until \(Text(until, style: .time))")
        }
    }
}
