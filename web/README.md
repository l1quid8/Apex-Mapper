# Apex Mapper · Aperture

This is an isolated React and TypeScript prototype. It reads the native shader library and catalog during the build. It makes no changes to the iOS application.

## Run locally

Use Node 22.13+ and a browser with WebGL 2. From this directory run `npm ci` and `npm run dev`. The generated library and GLSL are ignored by Git. Restart Vite after changing the native shader sources.

Run `npm run build` for a self-contained `dist/index.html` with embedded fonts, JS, CSS and shaders. It opens offline in Chrome. Project JSON and preferences use browser-local storage when available. Use **Project vault → Export** to keep an explicit copy. Imported media is session-local. Reattach the files by name after reloading. The reference image stays on the editor only.

## Desktop media library

Open the page with `?desktop` (what the desktop shell does) and imported videos and photos are also written to an IndexedDB library, so a project reopened after a restart still finds its files. Without the flag nothing changes: a plain browser tab keeps media in memory for the session only.

The library lives in `src/media.ts` and is reached through `Studio`: `remember` saves and loads a file, `restoreMedia` rebuilds every element at startup, `relink` repoints a missing name at a file you pick, and `forget` / `forgetAll` delete saved files. **Project vault** lists the saved files with their sizes and a Clear button. A slot whose file is gone shows `File not on this device` with a Relink control in the vault instead of silently rendering black. Files above 2 GB, quota errors and blocked storage are reported next to the tile rather than thrown. A file is decoded before it is written, so an unreadable one is reported once and never comes back after a restart, and restored videos start playing by themselves.

## Focus phone study

Append `?focus` to the local page address or serve the standalone file as `focus/index.html` and open `/focus/`. The default page still opens Aperture. Each design uses separate recovery and preference keys. Export and import a project to compare it in both.

Focus opens on Play. Drag on the color field to change hue horizontally and saturation vertically. Motion pairs speed with density. Light pairs brightness with glow. Arrow keys adjust the focused pad, and Shift makes a larger step. A burst of arrow presses counts as one edit. Swipe with two fingers on the Play preview to undo (left) or redo (right). Use Full frame to check the entire output or Fit surfaces to enlarge the mapped area locally. Neither changes the projection. Tap the source name to browse, the layer count to add or manage visuals, or More for the mixer, cropping and assignment tools. Tap FX to compare Projector, Raw and Split views even before adding an effect. In Map, tap Add to create a surface. Fit surfaces holds the camera still while you move corners. Rotating the phone or leaving Map restores the full frame. In Show, start with the current scene. The prism opens project settings. Append `?mockup` (or press Shift+M on desktop) to show the device switcher and Workbench.

## Map Pad phone study

Open `/?map-pad` or serve the same file at `/map-pad/index.html`. This version keeps its own local project and preferences. A fresh session, Starter Cube and Dual Panels open on Play. Calibration Quad opens on Map. Reloading restores the workspace.

- In **Map**, choose a face or tap a corner. Drag anywhere on the pad to move the target, or drag directly on the preview. The target name opens a picker. Precision reduces pad movement to one tenth and bypasses snapping. Arrow keys move one output pixel per press. A burst of presses takes one undo. If a pin leaves the preview, tap **Fit surfaces** to bring it back, even beyond the projector boundary.
- **Warp** bends the selected edge. Tap a different straight edge or use the edge picker. Tap a bend point or choose **Curve** to adjust its curvature or delete it without leaving the preview. Use **•••** for additional points, rounding, layers, rotation grips, duplication, deletion and the reference wall.
- **Mask** uses the active Play slot. Inside keeps pixels in the selected shapes and Cutout removes them. The slot shares one mask direction across all its shapes. Off removes the current face from the mask. Moving a mask moves the underlying surface too.
- The preview fits visible surfaces on entry and stays still during edits. Full frame shows the whole output. Fit surfaces refocuses after panning. A reference wall switches Map to calibration graphics. The projector remains simulated.

## Try these workflows

The opening view is Deck with Starter Cube. Mockup controls (device switcher, footer, and Workbench) stay hidden by default so the app fills phones edge to edge and shows a clean phone frame on desktop. Append `?mockup` (or press Shift+M on desktop) to reveal the simulator and inspector. Tap the bright Aperture control to switch workspace. Drag it across the frame to change hands. The workbench shows the current flick directions. Use H to hide or restore controls. Cmd/Ctrl+Z undoes an edit. Add Shift to redo.

- **Stage** — Select a surface and tap again for its tools. Double-tap a straight edge to insert a point or hold to bend. Drag the tangent ends, rotate or scale, then try Precision. A 10-point movement nudges one output pixel. Pinch outside a surface to zoom, or use the wheel and Space-drag.
- **Deck** — On portrait phones, tap the live Slot Capsule to reveal the slot strip and actions. Swipe the thumbnail left or right to switch slots. Drag up onto a surface to patch it, or onto the dashed frame to toggle background fill. In landscape or on a tablet, scrub the vertical slot spine and flick sideways to step shaders. Hold a Vault tile to audition, release to restore, then tap to commit. Drag a slot onto a surface. Turn on Mask mode under the prism's preferences, then try Patch → Cutout. Set a Center crop and compare Tile on opposite sides of the crop gate. Drag Tune by its grip and compare the raw and projected images with the split wipe.
- **Show** — Use the scene cue to capture and add scenes. Trim or set durations to 3, 2 and 3 seconds. Scrub to 2.40 seconds, split, edit curves and make one clip unique. Open its scene and return at the same tick. The sample clock uses 600 ticks per second.
- **Free tier** — Add a fifth surface to see the paywall. Set usage to 9:50 in the Workbench, connect the projector and wait for the drifting mark on the output canvas. **Pretend unlocked** lifts both limits. The rules match iOS (`docs/paywall.md`). No payment is taken.
- **Workbench** — Check phone, rotated phone, tablet and fluid layouts. Inspect live JSON, assignments, extension fields and undo groups. Try an interruption, missing media or recovery failure. Choose the full-resolution buffer for pixel inspection. The default preview downsamples to conserve GPU resources while preserving output coordinates.

## Desktop workspace

Open `/?desktop` for the wide desktop shell. It mounts the same engine and project data, but lays the app out for a laptop or desktop screen: a media library, surface list, scenes and project settings on the left, the mapping canvas in the middle, an inspector with the mixer, tune, crop and effects tools on the right, and a timeline across the bottom. The phone, landscape and tablet layouts stay exactly as they were.

The toolbar carries the projector output controls (canvas aspect, rotation, render size, calibration grid and connect/disconnect), an always-visible `#desktop-output` mount for host-specific projector controls, and a hidden clean-output canvas the render loop paints into. Hold a media tile to audition on both screens, release to restore and click to keep.

Both shells share one render loop in `src/loop.ts`, so ticking, video sync and painting behave the same in either layout.

## Verification

Run `npm test` for geometry, timeline, state and serialization. Run `npm run check:browser` with Chrome installed for Playwright pointer workflows and WebGL pixel checks. Set `PW_CHANNEL=chromium` to use a local Playwright Chromium installation.

The external canvas simulates output. It cannot verify a physical HDMI or AirPlay connection, device thermals, or Metal color management. The frame rate setting is a target. Vault and slot previews use a separate update budget on the shared clock. Actual playback depends on GPU, device, browser codec support, viewport and effect count. The demo loop is procedural. Unknown source kinds survive JSON round trips but cannot supply pixels unless supported by the browser renderer. Native compatibility fields such as isBankActive and videoCropUsesFittedCanvasCoordinates are retained in the inspector.
