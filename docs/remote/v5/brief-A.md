# Agent A — phone screens, native header with the target chevron

Write `docs/remote/v5/frag-a.html`, a bare fragment (no html/head/style). Use only classes from `docs/remote/v5/base.css`. Read `docs/remote/v4/frag-a.html` first — it is the closest existing work and you should adapt it, not restart.

Header rule for EVERY phone screen, in this exact order inside `<div class="bar tight">`:
1. `<button class="brand" data-link="none|on|warn" aria-label="Project and settings"><svg …apex diamond, 21px…><span class="tick"></span></button>` — this is the brand mark that opens setup.
2. `<span class="spacer"></span>`
3. `<div class="tabs">` Map / Play / Show with the right one `aria-selected="true"`.
4. `<span class="spacer"></span>`
5. `<button class="iconbtn proj" data-on="true|false" aria-label="Projector">…</button>`
Then, immediately after the bar's closing tag, the quick-swap chevron row: `<div class="subbar"><button class="chev" data-link="none|on|warn" aria-label="Swap machine"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><path d="M6 9l6 6 6-6"/></svg></button></div>`.
The machine NAME never sits in the header. It goes in the bottom status line (`<div class="dstatus" style="height:26px;font-size:11px">`) as `Wall 1 · 24 ms` in cyan, or `Wall 1 · Offline` in amber.

Screens (all `<div class="screen phone">`, caption first):
1. `Map · This iPhone` — data-link none on brand and chevron, projector `data-on="false"`, status line `This iPhone`. Full native Map body from the v4 fragment: stage with frame + two surfaces, action bar (undo, redo, spacer, Full frame, spacer, hide HUD), card with surface strip, Position/Warp/Mask/•••, target row, trackpad with cross+puck and the hint, switches with Snap / Precision.
2. `Map · driving Wall 1` — byte-identical body to 1, but brand and chevron are `data-link="on"`, projector `data-on="true"`, status line `Wall 1 · 24 ms` in cyan.
3. `Play · driving Wall 1` — same header and status line as 2. Play body from the v4 fragment: wider frame, source strip, colour XY pad with puck, colour/motion/light trio, opacity slider.
4. `Show · driving Wall 1` — same header. Scene strip of four scene cards with one live, transport row (previous, play, next), scrub track with playhead and `00:12:04 / 02:00:00` in `.num`.

Rules: every control at least 36 px tall; nothing scrolls; no emoji; inline SVG only; volt for action, cyan only for the link and the puck; captions exactly as written.
