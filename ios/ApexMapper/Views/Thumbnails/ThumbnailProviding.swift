import SwiftUI
import UIKit
import ApexRender
import ApexCore
import ApexMedia

/// Content a still thumbnail can be produced for. Only real, renderable content is representable:
/// starter shaders, local video and image files and whole mapping documents (presets or the current project).
enum ThumbnailSubject: Hashable, Sendable {
    /// One built-in procedural shader filling the frame.
    case shader(StarterShaderID)
    /// A still frame from a local video file (never a live player).
    case video(URL)
    /// An imported still image in the media store.
    case image(URL)
    /// A full mapping document composited through its quads, letterboxed to its projector aspect.
    case document(MappingDocument)
    case render(ThumbnailRequest)
}

/// Produces still thumbnails for the browser and gallery.
///
/// Views resolve the provider from the environment (`\.thumbnailProvider`), so a different
/// implementation (for example a store-owned thumbnail service) can be swapped in at the root with
/// `.environment(\.thumbnailProvider, otherProvider)` without touching any view.
protocol ThumbnailProviding: Sendable {
    /// Returns a still for `subject` rendered at `pointSize * scale` pixels, or `nil` if the content
    /// cannot be rendered (missing file, no GPU). Implementations cache by content and size.
    func thumbnail(for subject: ThumbnailSubject, pointSize: CGSize, scale: CGFloat) async -> UIImage?
}

private struct ThumbnailProviderKey: EnvironmentKey {
    static let defaultValue: any ThumbnailProviding = StudioThumbnails()
}

private struct ThumbnailRevisionKey: EnvironmentKey {
    static let defaultValue = 0
}

extension EnvironmentValues {
    /// Changes when files behind thumbnails change (for example a media delete), so loaded stills refresh.
    var thumbnailRevision: Int {
        get { self[ThumbnailRevisionKey.self] }
        set { self[ThumbnailRevisionKey.self] = newValue }
    }

    /// Thumbnail source used by `ThumbnailView`. Defaults to the shared Metal renderer for stills.
    var thumbnailProvider: any ThumbnailProviding {
        get { self[ThumbnailProviderKey.self] }
        set { self[ThumbnailProviderKey.self] = newValue }
    }
}
