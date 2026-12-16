import SwiftUI
import UIKit

/// Still thumbnail that fills its frame. Size it from outside (for example `.aspectRatio(16/9, contentMode: .fit)`);
/// `renderSize` is the point size requested from the provider and controls resolution only.
/// The image is decorative; the enclosing control carries the VoiceOver label.
struct ThumbnailView: View {
    /// `nil` while the caller is still resolving the subject (shows a spinner).
    let subject: ThumbnailSubject?
    var renderSize: CGSize = CGSize(width: 192, height: 108)

    @Environment(\.thumbnailProvider) private var provider
    @Environment(\.displayScale) private var displayScale
    @Environment(\.thumbnailRevision) private var revision
    @State private var image: UIImage?
    @State private var failed = false

    private struct LoadKey: Hashable {
        let subject: ThumbnailSubject?
        let width: CGFloat
        let height: CGFloat
        let scale: CGFloat
        let revision: Int
    }

    var body: some View {
        ApexTheme.Palette.stage.overlay {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .transition(.opacity)
            } else if failed {
                Image(systemName: "eye.slash")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(ApexTheme.Palette.stageWash(0.45))
            } else {
                ProgressView()
                    .tint(ApexTheme.Palette.stageWash(0.65))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .clipped()
        .accessibilityHidden(true)
        .task(id: LoadKey(subject: subject, width: renderSize.width, height: renderSize.height, scale: displayScale, revision: revision)) {
            guard let subject else {
                image = nil
                failed = false
                return
            }
            image = nil
            failed = false
            let result = await provider.thumbnail(for: subject, pointSize: renderSize, scale: displayScale)
            guard !Task.isCancelled else { return }
            withAnimation(.easeOut(duration: 0.18)) {
                image = result
                failed = result == nil
            }
        }
    }
}
