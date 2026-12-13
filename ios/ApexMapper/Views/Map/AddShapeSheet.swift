import SwiftUI
import UniformTypeIdentifiers
import ApexCore

/// Add Shape sheet matching Lazy Lighting's Map `+` menu:
/// 2x3 shape grid (`Square`, `Circle`, `Text`, `Outline`, `Cube`, `Box`) + Reference Image (`Mapping Background`).
struct AddShapeSheet: View {
    @ObservedObject var store: ProjectStore
    @Environment(\.dismiss) private var dismiss
    @State private var showImageImporter = false

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 10), count: 3)

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Text("Add Shape")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(.white)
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
                Button {
                    showImageImporter = true
                } label: {
                    HStack(spacing: 14) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(ApexTheme.Palette.action.opacity(0.25))
                                .frame(width: 44, height: 44)
                            Image(systemName: "photo.artframe")
                                .font(.system(size: 20, weight: .medium))
                                .foregroundStyle(ApexTheme.Palette.action)
                        }
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Mapping Background")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(.white)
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
                .buttonStyle(ApexPressStyle())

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
        .background(ApexTheme.Palette.raised.ignoresSafeArea())
        .preferredColorScheme(.dark)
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
    }

    private func shapeTile(_ template: ProjectStore.StudioShapeTemplate, icon: String) -> some View {
        Button {
            store.addStudioShape(template)
            dismiss()
        } label: {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 24, weight: .regular))
                    .foregroundStyle(.white)
                Text(template.rawValue)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(ApexTheme.Palette.textPrimary)
            }
            .frame(maxWidth: .infinity, minHeight: 72)
            .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(ApexPressStyle())
        .accessibilityLabel("Add \(template.rawValue)")
    }
}
