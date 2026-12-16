import SwiftUI
import UniformTypeIdentifiers
import ApexCore

// MARK: - Scene chip

/// Centered header pill matching Lazy Lighting's `Scene 1` pill in Play mode.
struct SceneChip: View {
    let name: String
    let colorIndex: Int
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(name)
                .font(.system(size: 14, weight: .semibold))
                .minimumScaleFactor(0.8)
                .foregroundStyle(ApexTheme.Palette.textPrimary)
                .lineLimit(1)
                .padding(.horizontal, 16)
                .frame(height: 32)
                .background(ApexTheme.Palette.panel, in: Capsule())
                .overlay(Capsule().strokeBorder(ApexTheme.Palette.wash(0.22), lineWidth: 1))
                .frame(height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(ApexPressStyle())
        .accessibilityLabel("Scene: \(name)")
        .accessibilityHint("Opens the Scenes browser")
    }
}

// MARK: - Scenes sheet

/// Scenes sheet matching Lazy Lighting v4.3:
/// Top bar (`i` | `Scenes` | `✕`), horizontal columns of active purple + scene cards with live thumbnails
/// and green shape badges + inline `+ Add Scene`, plus pinned bottom cards for `+ Add Scene` and `Timeline`.
struct ScenesSheet: View {
    let state: ShowViewState
    let actions: ShowActions

