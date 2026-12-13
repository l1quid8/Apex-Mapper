# Lazy Lighting — reverse-engineering artifacts

Everything gathered from Lazy Lighting 4.3 (48), bundle id `com.audityapps.light`,
App Store id `6751762579`, pulled from a free App Store licence with `ipatool` on
2024-12-12. Kept out of the mapmap repository on purpose: the app bundle and the
IPA are Apple's and the developer's, not ours.

## Layout

| Path | What it is |
| --- | --- |
| `LazyLighting.ipa` | The original 137,018,233-byte download. Untouched. |
| `REVERSE-ENGINEERING.md` | The write-up. Sections 1-11 are the engine, the document format, the network paths and the ML model; section 12 is the measured proof that the ciphertext is opaque. |
| `app/` | `Payload/LazyLighting.app`, extracted. 130 top-level entries. Includes `default.metallib`, `Assets.car`, `DepthAnythingV2SmallF16.mlmodelc`, the 37 `.lproj` directories and the ten fonts. |
| `bitcode/` | 174 `.bc` modules pulled out of `default.metallib`. Raw LLVM bitcode for `air64_v26-apple-ios17.0.0`. |
| `shader-ir/` | The same 173 shaders disassembled to `.ll` with `llvm-dis`. Same index, `.ll` form — this is the readable one. |
| `analysis/` | `shader_abi.json` and `uniform_structs.json` (every AIR entry point with its named uniform struct and byte offsets), `imports.txt` (4,767 undefined symbols), `assets.json`, `en.lproj.tsv` (2,798 English strings), `visual-name-resolver.md` (the resolver table), and the three Python probes `macho_deep.py`, `objc_graph.py`, `cipher_and_lists.py`. |
| `analysis/strings/` | One dump per `.strings` file, 37 locales. |
| `presets/` | The six shipped `.mapping.json` documents, `preset-manifest.json`, and the `.mmp` files the converter produced from them. Note the two deliberately misspelled on-demand asset names: `...forest-down-12s-16x91` and `...berry-left-12s-16xs9`. They are literal strings in `OnDemandResources.plist`; do not correct them. |
| `odr.json` | The on-demand resource catalogue: 132 asset-pack tags, each an Apple-hosted `.mp4` that is **not** inside the IPA. |
| `iTunesMetadata.plist` | Store metadata as bought. |

## What is not here

- **The app's own code.** The whole of `__TEXT` is FairPlay-encrypted: 28,049,408 of
  33,504,960 bytes, no plaintext islands, all 1,712 blocks at 7.985-7.992 entropy and
  1,753,087 unique 16-byte blocks, so it is chained and not ECB. Only the
  Secure Enclave can undo it.
- **The on-demand videos.** They live on Apple's CDN and are fetched by tag. The
  `.mapping.json` documents refer to them by name; `LazyLighting.ipa` does not contain
  them.
- **The mapmap side.** The importer that consumes these presets used to be
  `scripts/convert-lazylighting-project.py` in the mapmap repository. It now lives
  here, in this repository's `scripts/`, along with its tests.

## Re-extracting from scratch

The extraction is reproducible without any of the above:

```sh
cd "/Users/tylercaldwell/Projects/apex mapper/lazylighting"
mkdir -p app
unzip -q -o LazyLighting.ipa 'Payload/*' -d app
mkdir -p bitcode shader-ir
# default.metallib is a wrapper: 4-byte magic, 4-byte length, then LLVM bitcode.
# Pull every module out, then disassemble it.
```

`REVERSE-ENGINEERING.md` section 11 has the exact loop, including the
`de c0 17 0b` wrapper magic and the `xxd`/`dd` incantations.
