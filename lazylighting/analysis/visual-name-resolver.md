# Lazy Lighting 4.3 (build 48) — Visual-Name & FX Resolver Table

Prepared for the MapMap `.mapping.json` importer.
All entries are verified statically against the extracted bundle at `/tmp/ll-re/Payload/LazyLighting.app` (`preset-manifest.json`, 6 `preset-*.mapping.json` files, `OnDemandResources.plist`, `Assets.car`, `DepthAnythingV2SmallF16.mlmodelc`, 13 `en.lproj/*.strings` via `analysis/en.lproj.tsv`, and all 173 disassembled AIR modules in `shader-ir/000.ll`–`172.ll`). Nothing was decrypted or patched.

Companion machine-readable table: [`visual-name-resolver.json`](visual-name-resolver.json).

---

## 1. Distinct `input.kind + name` Resolver Table (All 6 Shipped Presets)

Across the 6 shipped `preset-*.mapping.json` files there are **11 total slots** resolving to **7 distinct `(input.kind, input.name)` pairs**: **1 shader** and **6 ODR `.mp4` videos**.

> **Important filename quirk for the importer:** `gift-tower` uses `...16x91` (trailing `1`) while `wrapped-presents` uses `...16x9` (no trailing `1`) and `...16xs9` (literal `s` before `9`). **All three are exact, intentional tags in `OnDemandResources.plist`** pointing to distinct asset packs — do **not** normalize or "typo-fix" `input.name` before lookup.

| `input.kind` | `input.name` (`ext`) | Presets Using It (Slots) | `default.metallib` Module(s) & Uniform Struct | Asset / ODR Resolution | `Parameters.strings` Group & Labels (UI Display Label) | `preset-manifest.json` `isPro` |
|---|---|---|---|---|---|---|
| `shader` | `discoTexture` *(none)* | `preset-design-box` (1), `preset-welcome` (1) | **`071.ll`** `dtx_fullscreen_vertex` + **`072.ll`** `dtx_fragment` (`DiscoTextureUniforms`, 14 fields, 64 B); warped via `022.ll` `vtx_passthrough` + `023.ll` `frag_sample_texture` (`WarpParams`) | `Assets.car` thumbnail `discoTexture` (640×360); `UI.strings`: `"Disco Texture"` | Groups: `PARAMETERS_GROUP_TEXTURE`, `PARAMETERS_GROUP_COLOR`, `PARAMETERS_GROUP_ROTATION` / `PARAMETERS_GROUP_TRANSFORM`, `PARAMETERS_GROUP_OPACITY` (exact 14-field map below) | `true` in `design-box`; **unmanifested** in `preset-welcome` (free starter onboarding project) |
| `video` | `xmas-santa-s-sleigh-16s-1080p` (`mp4`) | `preset-design-tiles` (1) | No generative shader; video frame textured through **`022.ll`** `vtx_passthrough` + **`023.ll`** `frag_sample_texture` (`WarpParams`, 144 B); pre-crop via **`015.ll`** `fx_precrop` (`PreCropParams`) | ODR tag `xmas-santa-s-sleigh-16s-1080p` → pack `com.audityapps.light.asset-pack-bc20031cd349bf8e85ea7870f9152182` (`xmas-santa-s-sleigh-16s-1080p.mp4`); `Assets.car` thumb same name | Video slot controls only (`PARAMETERS_APPLY_ALL` *"Apply to All Videos"*, `PARAMETERS_SPEED` / `PARAMETERS_OPACITY` / `PARAMETERS_GROUP_OPACITY`); Advent label `Home.strings::HOME_ADVENT_GIFT_SLEIGH` = `"Santa's Sleigh"` | `true` (`design-tiles`) |
| `video` | `xmas-illustrated-pattern-forest-down-12s-16x91` (`mp4`) | `preset-gift-tower` (2 slots, same video) | Same video warp pipeline: **`022.ll`** + **`023.ll`** (`WarpParams`) + **`015.ll`** (`PreCropParams`) | ODR tag `xmas-illustrated-pattern-forest-down-12s-16x91` → pack `com.audityapps.light.asset-pack-726c836d64d5570ec9ad0334eea7de6d` (`xmas-illustrated-pattern-forest-down-12s-16x91.mp4`); `Assets.car` thumb same name | Video slot controls (`PARAMETERS_APPLY_ALL`, `PARAMETERS_GROUP_OPACITY`, `PARAMETERS_SPEED`); Advent seasonal pattern (`HOME_ADVENT_GIFT_TREE_PATTERN` / `HOME_ADVENT_GIFT_PINE_PATTERN` family) | `true` (`gift-tower`) |
| `video` | `xmas-illustrated-pattern-forest-down-12s-16x9` (`mp4`) | `preset-wrapped-presents` (1) | Same video warp pipeline: **`022.ll`** + **`023.ll`** (`WarpParams`) + **`015.ll`** (`PreCropParams`) | ODR tag `xmas-illustrated-pattern-forest-down-12s-16x9` → pack `com.audityapps.light.asset-pack-f03f5afc5b1183d043ccf6158475d722` (`xmas-illustrated-pattern-forest-down-12s-16x9.mp4`); `Assets.car` thumb same name | Video slot controls (`PARAMETERS_APPLY_ALL`, `PARAMETERS_GROUP_OPACITY`, `PARAMETERS_SPEED`) | `true` (`wrapped-presents`) |
| `video` | `xmas-illustrated-pattern-berry-left-12s-16xs9` (`mp4`) | `preset-wrapped-presents` (1) | Same video warp pipeline: **`022.ll`** + **`023.ll`** (`WarpParams`) + **`015.ll`** (`PreCropParams`) | ODR tag `xmas-illustrated-pattern-berry-left-12s-16xs9` → pack `com.audityapps.light.asset-pack-aed0d4f5d53154f37634f4b8da779873` (`xmas-illustrated-pattern-berry-left-12s-16xs9.mp4`); `Assets.car` thumb same name | Video slot controls (`PARAMETERS_APPLY_ALL`, `PARAMETERS_GROUP_OPACITY`, `PARAMETERS_SPEED`) | `true` (`wrapped-presents`) |
| `video` | `xmas-two-tone-dots-gifts-cozy-cranberry-14s-16x9` (`mp4`) | `preset-holiday-house` (2 slots, same video) | Same video warp pipeline: **`022.ll`** + **`023.ll`** (`WarpParams`) + **`015.ll`** (`PreCropParams`) | ODR tag `xmas-two-tone-dots-gifts-cozy-cranberry-14s-16x9` → pack `com.audityapps.light.asset-pack-78733cfa0ff46093b5bcb6fce1a35231` (`xmas-two-tone-dots-gifts-cozy-cranberry-14s-16x9.mp4`); `Assets.car` thumb same name | Video slot controls (`PARAMETERS_APPLY_ALL`, `PARAMETERS_GROUP_OPACITY`, `PARAMETERS_SPEED`); Advent label `Home.strings::HOME_ADVENT_GIFT_CRANBERRY_GIFTS` = `"Cranberry Gifts"` | `true` (`holiday-house`) |
| `video` | `xmas-candy-cane-stripes-6s-1080p` (`mp4`) | `preset-holiday-house` (2 slots, same video) | Same video warp pipeline: **`022.ll`** + **`023.ll`** (`WarpParams`) + **`015.ll`** (`PreCropParams`) | ODR tag `xmas-candy-cane-stripes-6s-1080p` → pack `com.audityapps.light.asset-pack-57ba2f9e495c1474eb14952c99959c23` (`xmas-candy-cane-stripes-6s-1080p.mp4`); `Assets.car` thumb same name | Video slot controls (`PARAMETERS_APPLY_ALL`, `PARAMETERS_GROUP_OPACITY`, `PARAMETERS_SPEED`); Advent label `Home.strings::HOME_ADVENT_GIFT_CANDY_STRIPES` = `"Candy Cane Stripes"` | `true` (`holiday-house`) |

