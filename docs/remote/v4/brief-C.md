# Agent C — connection states and failure screens

Write `docs/remote/v4/frag-c.html` — bare HTML fragment, no wrapper, no `<style>`. Read `docs/remote/v4/base.css` first, use ONLY its classes.

Ground truth for the phone chrome: `ios/ApexMapper/Views/Focus/FocusRootView.swift` (header) and `FocusMapWorkspaceView.swift` (action bar, control card). Each screen is a `<figure>` with `<div class="screen phone">` 300x650, caption first. Header on all of them: `.brand`, `.machine` chip, `.tabs` Map selected, `.proj`.

1. `figcaption` **Disconnected mid-show** — chip `data-s="warn"`, text "Wall 1" / small "Offline · edits frozen", dot. The stage frame still shows the last mapped view. The `.card` is visibly inert: a 2px amber top rule, every control in `.card` at `opacity:.45` and `disabled`, and a centred `.hint` inside the trackpad reading "Frozen — reconnecting". No local edits, nothing auto-redirects to This iPhone.

2. `figcaption` **Machine dropdown · warning state** — same shell, dimmed, `.menu` open under the chip. Rows: header `.h` "This session", a row "This iPhone" with a neutral dot and no check, sep, header `.h` "Paired", row "Wall 1" with an amber dot and right-aligned `Offline` tag (amber), row "Studio iPad" with a `Driving` tag in cyan, sep, row "Reconnect to Wall 1" with a refresh glyph in volt, row "Take control here" (This iPhone) ghost. All rows 44px.

3. `figcaption` **Revoked** — chip `data-s="warn"` reading "Access revoked", body: stage blurred behind a centred card in the stage: h3 "The desk revoked this iPhone", p "Your work on the desk is safe. Pick a target to keep going.", volt `Pair again` button, ghost `Work on This iPhone`. Nothing changes until the person taps.

4. `figcaption` **Controller transfer on the phone** — the phone is idle while another device drives: chip `data-s="remote"` with `Studio iPad` / `Driving · 31 ms`, a `.badge` "View only" in the card header, `.card` controls dimmed to `opacity:.55` and disabled, and a small notice line at the top of the card: "Studio iPad is driving. Take over from the dropdown."

5. `figcaption` **Show tab · remote** — header with the chip, the `showScenesStrip`-shaped row: a scene pill with film glyph "Scene 1" plus `+`, then a timeline band (ruler ticks, a playhead in volt, three cue blocks) and a transport row with prev/play/next, Loop, and a timecode in `.num`. Keep it consistent with the real `showScenesStrip` + timeline, not invented.

Rules: nothing under 36px, no scroll, no emoji. Use `.num` for timecode. Captions exactly as written.

## Header rule
The phone is 393px wide (real iPhone 15). Put the header on `<div class="bar tight">`. Order: `.brand`, then the `.machine.compact` chip, then `.tabs`, then the `.proj` button. The chip subtitle truncates with an ellipsis, which is intended. No inline styles needed for the header.

## Correction to screen 5
Match the real `ShowTimelineView.swift` transport (~line 199) exactly: undo, redo, spacer, timecode stack (current over total), spacer, play/pause, Loop. There are no prev/next buttons. Also match its real scene row: the New Scene button is a volt capsule with a plus glyph and the words "New Scene".
