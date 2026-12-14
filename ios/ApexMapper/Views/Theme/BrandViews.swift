import SwiftUI

/// The Apex Mapper prism diamond mark for dark surfaces (e.g. compact header button).
struct BrandMark: View {
    var size: CGFloat = 36

    var body: some View {
        Image("ApexMapperMark")
            .resizable()
            .interpolation(.high)
            .scaledToFit()
            .frame(width: size, height: size)
            .accessibilityLabel("Apex Mapper")
    }
}

/// The Apex Mapper horizontal lockup (diamond mark plus wordmark) for dark surfaces.
struct BrandLockup: View {
    var height: CGFloat = 40

    var body: some View {
        Image("ApexMapperHorizontal")
            .resizable()
            .interpolation(.high)
            .scaledToFit()
            .frame(height: height)
            .accessibilityLabel("Apex Mapper")
    }
}

/// Logo lockup with the installed version, shown at the foot of General Settings.
struct BrandFooter: View {
    var body: some View {
        VStack(spacing: 6) {
            BrandLockup(height: 40)
            Text(Self.versionText(info: Bundle.main.infoDictionary ?? [:]))
                .font(ApexTheme.numberFont(12))
                .foregroundStyle(ApexTheme.Palette.textTertiary)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 12)
        .padding(.bottom, 8)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Apex Mapper, \(Self.versionText(info: Bundle.main.infoDictionary ?? [:]))")
    }

    /// "Version 0.1.0 (56)", dropping whichever part the bundle does not carry.
    static func versionText(info: [String: Any]) -> String {
        let version = (info["CFBundleShortVersionString"] as? String) ?? ""
        let build = (info["CFBundleVersion"] as? String) ?? ""
        switch (version.isEmpty, build.isEmpty) {
        case (false, false): return "Version \(version) (\(build))"
        case (false, true): return "Version \(version)"
        case (true, false): return "Build \(build)"
        case (true, true): return "Apex Mapper"
        }
    }
}
