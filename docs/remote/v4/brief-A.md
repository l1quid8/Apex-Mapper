# Agent A — native iOS screens (Map / Play / Show)

Write `docs/remote/v4/frag-a.html` — a bare HTML fragment, no <html> wrapper, no <style> (link nothing; the assembler injects `base.css`). Read `docs/remote/v4/base.css` first and use ONLY its classes.

Ground truth, read these before drawing:
- `ios/ApexMapper/Views/Focus/FocusRootView.swift` (FocusHeaderView ~line 409, showScenesStrip ~line 221)
- `ios/ApexMapper/Views/Focus/FocusMapWorkspaceView.swift` (actionBar ~218, controlCard ~293, surfaceStrip, modeRow, targetOrMaskRow, relativeTrackpad, switchRow)
- `ios/ApexMapper/Views/Focus/FocusPlayWorkspaceView.swift` (actionBar, sourceStrip)
- `ios/ApexMapper/Views/Focus/FocusTheme.swift` (tokens, radii)

Three `<figure>` blocks, each `<div class="screen phone">` 300x650, caption first.

1. `figcaption` **Map · This iPhone** — header: `.brand` (Apex mark, 36px, 44px tap frame) left, `.tabs` Map/Play/Show with Map selected, `.proj` projector button right with `data-on="false"`. Then `.stage` with one `.frame` (16:9, ~250x140) holding two `.surf` rects, one with 4 `.handle` dots. `.actionbar`: undo, redo, spacer, `Full frame` ghost pill, spacer, hide-HUD. Then `.card`: `.strip` with 3 `.chip` surface labels (Top / Left / Right, first `.on`) plus a 38x38 `+` chip; `.modes` Position / Warp / Mask / •••; `.targetrow` ("Surface ⌄" chip left, `X 50%   Y 50%` right in `.num`); `.trackpad` with `.cross`, `.puck`, `.hint` "Drag to move surface"; `.switches` with Snap (off), Spacer, a "Precision" toggle.

2. `figcaption` **Map · paired to Wall 1** — identical body, but the header carries the machine chip: between `.brand` and `.tabs`, `<button class="machine" data-s="remote"><span class="dot"></span><span>Wall 1<small>24 ms · Tyler's MacBook</small></span>⌄</button>`. Everything else byte-identical to screen 1 so the only change reads as the target.

3. `figcaption` **Play · paired to Wall 1** — same header (chip present). Stage with a wider `.frame`. Actionbar: undo, redo, spacer, Scene 1 pill, Full frame pill, spacer, hide-HUD. Card: source strip button (38x38 thumb + "Torus loop" + ⌄), then an XY pad block: `.trackpad`-sized 2D pad with a colour gradient and `.puck`, `.hint` "Drag for colour"; `.switches` with a colour/motion/light segmented trio and an Opacity row (label + slider track with a volt thumb).

Rules: every control ≥36px tall except the 38px chips which are fine. No scrollbars, no invented controls, no emoji, use inline SVG only if you need an icon glyph (simple paths, `currentColor`). Accent is volt, cyan only for the tether/puck. Captions exactly as written.

## Header rule
The phone is 393px wide (real iPhone 15). Put the header on `<div class="bar tight">`. Order: `.brand`, then the `.machine.compact` chip, then `.tabs`, then the `.proj` button. The chip subtitle truncates with an ellipsis, which is intended. No inline styles needed for the header.
