# Lazy Lighting 4.3 (build 48) — reverse-engineering notes

Target: `lazylighting_ipa/LazyLighting.ipa` (137,018,233 bytes), `com.audityapps.light`, AUDITY APPS LLC.
App Store id 6751762579, 23 shipped builds, first release 2025-09-21.
Extracted app: 723 files, 150 MB.

Everything below was read out of the shipped bundle. Nothing was decrypted, patched or run.

---

## 0. What is readable, and what is not

The main binary is FairPlay-wrapped. From `otool -l`:

```
__TEXT  fileoff 0  filesize 28,082,176
LC_ENCRYPTION_INFO_64  cryptoff 16,384  cryptsize 28,049,408  cryptid 1
```

`16384 + 28049408 = 28065792`, i.e. **all of `__TEXT` is encrypted**. That takes out the app's own Swift/ObjC code, its `__cstring` string literals, `__objc_methname`, and the Swift reflection metadata (`__swift5_reflstr` — struct field names live there). So the app's own class names, function bodies and runtime strings are not recoverable statically, and I did not attempt to break the DRM.

What *is* readable, and turned out to be most of what matters:

| Source | What it gave |
|---|---|
| `__LINKEDIT` symbol table (unencrypted) | 4,767 imported symbols → exact API surface, framework by framework |
| `__DATA_CONST` / `__DATA` | chained-fixup tables, static grpc/abseil C++ payload |
| `default.metallib` (1,360,684 bytes) | **173 AIR bitcode modules** — the whole shader library, disassembled with `llvm-dis`, plus per-shader reflection metadata |
| `en.lproj/*.strings` | 2,797 UI keys (identical key set in all 36 localisations) |
| `preset-*.mapping.json` | the app's own document format, in clear JSON |
| `OnDemandResources.plist`, `Assets.car` | the content catalogue: 132 video asset packs, 427 assets |
| `DepthAnythingV2SmallF16.mlmodelc` | full Core ML program (`model.mil`), weights, op histogram |
| `Info.plist`, `GoogleService-Info.plist` | scenes, Bonjour services, ATS exceptions, Firebase project |

The metallib is the find: compiled Metal is stored as LLVM bitcode for `air64_v26-apple-ios17.0.0`, not as GPU ISA, so `llvm-dis` gets you readable IR with `!air.*` metadata that *names every argument, every uniform struct member and its byte offset*.

---

## 1. Product shape

- iPhone + iPad, iOS 17.0+, portrait and landscape, built with Xcode 27 / SDK `iphoneos27.2`, arm64.
- Two scene roles, both `LazyLighting.SceneDelegate`: `Main Scene` and **`External Display Scene`** — the projection output is a real second `UIWindow` on a connected display (HDMI adapter, AirPlay mirroring, or an iPad in sidecar-ish multiwindow).
- Entitlements: `application-identifier 4899V8F6T8.com.audityapps.light`, `com.apple.developer.homekit`, `appattest-environment: production`.
- 4 tabs, from the localisation file names: `Home`, `Mapping`, `Play`, `Audio`, plus `Settings`, `Survey` (onboarding questionnaire), `Subscription`, `Alert`, `Onboarding`.
- 2797 strings × 36 languages. Genre Graphics & Design. Free with a Pro tier (`isPro` on presets, "Audio Reactivity is a Pro Feature", RevenueCat paywall).

---

## 2. Resource budget (what 150 MB buys)

| Item | Size |
|---|---|
| `DepthAnythingV2SmallF16` weights | 49.4 MB |
| `Assets.car` (352 images, 44 vectors, 10 packed, 6 icons, 5 colours) | 29.0 MB |
| 15 bundled `.mp4` demos | 21 MB |
| 13 frameworks (Firebase/Firestore+grpc, AppsFlyer, FBSDK, RevenueCat, MIDIKit) | ~11 MB |
| `default.metallib` (113 fragment + 60 vertex shaders) | 1.4 MB |
| 10 fonts (Afacad ×4, LeagueGothic, Pilowlava, le-murmure, soria, Stardom, Telma) | 0.8 MB |
| 132 on-demand video packs (Halloween, Christmas, sweaters, 3D loops) | on demand |
| Main binary (encrypted) | 33.5 MB |

The 132 on-demand packs are the seasonal content model: each `com.audityapps.light.asset-pack-<md5>` maps 1:1 to one `.mp4` (`jackolantern-73-hypnotized-vector-16x9.mp4`, `xmas-3d-stardust-tree-10s-720p-alpha.mp4`, `3d_jellyfish_1.mp4`…). Content ships as a catalogue, not in the binary — a cheap way to keep holiday assets out of the first install.

---

## 3. The document format (`*.mapping.json`) — the most portable thing in here

Versioned, flat, normalised coordinates, snake-free camelCase, `version: 1`. Three shipped presets plus a manifest:

