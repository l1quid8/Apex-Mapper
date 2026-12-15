# Apex Mapper (iOS 17+)

Clean-room SwiftUI + Metal projection mapping app with zero tracking or cloud analytics SDKs.

## Architecture

- **`Packages/ApexCore`** — `.mapping.json`-compatible `Codable` document model (with lossless carry-through of unknown keys), CPU 3×3 projective homography solver (`HomographySolver`), touch corner snapper (`CornerSnapper`), post-FX & crop catalog (`PostFXKind`, `NormalizedRect.clampedCrop`), and starter presets (`PresetLoader`).
- **`Packages/ApexRender`** — Metal `MTKView` renderer (`ApexMetalRenderer`, `ApexMetalView`) with fullscreen procedural shaders, live video texture input, ping-pong pre-crop / post-crop FX pipeline (12 clean-room post-FX shaders split around `cropRect` via `fxCropSplitIndex`), 3×3 homography quad warp, optional border glow, and stencil quad masking.
- **`Packages/ApexMedia`** — Starter visual catalog (`VisualCatalog`) preserving exact media identifiers, local sandbox `MediaAssetStore`, `SampleVideoGenerator`, thread-safe `VideoFrameProvider` (`AVPlayer` + `CVMetalTextureCache`), and shared `SlotVideoPlaybackPool`.
- **`ApexMapper/`** — iOS 17+ SwiftUI app with dual `UIWindowScene` support (`MainSceneDelegate` for the editor and `ExternalDisplaySceneDelegate` for clean fullscreen projection output), Play-mode Source/Crop/FX inspector, and `.mapping.json` import/export.

## Free tier and unlock

A free project holds up to 4 shapes. Free projection lasts 10 minutes, after which the Apex Mapper mark stays on the projector for 24 hours. One non-consumable purchase (`com.apexmapper.ios.unlock`) removes both limits. `docs/paywall.md` has the rules and the anti-gaming design. The scheme's Run action uses `ApexMapper/Resources/ApexMapper.storekit`, so purchase and restore work in the simulator. DEBUG builds have a Paywall section in Settings.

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

## TestFlight

`ios/scripts/testflight.sh` archives a Release build and uploads it to TestFlight:

```sh
ASC_KEY_ID=<key id> ASC_ISSUER_ID=<issuer id> ios/scripts/testflight.sh
```

It needs an App Store Connect app record for `com.apexmapper.ios` and an API key in
`~/.appstoreconnect/private_keys/`. The build number is the commit count unless
`BUILD_NUMBER` is set. `APEX_ARCHIVE_ONLY=1` stops after the archive and needs no key.
