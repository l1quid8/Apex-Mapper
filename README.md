# apex mapper

Home for the projector mapping application. Nothing in here is copied from
Lazy Lighting's code: its own binaries are encrypted, and what was readable was
its documents, resources and shaders. See `lazylighting/` for that record.

Large binaries (the `.ipa`, the extracted app bundle) are in Git LFS, so clone
with `git lfs install` in place or they come down as pointer files.

## Layout

- `desktop/` — [macOS, Windows and Linux app](desktop/README.md) with a separate projector window.
- `web/` — React editor and WebGL renderer shared by the browser and desktop builds.
- `ios/` — clean-room iOS 17+ SwiftUI + Metal projection mapping app (`ApexMapper`) and local Swift packages (`ApexCore`, `ApexRender`, `ApexMedia`). See `ios/README.md`.
- `lazylighting/` — everything taken out of the Lazy Lighting `.ipa`: the app
  bundle, its metal shaders as LLVM bitcode and disassembly, the gallery
  presets, the localisation strings, the reverse-engineering report and the
  resolver tables. `lazylighting/README.md` describes it.
- `scripts/` — tools that work on that material.
- `tests/` — tests for those tools. Each one runs with plain `python3`.

## Converting a Lazy Lighting preset

Lazy Lighting saves a gallery preset as a `.mapping.json` document. This turns
one into a MapMap project, one texture layer per shape and one source per
visual:

    python3 scripts/convert-lazylighting-project.py \
        --manifest lazylighting/presets/preset-manifest.json \
        lazylighting/presets/*.mapping.json

The `.mmp` files already in `lazylighting/presets/` are the output of that
command. It refuses to overwrite, so delete them before regenerating.

    python3 tests/test_convert_lazylighting_project.py

## Notes on the preset documents

- A layer needs both an output and an input shape, and the output may not be a
  plain quad, so both are written as a 2 by 2 mesh.
- Lazy Lighting stores its corners clockwise; a mesh is row major. The last two
  corners are swapped on the way through.
- Lazy Lighting draws its first slot at the back, MapMap its first layer at the
  front, so the layers are emitted in reverse slot order.
- `16x91` and `16xs9` inside the on-demand asset names are literal, not typos
  for `16x9`.