```jsonc
{
  "createdAt": "2026-10-21T12:00:00Z", "updatedAt": "...", "name": "Box", "lastMode": "mapping",
  "mapping": {
    "canvasRect": { "x": 0.2505, "y": 0.3594, "w": 0.4990, "h": 0.2813 },   // where the output canvas sits on the projector frame
    "warpViews": [{
      "warpID": "2F1C9CF7-...",        // UUID, stable per shape
      "kind": "quad",                   // quad | polygon | sphere | cube | text | image ...
      "points": [{ "x": 0.5136, "y": 0.3875 }, ...],   // normalised 0..1, clockwise, N points
      "cornerRadius": 0, "isSphere": false, "isVisible": true, "isSelected": false
    }]
  },
  "play": {
    "activeSlotIndex": 0,
    "slots": [{
      "slotID": "1D410ECF-...",
      "input": { "kind": "shader", "name": "discoTexture" },   // kind: shader | video | image | camera | sketch ; + "ext" for files
      "cropRect": { "x": 0.1625, "y": 0, "w": 0.675, "h": 1 },
      "opacity": 1,
      "selectedWarpIDs": ["2F1C9CF7-...", "CBC61C9D-...", "8C51AF0D-..."],  // which shapes this visual fills
      "maskWarpIDs": [], "maskInverse": false,                              // mask instead of fill
      "fillViewEnabled": false, "borderGlowEnabled": false,
      "fxStack": [], "fxCropSplitIndex": 0,      // effects before/after the crop
      "isBankActive": false,                     // A/B parameter bank (see §7)
      "videoCropUsesFittedCanvasCoordinates": true
    }]
  }
}
```

Read that as: **one canvas, N warped quads, N visual slots each targeting a set of quads, one crop per slot, one FX chain per slot split at the crop, and full carry-through of unknown keys.** Note `selectedWarpIDs` is a *list*: one visual can span several non-adjacent surfaces, and `maskWarpIDs` turns the same list into a punch-out with an even-odd/combine choice.

The box preset's three quads share corner coordinates exactly (`0.491278,0.485011` appears in two shapes) — the editor snaps shared edges, and the JSON records the result rather than a topology.

For MapMap this maps almost 1:1 onto `src/shape` (`Quad`, `Polygon`, `Ellipse`, `Mesh`): `points[] → Quad/Polygon`, `cornerRadius → ellipse-ish inset`, `canvasRect → output_layer` placement, `selectedWarpIDs → layer→shape assignment`, `fxStack → ISF effect chain`. A loader/writer is a few hundred lines and gives MapMap an import path for an app with a real user base. Their `kind: "sphere"` / `"cube"` are software-sphere and a 3D box (see §4.5) — those two would need new shape types, or can be skipped on import.

---

## 4. The render engine

### 4.1 Pipeline (reconstructed from the FX set and the string help text)

```
input (shader | video | image | camera | sketch)
  → pre-crop FX  [fx_precrop applied implicitly: rotate, fit, overscan]
  → CROP (cropRect, aspect-fit into the mapped quad)
  → post-crop FX stack
  → warp pass into each selected warpView (H: 3×3 homography, sphere/box, glow border)
  → mask pass (maskWarpIDs, even-odd or combine)
  → composite over canvas → output layer (external display / AirPlay / video export / TV link)
```

The UI strings state the ordering explicitly, which is unusual and nice: *"Effects run on the whole visual first, then the crop cuts out your part, so the effect can get cut off at the crop edges"* vs *"The crop happens first, then effects run on just the cropped part, so the effect fits inside the crop."* — `fxCropSplitIndex` is that switch, and it is in the file format.

### 4.2 Shader catalogue — 173 AIR modules, 113 fragment / 60 vertex

Compiled with `fast_math`, `denorms_disable`, `framebuffer_fetch`, Metal 3.1. Two design decisions jump out:

**a) Uber-shaders with an `effect` index.** The biggest modules are not one effect each:

| Function | IR instructions | Uniform struct |
|---|---|---|
| `pde_effect_fragment` | 3240 | `settings, controlsA, controlsB` (3× float4) |
| `avj_fragment` ("Abstract VJ") | 2173 | `AbstractVJUniforms`: time, resolution, **effect**, color, rainbow, motion, density, shape, warp, detail |
| `synthwave_fragment` | 1801 | `SynthwaveLoFiUniforms` (+ bandSpacing, squareAmount) |
| `gr_gift_ribbon_frag` | 1308 | `GR_Uniforms` (bow/style/thickness/hue/accent/shine) |

So a dozen "different" visuals in the picker are one program with a different `effect` constant. That is why the app ships a **Shader Audit** screen (`SHADER_AUDIT_GPU_TIMING`, "Measure every shader render time", avg/P95/max ms, %d samples) — they benchmark the uber-shaders per device.

**b) Slot-packed parameters.** Two families share one tiny struct and get everything else from packed float4s:

- `pl_Uniforms { float4 settings@0; float4 controlsA@16; float4 controlsB@32; float4 field@48 }` — used by **20** depth-effect shaders (`pl_brushflow`, `pl_constellation`, `pl_fireflies`, `pl_flames`, `pl_glitch`, `pl_halftone`, `pl_hatch`, `pl_laser`, `pl_lightning`, `pl_melt`, `pl_mosaic`, `pl_neon`, `pl_palette`, `pl_rain`, `pl_raking`, `pl_ripples`, `pl_runners`, `pl_sketch`, `pl_tonesweep`, `pl_topo`).
- `FilterParams { float4 values@0; float4 aux@16 }` — used by **7** post FX shaders.

Sixteen anonymous slots per shader, named only on the CPU side (the 547 `PARAMETERS_*` keys, see §7). Cheap and uniform for the UI; the cost is that the shader has no self-describing interface. MapMap's ISF inputs (named, typed, with `MIN`/`MAX`/`DEFAULT` in the header) are the opposite trade — more verbose, but a shader is a document rather than a slot table. Worth keeping MapMap's choice.

**Base visual shaders** (the id in `input.name` → entry point):

