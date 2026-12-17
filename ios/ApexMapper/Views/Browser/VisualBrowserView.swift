import PhotosUI
import SwiftUI
import UniformTypeIdentifiers
import ApexCore
import ApexMedia
import ApexRender

/// Full-screen visual browser opened from add / replace. Lists only content that exists on this device:
/// the starter shaders, the generated demo loop and the videos and images the user has imported into local media.
/// Choosing an item applies it to the active slot and dismisses.
struct VisualBrowserView: View {
    @ObservedObject var store: ProjectStore
    var adding = false

    @Environment(\.dismiss) private var dismiss
    @State private var filter: VisualBrowserCategory = .all
    @State private var searchText: String = ""
    @State private var showSolidColorPicker = false
    @State private var pickedSolidColor: Color = ApexTheme.Palette.action
    @State private var demoURL: URL?
    @State private var localMedia: [URL] = []
    @State private var pendingDeletion: URL?
    @State private var showVideoImporter = false
    @State private var showPhotosPicker = false
    @State private var pickedPhotosItem: PhotosPickerItem?
    @State private var errorMessage: String?
    @State private var loading = false

    /// Fixed for the life of the sheet so shelves never reorder under the user's finger.
    private let shelfOrder = VisualBrowserCategory.shelves(on: Date())

