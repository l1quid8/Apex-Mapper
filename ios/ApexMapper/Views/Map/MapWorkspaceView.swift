import SwiftUI
import ApexCore

/// Map-mode body below the shell top bar: near-black workspace with the fitted canvas (editor-local
/// pinch zoom / pan), history, snapping and zoom in the top right, a contextual tool row while a quad is
/// selected, and the anchored shape strip. Portrait stacks; landscape moves the controls to a side column.
struct MapWorkspaceView: View {
    @ObservedObject var store: ProjectStore

    @State private var viewport = StageViewport.identity
    @State private var showsPrecision = false
    @State private var precisionTarget: PrecisionTarget = .corner(0)
    @State private var showsLayers = false

    private static let quickZoom: CGFloat = 2

    var body: some View {
        GeometryReader { geo in
            let isLandscape = geo.size.width > geo.size.height
            Group {
                if isLandscape {
                    HStack(spacing: 0) {
                        workspace
                        controls(isLandscape: true)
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
                        controls(isLandscape: false)
                            .background(ApexTheme.Palette.panel)
                            .overlay(alignment: .top) {
                                Rectangle().fill(ApexTheme.Palette.hairline).frame(height: 1)
                            }
                    }
                }
            }
        }
        .background(ApexTheme.Palette.base)
        .sheet(isPresented: $showsLayers) {
            LayersSheet(store: store)
        }
        .onChange(of: store.selectedWarpID) { _, id in
            if id == nil { showsPrecision = false }
        }
        .animation(.easeInOut(duration: 0.18), value: store.selectedWarpID == nil)
        .animation(.easeInOut(duration: 0.18), value: showsPrecision)
    }

    // MARK: - Workspace

    private var workspace: some View {
        ZStack(alignment: .topTrailing) {
            MappingCanvasView(
                store: store,
                viewport: $viewport,
                highlightedCorner: showsPrecision ? precisionTarget.cornerIndex : nil
            )
            .clipped()

            HStack(spacing: ApexTheme.Space.s) {
                ApexIconButton(
                    systemImage: "arrow.uturn.backward",
                    accessibilityLabel: "Undo",
                    isEnabled: store.canUndo
                ) {
                    store.undo()
                }
                ApexIconButton(
                    systemImage: "dot.squareshape.split.2x2",
                    accessibilityLabel: store.isSnappingEnabled ? "Snapping on" : "Snapping off",
                    isActive: store.isSnappingEnabled
                ) {
                    store.isSnappingEnabled.toggle()
                }
                zoomButton
            }
            .padding(ApexTheme.Space.m)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(ApexTheme.Palette.stage)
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
            Text(zoom < 1.05 ? "1×" : String(format: "%.1f×", Double(zoom)))
                .font(ApexTheme.numberFont(13))
                .foregroundStyle(isZoomed ? Color.black : ApexTheme.Palette.textPrimary)
                .frame(minWidth: ApexTheme.minTarget, minHeight: ApexTheme.minTarget)
                .padding(.horizontal, 2)
                .background(
                    isZoomed ? ApexTheme.Palette.activeTab : ApexTheme.Palette.raised,
                    in: RoundedRectangle(cornerRadius: ApexTheme.Radius.s + 2, style: .continuous)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: ApexTheme.Radius.s + 2, style: .continuous)
                        .stroke(ApexTheme.Palette.hairline, lineWidth: 1)
                )
        }
        .buttonStyle(ApexPressStyle())
        .accessibilityLabel("Stage zoom")
        .accessibilityValue("\(Int((zoom * 100).rounded())) percent")
        .accessibilityHint(isZoomed ? "Resets the stage view" : "Zooms the stage to 200 percent. Pinch to zoom, drag empty space to pan")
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
            ShapeThumbnailStrip(store: store)
        }
    }

    private func toolRow(selected: WarpView) -> some View {
        let warps = store.document.mapping.warpViews
        let index = warps.firstIndex(where: { $0.warpID == selected.warpID }) ?? 0
        let canDuplicate = QuadDuplicator.duplicatedCopy(
            of: selected.points,
            canvasRect: store.document.mapping.canvasRect
        ) != nil
        return ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: ApexTheme.Space.s) {
                HStack(spacing: 6) {
                    Circle().fill(ApexTheme.quadColor(index: index)).frame(width: 10, height: 10)
                    Text("Q\(index + 1)")
                        .font(ApexTheme.numberFont(13))
                        .foregroundStyle(ApexTheme.Palette.textPrimary)
                }
                .padding(.horizontal, ApexTheme.Space.s)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Selected quad \(index + 1)")

                toolButton("Duplicate", systemImage: "plus.square.on.square", isEnabled: canDuplicate) {
                    store.duplicateSelectedQuad()
                }
                toolButton(
                    selected.isVisible ? "Hide" : "Show",
                    systemImage: selected.isVisible ? "eye.slash" : "eye"
                ) {
                    store.toggleVisibilityForSelectedQuad()
                }
                toolButton("Precision", systemImage: "scope", isActive: showsPrecision) {
                    showsPrecision.toggle()
                }
                toolButton("Layers", systemImage: "square.3.layers.3d") {
                    showsLayers = true
                }
                toolButton("Delete", systemImage: "trash", isEnabled: warps.count > 1, isDestructive: true) {
                    store.deleteSelectedQuad()
                }
                toolButton("Deselect", systemImage: "xmark") {
                    store.selectWarp(nil)
                }
            }
            .padding(.horizontal, ApexTheme.Space.m)
            .padding(.vertical, ApexTheme.Space.s)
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
            ? .black
            : (isDestructive ? ApexTheme.Palette.destructive : ApexTheme.Palette.textPrimary)
        return Button(action: action) {
            VStack(spacing: 3) {
                Image(systemName: systemImage)
                    .font(.system(size: 16, weight: .semibold))
                Text(title)
                    .font(.system(size: 10, weight: .semibold))
                    .lineLimit(1)
            }
            .foregroundStyle(foreground)
            .frame(minWidth: 60, minHeight: 50)
            .background(
                isActive ? ApexTheme.Palette.activeTab : ApexTheme.Palette.raised,
                in: RoundedRectangle(cornerRadius: ApexTheme.Radius.s + 2, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: ApexTheme.Radius.s + 2, style: .continuous)
                    .stroke(isDestructive ? ApexTheme.Palette.destructive.opacity(0.4) : ApexTheme.Palette.hairline, lineWidth: 1)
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
