import SwiftUI
import UniformTypeIdentifiers
import ApexCore
import ApexMedia

/// Full-screen visual browser opened from add / replace. Lists only content that exists on this device:
/// the starter shaders, the generated demo loop and videos the user has imported into local media.
/// Choosing an item applies it to the active slot and dismisses.
struct VisualBrowserView: View {
    @ObservedObject var store: ProjectStore
    var adding = false

    @Environment(\.dismiss) private var dismiss
    @State private var filter: VisualBrowserCategory = .all
    @State private var demoURL: URL?
    @State private var localVideos: [URL] = []
    @State private var showVideoImporter = false
    @State private var errorMessage: String?

    private static let videoExtensions: Set<String> = ["mp4", "mov", "m4v"]

    var body: some View {
        VStack(spacing: 0) {
            header
            filterBar
            if let errorMessage {
                errorBanner(errorMessage)
            }
            ScrollView {
                VStack(alignment: .leading, spacing: ApexTheme.Space.xl) {
                    switch filter {
                    case .all:
                        shelf(.shaders)
                        shelf(.video)
                    case .shaders, .video:
                        grid(filter)
                    }
                }
                .padding(.vertical, ApexTheme.Space.l)
            }
        }
        .background(ApexTheme.Palette.base.ignoresSafeArea())
        .preferredColorScheme(.dark)
        .disabled(!hasSlot)
        .overlay {
            if !hasSlot { noSlotNotice }
        }
        .fileImporter(
            isPresented: $showVideoImporter,
            allowedContentTypes: [.movie, .mpeg4Movie, .quickTimeMovie],
            allowsMultipleSelection: false
        ) { result in
            switch result {
            case .success(let urls):
                if let url = urls.first { apply(.importVideo(url)) }
            case .failure(let error):
                errorMessage = "Import failed: \(error.localizedDescription)"
            }
        }
        .task { await loadMedia() }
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
            .accessibilityLabel("Close visuals")

            VStack(alignment: .leading, spacing: 2) {
                Text("Visuals")
                    .font(.headline)
                    .foregroundStyle(ApexTheme.Palette.textPrimary)
                if let slot = store.activeSlot {
                    Text("Applies to \(slot.name)")
                        .font(.caption)
                        .foregroundStyle(ApexTheme.Palette.textSecondary)
                        .lineLimit(1)
                }
            }
            .accessibilityElement(children: .combine)

            Spacer(minLength: ApexTheme.Space.s)

            Button { showVideoImporter = true } label: {
                Label("Import video", systemImage: "square.and.arrow.down")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, ApexTheme.Space.m)
                    .frame(minHeight: ApexTheme.minTarget)
                    .background(ApexTheme.Palette.action, in: RoundedRectangle(cornerRadius: ApexTheme.Radius.s))
            }
            .accessibilityLabel("Import video from Files")
            .accessibilityHint("Copies the video into Apex and applies it to the active slot")
        }
        .padding(.horizontal, ApexTheme.Space.l)
        .padding(.top, ApexTheme.Space.s)
    }

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: ApexTheme.Space.s) {
                ForEach(VisualBrowserCategory.allCases) { category in
                    let isOn = filter == category
                    Button {
                        withAnimation(.easeOut(duration: 0.2)) { filter = category }
                    } label: {
                        Text(category.title)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(isOn ? Color.black : ApexTheme.Palette.textPrimary)
                            .padding(.horizontal, ApexTheme.Space.l)
                            .frame(minHeight: ApexTheme.minTarget)
                            .background(
                                Capsule().fill(isOn ? ApexTheme.Palette.activeTab : ApexTheme.Palette.raised)
                            )
                    }
                    .accessibilityLabel("Show \(category.title)")
                    .accessibilityAddTraits(isOn ? .isSelected : [])
                }
            }
            .padding(.horizontal, ApexTheme.Space.l)
            .padding(.vertical, ApexTheme.Space.m)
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
        .padding(.bottom, ApexTheme.Space.s)
    }

    private var noSlotNotice: some View {
        VStack(spacing: ApexTheme.Space.s) {
            Text("No slot to fill")
                .font(.headline)
                .foregroundStyle(ApexTheme.Palette.textPrimary)
            Text("Add a slot in Play, then choose a visual for it.")
                .font(.subheadline)
                .foregroundStyle(ApexTheme.Palette.textSecondary)
                .multilineTextAlignment(.center)
            Button("Close") { dismiss() }
                .font(.subheadline.weight(.semibold))
                .frame(minWidth: 88, minHeight: ApexTheme.minTarget)
                .background(ApexTheme.Palette.raised, in: RoundedRectangle(cornerRadius: ApexTheme.Radius.s))
                .foregroundStyle(ApexTheme.Palette.textPrimary)
        }
        .padding(ApexTheme.Space.xl)
        .background(ApexTheme.Palette.panel, in: RoundedRectangle(cornerRadius: ApexTheme.Radius.l))
        .padding(ApexTheme.Space.xl)
    }

    // MARK: - Shelves and grids

    private func shelf(_ category: VisualBrowserCategory) -> some View {
        let entries = items(in: category)
        return VStack(alignment: .leading, spacing: ApexTheme.Space.s) {
            HStack {
                Text(category.title.uppercased())
                    .font(ApexTheme.sectionLabelFont())
                    .tracking(0.8)
                    .foregroundStyle(ApexTheme.Palette.textSecondary)
                Text("\(entries.count)")
                    .font(ApexTheme.numberFont(11))
                    .foregroundStyle(ApexTheme.Palette.textTertiary)
                Spacer()
                Button {
                    withAnimation(.easeOut(duration: 0.2)) { filter = category }
                } label: {
                    Text("See all")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(ApexTheme.Palette.action)
                        .frame(minWidth: ApexTheme.minTarget, minHeight: ApexTheme.minTarget)
                }
                .accessibilityLabel("See all \(category.title)")
            }
            .accessibilityElement(children: .contain)
            .padding(.horizontal, ApexTheme.Space.l)

            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(alignment: .top, spacing: ApexTheme.Space.m) {
                    ForEach(entries) { item in
                        tile(item).frame(width: 168)
                    }
                    if category == .video {
                        importTile.frame(width: 168)
                    }
                }
                .padding(.horizontal, ApexTheme.Space.l)
            }
        }
    }

    private func grid(_ category: VisualBrowserCategory) -> some View {
        let entries = items(in: category)
        return VStack(alignment: .leading, spacing: ApexTheme.Space.m) {
            if category == .video && localVideos.isEmpty {
                Text("Videos you import from Files appear here.")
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
                if category == .video {
                    importTile
                }
            }
        }
        .padding(.horizontal, ApexTheme.Space.l)
    }

    private func tile(_ item: VisualBrowserItem) -> some View {
        let isActive = isActive(item)
        return Button { apply(item.action) } label: {
            VStack(alignment: .leading, spacing: ApexTheme.Space.s) {
                ThumbnailView(subject: thumbnailSubject(for: item), renderSize: CGSize(width: 192, height: 108))
                    .aspectRatio(16.0 / 9.0, contentMode: .fit)
                    .clipShape(RoundedRectangle(cornerRadius: ApexTheme.Radius.m))
                    .overlay {
                        RoundedRectangle(cornerRadius: ApexTheme.Radius.m)
                            .strokeBorder(isActive ? ApexTheme.Palette.activeTab : ApexTheme.Palette.hairline,
                                          lineWidth: isActive ? 2 : 1)
                    }
                    .overlay(alignment: .topTrailing) {
                        if isActive {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundStyle(Color.black, ApexTheme.Palette.activeTab)
                                .padding(ApexTheme.Space.s)
                        }
                    }
                VStack(alignment: .leading, spacing: 1) {
                    Text(item.title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(ApexTheme.Palette.textPrimary)
                        .lineLimit(1)
                    Text(item.subtitle)
                        .font(.caption)
                        .foregroundStyle(ApexTheme.Palette.textSecondary)
                        .lineLimit(1)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(item.title), \(item.subtitle)")
        .accessibilityHint(isActive ? "Currently on \(store.activeSlot?.name ?? "the active slot")" : "Applies to the active slot")
        .accessibilityAddTraits(isActive ? [.isButton, .isSelected] : .isButton)
    }

    private var importTile: some View {
        Button { showVideoImporter = true } label: {
            VStack(alignment: .leading, spacing: ApexTheme.Space.s) {
                ZStack {
                    RoundedRectangle(cornerRadius: ApexTheme.Radius.m)
                        .fill(ApexTheme.Palette.panel)
                    RoundedRectangle(cornerRadius: ApexTheme.Radius.m)
                        .strokeBorder(ApexTheme.Palette.action.opacity(0.7), style: StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
                    Image(systemName: "plus")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(ApexTheme.Palette.action)
                }
                .aspectRatio(16.0 / 9.0, contentMode: .fit)
                VStack(alignment: .leading, spacing: 1) {
                    Text("Import video")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(ApexTheme.Palette.textPrimary)
                    Text("From Files")
                        .font(.caption)
                        .foregroundStyle(ApexTheme.Palette.textSecondary)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Import video from Files")
        .accessibilityAddTraits(.isButton)
    }

    // MARK: - Catalog

    private var hasSlot: Bool { adding || !store.document.play.slots.isEmpty }

    private func items(in category: VisualBrowserCategory) -> [VisualBrowserItem] {
        switch category {
        case .all:
            return items(in: .shaders) + items(in: .video)
        case .shaders:
            return StarterShaderID.allCases.map {
                VisualBrowserItem(id: "shader:\($0.rawValue)", title: $0.displayName, subtitle: "Shader", action: .shader($0))
            }
        case .video:
            var result = [VisualBrowserItem(id: "demo", title: "Demo loop", subtitle: "Generated video", action: .demoLoop)]
            result += localVideos.map { url in
                VisualBrowserItem(
                    id: "video:\(url.lastPathComponent)",
                    title: url.deletingPathExtension().lastPathComponent,
                    subtitle: "Video · \(url.pathExtension.uppercased())",
                    action: .localVideo(url)
                )
            }
            return result
        }
    }

    private func thumbnailSubject(for item: VisualBrowserItem) -> ThumbnailSubject? {
        switch item.action {
        case .shader(let shader): return .shader(shader)
        case .demoLoop: return demoURL.map(ThumbnailSubject.video)
        case .localVideo(let url), .importVideo(let url): return .video(url)
        }
    }

    private func isActive(_ item: VisualBrowserItem) -> Bool {
        guard let input = store.activeSlot?.input else { return false }
        switch item.action {
        case .shader(let shader):
            return input.kind == .shader && input.name == shader.rawValue
        case .demoLoop:
            return input.kind == .video && input.name == MediaAssetStore.demoLoopName
        case .localVideo(let url), .importVideo(let url):
            return input.kind == .video
                && input.name == url.deletingPathExtension().lastPathComponent
                && (input.ext ?? "mp4").lowercased() == url.pathExtension.lowercased()
        }
    }

    // MARK: - Actions

    private func apply(_ action: VisualBrowserItem.Action) {
        guard hasSlot else { return }
        errorMessage = nil
        store.beginUndoGroup()
        defer { store.endUndoGroup() }
        if adding { store.addSlot() }
        switch action {
        case .shader(let shader):
            store.setActiveShader(shader)
            dismiss()
        case .demoLoop:
            let before = store.activeSlot?.input
            store.loadDemoVideoForActiveSlot()
            finishMediaChange(before: before)
        case .localVideo(let url), .importVideo(let url):
            let before = store.activeSlot?.input
            store.importVideoForActiveSlot(from: url)
            finishMediaChange(before: before)
        }
    }

    /// Store media actions report failure through `statusMessage` without changing the slot.
    private func finishMediaChange(before: VisualInput?) {
        let after = store.activeSlot?.input
        let failed = after == before && (store.statusMessage.map { $0.hasPrefix("Video error") || $0.hasPrefix("Import failed") } ?? false)
        if failed {
            errorMessage = store.statusMessage
        } else {
            dismiss()
        }
    }

    private func loadMedia() async {
        let mediaStore = store.mediaStore
        let videoExtensions = Self.videoExtensions
        let result = await Task.detached(priority: .userInitiated) { () -> (URL?, [URL]) in
            let demo = (try? mediaStore.ensureDemoLoopVideo()).flatMap {
                mediaStore.resolveVideoURL(name: $0.name, ext: $0.ext ?? MediaAssetStore.demoLoopExt)
            }
            let directory = mediaStore.mediaDirectory
            let keys: [URLResourceKey] = [.contentModificationDateKey, .isRegularFileKey]
            let contents = (try? FileManager.default.contentsOfDirectory(
                at: directory, includingPropertiesForKeys: keys, options: [.skipsHiddenFiles]
            )) ?? []
            let videos = contents
                .filter { videoExtensions.contains($0.pathExtension.lowercased()) }
                .filter { $0.deletingPathExtension().lastPathComponent != MediaAssetStore.demoLoopName }
                .map { url -> (URL, Date) in
                    let date = (try? url.resourceValues(forKeys: [.contentModificationDateKey]))?.contentModificationDate
                    // Rebuild from the store directory so re-applying resolves to the existing copy.
                    return (directory.appendingPathComponent(url.lastPathComponent), date ?? .distantPast)
                }
                .sorted { $0.1 > $1.1 }
                .map(\.0)
            return (demo, videos)
        }.value
        demoURL = result.0
        localVideos = result.1
    }
}

// MARK: - Model

enum VisualBrowserCategory: String, CaseIterable, Identifiable {
    case all, shaders, video

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: return "All"
        case .shaders: return "Shaders"
        case .video: return "Video"
        }
    }
}

struct VisualBrowserItem: Identifiable, Hashable {
    enum Action: Hashable {
        case shader(StarterShaderID)
        case demoLoop
        case localVideo(URL)
        case importVideo(URL)
    }

    let id: String
    let title: String
    let subtitle: String
    let action: Action
}
