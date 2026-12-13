import SwiftUI
import UniformTypeIdentifiers
import ApexCore
import ApexMedia

/// Primary Apex Mapper workspace combining the live Metal mapping canvas with Mapping & Play controls.
struct RootEditorView: View {
    @ObservedObject var store: ProjectStore

    @State private var showProjectImporter = false
    @State private var showProjectExporter = false
    @State private var showVideoImporter = false
    @State private var showProjectorSettings = false
    @State private var exportDocument = MappingFileDocument(document: PresetLoader.makeBuiltIn(.starterCube))

    var body: some View {
        VStack(spacing: 0) {
            topToolbar

            if store.isExternalDisplayConnected {
                liveOutputBanner
            }

            if let message = store.statusMessage {
                statusBanner(message: message)
            }

            Spacer(minLength: 8)

            MappingCanvasView(store: store)
                .padding(.horizontal, 12)

            Spacer(minLength: 8)

            bottomInspector
        }
        .background(Color(red: 0.06, green: 0.065, blue: 0.085).ignoresSafeArea())
        .preferredColorScheme(.dark)
        .fileImporter(
            isPresented: $showProjectImporter,
            allowedContentTypes: [.json],
            allowsMultipleSelection: false
        ) { result in
            if case .success(let urls) = result, let url = urls.first {
                store.importMappingDocument(from: url)
            }
        }
        .fileExporter(
            isPresented: $showProjectExporter,
            document: exportDocument,
            contentType: .json,
            defaultFilename: "\(store.document.name).mapping"
        ) { result in
            switch result {
            case .success:
                store.statusMessage = "Exported \(store.document.name).mapping.json"
            case .failure(let error):
                store.statusMessage = "Export failed: \(error.localizedDescription)"
            }
        }
        .fileImporter(
            isPresented: $showVideoImporter,
            allowedContentTypes: [.movie, .mpeg4Movie, .quickTimeMovie],
            allowsMultipleSelection: false
        ) { result in
            if case .success(let urls) = result, let url = urls.first {
                store.importVideoForActiveSlot(from: url)
            }
        }
        .sheet(isPresented: $showProjectorSettings) {
            ProjectorSettingsSheet(store: store)
        }
    }

    private var liveOutputBanner: some View {
        let liveRed = Color(red: 1.0, green: 0.271, blue: 0.227)
        let accentBeam = Color(red: 0.843, green: 1.0, blue: 0.243)
        return HStack(spacing: 8) {
            Circle()
                .fill(liveRed)
                .frame(width: 7, height: 7)

            Button {
                showProjectorSettings = true
            } label: {
                HStack(spacing: 6) {
                    Text("ON AIR")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(liveRed)
                    if let res = store.externalDisplayResolutionLabel {
                        Text(res)
                            .font(.caption2.weight(.semibold).monospacedDigit())
                            .foregroundStyle(.white)
                    }
                    Text("· Edits live on projector")
                        .font(.caption2)
                        .foregroundStyle(Color.white.opacity(0.68))
                        .lineLimit(1)
                }
            }
            .buttonStyle(.plain)

            Spacer(minLength: 4)

            Button {
                store.toggleTestPattern()
            } label: {
                Label("Grid", systemImage: "grid")
                    .font(.caption2.weight(.semibold))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(
                        store.projectionSettings.showsTestPattern ? accentBeam : Color.white.opacity(0.10),
                        in: Capsule()
                    )
                    .foregroundStyle(store.projectionSettings.showsTestPattern ? Color.black : Color.white)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Toggle projector test pattern")
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(liveRed.opacity(0.14), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(liveRed.opacity(0.32), lineWidth: 1)
        )
        .padding(.horizontal, 14)
        .padding(.bottom, 4)
    }

    private func statusBanner(message: String) -> some View {
        HStack(spacing: 8) {
            Text(message)
                .font(.caption2.weight(.medium))
                .foregroundStyle(.white)
                .lineLimit(1)
            Spacer(minLength: 4)
            Button {
                store.dismissStatusMessage()
            } label: {
                Image(systemName: "xmark")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(Color.cyan.opacity(0.16), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
        .padding(.horizontal, 14)
        .padding(.bottom, 4)
    }

    private var topToolbar: some View {
        HStack(spacing: 10) {
            Menu {
                Section("Built-In Presets") {
                    ForEach(PresetLoader.BuiltInPreset.allCases) { preset in
                        Button(preset.rawValue) {
                            store.loadBuiltInPreset(preset)
                        }
                    }
                }
                Divider()
                Button {
                    showProjectImporter = true
                } label: {
                    Label("Import .mapping.json…", systemImage: "square.and.arrow.down")
                }
                Button {
                    exportDocument = store.makeExportDocument()
                    showProjectExporter = true
                } label: {
                    Label("Export .mapping.json…", systemImage: "square.and.arrow.up")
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
            .accessibilityLabel("Choose preset or import project")

            Spacer(minLength: 4)

            // External display status pill -> opens Projector settings sheet
            Button {
                showProjectorSettings = true
            } label: {
                let liveRed = Color(red: 1.0, green: 0.271, blue: 0.227)
                HStack(spacing: 5) {
                    Circle()
                        .fill(store.isExternalDisplayConnected ? liveRed : Color.white.opacity(0.32))
                        .frame(width: 7, height: 7)
                    if store.isExternalDisplayConnected {
                        Text(store.externalDisplayResolutionLabel.map { "LIVE \($0)" } ?? "LIVE")
                            .font(.caption2.weight(.bold).monospacedDigit())
                            .foregroundStyle(liveRed)
                            .lineLimit(1)
                    } else {
                        Text("No output")
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(Color.white.opacity(0.65))
                            .lineLimit(1)
                    }
                }
                .padding(.horizontal, 9)
                .padding(.vertical, 6)
                .background(
                    store.isExternalDisplayConnected ? liveRed.opacity(0.16) : Color.white.opacity(0.06),
                    in: Capsule()
                )
            }
            .buttonStyle(.plain)
            .accessibilityLabel(
                store.isExternalDisplayConnected
                    ? "External display connected, open projector settings"
                    : "No external display, open projector settings"
            )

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
                PlayInspectorView(store: store, onImportVideo: {
                    showVideoImporter = true
                })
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
}
