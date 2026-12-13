import SwiftUI
import UniformTypeIdentifiers

// MARK: - Scene chip

/// Header chip showing the active scene. Tapping opens the Scenes browser.
struct SceneChip: View {
    let name: String
    let colorIndex: Int
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Text(name)
                    .font(.system(size: 13, weight: .medium))
                    .minimumScaleFactor(0.8)
                    .foregroundStyle(ApexTheme.Palette.textPrimary)
                    .lineLimit(1)
                Image(systemName: "chevron.down")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(ApexTheme.Palette.textSecondary)
            }
            .padding(.horizontal, 10)
            .frame(height: 32)
            .background(ApexTheme.Palette.panel, in: Capsule())
            .overlay(Capsule().strokeBorder(ApexTheme.Palette.hairline))
            .frame(height: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Scene: \(name)")
        .accessibilityHint("Opens the Scenes browser")
    }
}

// MARK: - Scenes sheet

/// Scene browser: recall, capture, rename, recolour, duplicate, add to timeline, delete and reorder.
struct ScenesSheet: View {
    let state: ShowViewState
    let actions: ShowActions

    @Environment(\.dismiss) private var dismiss
    @State private var renaming: SceneCardModel?
    @State private var renameText = ""
    @State private var refusal: String?

    private let columns = [GridItem(.adaptive(minimum: 150), spacing: ApexTheme.Space.m)]

    var body: some View {
        NavigationStack {
            ScrollView {
                Button(action: actions.captureScene) {
                    Label("Capture current look as a scene", systemImage: "plus")
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity, minHeight: 46)
                        .background(ApexTheme.Palette.action, in: RoundedRectangle(cornerRadius: 10))
                        .foregroundStyle(.white)
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .accessibilityLabel("Capture current visuals as a new scene")

                LazyVGrid(columns: columns, spacing: ApexTheme.Space.m) {
                    ForEach(Array(state.scenes.enumerated()), id: \.element.id) { index, scene in
                        VStack(spacing: 2) {
                            card(scene, index: index)
                            HStack {
                                Button { actions.appendClip(scene.id) } label: {
                                    Label("Add clip", systemImage: "film")
                                        .font(.footnote.weight(.medium))
                                        .frame(maxWidth: .infinity, minHeight: 44)
                                }
                                .accessibilityLabel("Add \(scene.name) to Timeline")
                                Menu { menu(for: scene) } label: {
                                    Image(systemName: "ellipsis").frame(width: 44, height: 44)
                                }
                                .accessibilityLabel("Options for \(scene.name)")
                            }
                            .foregroundStyle(.white)
                            .background(ApexTheme.Palette.panel, in: RoundedRectangle(cornerRadius: 8))
                        }
                    }
                }
                .padding(ApexTheme.Space.l)
                if state.scenes.isEmpty {
                    Text("No scenes yet. Capture the current visuals to make one.")
                        .font(.footnote)
                        .foregroundStyle(ApexTheme.Palette.textSecondary)
                        .padding()
                }
            }
            .background(ApexTheme.Palette.base)
            .navigationTitle("Scenes")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(ApexTheme.Palette.panel, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .frame(minHeight: ApexTheme.minTarget)
                }
            }
            .tint(.white)
        }
        .preferredColorScheme(.dark)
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

    private var renameBinding: Binding<Bool> {
        Binding(get: { renaming != nil }, set: { if !$0 { renaming = nil } })
    }

    private var refusalBinding: Binding<Bool> {
        Binding(get: { refusal != nil }, set: { if !$0 { refusal = nil } })
    }

    // MARK: Card

