import SwiftUI
import ApexCore

/// Map-mode body matching Lazy Lighting v4.3:
/// Near-black workspace with fitted checkerboard/grid mapping canvas, Undo/Redo + Zoom pills,
/// Lazy Lighting contextual shape options (`Duplicate`, `Delete`, `|`, `Hide`, `Rounded` / `Sphere`,
/// `Flip`, `Precision`, `Layers`, `Snap`), and anchored shape deck with Add Shape sheet.
struct MapWorkspaceView: View {
    @ObservedObject var store: ProjectStore

    @State private var viewport = StageViewport.identity
    @State private var showsPrecision = false
    @State private var precisionTarget: PrecisionTarget = .corner(0)
    @State private var showsLayers = false
    @State private var showsAddShape = false

    private static let quickZoom: CGFloat = 2

    var body: some View {
        GeometryReader { geo in
            let isLandscape = geo.size.width > geo.size.height
            Group {
                if isLandscape {
                    HStack(spacing: 0) {
                        workspace
                        ScrollView {
                            controls(isLandscape: true)
                        }
                        .frame(width: ApexTheme.inspectorWidth)
                        .frame(maxHeight: .infinity, alignment: .bottom)
                        .background(ApexTheme.Palette.panel)
                        .overlay(alignment: .leading) {
                            Rectangle().fill(ApexTheme.Palette.hairline).frame(width: 1)
                        }
                    }
                } else {
                    VStack(spacing: 0) {
                        workspace
                        if showsPrecision {
                            ScrollView {
                                controls(isLandscape: false)
                            }
                            .frame(height: min(geo.size.height * 0.61, 435))
                            .background(ApexTheme.Palette.raised.ignoresSafeArea(edges: .bottom))
                        } else {
                            controls(isLandscape: false)
                                .fixedSize(horizontal: false, vertical: true)
                                .background(ApexTheme.Palette.raised.ignoresSafeArea(edges: .bottom))
                        }
                    }
                }
            }
        }
        .background(ApexTheme.Palette.base)
        .sheet(isPresented: $showsLayers) {
            LayersSheet(store: store)
        }
        .sheet(isPresented: $showsAddShape) {
            AddShapeSheet(store: store)
                .presentationDetents([.medium, .large])
        }
        .onChange(of: store.selectedWarpID) { _, id in
            if id == nil { showsPrecision = false }
        }
        .animation(store.preferences.disableAppAnimations ? nil : .easeInOut(duration: 0.18), value: store.selectedWarpID == nil)
        .animation(store.preferences.disableAppAnimations ? nil : .easeInOut(duration: 0.18), value: showsPrecision)
    }

    // MARK: - Workspace

    @Environment(\.verticalSizeClass) private var verticalSizeClass