### 1.1 Exact `DiscoTextureUniforms` (`072.ll`) → `Parameters.strings` Mapping

`discoTexture` is the only generative shader used in the 6 shipped presets. Every field in `DiscoTextureUniforms` (64 bytes, `!air.struct_type_info` in `072.ll`) maps directly to `Parameters.strings`:

| Byte Offset | Type | Uniform Field | `Parameters.strings` Group | `Parameters.strings` Key (`Label`) |
|---:|---|---|---|---|
| 0 | `float` | `timeFlow` | `PARAMETERS_GROUP_TEXTURE` (`Texture`) | `PARAMETERS_TEXTURE_FLOW` (`Texture Flow`) / CPU clock |
| 4 | `float` | `flowPhase` | `PARAMETERS_GROUP_TEXTURE` (`Texture`) | CPU-integrated phase from `PARAMETERS_TEXTURE_FLOW` |
| 8 | `float` | `palettePhase` | `PARAMETERS_GROUP_COLOR` (`Color`) | CPU-integrated phase from `PARAMETERS_PALETTE_SPEED` (`Palette Speed`) / `PARAMETERS_COLOR_CYCLE` |
| 16 | `float2` | `resolution` | *(internal)* | Render target pixel size (not a user slider) |
| 24 | `float` | `zoom` | `PARAMETERS_GROUP_TRANSFORM` / `PARAMETERS_GROUP_VIEW` | `PARAMETERS_ZOOM` (`Zoom`) |
| 28 | `float` | `rotation` | `PARAMETERS_GROUP_ROTATION` (`Rotation`) | `PARAMETERS_ROTATION` (`Rotation`) / `PARAMETERS_TEXTURE_SPIN` (`Texture Spin`) |
| 32 | `float` | `texScale` | `PARAMETERS_GROUP_TEXTURE` (`Texture`) | `PARAMETERS_TEXTURE_SCALE` (`Texture Scale`) |
| 36 | `float` | `texWarp` | `PARAMETERS_GROUP_TEXTURE` (`Texture`) | `PARAMETERS_TEXTURE_WARP` (`Texture Warp`) |
| 40 | `float` | `texContrast` | `PARAMETERS_GROUP_TEXTURE` (`Texture`) | `PARAMETERS_TEXTURE_CONTRAST` (`Texture Contrast`) |
| 44 | `float` | `color` | `PARAMETERS_GROUP_COLOR` (`Color`) | `PARAMETERS_COLOR` (`Color`) |
| 48 | `float` | `rainbow` | `PARAMETERS_GROUP_COLOR` (`Color`) | `PARAMETERS_RAINBOW` (`Rainbow`) |
| 52 | `float` | `intensity` | `PARAMETERS_GROUP_COLOR` (`Color`) / `PARAMETERS_GROUP_OUTPUT` | `PARAMETERS_INTENSITY` (`Intensity`) |
| 56 | `float` | `alphaCut` | `PARAMETERS_GROUP_OPACITY` (`Opacity`) | `PARAMETERS_ALPHA` (`Alpha`) |
| 60 | `float` | `alphaSoft` | `PARAMETERS_GROUP_OPACITY` (`Opacity`) | `PARAMETERS_ALPHA_SOFT` (`Alpha Soft`) |