    @ViewBuilder
    private func card(_ scene: SceneCardModel, index: Int) -> some View {
        let isActive = scene.id == state.activeSceneID
        Button { actions.recallScene(scene.id) } label: {
            SceneCardView(scene: scene, isActive: isActive)
        }
        .buttonStyle(.plain)
        .contextMenu { menu(for: scene) }
        .draggable(scene.id) {
            SceneCardView(scene: scene, isActive: isActive)
                .frame(width: 150)
        }
        .dropDestination(for: String.self) { items, _ in
            guard let id = items.first,
                  let from = state.scenes.firstIndex(where: { $0.id == id }),
                  from != index else { return false }
            // List-style destination: index in the array before removal.
            actions.moveScene(IndexSet(integer: from), from < index ? index + 1 : index)
            return true
        } isTargeted: { _ in }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityLabel(scene, isActive: isActive))
        .accessibilityHint("Double-tap to recall this scene")
        .accessibilityAddTraits(isActive ? [.isButton, .isSelected] : .isButton)
        .accessibilityAction { actions.recallScene(scene.id) }
        .accessibilityAction(named: "Rename") { beginRename(scene) }
        .accessibilityAction(named: "Duplicate") { actions.duplicateScene(scene.id) }
        .accessibilityAction(named: "Add to Timeline") { actions.appendClip(scene.id) }
        .accessibilityAction(named: "Next colour") { actions.recolorScene(scene.id, ShowSceneColor.wrapped(scene.colorIndex + 1)) }
        .accessibilityAction(named: "Move earlier") {
            if index > 0 { actions.moveScene(IndexSet(integer: index), index - 1) }
        }
        .accessibilityAction(named: "Move later") {
            if index < state.scenes.count - 1 { actions.moveScene(IndexSet(integer: index), index + 2) }
        }
        .accessibilityAction(named: "Delete") { delete(scene) }
    }

    @ViewBuilder
    private func menu(for scene: SceneCardModel) -> some View {
        Button { beginRename(scene) } label: { Label("Rename", systemImage: "pencil") }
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
        } label: {
            Label("Colour", systemImage: "paintpalette")
        }
        Button { actions.duplicateScene(scene.id) } label: { Label("Duplicate", systemImage: "plus.square.on.square") }
        Button { actions.appendClip(scene.id) } label: { Label("Add to Timeline", systemImage: "text.append") }
        Divider()
        Button(role: .destructive) { delete(scene) } label: { Label("Delete", systemImage: "trash") }
    }

    private func beginRename(_ scene: SceneCardModel) {
        renameText = scene.name
        renaming = scene
    }

    private func delete(_ scene: SceneCardModel) {
        if let reason = actions.removeScene(scene.id) { refusal = reason }
    }

    private func accessibilityLabel(_ scene: SceneCardModel, isActive: Bool) -> String {
        var parts = [scene.name, ShowSceneColor.name(scene.colorIndex)]
        if isActive { parts.append("active") }
        switch scene.useCount {
        case 0: parts.append("not on timeline")
        case 1: parts.append("used once on timeline")
        default: parts.append("used \(scene.useCount) times on timeline")
        }
        return parts.joined(separator: ", ")
    }
}

/// Visual card: thumbnail (or colour tile), name, use-count badge and active highlight.
struct SceneCardView: View {
    let scene: SceneCardModel
    let isActive: Bool

    private var colour: Color { ShowSceneColor.color(scene.colorIndex) }

    var body: some View {
        VStack(alignment: .leading, spacing: ApexTheme.Space.s) {
            ZStack(alignment: .topTrailing) {
                Group {
                    if let image = scene.thumbnail {
                        Image(uiImage: image).resizable().scaledToFill()
                    } else {
                        LinearGradient(colors: [colour.opacity(0.85), colour.opacity(0.35)],
                                       startPoint: .topLeading, endPoint: .bottomTrailing)
                            .overlay(
                                Text(scene.name.prefix(1).uppercased())
                                    .font(.system(size: 34, weight: .bold, design: .rounded))
                                    .foregroundStyle(.white.opacity(0.85))
                            )
                    }
                }
                .frame(maxWidth: .infinity)
                .aspectRatio(16.0 / 9.0, contentMode: .fit)
                .background(ApexTheme.Palette.stage)
                .clipShape(RoundedRectangle(cornerRadius: ApexTheme.Radius.s))

                if scene.useCount > 0 {
                    Text("×\(scene.useCount)")
                        .font(ApexTheme.numberFont(11))
                        .foregroundStyle(ApexTheme.Palette.textPrimary)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(.black.opacity(0.6), in: Capsule())
                        .padding(6)
                }
            }

            HStack(spacing: ApexTheme.Space.s) {
                Circle().fill(colour).frame(width: 8, height: 8)
                Text(scene.name)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(ApexTheme.Palette.textPrimary)
                    .lineLimit(1)
                Spacer(minLength: 0)
                if isActive {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(ApexTheme.Palette.action)
                }
            }
            .frame(minHeight: 24)
        }
        .padding(ApexTheme.Space.s)
        .background(ApexTheme.Palette.panel, in: RoundedRectangle(cornerRadius: ApexTheme.Radius.m))
        .overlay(
            RoundedRectangle(cornerRadius: ApexTheme.Radius.m)
                .strokeBorder(isActive ? ApexTheme.Palette.action : ApexTheme.Palette.hairline,
                              lineWidth: isActive ? 2 : 1)
        )
        .contentShape(RoundedRectangle(cornerRadius: ApexTheme.Radius.m))
    }
}

#if DEBUG
private struct ScenesSheetPreviewHarness: View {
    @State private var model = ShowPreviewModel()
    @State private var showSheet = true

    var body: some View {
        VStack {
            SceneChip(name: activeScene?.name ?? "No Scene", colorIndex: activeScene?.colorIndex ?? 0) {
                showSheet = true
            }
            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(ApexTheme.Palette.base)
        .sheet(isPresented: $showSheet) {
            ScenesSheet(state: model.state, actions: model.actions)
        }
    }

    private var activeScene: SceneCardModel? {
        model.state.scenes.first { $0.id == model.state.activeSceneID }
    }
}

#Preview("Scenes sheet") {
    ScenesSheetPreviewHarness()
}

#Preview("Scene chip") {
    SceneChip(name: "Scene 1", colorIndex: 0) {}
        .padding()
        .background(ApexTheme.Palette.base)
}
#endif
