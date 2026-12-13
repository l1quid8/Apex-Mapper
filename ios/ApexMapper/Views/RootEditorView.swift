import SwiftUI
import ApexCore
import ApexMedia

/// Primary Apex Mapper workspace combining the live Metal mapping canvas with Mapping & Play controls.
struct RootEditorView: View {
    @ObservedObject var store: ProjectStore

    var body: some View {
        VStack(spacing: 0) {
            topToolbar

            Spacer(minLength: 8)

            MappingCanvasView(store: store)
                .padding(.horizontal, 12)

            Spacer(minLength: 8)

            bottomInspector
        }
        .background(Color(red: 0.06, green: 0.065, blue: 0.085).ignoresSafeArea())
        .preferredColorScheme(.dark)
    }

    private var topToolbar: some View {
        HStack(spacing: 10) {
            Menu {
                ForEach(PresetLoader.BuiltInPreset.allCases) { preset in
                    Button(preset.rawValue) {
                        store.loadBuiltInPreset(preset)
                    }
                }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "cube.transparent")
                        .foregroundStyle(.cyan)
                    Text(store.document.name)
                        .font(.subheadline.weight(.semibold))
                        .lineLimit(1)
                        .fixedSize(horizontal: true, vertical: false)
                    Image(systemName: "chevron.down")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color.white.opacity(0.08), in: Capsule())
            }
            .layoutPriority(1)
            .accessibilityLabel("Choose starter preset")

            Spacer(minLength: 4)

            // External display status indicator
            HStack(spacing: 4) {
                Circle()
                    .fill(store.isExternalDisplayConnected ? Color.green : Color.gray.opacity(0.6))
                    .frame(width: 7, height: 7)
                Image(systemName: store.isExternalDisplayConnected ? "display" : "display.trianglebadge.exclamationmark")
                    .font(.caption2)
                    .foregroundStyle(store.isExternalDisplayConnected ? .green : .secondary)
                if store.isExternalDisplayConnected {
                    Text("Live")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.green)
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
            .background(Color.white.opacity(0.06), in: Capsule())
            .accessibilityLabel(store.isExternalDisplayConnected ? "External display connected" : "No external display")

            Button {
                store.undo()
            } label: {
                Image(systemName: "arrow.uturn.backward")
                    .font(.subheadline.weight(.semibold))
                    .frame(width: 32, height: 32)
                    .background(Color.white.opacity(0.08), in: Circle())
            }
            .disabled(!store.canUndo)
            .opacity(store.canUndo ? 1.0 : 0.35)
            .accessibilityLabel("Undo")

            Button {
                store.addQuad()
            } label: {
                Label("Quad", systemImage: "plus")
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .background(Color.cyan, in: Capsule())
                    .foregroundStyle(.black)
            }
            .accessibilityLabel("Add Quad")
        }
        .padding(.horizontal, 14)
        .padding(.top, 10)
        .padding(.bottom, 8)
    }

    private var bottomInspector: some View {
        VStack(spacing: 10) {
            Picker("Mode", selection: $store.editorMode) {
                ForEach(EditorMode.allCases) { mode in
                    Text(mode.rawValue).tag(mode)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 14)

            if store.editorMode == .mapping {
                mappingControls
            } else {
                playControls
            }
        }
        .padding(.top, 10)
        .padding(.bottom, 14)
        .background(Color(red: 0.09, green: 0.10, blue: 0.13))
        .overlay(alignment: .top) {
            Divider().overlay(Color.white.opacity(0.12))
        }
    }

    private var mappingControls: some View {
        VStack(spacing: 10) {
            // Quad selector strip
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(Array(store.document.mapping.warpViews.enumerated()), id: \.element.warpID) { idx, warp in
                        let isSelected = warp.warpID == store.selectedWarpID
                        Button {
                            store.selectWarp(warp.warpID)
                        } label: {
                            HStack(spacing: 5) {
                                Circle()
                                    .fill(warp.isVisible ? (isSelected ? Color.black : Color.cyan) : Color.gray)
                                    .frame(width: 6, height: 6)
                                Text("Quad \(idx + 1)")
                                    .font(.caption.weight(.semibold))
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(
                                isSelected ? Color.cyan : Color.white.opacity(0.08),
                                in: Capsule()
                            )
                            .foregroundStyle(isSelected ? Color.black : Color.white)
                        }
                    }
                }
                .padding(.horizontal, 14)
            }

            // Action row: Snap toggle, Visibility, Duplicate, Delete
            HStack(spacing: 10) {
                Toggle(isOn: $store.isSnappingEnabled) {
                    Label("Snap", systemImage: "viewfinder")
                        .font(.caption.weight(.semibold))
                }
                .toggleStyle(.button)
                .tint(.cyan)

                Button {
                    store.toggleVisibilityForSelectedQuad()
                } label: {
                    let visible = store.selectedWarp?.isVisible ?? true
                    Label(visible ? "Hide" : "Show", systemImage: visible ? "eye.slash" : "eye")
                        .font(.caption.weight(.semibold))
                }
                .buttonStyle(.bordered)
                .tint(.white)

                Button {
                    store.duplicateSelectedQuad()
                } label: {
                    Label("Duplicate", systemImage: "plus.square.on.square")
                        .font(.caption.weight(.semibold))
                }
                .buttonStyle(.bordered)
                .tint(.white)

                Spacer()

                Button(role: .destructive) {
                    store.deleteSelectedQuad()
                } label: {
                    Image(systemName: "trash")
                        .font(.caption.weight(.semibold))
                }
                .buttonStyle(.bordered)
                .disabled(store.document.mapping.warpViews.count <= 1)
                .accessibilityLabel("Delete Selected Quad")
            }
            .padding(.horizontal, 14)
        }
    }

    private var playControls: some View {
        VStack(spacing: 10) {
            // Starter shader selector
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(StarterShaderID.allCases) { shader in
                        let isActive = store.activeSlot?.input.name == shader.rawValue
                        Button {
                            store.setActiveShader(shader)
                        } label: {
                            Text(shader.displayName)
                                .font(.caption.weight(.semibold))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 7)
                                .background(
                                    isActive ? Color.cyan : Color.white.opacity(0.08),
                                    in: Capsule()
                                )
                                .foregroundStyle(isActive ? Color.black : Color.white)
                        }
                    }
                }
                .padding(.horizontal, 14)
            }

            // Opacity + border glow controls for active slot
            if let slot = store.activeSlot {
                HStack(spacing: 12) {
                    Text("Opacity")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.secondary)
                    Slider(
                        value: Binding(
                            get: { slot.opacity },
                            set: { store.setActiveSlotOpacity($0) }
                        ),
                        in: 0.0...1.0
                    )
                    .tint(.cyan)
                    Text("\(Int((slot.opacity * 100).rounded()))%")
                        .font(.caption.monospacedDigit())
                        .frame(width: 38, alignment: .trailing)

                    Button {
                        store.toggleActiveSlotBorderGlow()
                    } label: {
                        Label("Glow", systemImage: "sparkles")
                            .font(.caption.weight(.semibold))
                    }
                    .buttonStyle(.bordered)
                    .tint(slot.borderGlowEnabled ? .cyan : .gray)
                }
                .padding(.horizontal, 14)
            }
        }
    }
}