---

## 2. `fxStack` Resolver Table

### 2.1 Audit of Shipped Presets

**Every single slot across all 6 shipped `preset-*.mapping.json` files has `"fxStack": []` and `"fxCropSplitIndex": 0` (0 populated `fxStack` entries).**

Because no shipped preset contains a non-empty `fxStack` element and the Swift `Codable` enum raw values reside inside FairPlay-encrypted `__TEXT`, the exact JSON wire spelling of `fxStack` elements (e.g. `"kaleidoscope"` vs `"fx_kaleido"` vs `{"kind":..., "params":...}`) cannot be confirmed statically without a real user-exported `.mapping.json` that includes an effect.

### 2.2 Complete Post-FX Pipeline Resolver (All 12 User FX + Internal Pre-Crop)

All 13 `fx_*` fragment shaders in `default.metallib` share vertex shader **`002.ll` (`fs_fullscreen`)**, sample texture `src` at index 0, and map 1:1 to the 12 `Play.strings::FX_NAME_*` entries plus internal `fx_precrop`. Their UI parameter labels live in `Play.strings::SHADER_PARAM_*` (all 10 keys accounted for) alongside matching `Parameters.strings` keys under `PARAMETERS_GROUP_FX` / `PARAMETERS_GROUP_POST`.

| `Play.strings` Key (`UI Label`) | Candidate Wire Names (match case-insensitively) | `default.metallib` Module(s) | Uniform Struct & Decoded Lanes (from AIR IR) | `Play.strings::SHADER_PARAM_*` & `Parameters.strings` Labels | Pro Gating |
|---|---|---|---|---|---|
| `FX_NAME_SLIDE` (`Slide`) | `slide`, `fx_slide` | `002.ll` + **`003.ll`** `fx_slide` | `SlideParams { time@0, speed@4 }` (8 B) | `SHADER_PARAM_SPEED` (`Speed`) / `PARAMETERS_SPEED`; group `PARAMETERS_GROUP_FX` | Effect gate (`SUBSCRIPTION_LOCKED_EFFECT`) — exact per-FX free/Pro split is in encrypted binary |
| `FX_NAME_ROTATE` (`Rotate`) | `rotate`, `fx_rotate` | `002.ll` + **`004.ll`** `fx_rotate` | `RotateParams { phase@0, aspectRatio@4 }` (8 B) | `SHADER_PARAM_SPEED` (`Speed`) / `PARAMETERS_ROTATE`; group `PARAMETERS_GROUP_FX` | Same (`SUBSCRIPTION_LOCKED_EFFECT`) |
| `FX_NAME_ZOOM` (`Zoom`) | `zoom`, `fx_zoom` | `002.ll` + **`005.ll`** `fx_zoom` | `ZoomParams { amount@0, maxScale@4 }` (8 B) | `SHADER_PARAM_AMOUNT` (`Amount`) / `PARAMETERS_ZOOM`; group `PARAMETERS_GROUP_FX` | Same |
| `FX_NAME_BLUR` (`Blur`) | `blur`, `gaussianBlur`, `fx_gaussian_blur` | `002.ll` + **`006.ll`** `fx_gaussian_blur` | `FilterParams { values.x = blurRadius, aux.xy = resolution }` (32 B) | `SHADER_PARAM_BLUR` (`Blur`); group `PARAMETERS_GROUP_FX` | Same |
| `FX_NAME_BLACK_AND_WHITE` (`B&W`) | `blackAndWhite`, `black_and_white`, `bw`, `fx_black_and_white` | `002.ll` + **`007.ll`** `fx_black_and_white` | `FilterParams { values.x = clamp(mix, 0..1) }` (luma dot `0.299, 0.587, 0.114`) | `SHADER_PARAM_ENABLED` (`Enabled`) / `SHADER_PARAM_AMOUNT` (`Amount`); group `PARAMETERS_GROUP_FX` | Same |
| `FX_NAME_INVERT` (`Invert`) | `invert`, `fx_invert` | `002.ll` + **`008.ll`** `fx_invert` | `FilterParams { values.x = clamp(mix, 0..1) }` (`1.0 - rgb`) | `SHADER_PARAM_ENABLED` (`Enabled`) / `SHADER_PARAM_AMOUNT` (`Amount`); group `PARAMETERS_GROUP_FX` | Same |
| `FX_NAME_COLOR_CYCLE` (`Color Cycle`) | `colorCycle`, `color_cycle`, `fx_color_cycle` | `002.ll` + **`009.ll`** `fx_color_cycle` | `FilterParams { values.x = fract(huePhase), values.y = clamp(mix, 0..1) }` | `SHADER_PARAM_SPEED` (`Speed`) + `SHADER_PARAM_AMOUNT` (`Amount`) / `PARAMETERS_COLOR_CYCLE`; group `PARAMETERS_GROUP_FX` | Same |
| `FX_NAME_FISHEYE` (`Fisheye`) | `fisheye`, `fx_fisheye` | `002.ll` + **`010.ll`** `fx_fisheye` | `FilterParams { values.x = strength, values.y = radius, values.zw = centerUV, aux.xy = resolution }` | `SHADER_PARAM_AMOUNT` (`Amount`), `SHADER_PARAM_CENTER_X` (`Center X`), `SHADER_PARAM_CENTER_Y` (`Center Y`); group `PARAMETERS_GROUP_FX` | Same |
| `FX_NAME_CRT` (`CRT`) | `crt`, `fx_crt` | `002.ll` + **`011.ll`** `fx_crt` | `FilterParams { values.x = clamp(amount, 0..1), aux.xy = resolution }` | `SHADER_PARAM_AMOUNT` (`Amount`); group `PARAMETERS_GROUP_FX` | Same |
| `FX_NAME_VINTAGE` (`Vintage`) | `vintage`, `fx_vintage` | `002.ll` + **`012.ll`** `fx_vintage` | `FilterParams { values.x = clamp(amount, 0..1), values.y = grainTime, aux.xy = resolution }` (sepia matrix + vignette) | `SHADER_PARAM_AMOUNT` (`Amount`) / `PARAMETERS_VIGNETTE`; group `PARAMETERS_GROUP_FX` | Same |
| `FX_NAME_TILE` (`Tile`) | `tile`, `fx_tile` | `002.ll` + **`013.ll`** `fx_tile` | `TileParams { count@0 }` (4 B) | `SHADER_PARAM_TILES` (`Tiles`) / `PARAMETERS_TILES`; group `PARAMETERS_GROUP_FX` | Same |
| `FX_NAME_KALEIDOSCOPE` (`Kaleidoscope`) | `kaleidoscope`, `kaleido`, `fx_kaleido` | `002.ll` + **`014.ll`** `fx_kaleido` | `KaleidoParams { dstSize@0 (float2), slices@8, overscan@12, orientation@16 (>=0.5 => +pi/4) }` (24 B) | `SHADER_PARAM_SLICES` (`Slices`), `SHADER_PARAM_OVERSCAN` (`Overscan`), `SHADER_PARAM_DIAGONAL` (`Diagonal`) / `PARAMETERS_KALEIDO`, `PARAMETERS_SLICES`, `PARAMETERS_OVERSCAN`; group `PARAMETERS_GROUP_FX` | Same |
| *(internal pre-crop pass)* | *(driven by `cropRect` + `fxCropSplitIndex`, not an `fxStack` item)* | `002.ll` + **`015.ll`** `fx_precrop` | `PreCropParams { crop@0 (float4), rotateQuarterTurns@16, fitContentMode@20, _pad@24, contentAspectRatio@28, outputAspectRatio@32, _pad2@36 }` | `PLAY_FX_PRE_CROP` / `PLAY_FX_POST_CROP` (`fxStack[0..<fxCropSplitIndex]` runs before `fx_precrop`; `fxStack[fxCropSplitIndex...]` runs after) | Built-in pipeline stage |