| id | entry | struct |
|---|---|---|
| `amoebaSmooth`, `amoebaWalk` | `amoebaSmooth_frag`, `amoeba_walk_frag` | `Amoeba(Smooth)_Uniforms` (14–15 fields: hue/sat/val, wobble, blobCount, blobRadius, smoothK, dotRadius, bgLevel) |
| `ballDrop` | `bd_ball_fragment` + `bd_ball_vertex` | `BDUniforms` (textureMode/Columns/Rows/Fill → sprite-sheet) |
| `blobJello` | `bj_blob_jello_frag` | `BJ_Uniforms` (rotX/rotY speed+base, pos, size, translucency) |
| `boxGrid`, `boxRay` | `bg_box_grid_frag`, `br_boxray_frag` | `BRUniforms` — ray-marched box, **two point lights**, focal/z/depth/open/roughness/ambient |
| `colorExplosion` | `ce_fragment` | 15 fields incl. kaleidoSmooth, paletteSpeed |
| `discoTexture` | `dtx_fragment` | `DiscoTextureUniforms` (14) |
| `fairyLights` | `fl_fairy_lights_frag` | `FL_Uniforms` (strands, drop, seed, layout, twinkle, warmth) |
| `flowGradient`, `interference`, `lineDrop`, `rainbow`, `levelsSquares`, `neonGrid`, `chromeWeave`, `laserLattice`, `synthTiles`, `neon_contour`, `cloudscape`, `sgtunnel`, `sqseq`, `astunnel`, `psych_*` | one each | one struct each, 8–17 fields |
| `kaleido2` | `k2_fragment` | `Kaleido2Uniforms` (twist, reps, layers, lineWidth, smoothness, post) |
| `liquidDraw` | `liquidDraw_sim_fragment` + `liquidDraw_display_fragment` | see §4.4 |
| `oscilloRing` | `or_oscillo_ring_frag` | `ORUniforms` (radius, thickness, wiggle, smoke, glow) |
| `pieShape` | `ps_pie_shape_frag` | `PSUniforms` (border, pieFill, radialFill, fill/border colour+opacity, morph) |
| `plasmaGlow` | `plasma_glow_frag` | `PlasmaUniforms` (17: rotX/rotY speed, iterations, scaleGrowth, coreBias…) |
| `psychedelicOil` | `psyOil_evolve_fragment` + `psyOil_display_fragment` | touch paint, `previousTouchUV`, `surfacePull`, `splatter`, `bubbleContrast` |
| `revealDraw`, `draw` | `draw_fragment` | `DrawUniforms` (uv, sizePx, hue, dstSize) — 50 instructions, a paint stamp |
| `simplex` | `sx_fragment` | `SimplexUniforms` (17: scroll, light/darkMode, zSpeed, usePerlin, animPhase) |
| `softBlob` | `sbl_fragment` | `SoftBlobUniforms` (20: fold, torus, palette, gamma, shapeCdGain/Bias) |
| `squiggleContours` | `sc_squiggle_contours_frag`, `ssc_smooth_squiggle_contours_frag` | `SC/SSCUniforms` |
| `turboLence` | `tl_fragment` | `TurboLenceUniforms` (octaves, amplitude, frequency, exponent) |
| `warpPlasma` | `wp_plasma_frag` | `WPUniforms` + `WarpParams` |
| `solidColor` | `frag_solid_color` | 4 floats |
| `glowBorder` | `gb_glow_border_frag` | `GBUniforms` (thickness, glowAmount/Falloff, rainbowMode) |

…plus `pixel_*` (6: acid_checker, kaleido_burst, plasma_tiles, rainbow_spiral, solar_flare, square_tunnel, sharing `PixelShaderUniforms` with 26 fields), `vhs_flow`, `cyber`, `pg_grid`, `nf_neon_family`, `laser_lattice`, `rvd_*` (§4.4), `gs_strata`, `rb_relief`.

**Post FX** (the "Effects" stack, 13): `fx_black_and_white`, `fx_color_cycle`, `fx_crt`, `fx_fisheye`, `fx_gaussian_blur`, `fx_invert`, `fx_kaleido`, `fx_precrop`, `fx_rotate`, `fx_slide`, `fx_tile`, `fx_vintage`, `fx_zoom`. All but two are tiny (8–115 instructions) and take `FilterParams`. `fx_kaleido` takes `KaleidoParams { dstSize, slices, overscan, orientation }`; `fx_precrop` takes `PreCropParams { crop, rotateQuarterTurns, fitContentMode, contentAspectRatio, outputAspectRatio }` — the rotate/fit/overscan logic is a GPU pass, not CPU.

### 4.3 The warp pass

`WarpParams` — bound by `warpPlasma` and the relief pass, 9 fields, 144 bytes:

```
H: float3x3 @0      // the homography, computed on the CPU from the 4 quad corners
crop: float4 @48    // x,y,w,h
sphere: float4 @64  // sphere-mode amount
renderSize: float2 @80
sampleMode: float @88
glow: float @92     // border glow strength
warpField: float4 @96
glowParams: float4 @112
key: float4 @128
```

So the whole corner-pin is **one 3×3 matrix in a uniform**: the CPU solves the quad→rect homography once per shape per resize, and every visual samples through `H * uv`. `sampleMode` selects filtering; `sphere`/`glow`/`warpField` ride along in the same buffer so a single shader does warp + sphere + border glow in one pass. There are two warp fragment entries (`wp_plasma_frag` and `rb_relief_fragment`) — the second is the depth-relief variant.

`PreCropParams` is the other half: `rotationQuarterTurns`, `fitContentMode`, `contentAspectRatio`, `outputAspectRatio` are all resolved in-shader, which is why "Fit", "Overscan" and "Align" feel instant on device.

### 4.4 Two real simulation pipelines

**Stable-fluids ink** (`liquidDraw`, 9 shaders share `ldt_BufferData`):