    private var workspace: some View {
        ZStack(alignment: .topTrailing) {
            MappingCanvasView(
                store: store,
                viewport: $viewport,
                highlightedCorner: showsPrecision ? precisionTarget.cornerIndex : nil
            )
            .padding(.top, verticalSizeClass == .compact ? 0 : (showsPrecision ? 36 : (store.selectedWarp != nil ? 44 : 0)))
            .clipped()

            HStack(spacing: ApexTheme.Space.s) {
                StageHistory(store: store)
                zoomButton
            }
            .padding(ApexTheme.Space.s)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(ApexTheme.Palette.base)
        .clipped()
    }

    private var zoomButton: some View {
        let zoom = viewport.zoom
        let isZoomed = !viewport.isIdentity
        return Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                if isZoomed {
                    viewport = .identity
                } else {
                    viewport = StageViewport(zoom: Self.quickZoom, offset: .zero)
                }
            }
        } label: {
            Image(systemName: isZoomed ? "minus.magnifyingglass" : "plus.magnifyingglass")
                .font(.system(size: 16))
                .foregroundStyle(Color.white)
                .frame(width: 44, height: 44)
                .background(ApexTheme.Palette.raised, in: Circle())
                .shadow(color: .black.opacity(0.45), radius: 3, y: 2)
        }
        .buttonStyle(ApexPressStyle())
        .accessibilityLabel("Stage zoom")
        .accessibilityValue("\(Int((zoom * 100).rounded())) percent")
    }

    // MARK: - Controls

    @ViewBuilder
    private func controls(isLandscape: Bool) -> some View {
        VStack(spacing: 0) {
            if isLandscape { Spacer(minLength: 0) }
            if let selected = store.selectedWarp {
                if showsPrecision {
                    PrecisionPad(store: store, target: $precisionTarget)
                        .padding(.horizontal, ApexTheme.Space.m)
                        .padding(.top, ApexTheme.Space.s)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
                toolRow(selected: selected)
                    .transition(.opacity)
                Rectangle().fill(ApexTheme.Palette.hairline).frame(height: 1)
            }
            ShapeThumbnailStrip(store: store) {
                showsAddShape = true
            }
        }
    }

    private func toolRow(selected: WarpView) -> some View {
        let warps = store.document.mapping.warpViews
        let canDuplicate = QuadDuplicator.duplicatedCopy(
            of: selected.points,
            canvasRect: store.document.mapping.canvasRect
        ) != nil
        let isCircle = selected.kind == .sphere
        let isRounded = selected.cornerRadius > 0.01

        return ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: ApexTheme.Space.s) {
                toolButton("Duplicate", systemImage: "square.on.square", isEnabled: canDuplicate) {
                    store.duplicateSelectedQuad()
                }
                toolButton("Delete", systemImage: "trash", isEnabled: warps.count > 1, isDestructive: true) {
                    store.deleteSelectedQuad()
                }
                Rectangle()
                    .fill(Color.white.opacity(0.16))
                    .frame(width: 1, height: 28)
                    .padding(.horizontal, 2)
                toolButton(
                    selected.isVisible ? "Hide" : "Show",
                    systemImage: selected.isVisible ? "eye.slash" : "eye"
                ) {
                    store.toggleVisibilityForSelectedQuad()
                }
                if isCircle {
                    toolButton("Sphere", systemImage: "rotate.3d", isActive: selected.isSphere) {
                        store.toggleSelectedWarpSphere()
                    }
                } else {
                    toolButton("Rounded", systemImage: "square.dashed", isActive: isRounded) {
                        store.toggleSelectedWarpRounded()
                    }
                }
                toolButton("Flip", systemImage: "arrow.left.arrow.right") {
                    store.flipSelectedWarpHorizontal()
                }
                toolButton("Precision", systemImage: "scope", isActive: showsPrecision) {
                    showsPrecision.toggle()
                }
                toolButton("Layers", systemImage: "square.3.layers.3d") {
                    showsLayers = true
                }
                toolButton("Snap", systemImage: "dot.squareshape.split.2x2", isActive: store.isSnappingEnabled) {
                    store.isSnappingEnabled.toggle()
                }
            }
            .padding(.horizontal, ApexTheme.Space.m)
            .padding(.vertical, 8)
        }
    }

    private func toolButton(
        _ title: String,
        systemImage: String,
        isEnabled: Bool = true,
        isActive: Bool = false,
        isDestructive: Bool = false,
        action: @escaping () -> Void
    ) -> some View {
        let foreground: Color = isActive
            ? .white
            : (isDestructive ? ApexTheme.Palette.destructive : ApexTheme.Palette.textPrimary)
        return Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: systemImage)
                    .font(.system(size: 19, weight: .regular))
                Text(title)
                    .font(.system(size: 11, weight: .regular))
                    .lineLimit(1)
            }
            .foregroundStyle(foreground)
            .frame(minWidth: 56, minHeight: 62)
            .padding(.horizontal, isActive ? 4 : 0)
            .background(
                isActive ? ApexTheme.Palette.action : Color.clear,
                in: RoundedRectangle(cornerRadius: ApexTheme.Radius.m, style: .continuous)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(ApexPressStyle())
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1 : 0.35)
        .accessibilityLabel(title == "Delete" || title == "Duplicate" ? "\(title) quad" : title)
        .accessibilityAddTraits(isActive ? .isSelected : [])
    }
}