> **Importer recommendation for `fxStack`:** Parse `fxStack` permissively (accept both string elements and object elements with `kind`/`type`/`name`/`id` + `params`), normalize keys by lowercasing and stripping `fx_` / spaces / underscores, and warn-and-skip unknown effects per MapMap's project-reader resilience rules.

---

## 3. Extended Visual-Name Catalog (For User-Exported `.mapping.json` Files)

When a user exports their own `.mapping.json` project (outside the 6 bundled presets), `input.kind` can be `shader`, `video`, `image`, `camera`, or `sketch`. Below is the complete static catalog of resolvable `shader` and `video` names found in `Assets.car`, `default.metallib`, `OnDemandResources.plist`, and `en.lproj`.

### 3.1 Named Base Shaders (`Assets.car` camelCase IDs → `default.metallib`)

The 34 camelCase thumbnail IDs in `Assets.car` follow the exact naming convention used by `"input": {"kind": "shader", "name": "discoTexture"}`:

| `input.name` (`Assets.car` ID) | `default.metallib` Vertex + Fragment Module(s) | Uniform Struct (Fields) | `UI.strings` Display Name | Primary `Parameters.strings` Group(s) |
|---|---|---|---|---|
| `amoebaSmooth` | `016.ll` `amoebaSmooth_fullscreen_vertex` + `017.ll` `amoebaSmooth_frag` | `AmoebaSmooth_Uniforms` (14) | `Amoeba Smooth` *(inferred)* | `PARAMETERS_GROUP_BLOB`, `PARAMETERS_GROUP_COLOR` |
| `amoebaWalk` | `149.ll` `amoeba_fullscreen_vertex` + `150.ll` `amoeba_walk_frag` | `AmoebaUniforms` (15) | `Amoeba Walk` *(inferred)* | `PARAMETERS_GROUP_BLOB`, `PARAMETERS_GROUP_MOTION` |
| `ballDrop` | `069.ll` `bd_ball_vertex` + `070.ll` `bd_ball_fragment` | `BDBall` (2), `BDUniforms` (8) + `dropTexture` | `Ball Drop` (`PLAY_BALL_DROP_*`) | `PARAMETERS_GROUP_PHYSICS`, `PARAMETERS_GROUP_SHAPE` |
| `blobJello` | `052.ll` `bj_fullscreen_vertex` + `053.ll` `bj_blob_jello_frag` | `BJ_Uniforms` (13) | `Blob Jello` *(inferred)* | `PARAMETERS_GROUP_BLOB`, `PARAMETERS_GROUP_MATERIAL`, `PARAMETERS_GROUP_ROTATION` |
| `boxGrid` | `084.ll` `bg_fullscreen_vertex` + `085.ll` `bg_box_grid_frag` | `BGUniforms` (6) | `Box Grid` *(inferred)* | `PARAMETERS_GROUP_BOX`, `PARAMETERS_GROUP_LAYOUT` |
| `boxRay` | `099.ll` `br_fullscreen_vertex` + `100.ll` `br_boxray_frag` | `BRUniforms` (18) | `Box Ray` *(inferred)* | `PARAMETERS_GROUP_BOX`, `PARAMETERS_GROUP_OPENING`, `PARAMETERS_GROUP_LIGHT_1`, `PARAMETERS_GROUP_LIGHT_2` |
| `colorExplosion` | `080.ll` `ce_fullscreen_vertex` + `081.ll` `ce_fragment` | `ColorExplosionUniforms` (15) | `Color Explosion` | `PARAMETERS_GROUP_COLOR`, `PARAMETERS_GROUP_WARP` |
| `discoTexture` | `071.ll` `dtx_fullscreen_vertex` + `072.ll` `dtx_fragment` | `DiscoTextureUniforms` (14) | `Disco Texture` | `PARAMETERS_GROUP_TEXTURE`, `PARAMETERS_GROUP_COLOR`, `PARAMETERS_GROUP_ROTATION`, `PARAMETERS_GROUP_OPACITY` |
| `fairyLights` | `120.ll` `fl_fullscreen_vertex` + `121.ll` `fl_fairy_lights_frag` | `FL_Uniforms` (13) | `Fairy Lights` | `PARAMETERS_GROUP_LIGHT`, `PARAMETERS_GROUP_LAYOUT` |
| `flowGradient` | `171.ll` `fg_fullscreen_vertex` + `172.ll` `fg_fragment` | `FlowGradientUniforms` (10) | `Flow Gradient` | `PARAMETERS_GROUP_COLOR`, `PARAMETERS_GROUP_MOTION` |
| `giftBow` / `giftRibbon` / `pomBow` | `155.ll` `gr_fullscreen_vertex` + `156.ll` `gr_gift_ribbon_frag` | `GR_Uniforms` (15, style/bow selector) | `Gift Ribbon` / `Gift Bow` / `Pom Bow` | `PARAMETERS_GROUP_LOOK`, `PARAMETERS_GROUP_COLOR`, `PARAMETERS_GROUP_MATERIAL` |
| `glowBorder` | `151.ll` `gb_fullscreen_vertex` + `152.ll` `gb_glow_border_frag` | `GBUniforms` (10) | `Glow Border` | `PARAMETERS_GROUP_BORDER`, `PARAMETERS_GROUP_GLOW`, `PARAMETERS_GROUP_FALLOFF` |
| `interference` | `163.ll` `ip_fullscreen_vertex` + `164.ll` `ip_fragment` | `InterferenceUniforms` (11) | `Interference` | `PARAMETERS_GROUP_PATTERN`, `PARAMETERS_GROUP_SIGNAL` |
| `kaleido2` | `020.ll` `k2_fullscreen_vertex` + `021.ll` `k2_fragment` | `Kaleido2Uniforms` (11) | `Kaleido 2` | `PARAMETERS_GROUP_PATTERN`, `PARAMETERS_GROUP_POST` |
| `levelsSquares` | `118.ll` `ls_fullscreen_vertex` + `119.ll` `ls_fragment` | `LevelsSquaresUniforms` (8) | `Levels Squares` | `PARAMETERS_GROUP_LAYOUT`, `PARAMETERS_GROUP_COLOR` |
| `lineDrop` | `165.ll` `ld_fullscreen_vertex` + `166.ll` `ld_fragment` | `LineDropUniforms` (8) | `Line Drop` | `PARAMETERS_GROUP_MOTION`, `PARAMETERS_GROUP_COLOR` |
| `liquidDraw` | `028.ll` `liquidDraw_fullscreen_vertex` + `029.ll` `liquidDraw_sim_fragment` + `030.ll` `liquidDraw_display_fragment` | `liquidDraw_SimUniforms` (15), `liquidDraw_DisplayUniforms` (11) | `Liquid Draw` (`PLAY_LIQUID_DRAW_*`) | `PARAMETERS_GROUP_LIQUID`, `PARAMETERS_GROUP_DRAW`, `PARAMETERS_GROUP_TOUCH` |
| `liquidDrawThing` | `054.ll` `ldt_fullscreen_vertex` + `055.ll`–`064.ll` (`ldt_applyForceVector`, `ldt_applyForceDye`, `ldt_advect`, `ldt_advectRGBA`, `ldt_divergence`, `ldt_jacobi`, `ldt_vorticity`, `ldt_vorticityConfinement`, `ldt_gradient`, `ldt_visualizeDye`) | `ldt_BufferData` (15), `ldt_Globals` (4) | Stable-fluids ink simulator | `PARAMETERS_GROUP_LIQUID`, `PARAMETERS_GROUP_PHYSICS`, `PARAMETERS_GROUP_TOUCH` |
| `oilSwirl` | `142.ll` `osw_fullscreen_vertex` + `143.ll` `osw_fragment` | `OilSwirlUniforms` (11) | `Oil Swirl` | `PARAMETERS_GROUP_LIQUID`, `PARAMETERS_GROUP_COLOR` |
| `oscilloRing` | `067.ll` `or_fullscreen_vertex` + `068.ll` `or_oscillo_ring_frag` | `ORUniforms` (14) | `Oscillo Ring` | `PARAMETERS_GROUP_RING`, `PARAMETERS_GROUP_GLOW` |
| `pieShape` | `130.ll` `ps_fullscreen_vertex` + `131.ll` `ps_pie_shape_frag` | `PSUniforms` (13) | `Pie Shape` | `PARAMETERS_GROUP_SHAPE`, `PARAMETERS_GROUP_FILL`, `PARAMETERS_GROUP_BORDER` |
| `plasmaGlow` | `157.ll` `plasma_fullscreen_vertex` + `158.ll` `plasma_glow_frag` | `PlasmaUniforms` (17) | `Plasma Glow` | `PARAMETERS_GROUP_PLASMA`, `PARAMETERS_GROUP_GLOW`, `PARAMETERS_GROUP_ROTATION` |
| `psychedelicOil` | `146.ll` `psyOil_vertex` + `147.ll` `psyOil_evolve_fragment` + `148.ll` `psyOil_display_fragment` | `PsyOilUniforms` (14), `PsyOilDisplayUniforms` (9) | `Psychedelic Oil` | `PARAMETERS_GROUP_LIQUID`, `PARAMETERS_GROUP_TOUCH`, `PARAMETERS_GROUP_COLOR` |
| `rainbow` | `144.ll` `rb_fullscreen_vertex` + `145.ll` `rb_fragment` | `RainbowUniforms` (8) | `Rainbow` | `PARAMETERS_GROUP_COLOR`, `PARAMETERS_GROUP_MOTION` |
| `revealDraw` | `111.ll` `rvd_fullscreen_vertex` + `112.ll` `rvd_evolve_frag` + `113.ll` `rvd_display_frag` (+ `097.ll`/`098.ll` `draw_fragment` brush stamp) | `RVDEvolveUniforms` (10), `RVDDisplayUniforms` (4), `DrawUniforms` (4) | `Reveal Draw` | `PARAMETERS_GROUP_DRAW`, `PARAMETERS_GROUP_TOUCH` |
| `simplex` | `153.ll` `sx_fullscreen_vertex` + `154.ll` `sx_fragment` | `SimplexUniforms` (17) | `Simplex` | `PARAMETERS_GROUP_NOISE`, `PARAMETERS_GROUP_COLOR` |
| `sineWarpThing` | `116.ll` `sw_fullscreen_vertex` + `117.ll` `sw_sinewarp_frag` | `SWUniforms` (10) | `Sine Warp` | `PARAMETERS_GROUP_WARP`, `PARAMETERS_GROUP_PATTERN` |
| `softBlob` | `134.ll` `sbl_fullscreen_vertex` + `135.ll` `sbl_fragment` | `SoftBlobUniforms` (20) | `Soft Blob` | `PARAMETERS_GROUP_BLOB`, `PARAMETERS_GROUP_SHAPE`, `PARAMETERS_GROUP_COLOR` |
| `solidColor` | `022.ll` `vtx_passthrough` + `024.ll` `frag_solid_color` / `025.ll` `frag_solid_color_masked` | `float4` / `WarpParams` | `Solid Color` | `PARAMETERS_GROUP_COLOR`, `PARAMETERS_GROUP_OPACITY` |
| `squiggleContours` | `105.ll`+`106.ll` `sc_squiggle_contours_frag` (and smooth variant `114.ll`+`115.ll` `ssc_smooth_squiggle_contours_frag`) | `SCUniforms` (10) / `SSCUniforms` (11) | `Squiggle Contours` | `PARAMETERS_GROUP_PATTERN`, `PARAMETERS_GROUP_MOTION` |
| `turboLence` | `103.ll` `tl_fullscreen_vertex` + `104.ll` `tl_fragment` | `TurboLenceUniforms` (13) | `Turbo Lence` | `PARAMETERS_GROUP_NOISE`, `PARAMETERS_GROUP_WARP` |
| `warpPlasma` | `122.ll` `wp_fullscreen_vertex` + `123.ll` `wp_plasma_frag` | `WPUniforms` (13) | `Warp Plasma` | `PARAMETERS_GROUP_PLASMA`, `PARAMETERS_GROUP_WARP` |