```
ldt_BufferData (160 bytes)
  positions:float2[5] @0     impulses:float2[5] @40     // 5 simultaneous touches
  impulseScalar:float2 @80   offsets:float2 @88         screenSize:float2 @96
  inkRadius @104  forceScale @108  dyeColor:float3 @112  dyeStrength @128
  flowScaleVel @132  flowScaleDye @136  vorticityScale @140
  velDamping @144  dyeDamping @148  inkBrightness @152
```

Entry points: `ldt_advect`, `ldt_advectRGBA`, `ldt_divergence`, `ldt_jacobi`, `ldt_gradient`, `ldt_vorticity`, `ldt_vorticityConfinement`, `ldt_applyForceVector`, `ldt_applyForceDye`, `ldt_visualizeDye`. Textbook Stam: `ldt_jacobi` is literally

```
p_new = (p_left + p_right + p_down + p_up − divergence) * 0.25     // 5 taps, half precision
```

(`ldt_jacobi` disassembles to 29 instructions, 5 `air.sample_texture_2d` calls and one `fmul 2.5e-1`.) Velocity is RG, dye is RGBA in a second target, vorticity confinement has its own pass, and `visualizeDye` maps it out for display. Five touch points, per-frame `dt`, explicit damping constants — same papers everyone uses, but the whole thing is nine 30–70-instruction kernels, which is why it runs on a phone.

**Reaction–diffusion** (`rvd_evolve_frag` / `rvd_display_frag`): `RVDEvolveUniforms { texel, strokeA:float2, strokeB:float2, aspect, brushRadiusUV, returnRate, flow, dt, stampActive, time }`. `strokeA`/`strokeB` are two brush positions — the sketch mode stamps two reagents and the pattern grows between them. 134 instructions.

**Point cloud** is the only vertex shader that binds a texture (`map`, `texture2d<float>`) and samples it in the vertex stage: `pc_cloud_vertex` (162 instructions, `pc_Uniforms { settings, controlsA, controlsB }`) reads a map, generates points from `vertex_id`, and writes `position/u/size/color/alpha` — the depth-displaced point cloud behind *Pulse Point Cloud*.

### 4.5 Shapes as shader features, not geometry

- **3D cube**: `bg_box_grid_frag` / `br_boxray_frag` ray-march a box with two point lights. The "cube" is not a mesh; it is `focal`, `z`, `depth`, `open`, `openW`, `openH`, `roughness`, `ambient`, `light1Pos/Intensity`, `light2Pos/Intensity` in a fragment shader.
- **Sphere**: `sphere:float4` inside `WarpParams`.
- **Bend**: the mapping UI adds a bend to a quad edge ("Tap on a shape edge to add a bend", and it refuses on multi-point polygons) — so bends are a quad-only surface deformation, resolved before the homography.
- **Mask/cutout**: `frag_solid_color_masked` is 714 instructions — by far the largest "simple" shader — and the strings spell out the two combination rules: *"Even-Odd cuts the overlap out, Combine keeps it filled"*, *"Mask shows the visual only inside the selected shapes. Cutout removes the selected shapes from the visual"*, *"Masked by an overlapping shape: the visual shows only at the intersection."* Accumulated coverage with per-shape boolean ops, plus `maskInverse`, `fillViewEnabled` (fill everything but the shapes), `borderGlowEnabled`.

---

## 5. Depth: one 49 MB model and 245 parameters

`DepthAnythingV2SmallF16.mlmodelc` is Apple's sample conversion (Apache-2.0, `PhotoDepthModel-LICENSE.txt`, coremltools 7.2.1 from TorchScript):

- input `image`: Colour 518 × 392, float32 → cast to fp16 internally, ImageNet mean/scale folded into the graph
- output `depth`: Grayscale16Half 518 × 392
- ops: 103 conv, 144 einsum (attention), 72 softmax, 28 layerNorm, 220 sliceByIndex, 23 transpose, 6 upsampleBilinear, 2 convTranspose, 16 relu, 12 gelu → ViT-Small backbone + DPT head
- 49,419,072 bytes of fp16 weights; `LSBundleContainsCoreMLmlmodelc` is set, and the UI has a download path ("First use downloads the depth model (%@)") with `OnDemandResources` alongside

The depth map then becomes a *parameter of the whole engine*: **245 of the 547 `PARAMETERS_*` keys are `PARAMETERS_DEPTH_*`** — `depthMap`, `depthImage`, `depthCharg`/`depthBeat`, `depthLayerCount`, `layerSeparation`, `depthRange`, `depthCurve`, `depthBend`, `depthWarp`, `depthParallax`, `depthRefraction`, `depthSpecular`, `depthRimGlow`, `depthCastShadow`, `depthHatchLayers`, `depthScanlineWidth`, `depthLensStrength`, `depthIridescence`, `depthHammerDepth`… Each is a named knob on some depth shader.

Two layers of UI sit on top:

