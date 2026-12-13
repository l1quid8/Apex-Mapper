import SwiftUI
import ApexCore

/// Layer list: select, show/hide and delete shapes. Listed top-most first (the canvas draws and
/// hit-tests later shapes on top). Reordering is not offered: ProjectStore has no reorder action yet.
struct LayersSheet: View {
    @ObservedObject var store: ProjectStore
    @Environment(\.dismiss) private var dismiss

    private var rows: [(index: Int, warp: WarpView)] {
        Array(store.document.mapping.warpViews.enumerated()).map { ($0.offset, $0.element) }.reversed()
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Layers")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(ApexTheme.Palette.textPrimary)
                Spacer()
                ApexButton("Done", style: .quiet) { dismiss() }
            }
            .padding(.horizontal, ApexTheme.Space.l)
            .padding(.vertical, ApexTheme.Space.m)

            HStack {
                ApexSectionLabel("Top")
                Spacer()
                Text("\(store.document.mapping.warpViews.count) shapes")
                    .font(ApexTheme.numberFont(11))
                    .foregroundStyle(ApexTheme.Palette.textTertiary)
            }
            .padding(.horizontal, ApexTheme.Space.l)
            .padding(.bottom, ApexTheme.Space.xs)

            ScrollView {
                LazyVStack(spacing: ApexTheme.Space.s) {
                    ForEach(rows, id: \.warp.warpID) { row in
                        layerRow(index: row.index, warp: row.warp)
                    }
                }
                .padding(.horizontal, ApexTheme.Space.l)
                .padding(.bottom, ApexTheme.Space.l)
            }
        }
        .background(ApexTheme.Palette.base.ignoresSafeArea())
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .preferredColorScheme(.dark)
    }

    private func layerRow(index: Int, warp: WarpView) -> some View {
        let isSelected = warp.warpID == store.selectedWarpID
        let color = ApexTheme.quadColor(index: index)
        let canDelete = store.document.mapping.warpViews.count > 1
        return HStack(spacing: ApexTheme.Space.m) {
            Button {
                store.selectWarp(warp.warpID)
            } label: {
                HStack(spacing: ApexTheme.Space.m) {
                    QuadThumbnail(
                        points: warp.points,
                        color: color,
                        isVisible: warp.isVisible,
                        canvasAspect: store.effectiveCanvasAspectRatio
                    )
                    .frame(width: 56, height: 34)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Quad \(index + 1)")
                            .font(.system(size: 15, weight: .semibold).monospacedDigit())
                            .foregroundStyle(ApexTheme.Palette.textPrimary)
                        Text(warp.isVisible ? "Visible" : "Hidden")
                            .font(.system(size: 12))
                            .foregroundStyle(ApexTheme.Palette.textSecondary)
                    }
                    Spacer(minLength: 0)
                }
                .frame(minHeight: ApexTheme.minTarget)
                .contentShape(Rectangle())
            }
            .buttonStyle(ApexPressStyle())
            .accessibilityLabel("Quad \(index + 1)")
            .accessibilityValue(warp.isVisible ? "Visible" : "Hidden")
            .accessibilityAddTraits(isSelected ? .isSelected : [])

            ApexIconButton(
                systemImage: warp.isVisible ? "eye" : "eye.slash",
                accessibilityLabel: warp.isVisible ? "Hide quad \(index + 1)" : "Show quad \(index + 1)"
            ) {
                toggleVisibility(of: warp.warpID)
            }

            ApexIconButton(
                systemImage: "trash",
                accessibilityLabel: "Delete quad \(index + 1)",
                isEnabled: canDelete,
                tint: ApexTheme.Palette.destructive
            ) {
                store.selectWarp(warp.warpID)
                store.deleteSelectedQuad()
            }
        }
        .padding(ApexTheme.Space.s)
        .background(ApexTheme.Palette.panel, in: RoundedRectangle(cornerRadius: ApexTheme.Radius.m, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: ApexTheme.Radius.m, style: .continuous)
                .stroke(isSelected ? Color.white : ApexTheme.Palette.hairline, lineWidth: isSelected ? 2 : 1)
        )
    }

    /// The store toggles the selected quad only, so target it and then restore the prior selection.
    private func toggleVisibility(of warpID: String) {
        let previous = store.selectedWarpID
        store.selectWarp(warpID)
        store.toggleVisibilityForSelectedQuad()
        if previous != warpID { store.selectWarp(previous) }
    }
}
