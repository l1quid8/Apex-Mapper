import SwiftUI
import UniformTypeIdentifiers
import ApexCore

/// Full-screen project gallery: rendered stills of the current project and the built-in presets,
/// plus `.mapping.json` import and export through Files.
struct GalleryView: View {
    @ObservedObject var store: ProjectStore

    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var pendingPreset: PresetLoader.BuiltInPreset?
    @State private var showImporter = false
    @State private var showExporter = false
    @State private var exportDocument: MappingFileDocument?
    @State private var errorMessage: String?

    private let presets: [(preset: PresetLoader.BuiltInPreset, document: MappingDocument)] =
        PresetLoader.BuiltInPreset.allCases.map { ($0, PresetLoader.makeBuiltIn($0)) }

    var body: some View {
        VStack(spacing: 0) {
            header
            if let errorMessage {
                errorBanner(errorMessage)
            }
            ScrollView {
                VStack(alignment: .leading, spacing: ApexTheme.Space.xl) {
                    BrandLockup(height: 40)
                        .frame(maxWidth: .infinity)
                    currentProject
                    presetSection
                }
                .padding(ApexTheme.Space.l)
            }
        }
        .background(ApexTheme.Palette.base.ignoresSafeArea())
        .preferredColorScheme(ApexTheme.colorScheme)
        .confirmationDialog(
            "Load \(pendingPreset?.rawValue ?? "preset")?",
            isPresented: Binding(get: { pendingPreset != nil }, set: { if !$0 { pendingPreset = nil } }),
            titleVisibility: .visible,
            presenting: pendingPreset
        ) { preset in
            Button("Load \(preset.rawValue)") {
                store.loadBuiltInPreset(preset)
                dismiss()
            }
            Button("Cancel", role: .cancel) {}
        } message: { _ in
            Text("This replaces the current project. You can undo it from the editor.")
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack(spacing: ApexTheme.Space.s) {
            Button { dismiss() } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(ApexTheme.Palette.textPrimary)
                    .frame(width: ApexTheme.minTarget, height: ApexTheme.minTarget)
                    .background(ApexTheme.Palette.raised, in: RoundedRectangle(cornerRadius: ApexTheme.Radius.s))
            }
            .accessibilityLabel("Close gallery")

            Text("Gallery")
                .font(.headline)
                .foregroundStyle(ApexTheme.Palette.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .layoutPriority(1)
                .accessibilityAddTraits(.isHeader)

            Spacer(minLength: ApexTheme.Space.s)

            Button { showImporter = true } label: {
                headerActionLabel("Import", systemImage: "square.and.arrow.down", filled: false)
            }
            .accessibilityLabel("Import mapping file")
            .accessibilityHint("Opens a .mapping.json project from Files and replaces the current project")
            .fileImporter(isPresented: $showImporter, allowedContentTypes: [.json], allowsMultipleSelection: false) { result in
                switch result {
                case .success(let urls):
                    guard let url = urls.first else { return }
                    store.importMappingDocument(from: url)
                    if let message = store.lastOperationError {
                        errorMessage = message
                    } else {
                        dismiss()
                    }
                case .failure(let error):
                    errorMessage = "Import failed: \(error.localizedDescription)"
                }
            }

            Button {
                exportDocument = store.makeExportDocument()
                showExporter = true
            } label: {
                headerActionLabel("Export", systemImage: "square.and.arrow.up", filled: true)
            }
            .accessibilityLabel("Export mapping file")
            .accessibilityHint("Saves the current project as .mapping.json to Files")
            .fileExporter(
                isPresented: $showExporter,
                document: exportDocument,
                contentType: .json,
                defaultFilename: "\(store.document.name).mapping"
            ) { result in
                switch result {
                case .success:
                    store.statusMessage = "Exported \(store.document.name).mapping.json"
                    errorMessage = nil
                case .failure(let error):
                    errorMessage = "Export failed: \(error.localizedDescription)"
                }
            }
        }
        .padding(.horizontal, ApexTheme.Space.l)
        .padding(.top, ApexTheme.Space.s)
    }

    private func headerActionLabel(_ title: String, systemImage: String, filled: Bool) -> some View {
        // At accessibility text sizes the worded buttons would crowd the title out of the row, so they
        // drop to icons; the long-press large content viewer still shows the word.
        Label(title, systemImage: systemImage)
            .labelStyle(HeaderActionLabelStyle(iconOnly: dynamicTypeSize.isAccessibilitySize))
            .font(.subheadline.weight(.semibold))
            .lineLimit(1)
            .fixedSize()
            .foregroundStyle(filled ? ApexTheme.Palette.onAction : ApexTheme.Palette.textPrimary)
            .padding(.horizontal, ApexTheme.Space.m)
            .frame(minWidth: ApexTheme.minTarget, minHeight: ApexTheme.minTarget)
            .background(
                filled ? ApexTheme.Palette.action : ApexTheme.Palette.raised,
                in: RoundedRectangle(cornerRadius: ApexTheme.Radius.s)
            )
            .accessibilityShowsLargeContentViewer {
                Label(title, systemImage: systemImage)
            }
    }

    private func errorBanner(_ message: String) -> some View {
        HStack(spacing: ApexTheme.Space.s) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(ApexTheme.Palette.destructive)
                .accessibilityHidden(true)
            Text(message)
                .font(.footnote)
                .foregroundStyle(ApexTheme.Palette.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button { errorMessage = nil } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(ApexTheme.Palette.textSecondary)
                    .frame(width: ApexTheme.minTarget, height: ApexTheme.minTarget)
            }
            .accessibilityLabel("Dismiss error")
        }
        .padding(.leading, ApexTheme.Space.m)
        .background(ApexTheme.Palette.panel, in: RoundedRectangle(cornerRadius: ApexTheme.Radius.s))
        .padding(.horizontal, ApexTheme.Space.l)
        .padding(.top, ApexTheme.Space.s)
    }