### 3.2 Additional Shader Families in `default.metallib` (Without Direct camelCase `Assets.car` Thumbnail)

- **Uber-shaders (variant selected by integer `effect`/mode uniform):**
  - `132.ll`+`133.ll` `avj_fragment` (`AbstractVJUniforms`, 10 fields incl. `effect`) → 12 `UI.strings` `"Abstract *"` visuals (`Abstract Cloud Tunnel`, `Abstract Crystal Soup`, `Abstract Ink Vortex`, `Abstract Liquid Wire`, `Abstract Matter Bloom`, `Abstract Plasma Fog`, `Abstract Pulse Core`, `Abstract Pulse Veins`, `Abstract Pulse Web`, `Abstract Ribbon Storm`, `Abstract Shape Rift`, `Abstract Square Tunnel`).
  - `136.ll`+`137.ll` `synthwave_fragment` (`SynthwaveLoFiUniforms`, 12 fields) → 4 `UI.strings` `"Synthwave *"` visuals (`Synthwave Chrome Road`, `Synthwave Glow Rain`, `Synthwave Neon Sun Bands`, `Synthwave Wire Tunnel`).
  - `124.ll`+`125.ll` `pde_effect_fragment` (`pde_Uniforms`, 3×float4 + `depthImage`) → core photo-depth uber-shader serving the `depth_*` catalogue (45 `Assets.car` thumbnails / `UI.strings::PHOTO_DEPTH_EFFECT_*`, 245 `PARAMETERS_DEPTH_*` keys).