1. **Photo depth effects, 45 catalogue entries** (`depth_*` asset thumbnails, 41 distinct + `_pulse`/`_original` variants) with authored names and one-line descriptions: *Aurora*, *Bioluminescence*, *Cosmic Dust*, *Crystal Facets*, *Digital Rain*, *Electric Storm*, *Hologram*, *Iridescent Pearl*, *Lava Flow*, *Liquid Chrome*, *Molten Gold*, *Neon Contours*, *Ocean Caustics*, *Plasma Ribbons*, *Prism Glass*, *Pulse Echo/Ember/Glass Strata/Ice/Interference/Ladder/Orbit/Parallax Weave/Point Cloud/Rainbow/Relief Beacon/Rift/Slope Current*, *Radar Sweep*, *Rainbow*, *Sonar Pulse*, *Stained Glass*, *Velvet Waves*. The `_original` entries are the pre-rewrite versions kept as separate catalogue items ("Pulse Echo (Original) — Several bright echoes travel through the depth layers") — an honest, unusual thing to ship.
2. **Mapping-side depth**: `MAPPING_DEPTH`, `MAPPING_DEPTH_INSET`, `MAPPING_DEPTH_DIVIDER` ("Boundary %d"), `MAPPING_DEPTH_CURVE_HINT` ("Far → Near. Drag the curve or its handle to make one smooth bend"), `MAPPING_DEPTH_NO_MAPS` ("No depth region remains with these settings"). So depth also *slices the mapping shape into regions*, one per depth band, each getting its own visual. That is the clever bit: the depth map is not just a fragment-shader input, it partitions the mapped surface.

Photograph-to-mapping is also depth-adjacent: `MAPPING_PHOTO_SHAPE_TYPE_HINT` — "Switches between Cutout, Depth and Lines" — three extraction modes from one photo.

---

## 6. Mapping engine: four ways to get corners

1. **Manual** — drag corners, `Snap Corners`/`Snap Enabled`, edge handles, bend, corner radius, rotate 90/180, flip H/V.
2. **Vision cutout** (`MAPPING_CONTOUR_*`) — `VNDetectContoursRequest` + `VNContoursObservation`, with `Mode` (Fast/Detailed/Fine…), `Sensitivity`, `Min Size`, `Focus` (Main Object / All), `Detail`, `Analyze Again`, up to N found shapes toggled by chips. Plus `VNDetectRectanglesRequest` for "Rectangle Mask" ("Detected %1$d rectangle(s)"), and `VNGenerateForegroundInstanceMaskRequest` + `VNGenerateObjectnessBasedSaliencyImageRequest` for "Main Object" cutout and `instanceAtPoint` for "Tap the Shape you want to extract". That import list is exactly the modern Vision subject-lifting API.
3. **Photo background + corner pin** — photograph the projection, corner-pin your 16:9 canvas onto it, then edit the mapping over the photo. `MAPPING_BACKDROP_MANUAL_SUBTITLE`: "Photograph the projection and use it as the mapping background."
4. **AprilTag Tracking** — `MAPPING_BACKDROP_AUTOMATIC_SUBTITLE`: "Project four AprilTags to capture and align the backdrop automatically", with `Anchors: %d`, `Add second anchor`, `Locked`, `Reposition anchor`, "Main object found. Tap Done or switch to Shapes for manual contours." Requires a projector/external display first. Camera-based auto-alignment — the same idea as MapMap's `src/automap`, but marker-based instead of gray-code structured light.