    // MARK: - Sections

    private func sectionLabel(_ title: String) -> some View {
        Text(title.uppercased())
            .font(ApexTheme.sectionLabelFont())
            .tracking(0.8)
            .foregroundStyle(ApexTheme.Palette.textSecondary)
            .accessibilityAddTraits(.isHeader)
    }

    private var currentProject: some View {
        VStack(alignment: .leading, spacing: ApexTheme.Space.s) {
            sectionLabel("Current project")
            HStack(spacing: ApexTheme.Space.m) {
                still(for: store.document, renderWidth: 192)
                    .frame(width: 144)
                details(for: store.document)
                Spacer(minLength: 0)
            }
            .padding(ApexTheme.Space.m)
            .background(ApexTheme.Palette.panel, in: RoundedRectangle(cornerRadius: ApexTheme.Radius.l))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Current project, \(store.document.name), \(summary(for: store.document))")
        }
    }

    private var presetSection: some View {
        VStack(alignment: .leading, spacing: ApexTheme.Space.s) {
            sectionLabel("Starter presets")
            LazyVGrid(
                columns: [GridItem(.adaptive(minimum: 280), spacing: ApexTheme.Space.l)],
                alignment: .leading,
                spacing: ApexTheme.Space.l
            ) {
                ForEach(presets, id: \.preset) { entry in
                    presetCard(entry.preset, document: entry.document)
                }
            }
        }
    }

    private func presetCard(_ preset: PresetLoader.BuiltInPreset, document: MappingDocument) -> some View {
        Button { pendingPreset = preset } label: {
            VStack(alignment: .leading, spacing: ApexTheme.Space.m) {
                still(for: document, renderWidth: 400)
                details(for: document)
            }
            .padding(ApexTheme.Space.m)
            .background(ApexTheme.Palette.panel, in: RoundedRectangle(cornerRadius: ApexTheme.Radius.l))
            .contentShape(RoundedRectangle(cornerRadius: ApexTheme.Radius.l))
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(preset.rawValue), \(summary(for: document))")
        .accessibilityHint("Loads this preset, replacing the current project")
        .accessibilityAddTraits(.isButton)
    }

    private func still(for document: MappingDocument, renderWidth: CGFloat) -> some View {
        let aspect = document.mapping.projection.aspect.ratio ?? 16.0 / 9.0
        return ThumbnailView(
            subject: .document(document),
            renderSize: CGSize(width: renderWidth, height: (renderWidth / aspect).rounded())
        )
        .aspectRatio(aspect, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: ApexTheme.Radius.m))
        .overlay {
            RoundedRectangle(cornerRadius: ApexTheme.Radius.m)
                .strokeBorder(ApexTheme.Palette.hairline, lineWidth: 1)
        }
    }

    private func details(for document: MappingDocument) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(document.name)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(ApexTheme.Palette.textPrimary)
                .lineLimit(1)
            Text(summary(for: document))
                .font(ApexTheme.numberFont(12))
                .foregroundStyle(ApexTheme.Palette.textSecondary)
        }
    }

    private func summary(for document: MappingDocument) -> String {
        let quads = document.mapping.warpViews.count
        let slots = document.play.slots.count
        return "\(quads) \(quads == 1 ? "shape" : "shapes") · \(slots) \(slots == 1 ? "slot" : "slots")"
    }
}

/// Title-and-icon label that can collapse to its icon alone.
private struct HeaderActionLabelStyle: LabelStyle {
    let iconOnly: Bool

    func makeBody(configuration: Configuration) -> some View {
        if iconOnly {
            configuration.icon
        } else {
            Label(configuration)
        }
    }
}