- **Cyber / Retro / Tunnel / Pixel / Psych families:**
  - `073.ll` `cyber_fullscreen_vertex` + `074.ll` `neon_grid_fragment`, `075.ll` `chrome_weave_fragment`, `076.ll` `laser_lattice_fragment`, `077.ll` `synth_tiles_fragment` (`UI.strings`: `"Synth Tiles"`, etc.)
  - `086.ll` `pixel_fullscreen_vertex` + `087.ll`–`092.ll` (`pixel_rainbow_spiral`, `pixel_acid_checker`, `pixel_kaleido_burst`, `pixel_solar_flare`, `pixel_plasma_tiles`, `pixel_square_tunnel`; all share `PixelShaderUniforms`, 26 fields)
  - `018.ll`+`019.ll` `psych_velvet_fragment`, `065.ll`+`066.ll` `psych_petal_fragment`, `159.ll`+`160.ll` `psych_candy_fragment`
  - Standalone procedural shaders: `026.ll`+`027.ll` `ag_ambient_glow_frag`, `082.ll`+`083.ll` `cseq_fragment`, `101.ll`+`102.ll` `neon_contour_fragment`, `107.ll`+`108.ll` `cloudscape_fragment`, `109.ll`+`110.ll` `astunnel_fragment`, `126.ll`+`127.ll` `nf_neon_family_frag`, `128.ll`+`129.ll` `fr_fractal_ribbons_frag`, `138.ll`+`139.ll` `pg_grid_frag`, `140.ll`+`141.ll` `sgtunnel_fragment`, `161.ll`+`162.ll` `vhs_flow_fragment` (`UI.strings`: `"VHS Tape Contour"`), `167.ll`+`168.ll` `sqseq_fragment` (`UI.strings`: `"Square Sequence Tiles"`).