    var body: some View {
        VStack(spacing: 0) {
            header
            if let errorMessage { errorBanner(errorMessage) }
            ScrollViewReader { reader in
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        searchBar
                        Text("Visuals")
                            .id("top")
                            .font(.system(size: 21, weight: .semibold))
                            .padding(.horizontal, 18)
                            .padding(.top, 8)
                        filterBar
                        if !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                            searchResultsGrid
                        } else if filter == .all {
                            ForEach(shelfOrder) { category in
                                shelf(category)
                                    .padding(.bottom, 5.5)
                            }
                        } else {
                            grid(filter)
                        }
                    }
                    .padding(.bottom, 24)
                }
                .onChange(of: filter) { reader.scrollTo("top", anchor: .top) }
            }
        }
        .background(ApexTheme.Palette.panel.ignoresSafeArea())
        .disabled(loading)
        .interactiveDismissDisabled(loading)
        .overlay {
            if loading { ProgressView("Loading visual").padding().background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12)) }
        }
        .fileImporter(
            isPresented: $showVideoImporter,
            allowedContentTypes: [.movie, .image],
            allowsMultipleSelection: false
        ) { result in
            switch result {
            case .success(let urls):
                if let url = urls.first { apply(.importFile(url)) }
            case .failure(let error):
                errorMessage = "Import failed: \(error.localizedDescription)"
            }
        }
        .photosPicker(
            isPresented: $showPhotosPicker,
            selection: $pickedPhotosItem,
            matching: .any(of: [.videos, .images]),
            preferredItemEncoding: .compatible
        )
        .onChange(of: pickedPhotosItem) {
            guard let item = pickedPhotosItem else { return }
            pickedPhotosItem = nil
            apply(.importPhotos(item))
        }
        .confirmationDialog(
            deletionTitle,
            isPresented: Binding(get: { pendingDeletion != nil }, set: { if !$0 { pendingDeletion = nil } }),
            titleVisibility: .visible,
            presenting: pendingDeletion
        ) { url in
            Button("Delete", role: .destructive) { delete(url) }
            Button("Cancel", role: .cancel) {}
        } message: { url in
            Text(deletionMessage(for: url))
        }
        .task { await loadMedia() }
        .sheet(isPresented: $showSolidColorPicker) {
            NavigationStack {
                VStack(spacing: 20) {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(pickedSolidColor)
                        .frame(height: 140)
                    ColorPicker("Solid Color", selection: $pickedSolidColor, supportsOpacity: false)
                        .padding(.horizontal, 16)
                        .frame(height: 52)
                        .background(ApexTheme.Palette.panel, in: RoundedRectangle(cornerRadius: 12))
                    Button {
                        store.setActiveSlotSolidColor(hex: pickedSolidColor.studioHexString, addingSlot: adding)
                        showSolidColorPicker = false
                        dismiss()
                    } label: {
                        Text("Apply Solid Color")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(ApexTheme.Palette.onAction)
                            .frame(maxWidth: .infinity, minHeight: 48)
                            .background(ApexTheme.Palette.action, in: RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(ApexPressStyle())
                    Spacer()
                }
                .padding(20)
                .background(ApexTheme.Palette.base.ignoresSafeArea())
                .navigationTitle("Solid Color")
                .navigationBarTitleDisplayMode(.inline)
            }
            .presentationDetents([.medium])
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            Button { dismiss() } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(ApexTheme.Palette.ink)
                    .frame(width: 36, height: 36)
                    .background(ApexTheme.Palette.raised, in: Circle())
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel("Close visuals")
            Spacer()
            Text("Select Visual").font(.headline)
            Spacer()
            Menu {
                if !store.isRemote {
                    Button { showPhotosPicker = true } label: {
                        Label("Photo or Video from Photos", systemImage: "photo.on.rectangle")
                    }
                    Button { showVideoImporter = true } label: {
                        Label("Photo or Video from Files", systemImage: "folder")
                    }
                }
                Button { showSolidColorPicker = true } label: {
                    Label("Solid Color", systemImage: "paintpalette.fill")
                }
                Button { apply(.demoLoop) } label: {
                    Label("Demo Video Loop", systemImage: "play.rectangle.fill")
                }
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(ApexTheme.Palette.ink)
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel("Import visual")
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 10)
        .padding(.top, 12)
        .padding(.bottom, 8)
        .overlay(alignment: .bottom) { Divider() }
    }

    /// White rounded `Search visuals` bar matching Lazy Lighting's Visual Browser.
    private var searchBar: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(Color(white: 0.42))
            TextField(
                "",
                text: $searchText,
                prompt: Text("Search visuals").foregroundStyle(Color(white: 0.45))
            )
                .font(.system(size: 15))
                .foregroundStyle(ApexTheme.Palette.darkInk)
                .tint(ApexTheme.Palette.onLightField)
                .autocorrectionDisabled()
            if !searchText.isEmpty {
                Button { searchText = "" } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(Color(white: 0.5))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 12)
        .frame(height: 42)
        .background(ApexTheme.Palette.stageInk, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(ApexTheme.Palette.hairline, lineWidth: 1)
        )
        .padding(.horizontal, 16)
        .padding(.top, 12)
        .padding(.bottom, 6)
    }

    private var searchResultsGrid: some View {
        let matches = (items(in: .shaders) + items(in: .video)).filter { $0.matches(searchText) }
        return VStack(alignment: .leading, spacing: ApexTheme.Space.m) {
            if matches.isEmpty {
                Text("No visuals match \"\(searchText)\".")
                    .font(.footnote)
                    .foregroundStyle(ApexTheme.Palette.textSecondary)
                    .padding(.top, 12)
            } else {
                LazyVGrid(
                    columns: [GridItem(.adaptive(minimum: 150), spacing: ApexTheme.Space.m)],
                    alignment: .leading,
                    spacing: ApexTheme.Space.l
                ) {
                    ForEach(matches) { item in
                        tile(item)
                    }
                }
            }
        }
        .padding(.horizontal, ApexTheme.Space.l)
        .padding(.top, 8)
    }

    private var filterBar: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(VisualBrowserCategory.rows, id: \.self) { row in
                HStack(spacing: 6) {
                    ForEach(row) { category in
                        let isOn = filter == category
                        Button {
                            filter = category
                        } label: {
                            Text(category.title)
                                .font(.system(size: 13, weight: .medium))
                                .lineLimit(1)
                                .minimumScaleFactor(0.82)
                                .padding(.horizontal, isOn ? 12 : 8)
                                .frame(minWidth: 44, minHeight: 29)
                                .foregroundStyle(isOn ? ApexTheme.Palette.onAction : Color.primary)
                                .background(isOn ? ApexTheme.Palette.action : Color.clear, in: Capsule())
                                .frame(minHeight: 38)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Show \(category.title)")
                        .accessibilityAddTraits(isOn ? .isSelected : [])
                    }
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 4)
        .padding(.bottom, 4)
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
        .padding(.bottom, ApexTheme.Space.s)
    }

    private func shelf(_ category: VisualBrowserCategory) -> some View {
        let entries = items(in: category)
        return VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(category.title)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(ApexTheme.Palette.textPrimary)
                Spacer()
                Button {
                    filter = category
                } label: {
                    Text("See all")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(ApexTheme.Palette.accentOnSurface)
                        .frame(minWidth: ApexTheme.minTarget, minHeight: ApexTheme.minTarget)
                }
                .accessibilityLabel("See all \(category.title)")
            }
            .accessibilityElement(children: .contain)
            .padding(.horizontal, ApexTheme.Space.l)

            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(alignment: .top, spacing: ApexTheme.Space.m) {
                    ForEach(entries) { item in
                        tile(item, shelf: category).frame(width: 108)
                    }
                    if category == .video && !store.isRemote {
                        importTile.frame(width: 108)
                    }
                }
                .padding(.horizontal, ApexTheme.Space.l)
            }
        }
    }

    private func grid(_ category: VisualBrowserCategory) -> some View {
        let entries = items(in: category)
        return VStack(alignment: .leading, spacing: ApexTheme.Space.m) {
            if category == .video && !store.isRemote && localMedia.isEmpty {
                Text("Photos and videos you import from Photos or Files appear here. Tap ⋯ on one to delete it.")
                    .font(.footnote)
                    .foregroundStyle(ApexTheme.Palette.textSecondary)
            } else if category == .video && store.isRemote && store.remoteMediaSources.isEmpty {
                Text("Media loaded on \(store.remoteTargetName) appears here. Import new files on the desktop.")
                    .font(.footnote)
                    .foregroundStyle(ApexTheme.Palette.textSecondary)
            }
            LazyVGrid(
                columns: [GridItem(.adaptive(minimum: 150), spacing: ApexTheme.Space.m)],
                alignment: .leading,
                spacing: ApexTheme.Space.l
            ) {
                ForEach(entries) { item in
                    tile(item)
                }
                if category == .video && !store.isRemote {
                    importTile
                }
            }
        }
        .padding(.horizontal, ApexTheme.Space.l)
    }

    private func tile(_ item: VisualBrowserItem, shelf: VisualBrowserCategory? = nil) -> some View {
        let isActive = isActive(item)
        return Button { apply(item.action) } label: {
            VStack(alignment: .leading, spacing: ApexTheme.Space.s) {
                ThumbnailView(subject: thumbnailSubject(for: item), renderSize: CGSize(width: 176, height: shelf == .lines ? 132 : 176))
                    .aspectRatio(shelf == .lines ? 4.0/3.0 : 0.8, contentMode: .fit)
                    .clipShape(RoundedRectangle(cornerRadius: shelf == .lines ? 2 : 8))
                    .overlay(alignment: .topTrailing) {
                        if isActive && !adding {
                            if shelf == nil {
                                RoundedRectangle(cornerRadius: 8)
                                    .strokeBorder(ApexTheme.Palette.accentOnSurface, lineWidth: 2)
                            } else {
                                Circle()
                                    .fill(ApexTheme.Palette.action)
                                    .overlay(Circle().stroke(ApexTheme.Palette.shade(0.6), lineWidth: 1))
                                    .frame(width: 8, height: 8)
                                    .padding(6)
                            }
                        }
                    }
                    .frame(minHeight: shelf == nil ? 0 : 134)
                if shelf == nil {
                    Text(item.title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(ApexTheme.Palette.textPrimary)
                        .lineLimit(1)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .contextMenu {
            if let url = item.deletableURL {
                Button(role: .destructive) { pendingDeletion = url } label: {
                    Label("Delete", systemImage: "trash")
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(item.title), \(item.subtitle)")
        .accessibilityHint(isActive ? "Currently on \(store.activeSlot?.name ?? "the active slot")" : "Applies to the active slot")
        .accessibilityAddTraits(isActive ? [.isButton, .isSelected] : .isButton)
        .accessibilityActions {
            if let url = item.deletableURL {
                Button("Delete") { pendingDeletion = url }
            }
        }
        .overlay(alignment: .topLeading) {
            if let url = item.deletableURL {
                Menu {
                    Button(role: .destructive) { pendingDeletion = url } label: {
                        Label("Delete", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(ApexTheme.Palette.ink)
                        .frame(width: 28, height: 28)
                        .background(ApexTheme.Palette.raised.opacity(0.92), in: Circle())
                        .overlay(Circle().strokeBorder(ApexTheme.Palette.wash(0.35), lineWidth: 1))
                        .frame(width: ApexTheme.minTarget, height: ApexTheme.minTarget)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel("More options for \(item.title)")
            }
        }
    }

    private var importTile: some View {
        Menu {
            Button { showPhotosPicker = true } label: {
                Label("From Photos", systemImage: "photo.on.rectangle")
            }
            Button { showVideoImporter = true } label: {
                Label("From Files", systemImage: "folder")
            }
        } label: {
            VStack(alignment: .leading, spacing: ApexTheme.Space.s) {
                ZStack {
                    RoundedRectangle(cornerRadius: ApexTheme.Radius.m)
                        .fill(ApexTheme.Palette.panel)
                    RoundedRectangle(cornerRadius: ApexTheme.Radius.m)
                        .strokeBorder(ApexTheme.Palette.accentOnSurface.opacity(0.7), style: StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
                    Image(systemName: "plus")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(ApexTheme.Palette.accentOnSurface)
                }
                .aspectRatio(16.0 / 9.0, contentMode: .fit)
                VStack(alignment: .leading, spacing: 1) {
                    Text("Import")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(ApexTheme.Palette.textPrimary)
                    Text("Photo or video")
                        .font(.caption)
                        .foregroundStyle(ApexTheme.Palette.textSecondary)
                }
                .multilineTextAlignment(.leading)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Import a photo or video from Photos or Files")
        .accessibilityAddTraits(.isButton)
    }

    // MARK: - Catalog

    private func items(in category: VisualBrowserCategory) -> [VisualBrowserItem] {
        switch category {
        case .all:
            return VisualBrowserCategory.shelves.flatMap { items(in: $0) }
        case .video:
            var result = [VisualBrowserItem(id: "demo", title: "Demo loop", subtitle: "Generated video", action: .demoLoop)]
            if store.isRemote {
                result += store.remoteMediaSources.map { source in
                    VisualBrowserItem(
                        id: "remote:\(source.id)",
                        title: source.title,
                        subtitle: source.kind == .image ? "Desktop Image" : "Desktop Video",
                        action: .remoteSource(source)
                    )
                }
            } else {
                result += localMedia.map { url in
                    VisualBrowserItem(
                        id: "media:\(url.lastPathComponent)",
                        title: url.deletingPathExtension().lastPathComponent,
                        subtitle: "\(Self.isImage(url) ? "Image" : "Video") · \(url.pathExtension.uppercased())",
                        action: .localFile(url)
                    )
                }
            }
            return result
        default:
            return category.sources.map {
                VisualBrowserItem(
                    id: "shader:\($0.rawValue)",
                    title: $0.displayName,
                    subtitle: "Shader",
                    keywords: $0.browserKeywords,
                    action: .shader($0)
                )
            }
        }
    }

    private func thumbnailSubject(for item: VisualBrowserItem) -> ThumbnailSubject? {
        switch item.action {
        case .shader(let shader): return .shader(shader)
        case .demoLoop: return demoURL.map(ThumbnailSubject.video)
        case .localFile(let url), .importFile(let url):
            return Self.isImage(url) ? .image(url) : .video(url)
        case .remoteSource, .importPhotos: return nil
        }
    }

    private func isActive(_ item: VisualBrowserItem) -> Bool {
        guard let input = store.activeSlot?.input else { return false }
        switch item.action {
        case .shader(let shader):
            return input.kind == .shader && input.name == shader.rawValue
        case .demoLoop:
            return input.kind == .video && input.name == MediaAssetStore.demoLoopName
        case .localFile(let url), .importFile(let url):
            return Self.input(input, refersTo: url)
        case .remoteSource(let source):
            return input.kind == source.kind && input.name == source.name
        case .importPhotos:
            return false
        }
    }

    // MARK: - Actions

    private func apply(_ action: VisualBrowserItem.Action) {
        guard !loading else { return }
        errorMessage = nil
        let sceneID = store.activeSceneID
        let slotID = store.activeSlot?.slotID
        let media = store.mediaStore
        loading = true
        Task {
            defer { loading = false }
            do {
                // Do not create an empty slot when the picker is cancelled or the copy fails.
                let input: VisualInput
                switch action {
                case .shader(let shader):
                    input = VisualInput(kind: .shader, name: shader.rawValue)
                case .demoLoop:
                    if store.isRemote {
                        input = VisualInput(kind: .video, name: MediaAssetStore.demoLoopName, ext: MediaAssetStore.demoLoopExt)
                    } else {
                        input = try await Task.detached { try media.ensureDemoLoopVideo() }.value
                    }
                case .remoteSource(let source):
                    input = VisualInput(kind: source.kind, name: source.name, ext: source.ext)
                case .localFile(let url), .importFile(let url):
                    let isImage = Self.isImage(url)
                    input = try await Task.detached {
                        isImage ? try media.importImage(from: url) : try media.importVideo(from: url)
                    }.value
                case .importPhotos(let item):
                    if item.supportedContentTypes.contains(where: { $0.conforms(to: .movie) }) {
                        guard let movie = try await item.loadTransferable(type: PickedMovie.self) else {
                            errorMessage = "That video could not be loaded from Photos."
                            return
                        }
                        defer { movie.discard() }
                        input = try await Task.detached { try media.importVideo(from: movie.url) }.value
                    } else {
                        guard let data = try await item.loadTransferable(type: Data.self) else {
                            errorMessage = "That photo could not be loaded from Photos."
                            return
                        }
                        let name = Self.photoName()
                        input = try await Task.detached { try media.importImage(data: data, suggestedName: name) }.value
                    }
                }
                guard store.activeSceneID == sceneID, store.activeSlot?.slotID == slotID else {
                    errorMessage = "The destination changed. Select a visual again."
                    return
                }
                store.beginUndoGroup()
                defer { store.endUndoGroup() }
                if adding || slotID == nil { store.addSlot() }
                guard let slot = store.activeSlot,
                      store.setSlotInput(input, sceneID: sceneID, slotID: slot.slotID) else {
                    errorMessage = "The selected slot is no longer available."
                    return
                }
                dismiss()
            } catch {
                errorMessage = "Import failed. \(error.localizedDescription)"
            }
        }
    }

    private func loadMedia() async {
        let mediaStore = store.mediaStore
        let result = await Task.detached(priority: .userInitiated) { () -> (URL?, [URL]) in
            let demo = (try? mediaStore.ensureDemoLoopVideo()).flatMap {
                mediaStore.resolveVideoURL(name: $0.name, ext: $0.ext ?? MediaAssetStore.demoLoopExt)
            }
            return (demo, mediaStore.importedMedia())
        }.value
        demoURL = result.0
        localMedia = result.1
    }

    // MARK: - Deleting imported media

    static func isImage(_ url: URL) -> Bool {
        if MediaAssetStore.imageExtensions.contains(url.pathExtension.lowercased()) { return true }
        return UTType(filenameExtension: url.pathExtension)?.conforms(to: .image) ?? false
    }

    /// `true` when `input` points at the stored file `url`.
    static func input(_ input: VisualInput, refersTo url: URL) -> Bool {
        guard input.kind == .video || input.kind == .image,
              let reference = MediaAssetStore.fileReference(for: input) else { return false }
        return reference.name == url.deletingPathExtension().lastPathComponent
            && reference.ext.lowercased() == url.pathExtension.lowercased()
    }

    /// A readable file name for a Photos item. Photos does not share the original file name, so this is
    /// based on the date the photo is imported.
    static func photoName(date: Date = Date()) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "'Photo' yyyy-MM-dd HH.mm.ss"
        return formatter.string(from: date)
    }

    /// Number of visuals in the whole project (every scene) that show the file at `url`.
    private func usageCount(of url: URL) -> Int {
        let slots = store.scenes.isEmpty ? store.document.play.slots : store.scenes.flatMap(\.slots)
        return slots.filter { Self.input($0.input, refersTo: url) }.count
    }

    private var deletionTitle: String {
        guard let url = pendingDeletion else { return "Delete?" }
        return "Delete \"\(url.deletingPathExtension().lastPathComponent)\"?"
    }

    private func deletionMessage(for url: URL) -> String {
        let uses = usageCount(of: url)
        let original = "The original in Photos or Files is not affected."
        guard uses > 0 else { return "This removes it from Apex Mapper. \(original)" }
        let inUse = uses == 1
            ? "It is used by 1 visual in this project, which will show black until you replace it."
            : "It is used by \(uses) visuals in this project, which will show black until you replace them."
        return "\(inUse) \(original)"
    }

    private func delete(_ url: URL) {
        pendingDeletion = nil
        do {
            try store.mediaStore.deleteMedia(at: url)
            localMedia.removeAll { $0 == url }
            ApexRender.ThumbnailRenderer.shared?.clearCache()
            store.mediaFilesDidChange()
        } catch {
            errorMessage = "Could not delete. \(error.localizedDescription)"
        }
    }
}

// MARK: - Model

enum VisualBrowserCategory: String, CaseIterable, Identifiable {
    case all = "All", lines = "Light Lines", pulse = "Pulse", orbs = "Orb visuals"
    case contours = "Contours", video = "Media", abstract = "Abstract", neon = "Neon"
    case geometric = "Geometric", psychedelic = "Psychedelic", christmas = "Christmas", shaders = "Shaders"

    var id: String { rawValue }
    var title: String { rawValue }

    static let rows: [[Self]] = [
        [.all, .lines, .pulse, .orbs], [.contours, .video, .abstract, .neon],
        [.geometric, .psychedelic, .christmas, .shaders]
    ]
    /// Every shelf, in its out-of-season order.
    static let shelves: [Self] = [
        .lines, .pulse, .orbs, .contours, .video, .abstract, .neon, .geometric, .psychedelic, .christmas
    ]

    /// Shelves in display order for `date`. The Christmas shelf leads from 15 November to
    /// 6 January and closes the list for the rest of the year.
    static func shelves(on date: Date, calendar: Calendar = .current) -> [Self] {
        let parts = calendar.dateComponents([.month, .day], from: date)
        let month = parts.month ?? 1
        let day = parts.day ?? 1
        let inSeason = (month == 11 && day >= 15) || month == 12 || (month == 1 && day <= 6)
        guard inSeason else { return shelves }
        return [.christmas] + shelves.filter { $0 != .christmas }
    }

    var sources: [StarterShaderID] {
        switch self {
        case .all, .video: return []
        case .lines: return [.starStrings, .thermalTide, .duskHills, .silverWeave, .dataRain, .icicleDrip, .pulseBars]
        case .pulse: return [.iceBow, .amberEcho, .ionField, .rosePetal, .fireworks, .warpStars, .emberFire]
        case .orbs: return [.spectrumOrb, .indigoCore, .mercury, .opal, .lavaLamp, .peppermintSwirl]
        case .contours: return [.trace, .laserGate, .ripple, .iris, .neonMaze, .poolLight]
        case .abstract: return [.aurora, .flowGradient, .chromaticSilk, .mirage, .nebula, .poolLight, .emberFire]
        case .neon: return [.laserGate, .starTunnel, .iceBow, .rosePetal, .retroGrid, .neonMaze, .dataRain]
        case .geometric:
            return [.honeycomb, .spinGlass, .discoTexture, .calibrationGrid, .mosaic, .sunburst, .retroGrid]
        case .psychedelic: return [.mirage, .starTunnel, .chromaticSilk, .spinGlass, .lavaLamp, .sunburst, .nebula]
        case .christmas:
            return [
                .firstSnow, .twinkleLights, .tinselTree, .candyCane, .frostCrystals, .giftWrap, .baubles,
                .nordicKnit, .northStar, .icicleDrip, .holidayPlaid, .peppermintSwirl, .emberFire
            ]
        case .shaders: return StarterShaderID.allCases
        }
    }
}

extension StarterShaderID {
    /// Lowercase words the browser search accepts for this shader besides its name:
    /// the shelves it sits on, then its own search terms.
    var browserKeywords: [String] {
        VisualBrowserCategory.shelves.filter { $0.sources.contains(self) }.map { $0.title.lowercased() }
            + searchTerms
    }
}

struct VisualBrowserItem: Identifiable, Hashable {
    enum Action: Hashable {
        case shader(StarterShaderID)
        case demoLoop
        /// A video or image already in the media store.
        case localFile(URL)
        /// A video or image picked in the Files app.
        case importFile(URL)
        /// A video or image already loaded on the paired desktop host.
        case remoteSource(RemoteMediaSource)
        /// A video or photo picked in Photos.
        case importPhotos(PhotosPickerItem)
    }

    let id: String
    let title: String
    let subtitle: String
    var keywords: [String] = []
    let action: Action

    /// The stored file this item shows, when the person may delete it. The demo loop and shaders return `nil`.
    var deletableURL: URL? {
        if case .localFile(let url) = action { return url }
        return nil
    }

    /// `true` when every word of `query` appears in the title, subtitle or keywords.
    /// "snow christmas" and "Christmas snow" find the same visuals.
    func matches(_ query: String) -> Bool {
        let words = query.lowercased().split(whereSeparator: \.isWhitespace)
        guard !words.isEmpty else { return true }
        let haystack = ([title, subtitle] + keywords).joined(separator: " ").lowercased()
        return words.allSatisfy { haystack.contains($0) }
    }
}
