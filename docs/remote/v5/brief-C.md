# Agent C — brand menu, remote settings, and the connection states

Write `docs/remote/v5/frag-c.html`, a bare fragment. Use only `docs/remote/v5/base.css` classes. Adapt `docs/remote/v4/frag-c.html`.

Header on every phone screen, in this order inside `<div class="bar tight">`: `<button class="brand" data-link="…" aria-label="Project and settings">` + apex diamond svg + `<span class="tick"></span>`, spacer, `.tabs` Map/Play/Show, spacer, `.iconbtn proj`. Then the `<div class="subbar"><button class="chev" data-link="…">` chevron row after the bar. Machine name lives in the bottom status line only.

Screens:
1. `Brand menu · setup` — brand menu open under the brand mark as `<div class="bmenu" style="top:52px;left:8px">`: header `Remote connections`, then rows `Show QR code` (qr icon), `Open with camera` (camera icon), `Paired machines` with a `2` badge; separator; header `App`; rows `General settings`, `Rename project`, `Help`. Chevron state `none`, status line `This iPhone`.
2. `Quick swap · chevron menu` — the chevron pressed and its menu open (`<div class="bmenu" style="top:96px;left:50%;transform:translateX(-50%)">`): row `This iPhone` unchecked, separator, header `Paired`, row `Wall 1` with `24 ms` in cyan and a diamond dot, row `Studio iPad` with `Driving` in cyan, separator, row `Reconnect to Wall 1`. Rest of the screen dimmed.
3. `General settings · Remote connections` — full sheet content in a `.screen phone` scroll-free layout: section title `REMOTE CONNECTIONS`, a `.rset` with rows `Show QR code`, `Open with camera`, `Paired machines`, plus a paired list (`.list`) with `Studio iPad · Driving`, `Tyler's iPhone · Idle` and `Revoke` actions, and a `Disconnect all` ghost button at the bottom. Chevron `on`, status line `Wall 1 · 24 ms`.
4. `Scan a code` — a dark camera viewport block with volt corner brackets, `Point at the code on the desk` under it, an `Enter code instead` ghost button, `Cancel`. Chevron `none`.
5. `Awaiting approval` — spinner, `Waiting for Wall 1`, `Approve this iPhone on the desk. The code dies in 1:42.`, six empty code boxes, `Cancel`. Chevron `none`.
6. `Disconnected mid-show` — brand and chevron `warn`, amber status line `Wall 1 · Offline`, Map body with the control card at 45% and `Frozen — reconnecting` over the trackpad, and the chevron menu closed.
7. `Revoked` — brand `none`, blurred stage, a centred card: `The desk revoked this iPhone`, `Your work on the desk is safe. Pick a target to keep going.`, `Pair again` volt, `Work on This iPhone` ghost.
8. `Controller transfer` — centred card: `Studio iPad has control`, `Ask the desk for control?`, `Request control` volt, `Stay watching` ghost, chevron `on`.

Rules: nothing under 36 px tall, no scroll, no emoji, captions exactly as written.