- **Dedicated Depth / Photo-Line Modules (requiring `DepthAnythingV2SmallF16.mlmodelc` depth map):**
  - `000.ll`+`001.ll` `pc_cloud_vertex`/`pc_cloud_fragment` (`depth_pulse_point_cloud`)
  - `031.ll` `pl_fullscreen_vertex` + `032.ll`–`051.ll` (20 `pl_*` shaders sharing `pl_Uniforms` and 6 texture maps: `depthMap`, `photo`, `fieldMap`, `infoMap`, `flowMap`, `cornerMap`)
  - `078.ll`+`079.ll` `pulse_slope_current_vertex`/`sc_current_fragment` (`depth_pulse_slope_current`)
  - `093.ll`+`094.ll` `gs_fullscreen_vertex`/`gs_strata_fragment` (`depth_pulse_glass_strata`)
  - `095.ll`+`096.ll` `pulse_relief_beacon_vertex`/`rb_relief_fragment` (`depth_pulse_relief_beacon`)
  - `169.ll`+`170.ll` `pw_fullscreen_vertex`/`pw_weave_fragment` (`depth_pulse_parallax_weave`)

### 3.3 Video & Media Resolution (`input.kind == "video"`)

1. **On-Demand Resources (132 packs):** `OnDemandResources.plist` maps every `input.name` tag 1:1 to a single `com.audityapps.light.asset-pack-<md5>` containing `<name>.mp4` (Halloween/jackolanterns, Christmas/xmas loops, holiday sweaters, 3D loops, eyes, windows, silhouettes). These are **not** bundled inside the IPA — they are fetched from Apple's ODR CDN at runtime. For MapMap, the importer must treat unresolved ODR video names as missing external media (warn + placeholder/relink prompt, never crash).
2. **Bundled `.mp4` files (15 files):** UI/onboarding/preset-preview demos (`preset-*.mp4`, `welcome_*.mp4`, `effects_demo.mp4`, `mapping_demo.mp4`, `reactive_demo.mp4`, `sketch_tutorial.mp4`, `survey_no_projector_demo.mp4`, `loop2.mp4`). None of these are referenced by the 6 preset `.mapping.json` files.
3. **Other `input.kind` values** (from UI strings, not used in shipped presets): `image` (user Photos import or `01`–`16` 1920×1080 `Assets.car` stills), `camera` (live/remote camera feed), `sketch` (PencilKit loop).

