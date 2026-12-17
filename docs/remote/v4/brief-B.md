# Agent B — pairing and the desktop Phones dock

Write `docs/remote/v4/frag-b.html` — a bare HTML fragment, no wrapper, no `<style>`. Read `docs/remote/v4/base.css` first, use ONLY its classes.

Ground truth: `web/src/desk/panels/ProjectPanel.tsx` (Name, Target frame rate, Appearance, Accent color, checkbox grid, Import/Export), `web/src/desk/Workspace.tsx` + `contracts.ts` (docks left/right/bottom, panels media/surfaces/scenes/project/fx/timeline), `web/src/Desktop.tsx` (~814 top bar: brand, project menu, history, workspaces, spacer, transport, spacer, Layout, Help; then the output bar, then the workspace, then the status bar), `web/src/desk/dialog.css` (380px, 18px radius), `ios/ApexMapper/Views/Focus/FocusRootView.swift` FocusProjectSheet (~487).

**QR is generated on the desk only. The phone scans. Approval only on the desk.**

Five figures:

1. `figcaption` **Desktop · Project dock with Phones** — `<div class="screen desk">`. `.dtop`: `.brand`, `.grp` (File/Edit/View), `.grp` (undo/redo), `.grp` (Map/Play/Show), `.dgrow`, `.tp` transport (prev, play, next, Loop) + `.tcode` `00:00:12:04 / 00:02:00:00`, `.dgrow`, Layout + Help buttons. `.obar` with `1920 × 1080 · 60 fps` and a right-side chip. `.dbody`: left `.dock` with `.dockhead` (Media, Surfaces, Scenes, Project selected, FX) and `.dpanel` — Name input, Target frame rate seg 30/60, Appearance seg, Accent swatches, a `.phonerow` "Phones  [2]" (volt count badge), then the `.checks` grid, Import/Export. Center `.center` with a stage frame. Right `.dock.r` with `.dockhead` (Tune, Crop, FX) and a short inspector. Bottom `.dock.b` with Timeline. `.dstatus` with "Ready" and `60 FPS`.

2. `figcaption` **Desktop · Phones sheet open** — same shell, dimmed by `.dlgwrap`, with the 380px `.dlg`: h2 "Phones", p "Scan from Apex Mapper on the iPhone, then approve it here. Codes are single use and expire in two minutes.", `.qr`, `.code` with 6 cells, p "expires in 1:42", a `.list` with two `.li` rows (Tyler's iPhone 15 — "Driving · 24 ms" + `.badge` Active; Studio iPad — "Paired · idle" + `.badge.off`), and buttons: `New code` ghost and `Done` volt, both 36px.

3. `figcaption` **Desktop · approval popover** — the shell with a `.pop` anchored top-right under the top bar: h3 "Tyler's iPhone 15 wants control", small "Approved 2 days ago · Wall 1", a row of the two paired devices showing which is driving, then buttons `Transfer control` (volt) and `Deny` (ghost). Plus a `.sr` line "Also in Project → Phones".

4. `figcaption` **Phone · Pair a machine** — `.screen.phone`: header with `.brand`, a `.machine` chip reading "This iPhone ⌄", projector. Sheet-style `.panel` filling the rest: grab handle, h2 "Pair a machine", p "Point the camera at the code on the desk, or type the 6 characters.", a scan viewport (rounded rect with corner brackets), a `.code` row with 6 empty cells, `Scan code` volt button, `Enter code` ghost button.

5. `figcaption` **Phone · awaiting approval** — same header, panel with a spinner ring, h2 "Waiting for Wall 1", p "Approve this iPhone on the desk. The code dies in 1:42.", a read-only `.code` row with the typed characters, and a `Cancel` ghost button.

Rules: every interactive control ≥36px, nothing under 36px except the 26px `.sw` swatches and 30px desktop `.grp` buttons which mirror the real desk. Captions exactly as written. Simple inline SVG icons only.

## Header rule
The phone is 393px wide (real iPhone 15). Put the header on `<div class="bar tight">`. Order: `.brand`, then the `.machine.compact` chip, then `.tabs`, then the `.proj` button. The chip subtitle truncates with an ellipsis, which is intended. No inline styles needed for the header.