    @Environment(\.dismiss) private var dismiss
    @State private var renaming: SceneCardModel?
    @State private var renameText = ""
    @State private var refusal: String?
    @State private var showInfo = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(alignment: .top, spacing: 14) {
                        ForEach(Array(state.scenes.enumerated()), id: \.element.id) { index, scene in
                            sceneColumn(scene, index: index)
                        }

                        // Inline dashed "+ Add Scene" card next to existing scenes
                        Button(action: actions.captureScene) {
                            HStack(spacing: 6) {
                                Image(systemName: "plus")
                                    .font(.system(size: 14, weight: .semibold))
                                Text("Add Scene")
                                    .font(.system(size: 14, weight: .semibold))
                            }
                            .foregroundStyle(ApexTheme.Palette.ink)
                            .frame(width: 160, height: 64)
                            .background(ApexTheme.Palette.panel.opacity(0.6), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .stroke(ApexTheme.Palette.wash(0.22), lineWidth: 1)
                            )
                        }
                        .buttonStyle(ApexPressStyle())
                        .accessibilityLabel("Capture current visuals as a new scene")
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 16)
                }

                Spacer(minLength: 16)

                // Pinned bottom action cards: "+ Add Scene" and "Timeline"
                VStack(spacing: 12) {
                    bottomActionCard(title: "Add Scene", systemImage: "plus") {
                        actions.captureScene()
                    }
                    bottomActionCard(title: "Timeline", systemImage: "rectangle.split.3x1.fill") {
                        dismiss()
                        actions.openTimeline()
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 20)
            }
            .background(ApexTheme.Palette.base.ignoresSafeArea())
            .navigationTitle("Scenes")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { showInfo = true } label: {
                        Image(systemName: "info")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(ApexTheme.Palette.ink)
                            .frame(width: 34, height: 34)
                            .background(ApexTheme.Palette.raised, in: Circle())
                    }
                    .accessibilityLabel("About Scenes")
                }
                ToolbarItem(placement: .confirmationAction) {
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
        .preferredColorScheme(ApexTheme.colorScheme)
        .alert("Scenes & Timeline", isPresented: $showInfo) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Each scene saves a complete look of visuals, crop, and effects across your mapped shapes. Tap Timeline to sequence scenes with live parameter fades and music.")
        }
        .alert("Rename Scene", isPresented: renameBinding, presenting: renaming) { scene in
            TextField("Name", text: $renameText)
                .accessibilityLabel("Scene name")
            Button("Cancel", role: .cancel) {}
            Button("Rename") {
                let trimmed = renameText.trimmingCharacters(in: .whitespacesAndNewlines)
                if !trimmed.isEmpty { actions.renameScene(scene.id, trimmed) }
            }
        }
        .alert("Can't Delete Scene", isPresented: refusalBinding) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(refusal ?? "")
        }
    }

    private func sceneColumn(_ scene: SceneCardModel, index: Int) -> some View {
        let isActive = scene.id == state.activeSceneID
        let colour = ShowSceneColor.color(scene.colorIndex)
        let visualNoun = scene.visualCount == 1 ? "1 visual" : "\(scene.visualCount) visuals"
        let shapeNoun = scene.shapeCount == 1 ? "1 shape" : "\(scene.shapeCount) shapes"

        return VStack(spacing: 12) {
            // Scene header pill card
            Button {
                actions.recallScene(scene.id)
            } label: {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(scene.name)
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(isActive ? ApexTheme.Palette.onAction : ApexTheme.Palette.ink)
                            .lineLimit(1)
                        Text(visualNoun)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(isActive ? ApexTheme.Palette.onAction.opacity(0.85) : ApexTheme.Palette.ink(0.6))
                    }
                    Spacer(minLength: 4)
                    if isActive {
                        Image(systemName: "checkmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(ApexTheme.Palette.onAction)
                            .frame(width: 24, height: 24)
                            .background(ApexTheme.Palette.markBacking, in: Circle())
                    } else {
                        Circle()
                            .fill(colour)
                            .frame(width: 9, height: 9)
                    }
                }
                .padding(.horizontal, 14)
                .frame(width: 160, height: 64)
                .background {
                    if isActive {
                        LinearGradient(
                            colors: [ApexTheme.Palette.action, colour.opacity(0.85)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    } else {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(ApexTheme.Palette.panel)
                            .overlay(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .stroke(ApexTheme.Palette.wash(0.12), lineWidth: 1)
                            )
                    }
                }
            }
            .buttonStyle(ApexPressStyle())
            .contextMenu { menu(for: scene) }

            // Scene thumbnail card with mint-green shape count pill
            Button {
                actions.recallScene(scene.id)
            } label: {
                ZStack(alignment: .bottomLeading) {
                    Group {
                        if let image = scene.thumbnail {
                            Image(uiImage: image).resizable().scaledToFill()
                        } else {
                            LinearGradient(
                                colors: [colour.opacity(0.7), ApexTheme.Palette.stage],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        }
                    }
                    .frame(width: 160, height: 90)
                    .background(ApexTheme.Palette.stage)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                    Text(shapeNoun)
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(ApexTheme.Palette.darkInk)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 3)
                        .background(ApexTheme.Palette.activeTab, in: Capsule())
                        .padding(8)
                }
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(isActive ? ApexTheme.Palette.wash(0.28) : ApexTheme.Palette.wash(0.08), lineWidth: 1)
                )
            }
            .buttonStyle(.plain)
            .contextMenu { menu(for: scene) }

            // Compact clip + options bar below thumbnail
            HStack(spacing: 6) {
                Button {
                    actions.appendClip(scene.id)
                } label: {
                    Label(scene.useCount > 0 ? "Add (×\(scene.useCount))" : "Add clip", systemImage: "film")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(ApexTheme.Palette.ink)
                        .frame(maxWidth: .infinity, minHeight: 36)
                        .background(ApexTheme.Palette.panel, in: RoundedRectangle(cornerRadius: 9, style: .continuous))
                }
                .buttonStyle(ApexPressStyle())
                .accessibilityLabel("Add \(scene.name) to Timeline")

                Menu { menu(for: scene) } label: {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(ApexTheme.Palette.ink)
                        .frame(width: 36, height: 36)
                        .background(ApexTheme.Palette.panel, in: RoundedRectangle(cornerRadius: 9, style: .continuous))
                }
                .accessibilityLabel("Options for \(scene.name)")
            }
            .frame(width: 160)
        }
        .accessibilityElement(children: .contain)
    }

    private func bottomActionCard(title: String, systemImage: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(ApexTheme.Palette.action)
                        .frame(width: 38, height: 38)
                    Image(systemName: systemImage)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(ApexTheme.Palette.onAction)
                }
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(ApexTheme.Palette.ink)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 14)
            .frame(maxWidth: .infinity, minHeight: 58)
            .background(ApexTheme.Palette.panel, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(ApexTheme.Palette.wash(0.08), lineWidth: 1)
            )
        }
        .buttonStyle(ApexPressStyle())
    }

    private var renameBinding: Binding<Bool> {
        Binding(get: { renaming != nil }, set: { if !$0 { renaming = nil } })
    }

    private var refusalBinding: Binding<Bool> {
        Binding(get: { refusal != nil }, set: { if !$0 { refusal = nil } })
    }

    @ViewBuilder
    private func menu(for scene: SceneCardModel) -> some View {
        Button {
            renameText = scene.name
            renaming = scene
        } label: { Label("Rename", systemImage: "pencil") }

        Menu {
            ForEach(0..<ShowSceneColor.count, id: \.self) { colour in
                Button {
                    actions.recolorScene(scene.id, colour)
                } label: {
                    if ShowSceneColor.wrapped(scene.colorIndex) == colour {
                        Label(ShowSceneColor.name(colour), systemImage: "checkmark")
                    } else {
                        Text(ShowSceneColor.name(colour))
                    }
                }
            }
        } label: { Label("Colour", systemImage: "paintpalette") }

        Button { actions.duplicateScene(scene.id) } label: { Label("Duplicate", systemImage: "plus.square.on.square") }
        Button { actions.appendClip(scene.id) } label: { Label("Add to Timeline", systemImage: "text.append") }
        Divider()
        Button(role: .destructive) {
            if let reason = actions.removeScene(scene.id) { refusal = reason }
        } label: { Label("Delete", systemImage: "trash") }
    }
}