The camera stack for that is `AVCaptureSessionPresetPhoto/High/Medium`, dual/triple/telephoto/ultrawide/TrueDepth/**external** device types, `CVPixelBufferPool`, `CVOpenGLESTextureCache`-era plumbing replaced by `kCVPixelBufferMetalCompatibilityKey`, and `VNSequenceRequestHandler` for per-frame tracking.

---

## 7. The modulation graph

The parameter UI is deeper than "a slider per knob":

- **`Value & Range`** — "The slider sets the parameter's base value. When a modulation source is assigned, the source drives the parameter automatically and the range slider sets its start and end values. Drag either handle past the other to reverse the response." So every parameter is `(base, lo, hi)` plus a source, with inverted ranges.
- **Sources**: MIDI CC (`Control this parameter with a hardware knob or fader... Parameter assignments listen for that CC number on every MIDI channel`, with `Learn`, `CC %ld`, `Ch %ld • CC %ld`, `Note %ld`, bank A/B, `Bank %@ Inputs`/`Bank %@ Params`), 4× LFO and 4× envelope ("There are four of each; set their speed and shape in the Audio Reactive menu, and one LFO can drive many parameters at once", BPM-synced), audio bands (Bass/Middle/Treble/Total with per-band gate, floor, peaks, auto-gain), and camera tracking (`Hand Tracking` → X/Y/rotation/distance; `Face Tracking` → X/Y/tilt; `VNDetectHumanHandPoseRequest` + `VNDetectHumanBodyPoseRequest` + `VNDetectFaceLandmarksRequest`, with individual joint names imported).
- **Audio analysis**: `vDSP_create_fftsetup` / `vDSP_fft_zrip` / `vDSP_zvmags` for the spectrum plus `SNAudioStreamAnalyzer` + `SNClassifySoundRequest` (`SNClassifierIdentifierVersion1`) for on-device sound classification. `AVCaptureSessionPreset`-class audio plumbing via `AVFAudio`.
- **`isBankActive` in the file format** is an A/B parameter snapshot per slot.

MIDI is `CoreMIDI` + `MIDIKit` (SwiftPM `MIDIKitIO`, `MIDIKitInternals`), Bluetooth MIDI and network MIDI ("Ableton, Logic, Resolume, or another app sending Network MIDI"), plus wired.

---

## 8. Output: five paths

1. **External display scene** (`UIWindowSceneSessionRoleExternalDisplay`) — HDMI/USB-C adapter or AirPlay mirroring. This is the accurate, low-latency path and the one the app recommends: *"AirPlay has more latency than Lazy Lighting Link. For live performance we recommend Lazy Lighting Link."*
2. **AirPlay** — documented with the exact UI dance (Control Center → Screen Mirroring).
3. **"Lazy Lighting Link"** — a companion app for **Android TV / Google TV projectors**, discovered over Bonjour as **`_lazylighting-tv._tcp`**. Flow, from the strings and imports: `NWBrowser` (`.bonjour`) → `NWConnection(host:port:using:)` with `NWParameters(tls:tcp:)` and `NWProtocolTCP.Options.noDelay`; PIN entry ("Enter TV PIN", "Enter the four-digit PIN shown on the TV") with "Too many pairing attempts"; manual fallback "Enter the TV IP address shown under Manual Connection" (sample in strings: `192.168.1.8`); frames are rendered to an IOSurface-backed `CVPixelBuffer` and encoded with `VTCompressionSession` (`AverageBitRate`, `DataRateLimits`, `ExpectedFrameRate`, `AllowFrameReordering` = false); three "Cast Buffer" sizes — *Small buffer. Lowest delay, less forgiving on Wi-Fi* / *Medium, good default for local casting* / *Large, lower bitrate and extra send headroom for steadier playback*; error paths name HTTP-ish status codes ("The TV rejected the upload (%1$d)", "The TV rejected authentication (%1$d)") and they ship `CFHTTPMessage*` (hand-rolled HTTP over CFStream) alongside `NWConnection` — so a control channel in HTTP plus a bulk channel, with optional TLS (`kCFStreamPropertySSLSettings`, `kCFStreamSSLValidatesCertificateChain`) and `SecTrust*` evaluation.
4. **Remote video** — **`_ll-remote-video._tcp`** plus `MultipeerConnectivity` (`MCNearbyServiceAdvertiser/Browser`, `MCSession`, `MCPeerID`): one device's camera as a live input on another ("Live Video Input", "Remote Video", "Cast Buffer"). Bonjour advertising of a MIDI device is also there (`Advertise MIDI Device`).
5. **File export** — `VideoToolbox` → Photos ("Save to Camera Roll"), scene rendering ("Render your scenes to a video", "Rendering %@ %d%%"), and "Send to TV works over Wi-Fi … Or tap Download, copy the video to a USB drive".

`NSAppTransportSecurity` allows insecure HTTP on every private range (`10/8`, `172.16/12`, `192.168/16`, `169.254/16`, `127/8`, `fc00::/7`, `fe80::/10`) — consistent with a LAN appliance protocol that predates TLS everywhere.

### Other features worth naming
- **Scenes**: "A scene is a complete snapshot of your visuals — every assignment, effect and setting… the mapping stays put. Changes always save into the active scene." Transitions: cut / crossfade / dip-to-black / dissolve, sequenced to BPM.
- **Sketch animations**: pencil-drawn frame-by-frame animation projected as loops, `PencilKit` strokes (`PKDrawing`, `PKStroke`, `PKInk`, `PKStrokePath`) exported as a stroke list, with onion skinning, erase, fill, glow/pen/ribbon/marker/spray brushes.
- **Timeline export** with per-clip playhead rules ("Move the playhead further from the clip's edge").
- **HomeKit**: `HMHomeManager` + `HMServiceTypeLightbulb` characteristics (power, hue, saturation, brightness) — the phone lights up a real bulb in sync.
- **Localisation**: 36 languages, all complete, 2,797 keys each.

---

## 9. Telemetry and money

| SDK | Purpose |
|---|---|
| Firebase (`FirebaseAnalytics`, `Firestore`, `RemoteConfig`, `Crashlytics`, `Installations`, `ABTesting`) | analytics, remote config flags, crash + non-fatal logging |
| AppsFlyer (`AppsFlyerLib`) | install attribution; `NSAdvertisingAttributionReportEndpoint` and `AttributionCopyEndpoint` both point at `appsflyer-skadnetwork.com` |
| FBSDKCoreKit / FBAEMKit | Meta events + Aggregated Event Measurement; `FacebookAutoLogAppEventsEnabled: false` but `FacebookAdvertiserIDCollectionEnabled: true` |
| RevenueCat (`RevenueCat`, `StoreKit`, `_StoreKit_SwiftUI`) | subscriptions/paywall |
| ATT (`NSUserTrackingUsageDescription`: "We use tracking to help discover where our users came from") with 17 tracking domains in `NSPrivacyTrackingDomains` | attribution |
| `DCAppAttestService`, `DCDevice`, `MXMetricManager` | App Attest (the entitlement is `production`), DeviceCheck, MetricKit |
| `CryptoKit` Curve25519 signing + SHA-256/384/512, `CCCrypt`, `SecRandomCopyBytes` | handshake/signing for the TV link and stored secrets |
| `GoogleService-Info.plist` | project `lazy-lighting-9d699`, GCM sender `240491541269` (client key in the plist is public by design) |

It ships the Facebook SDK and the ATT prompt in a projection-mapping app. Whatever the store listing says, the app phones home about installs.

---

## 10. What this means for MapMap

Ranked by "useful per day of work", with the honest caveat that most of the value here is *design*, not borrowed code — every line of the app's own Swift is still encrypted.

1. **Steal the document shape, not the app.** Lazy Lighting's `.mapping.json` is small, flat, normalised, and carries unknown keys through untouched — the same principle already written down in `docs/project-format.md`. Adding a reader/writer (`lazylighting:` importer) gives MapMap a bridge to a live user base and costs maybe a day: `warpViews[].points → Quad`, `canvasRect → output placement`, `slots[].input.name → shader/video source`, `fxStack → ISF effects`, `selectedWarpIDs/maskWarpIDs → layer→shape bindings`. Two shape kinds (`cube`, `sphere`) have no MapMap equivalent; skip them loudly rather than faking them.
2. **Homography in a uniform.** `H: float3x3` computed once per shape on the CPU, applied in one pass together with crop, sphere, glow. MapMap currently carries per-vertex quad geometry; a single warp pass with a 3×3 matrix would let one shader serve every quad, simplify `src/shape/Quad.cpp`'s projection path, and make the mask pass trivial (same matrix, different target). If MapMap's mesh path stays, the homography is still the right thing to hand to ISF shaders that want to sample in canvas space.
3. **Two simulations are worth having as ISF.** `ldt_*` (nine tiny kernels, `paint`/fluid ink with 5 touches) and `rvd_*` (two kernels, reaction–diffusion between two brush points) are ~500 lines of MSL total, and they are the highest "wow per line" content in the app. As ISF fragments they would land in MapMap as ordinary effects.
4. **Depth as a first-class input, not a filter.** This is the app's actual differentiator: run a monocular depth model once per photo (or once per camera frame at reduced rate), keep the depth map as a texture, and then *every* parameter can be depth-aware — 245 of their 547 knobs are. In MapMap the cheapest version is one ISF input `depth_image` plus a shared depth-map texture on the render context, so any shader can `sample(depth_map, uv)` and slice by depth band. The model itself is Apple's Apache-2.0 sample — `DepthAnythingV2SmallF16` is already converted and could be run on macOS through Core ML, or swapped for any ONNX depth model via ONNX Runtime. This is complementary to `src/automap` (gray-code structured light = precise, needs calibration; monocular depth = instant, wrong by centimetres).
5. **Parameter routing: value + range + source.** The `(base, lo, hi, inverted, source)` model with LFO ×4, envelope ×4, audio bands, MIDI CC learn and camera tracking is a `control` layer, and MapMap's `src/control` + OSC/MCP story is half of it already. The parts MapMap lacks are audio-band analysis (an FFT with per-band gate/auto-gain is ~200 lines with `vDSP` or KissFFT) and "learn a controller control by moving it".
6. **A shader audit screen.** Nine lines of UI that measures avg/P95/max GPU time per shader and warns before a show. Embarrassingly cheap and it is the kind of thing that makes a tool trustworthy on someone else's laptop.
7. **Uber-shader discipline.** Worth reading as a cautionary tale: their biggest programs are 3,240 and 2,173 instructions of branchy uber-shader. It works because it is written for one GPU family and benchmarked. Do not copy this; keep ISF's one-effect-one-file model.
8. **Small details worth stealing outright**: the crop-vs-FX ordering switch (`fxCropSplitIndex`) exposed in the file format; a `_original` catalogue entry kept next to its rewrite; on-demand asset packs for seasonal content (MapMap could ship its demo content this way); the "value & range" slider that reverses when you drag one handle past the other.

---

## 11. Reproduce

```sh
# extract (the copy in extracted/ was incomplete — Payload/ was never written)
unzip -o LazyLighting.ipa -d /tmp/ll-re

APP=/tmp/ll-re/Payload/LazyLighting.app

# metadata
plutil -p $APP/Info.plist
plutil -p /tmp/ll-re/iTunesMetadata.plist

# FairPlay layout
otool -l $APP/LazyLighting | grep -A6 LC_ENCRYPTION_INFO_64

# API surface (the only part of the app's own linkage that is in the clear)
dyld_info -imports $APP/LazyLighting | sort > imports.txt

# localised UI vocabulary: 2797 keys, 36 languages
plutil -convert json -o - $APP/en.lproj/Parameters.strings | python3 -m json.tool | head

# asset catalogue
assetutil --info $APP/Assets.car > assets.json

# shaders: MTLB → per-function AIR bitcode → LLVM IR
python3 - <<'PY'
import struct, subprocess
d=open('/tmp/ll-re/Payload/LazyLighting.app/default.metallib','rb').read()
i=0; n=0
while True:
    i=d.find(b'\xde\xc0\x17\x0b', i)          # bitcode wrapper magic (LE 0x0B17C0DE)
    if i<0: break
    ver,off,size=struct.unpack('<III', d[i+4:i+16])
    open(f'/tmp/ll-re/air/{n:03d}.bc','wb').write(d[i+off:i+off+size]); n+=1; i+=1
print(n, 'modules')
PY
/opt/homebrew/opt/llvm/bin/llvm-dis -o - /tmp/ll-re/air/060.bc   # ldt_jacobi
```

Artifacts kept next to this file:

- `analysis/imports.txt` — all 4,767 imports with their originating dylib
- `analysis/assets.json` — 427 `Assets.car` entries
- `analysis/en.lproj.tsv` — all 2,797 English UI keys and values
- `analysis/shader_abi.json` — per-module argument list, types and binding indices
- `analysis/uniform_structs.json` — all 74 uniform structs with field names, types and byte offsets
- `shader-ir/*.ll` — the 173 disassembled AIR modules (index below)

### Shader index

113 fragment / 60 vertex modules. Notable ones by name:

- simulation: `ldt_advect`, `ldt_advectRGBA`, `ldt_divergence`, `ldt_jacobi`, `ldt_gradient`, `ldt_vorticity`, `ldt_vorticityConfinement`, `ldt_applyForceVector`, `ldt_applyForceDye`, `ldt_visualizeDye`, `rvd_evolve_frag`, `rvd_display_frag`
- geometry: `pc_cloud_vertex` (depth-displaced points), `bd_ball_vertex`, `br_boxray_frag` (ray-marched box, 2 lights), `ps_pie_shape_frag`
- compositing: `frag_solid_color`, `frag_solid_color_masked` (714 insts), `frag_sample_texture`, `fx_*` (13), `gb_glow_border_frag`
- depth catalogue: `pl_*` (20), plus `depth_*` variants sharing `pde_effect_fragment`
- uber-shaders: `avj_fragment`, `synthwave_fragment`, `pde_effect_fragment`, `sx_fragment`

---

## 12. Ciphertext assessment — what the FairPlay wall actually costs

Answer to "how much of this is unreachable": **the algorithm source, completely; the
architecture, largely not.** All numbers below are measured on `Payload/LazyLighting.app/LazyLighting`
(33,504,960 bytes) with `analysis/macho_deep.py`, `analysis/objc_graph.py` and
`analysis/cipher_and_lists.py`.

### 12.1 The wall is cryptographic, not cosmetic

| test | result | meaning |
|---|---|---|
| Shannon entropy, 1,712 × 16 KiB blocks over crypt range | min 7.985, max 7.992, **0 blocks < 6.0** | no residual plaintext, no partially-written pages |
| all-zero blocks in crypt range | 0 | no zero-padding leaks |
| ASCII runs ≥ 12 chars in crypt range | 109, all uniform random junk | no string-table leak |
| 16-byte blocks in crypt range | 1,753,087 blocks, **1,753,087 unique, 0 duplicates** | chained/IV'd cipher, not ECB — kills every known-plaintext and block-dictionary attack |
| crypt range boundary | `[16384, 28065792)`; `__TEXT,__oslogstring` starts at exactly 28065792 | the last 221 bytes of `__TEXT` are the only plaintext in the segment |

So 28,049,408 of 33,504,960 bytes (83.7%) are ciphertext, and 28,881,602 bytes of section
content sit inside the range. `__text` (22.6 MB), `__cstring`, `__objc_methname`,
`__objc_classname`, `__objc_methtype`, `__objc_methlist`, all six `__swift5_*` sections,
`__gcc_except_tab`, `__unwind_info` and `__eh_frame` are all inside it.
**Losing `__unwind_info` also kills exception-table-based control-flow reconstruction.**

Key material: `SC_Info/` is 876 KB across `LazyLighting.sinf`, `.supp`, `.supf`,
`v4.supp`, `v5.supf`, `.supx`. Each `.supp`/`.supf` payload is exactly **219,136 bytes =
cryptsize / 128** — i.e. one supplementary byte per 128-byte ciphertext block — at
entropy 7.999. They are per-block key selectors sealed to the device UID key in the
Secure Enclave. Nothing here is usable off-device; `.sinf` carries the scheme (`itun`)
and the FairPlay user id and nothing extractable.

### 12.2 What the plaintext still gives you

`__DATA`/`__DATA_CONST` (≈2.6 MB) is **not** encrypted, and it is richer than expected.
Decoded with `DYLD_CHAINED_PTR_64_OFFSET` awareness:

- **105,274 functions** enumerated from `LC_FUNCTION_STARTS` with exact extents: median
  64 B, p90 492 B, p99 2,372 B, max 48,920 B; 4,175 over 1 KB and 37 over 10 KB.
- **1,641 classes**, 16 categories, 314 protocols, 266 in-image superclass edges.
- **9,572 ivars** and **2,890 properties** counts per class; instance sizes up to
  **2,521 B with 318 ivars** and 2,081 B with 199 ivars (the document/project state).
- Class families without names: one root with **74 classes / 65 direct subclasses**
  (instSize 8) and one with **65 classes / 55 direct subclasses** (instSize 72) — the
  polymorphic visual/effect and parameter families. Then 32, 24, 9, 6, 6, 6, 5, 5.
- **5,657 CFString literals**, 170,658 chars total, average 30.2, max 456 — lengths and
  frequency distribution only; the characters live in encrypted `__cstring`.
- 9,215 selector refs, 892 class refs, 69 linked dylibs.
- **15,559 ObjC method entries** implied by `__objc_methlist` (186,712 B ÷ 12). **1,134 of
  1,641 classes have a method list and 1,134 of 1,134 point straight into that section —
  so not one method name, type encoding or IMP is readable.** 507 classes are pure Swift
  with no ObjC exposure.

### 12.3 Two negative results worth knowing

- **No parameter table exists in static data.** A float/double run scan over
  `__DATA.__data` (548,608 B) and `__DATA_CONST.__const` (919,896 B) found only 48 runs,
  all zeros or isolated dust (0.5/1.0, 2.375, 1.665). The 547 parameter min/max/default
  tuples are constructed at runtime, so they are not recoverable from the image.
- **No plaintext logic anywhere in the bundle.** Eight JSON files total: the six
  `preset-*.mapping.json` documents, `preset-manifest.json`, and the Core ML
  `metadata.json`. No JS, HTML, CSS, GLSL, `.metal`, `.isf` or Lottie payloads, and
  `Assets.car` contains no Lottie/Bodymovin assets despite the `WKWebView`+`WKUserScript`
  imports. The webview is for remote/licence pages, not app logic.

### 12.4 The only remaining route

Decrypting `__TEXT` needs the plaintext pages as they exist in memory on hardware
authorised for that Apple ID: a jailbroken device (or a Frida-capable one) plus a dumper
such as `bagbak`/`frida-ios-dump`, then a re-sign. That is a device and a legal decision,
not a technical one — and it buys the one layer we have already decided not to sell
(547-parameter depth). The simulator cannot help: the slice is arm64 device-only and
FairPlay pages do not load in the simulator at all.

Everything a competitor actually needs — document schema, shader parameter model with
byte offsets, simulation kernels, depth pipeline, cast protocol, feature inventory — is
already out and is documented in §1–§10.
