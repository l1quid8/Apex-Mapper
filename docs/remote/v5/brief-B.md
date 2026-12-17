# Agent B — desktop side: Phones dock, QR dialog, approval popover

Write `docs/remote/v5/frag-b.html`, a bare fragment. Use only `docs/remote/v5/base.css` classes. Adapt `docs/remote/v4/frag-b.html` — keep its desktop chrome exactly: brand, File/Edit/View, undo/redo, Map/Play/Show, transport with previous/play/next/**Loop**, timecode, Layout, Help, output bar, left Project dock (Media/Surfaces/Scenes/Project/FX, Name, frame rate, Appearance, Accent color, Phones row, checkbox grid, Import/Export), centre stage, right inspector dock (Tune/Crop/FX, Opacity, Blend, Feather), bottom Timeline dock, status bar. Do not drop any of it.

Phones row sits directly under Accent color: phone icon, `Phones`, count pill `2`.

Screens (`<div class="screen desk">`):
1. `Desktop · Project dock, Phones row` — full workspace above, nothing open.
2. `Desktop · Remote connections` — same workspace, the Phones row selected, and the Phones panel below it in the same left dock: a `Connect mobile remote` volt button, then a list (`.list`) of two paired machines (Studio iPad · Driving · `Revoke`, Tyler's iPhone · Idle · `Revoke`) with the Revoke control at least 36 px tall.
3. `Desktop · pairing code` — same workspace with a centred `.dlgwrap` and a 380 px `.dlg` at 18 px radius: close `x` at 36 px, title `Scan with Apex Mapper Mobile`, a white `.qr` block, the six-character code, `Waiting for a phone`, `New code`, `Done`.
4. `Desktop · approval popover` — workspace with the `.pop` anchored top-right: `Tyler's iPhone wants control`, `Studio iPad is driving`, `Transfer control` volt and `Deny` ghost, and a small `Also in Project → Phones` line.

Rules: 380 px dialog, 18 px radius, nothing under 36 px tall, no invented desktop controls, no emoji.
