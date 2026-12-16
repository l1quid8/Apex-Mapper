import PhotosUI
import SwiftUI
import UniformTypeIdentifiers
import ApexCore

/// Add Shape sheet matching Lazy Lighting's Map `+` menu:
/// 2x3 shape grid (`Square`, `Circle`, `Text`, `Outline`, `Cube`, `Box`) + Reference Image (`Mapping Background`).
struct AddShapeSheet: View {
    @ObservedObject var store: ProjectStore
    @Environment(\.dismiss) private var dismiss
    @State private var showImageImporter = false
    @State private var showPhotosPicker = false
    @State private var pickedPhotosItem: PhotosPickerItem?
    /// True while a picked photo loads; iCloud-only photos can take a few seconds to download.
    @State private var loadingPhoto = false

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 10), count: 3)

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Text("Add Shape")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(ApexTheme.Palette.ink)
                    .padding(.top, 12)

                LazyVGrid(columns: columns, spacing: 10) {
                    shapeTile(.square, icon: "square")
                    shapeTile(.circle, icon: "circle")
                    shapeTile(.text, icon: "t.circle")
                    shapeTile(.outline, icon: "pencil.and.outline")
                    shapeTile(.cube, icon: "cube")
                    shapeTile(.box, icon: "viewfinder")
                }

                // Mapping Background Reference Card
                Menu {
                    Button { showPhotosPicker = true } label: {
                        Label("From Photos", systemImage: "photo.on.rectangle")
                    }
                    Button { showImageImporter = true } label: {
                        Label("From Files", systemImage: "folder")
                    }
                } label: {
                    HStack(spacing: 14) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(ApexTheme.Palette.action.opacity(0.25))
                                .frame(width: 44, height: 44)
                            Image(systemName: "photo.artframe")
                                .font(.system(size: 20, weight: .medium))
                                .foregroundStyle(ApexTheme.Palette.accentOnSurface)
                        }
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Mapping Background")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(ApexTheme.Palette.ink)
                            Text("Load a reference photo for aligning your projection.")
                                .font(.system(size: 13))
                                .foregroundStyle(ApexTheme.Palette.textSecondary)
                                .multilineTextAlignment(.leading)
                        }
                        Spacer(minLength: 0)
                    }
                    .padding(14)
                    .background(ApexTheme.Palette.panel, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(ApexTheme.Palette.hairline, lineWidth: 1)
                    )
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Mapping Background, from Photos or Files")

                #if canImport(UIKit)
                if store.mappingBackgroundImage != nil {
                    Button(role: .destructive) {
                        store.clearMappingBackgroundImage()
                        dismiss()
                    } label: {
                        Label("Clear Mapping Background", systemImage: "trash")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(ApexTheme.Palette.destructive)
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .background(ApexTheme.Palette.panel, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
                #endif
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 20)
        }
        .disabled(loadingPhoto)
        .overlay {
            if loadingPhoto {
                ProgressView("Loading photo…")
                    .tint(ApexTheme.Palette.stageInk)
                    .foregroundStyle(ApexTheme.Palette.stageInk)
                    .padding(20)
                    .background(ApexTheme.Palette.shade(0.7), in: RoundedRectangle(cornerRadius: 12))
            }
        }
        .interactiveDismissDisabled(loadingPhoto)
        .background(ApexTheme.Palette.raised.ignoresSafeArea())
        .preferredColorScheme(ApexTheme.colorScheme)
        .fileImporter(
            isPresented: $showImageImporter,
            allowedContentTypes: [.image],
            allowsMultipleSelection: false
        ) { result in
            if case .success(let urls) = result, let url = urls.first {
                #if canImport(UIKit)
                store.importMappingBackgroundImage(from: url)
                #endif
                dismiss()
            }
        }
        .photosPicker(isPresented: $showPhotosPicker, selection: $pickedPhotosItem, matching: .images)
        .onChange(of: pickedPhotosItem) {
            guard let item = pickedPhotosItem else { return }
            pickedPhotosItem = nil
            loadingPhoto = true
            Task {
                defer { loadingPhoto = false }
                #if canImport(UIKit)
                if let data = try? await item.loadTransferable(type: Data.self) {
                    store.setMappingBackgroundImage(data: data)
                } else {
                    store.lastOperationError = "Could not load that photo."
                }
                #endif
                dismiss()
            }
        }
    }

    private func shapeTile(_ template: ProjectStore.StudioShapeTemplate, icon: String) -> some View {
        Button {
            store.addStudioShape(template)
            dismiss()
        } label: {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 24, weight: .regular))
                    .foregroundStyle(ApexTheme.Palette.ink)
                Text(template.rawValue)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(ApexTheme.Palette.textPrimary)
            }
            .frame(maxWidth: .infinity, minHeight: 72)
            .background(ApexTheme.Palette.wash(0.08), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(ApexPressStyle())
        .accessibilityLabel("Add \(template.rawValue)")
    }
}
