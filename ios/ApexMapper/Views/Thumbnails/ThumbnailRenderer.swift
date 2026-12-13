import ApexCore
import ApexRender
import UIKit

/// All browser, gallery, FX and slot requests share the same bounded Metal cache.
struct StudioThumbnails: ThumbnailProviding {
    func thumbnail(for subject: ThumbnailSubject, pointSize: CGSize, scale: CGFloat) async -> UIImage? {
        let request: ThumbnailRequest
        switch subject {
        case .shader(let shader):
            request = .source(VisualInput(kind: .shader, name: shader.rawValue))
        case .video(let url):
            request = .source(VisualInput(kind: .video,
                                          name: url.deletingPathExtension().lastPathComponent,
                                          ext: url.pathExtension))
        case .image(let url):
            request = .source(VisualInput(kind: .image,
                                          name: url.deletingPathExtension().lastPathComponent,
                                          ext: url.pathExtension.lowercased()))
        case .document(let document):
            request = .document(document)
        case .render(let value):
            request = value
        }
        let size = CGSize(width: pointSize.width * scale, height: pointSize.height * scale)
        return await ApexRender.ThumbnailRenderer.shared?.image(for: request, size: size)
    }
}
