# Apex Mapper (iOS 17+)

Clean-room SwiftUI + Metal projection mapping app with zero tracking or cloud analytics SDKs.

## Architecture

- **`Packages/ApexCore`** — `.mapping.json`-compatible `Codable` document model (with lossless carry-through of unknown keys), CPU 3×3 projective homography solver (`HomographySolver`), touch corner snapper (`CornerSnapper`), and starter presets (`PresetLoader`).
- **`Packages/ApexRender`** — Metal `MTKView` renderer (`ApexMetalRenderer`, `ApexMetalView`) with fullscreen procedural shaders, 3×3 homography quad warp, optional border glow, and stencil quad masking.
- **`Packages/ApexMedia`** — Starter visual catalog (`VisualCatalog`) preserving exact media identifiers and `AVPlayer` + `CVMetalTextureCache` video frame provider scaffold (`VideoFrameProvider`).
- **`ApexMapper/`** — iOS 17+ SwiftUI app with dual `UIWindowScene` support (`MainSceneDelegate` for the editor and `ExternalDisplaySceneDelegate` for clean fullscreen projection output).

## Generate & Build

```bash
cd ios
xcodegen generate
```

Run package unit tests:

```bash
swift test --package-path ios/Packages/ApexCore
swift test --package-path ios/Packages/ApexMedia
swift test --package-path ios/Packages/ApexRender
```