---

## 4. Free-Tier Shape & Pro-Gating Analysis

### 4.1 `preset-manifest.json` vs Shipped `.mapping.json` Counts

| Preset File | Manifest `id` | `isPro` | Manifest `shapes` | Actual `warpViews` | Manifest `visuals` | Actual `slots` | Distinct Inputs | `fxStack` Entries |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| `preset-design-box.mapping.json` | `design-box` | `true` | 3 | 3 | 1 | 1 | 1 (`shader:discoTexture`) | 0 |
| `preset-gift-tower.mapping.json` | `gift-tower` | `true` | 5 | 5 | 1 | 2 | 1 (`video:...forest...16x91`) | 0 |
| `preset-wrapped-presents.mapping.json` | `wrapped-presents` | `true` | 6 | 6 | 2 | 2 | 2 (`video:...forest...16x9`, `...berry...16xs9`) | 0 |
| `preset-holiday-house.mapping.json` | `holiday-house` | `true` | 6 | 6 | 2 | 4 | 2 (`video:...cranberry...`, `...candy-cane...`) | 0 |
| `preset-design-tiles.mapping.json` | `design-tiles` | `true` | 10 | 10 | 1 | 1 | 1 (`video:...sleigh...`) | 0 |
| `preset-welcome.mapping.json` | *(unmanifested)* | *(n/a — onboarding)* | *(n/a)* | 3 | *(n/a)* | 1 | 1 (`shader:discoTexture`) | 0 |

### 4.2 Key Structural Findings on `isPro`, `shapes`, and `visuals`

1. **100% of manifested presets are Pro-gated (`5 / 5` have `"isPro": true`, `0 / 5` have `"isPro": false`).** Every preset browsable in the preset gallery (`categories[0].id == "holidays"`) sits behind `SUBSCRIPTION_LOCKED_PRESET` (*"This Preset is a Pro Feature"*).
2. **`visuals` counts distinct `(input.kind, input.name)` sources — NOT `play.slots.count`:**
   - `preset-gift-tower`: `slots = 2`, distinct inputs = `1` → manifest says `"visuals": 1`.
   - `preset-holiday-house`: `slots = 4`, distinct inputs = `2` → manifest says `"visuals": 2`.
   - `preset-wrapped-presents`: `slots = 2`, distinct inputs = `2` → manifest says `"visuals": 2`.
   - `shapes` matches `mapping.warpViews.count` exactly (`3, 5, 6, 6, 10`; range 3–10, median 6).
3. **`preset-welcome.mapping.json` is the only free bundled project — and it is a literal clone of `preset-design-box.mapping.json`.** Diffing the two JSON documents yields exactly one changed key (`"name": "Welcome to Lazy Lighting"` vs `"Box"`): identical `canvasRect`, identical 3 quad `warpViews` & UUIDs, identical `slotID`, identical `cropRect`, and identical `"input": {"kind": "shader", "name": "discoTexture"}`.
4. **Implied Free-Tier Shape (combining manifest + `Home.strings` + `Play.strings` + `Subscription.strings`):**
   - **Projects:** Strictly **1 active project** (`HOME_FREE_SLOT_MESSAGE_FORMAT`: *"Free accounts keep one project. Starting a new one moves '%@' to Trash."* / `SUBSCRIPTION_LOCKED_SAVE`: *"Unlimited Projects is a Pro Feature"*).
   - **Starter geometry/visual footprint:** `preset-welcome` gives free users a working 3-quad, 1-visual (`shader:discoTexture`), 0-FX onboarding project right away.
   - **Visuals:** A curated free subset (`PLAY_VISUAL_CATEGORY_FREE = "Free"`, confirmed to include at least `discoTexture`, plus temporary seasonal Advent gifts unlocked one per day until event expiry via `HOME_ADVENT_INTRO_BODY_FORMAT`). All other built-in visuals hit `SUBSCRIPTION_LOCKED_VISUAL`.
   - **Output & features gated behind Pro (all 16 `SUBSCRIPTION_LOCKED_*` keys):** Watermark removal (`SUBSCRIPTION_LOCKED_WATERMARK` — free output carries a watermark), unlimited projects (`SAVE`), gallery presets (`PRESET`), Pro visuals (`VISUAL`), Pro FX (`EFFECT`), Audio Reactivity (`AUDIO`), Modulation (`MODULATION`), Video Export (`EXPORT`), Video Import (`VIDEO_IMPORT`), Image Import (`IMAGE_IMPORT`), Transparent Images (`TRANSPARENT_IMAGE`), Live Camera (`CAMERA`), Live Video Input (`LIVE_VIDEO`), Smart Shapes (`SMART_SHAPES`), Image Shapes (`IMAGE_SHAPE`), and Mapping Background (`MAPPING_BACKGROUND`).
   - **What is *not* determinable statically:** Exact numeric caps on free shapes/visuals per project (if any exist beyond the 1-project limit) and the exact list of which shaders/FX have `isPro == false` live in the FairPlay-encrypted Swift binary (or Firebase `RemoteConfig`).
