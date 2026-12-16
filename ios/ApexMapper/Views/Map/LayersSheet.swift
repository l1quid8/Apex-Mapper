import SwiftUI
import ApexCore

/// Layer list: select, show/hide and delete shapes. Listed top-most first (the canvas draws and
/// hit-tests later shapes on top). Translate the reversed display order back to document indices.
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

            List {
                ForEach(rows, id: \.warp.warpID) { row in
                    layerRow(index: row.index, warp: row.warp)
                        .listRowInsets(EdgeInsets(top: 3, leading: 8, bottom: 3, trailing: 8))
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                }
                .onMove { indices, destination in
                    let count = rows.count
                    store.moveWarp(fromOffsets: IndexSet(indices.map { count - 1 - $0 }),
                                   toOffset: count - destination)
                }
            }
            .listStyle(.plain)
            .environment(\.editMode, .constant(.active))
            .scrollContentBackground(.hidden)
        }
        .background(ApexTheme.Palette.base.ignoresSafeArea())
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .preferredColorScheme(ApexTheme.colorScheme)
    }

    private func layerRow(index: Int, warp: WarpView) -> some View {
        let isSelected = warp.warpID == store.selectedWarpID
        let color = ApexTheme.quadColor(index: index)
        let canDelete = store.document.mapping.warpViews.count > 1
        return HStack(spacing: 4) {
            Button {
                store.selectWarp(warp.warpID)
            } label: {
                HStack(spacing: 4) {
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
                store.toggleWarpVisibility(id: warp.warpID)
            }

            ApexIconButton(
                systemImage: "trash",
                accessibilityLabel: "Delete quad \(index + 1)",
                isEnabled: canDelete,
                tint: ApexTheme.Palette.destructive
            ) {
                store.deleteWarp(id: warp.warpID)
            }
        }
        .padding(ApexTheme.Space.s)
        .background(ApexTheme.Palette.panel, in: RoundedRectangle(cornerRadius: ApexTheme.Radius.m, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: ApexTheme.Radius.m, style: .continuous)
                .stroke(isSelected ? ApexTheme.Palette.ink : ApexTheme.Palette.hairline, lineWidth: isSelected ? 2 : 1)
        )
    }
}
