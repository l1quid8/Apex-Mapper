# Desktop Workspace v2 Implementation Plan

> **For agentic workers:** each task below is built by one agent in its own git worktree, in parallel with 19 others. Read **Global Constraints** and your own task; you do not need the other tasks. Steps use checkbox (`- [ ]`) syntax.

**Goal:** Replace the phone-derived desktop timeline and fixed panels with (a) dockable, resizable, rearrangeable side and bottom panels with switchable layouts, and (b) a single-axis timeline where every animated parameter is a row under its clip and animation is driven from the sliders.

**Architecture:** All new code lives in `web/src/desk/`. Twenty leaf modules are built in parallel against `web/src/desk/contracts.ts` and exercised alone in the lab bench (`/?desktop&lab=<name>`). A following integration pass composes them into `desk/Workspace.tsx` and `desk/timeline/Timeline.tsx`, swaps them into `Desktop.tsx`, and removes the `docked` branch from `Show.tsx`. The phone UI (`Show.tsx`, `main.tsx` `Frame`) keeps working unchanged throughout.

**Tech Stack:** React 19, TypeScript (strict), Vite 7, plain CSS, `lucide-react` icons, `tsx --test` unit tests, Playwright browser tests. No new dependencies.

**Spec:** the audit and proposal in the Deck thread of 2026-12-15 (summarised under "Design" below), plus the owner's addition: side and bottom panels fully customizable, interchangeable layouts, drag to resize.

## Design

1. **Docks.** Three docks (left, right, bottom) around a fixed preview. Each dock holds tabs; each tab is a panel (`media`, `surfaces`, `scenes`, `project`, `mixer`, `tune`, `crop`, `fx`, `timeline`). Panels move between docks by dragging a tab or from the tab's menu. Docks resize by dragging their inner edge and collapse to a strip. `timeline` only docks at the bottom.
2. **Layouts.** Four built-in layouts (Standard, Edit, Perform, Mapping) plus any number the person saves. Switching is one menu in the top bar. The current layout persists in `localStorage["mapper.layout.v1"]`.
3. **One time axis.** Ruler, clip track, lane rows and audio row share one `TimeScale` and one horizontal scroll. The ruler is the only scrubber. There is one transport.
4. **Lane rows.** Each animated parameter is a 26px row under its clip showing keyframe diamonds; expanding it shows the curve (120px) at the same horizontal scale.
5. **Animate from the slider.** The diamond beside a slider adds or removes a keyframe at the playhead. Moving an animated slider writes a keyframe at the playhead. Animated sliders display the value under the playhead. No workspace switch, no timeline resize.
6. **Desktop editing.** Click selects without moving the playhead; drag reorders with live feedback; both clip edges trim; Space/Delete/S; rare actions live in a right-click menu.

## Global Constraints

- **Project file format does not change.** No new fields in `Project`, `Clip`, `Lane`, `FXLane`. iOS must keep opening desktop projects. Keyframe `time` stays a 0…1 fraction of the clip.
- **Own files only.** Create and edit only the files listed under your task. Never edit `web/src/desk/contracts.ts`, `web/src/desk/lab.tsx`, `web/src/main.tsx`, `web/src/desktop.css`, `web/src/style.css`, `web/package.json`, or another task's files. If a contract is wrong or missing something, work to it anyway and say so in your report.
- **No new npm dependencies.** No `alert()`, `confirm()` or `prompt()`.
- **Import the contract types** from `web/src/desk/contracts.ts` and implement exactly those prop types and names.
- **Styling:** each component imports its own CSS file from `web/src/desk/`. Class names start with `dk` (for example `dkDock`, `dkSplitter`). Use the existing CSS variables from `web/src/desktop.css` (`.dtRoot` scope) for colour, radius and type; do not invent a palette.
- **Accessibility:** every control reachable and operable by keyboard, visible focus, correct roles and `aria-label`s. Tests select by role and name.
- **Undo:** every document change goes through `app.edit(label, mutate, true)`. A drag is one undo step: `app.begin()` on pointer down, `app.end()` on pointer up.
- **Lab:** add `web/src/desk/lab/<task>.lab.tsx` (default export `({ app }: { app: Studio }) => JSX`) that mounts your module with real data. `window.labApp` is the `Studio`. Pure-logic tasks skip the lab.
- **Tests:** unit tests in `web/tests/desk-<task>.test.ts` (run `npm test`), browser tests in `web/tests/desk-<task>.spec.ts` against your lab. Write the failing test first.
- **Formatting:** `npx prettier --write` on your own files only. Do not reformat files you did not otherwise change.
- **Done means:** `npx tsc --noEmit`, `npm test`, `PW_PORT=<your port> npx playwright test tests/desk-<task>.spec.ts` and `npm run build` all pass in `web/`.
- **Do not touch** `/Applications/Apex Mapper.app`, any running Apex Mapper window, the projector, or any simulator. Headless Playwright only.

## Review Focus

- **Corrupt or stale saved layout** (`mapper.layout.v1` holds junk, an unknown panel id, a panel listed twice, a size outside limits): the app opens with the Standard layout and every panel reachable. Pinned in Task 1.
- **Window smaller than the docks want** (1024×640 with both side docks at max): the preview keeps `minPreview`; docks give way. Pinned in Task 1 (`fit`) and checked again at integration.
- **Keyframe drag across a neighbour or past the clip edge:** times stay strictly ordered, the first and last keyframes stay at 0 and 1, no keyframe is lost. Pinned in Task 10.
- **Slider moved while the playhead is outside any clip of the scene:** the base value changes and no keyframe is written. Pinned in Task 10.
- **Shortcuts while typing** (Space or Delete in a text field, select, or rename input): the field gets the key; nothing is deleted or played. Pinned in Task 17.

---

## Tasks

Every task follows the same steps: write the failing tests → run them and see them fail → implement → run the "Done means" commands → commit → push. Only the decisions are listed per task.

### Task 1: Layout model — `layout-model` (port 5201)

**Files:** Create `web/src/desk/layout.ts`, `web/tests/desk-layout.test.ts`. No lab.

**Produces:**
- `presets: Record<(typeof presetNames)[number], Layout>`
  - Standard: left `[media, surfaces, scenes, project]` active `media`; right `[mixer, tune, crop, fx]` active `mixer`; bottom `[timeline]`; sizes = `dockLimits[dock].initial`.
  - Edit: as Standard, bottom size 420, left collapsed.
  - Perform: left and right collapsed, bottom size 160.
  - Mapping: left `[surfaces, media, project]` active `surfaces`; right `[mixer, tune, crop, fx, scenes]`; bottom collapsed.
- `initialStore(): LayoutStore` (Standard).
- `reduce(store: LayoutStore, action: LayoutAction): LayoutStore` — pure, returns the same object when nothing changes. `resize` clamps to `dockLimits`. `move` refuses docks not in `allowedDocks`, removes the panel from its old dock, fixes both docks' `active`, and un-collapses the target. `activate` on a collapsed dock un-collapses it; activating the already-active tab of an open dock collapses it. `apply` loads a preset or saved layout by name. `save` stores a copy of `current` under a trimmed, non-empty name of at most 32 characters, replacing a saved layout of the same name; preset names cannot be saved over, renamed or deleted. After any edit to `current` that makes it differ from the applied layout, `current.name` stays as it was (the menu shows it as modified by comparing).
- `isModified(store): boolean` — `current` differs from the preset or saved layout of the same name.
- `parse(raw: string | null): LayoutStore` — never throws. Invalid input returns `initialStore()`. Repairs: unknown panel ids dropped, duplicates removed (first wins), missing panels appended to their Standard dock, sizes clamped, `active` forced to a tab in the dock or `null` when empty.
- `load(): LayoutStore` and `save(store): void` using `LAYOUT_KEY`; both swallow storage errors.
- `fit(layout: Layout, width: number, height: number): Record<DockId, number>` — rendered sizes (0 when collapsed or empty) such that the preview keeps `minPreview`; shrinks right, then left, toward their minimums, then collapses them to 0; bottom shrinks to its minimum.

**Tests:** each rule above, including every Review Focus line for layout.

### Task 2: Splitter — `splitter` (port 5202)

**Files:** Create `web/src/desk/Splitter.tsx`, `splitter.css`, `lab/splitter.lab.tsx`, `web/tests/desk-splitter.spec.ts`.

**Produces:** `Splitter(props: SplitterProps)`. `role="separator"`, `aria-orientation` (`vertical` for left/right, `horizontal` for bottom), `aria-valuemin/max/now`, `aria-label={label}`, `tabIndex=0`. 6px hit area, 1px visible line, highlighted on hover/focus/drag. Pointer drag with pointer capture: left dock grows as the pointer moves right, right dock grows moving left, bottom grows moving up. Arrow keys step 16px (Shift 64px) in the same sense; Home/End go to min/max; Enter or double-click restores `initial`. Clamps to `[min, max]`. Sets `cursor` and disables text selection during a drag and restores both afterwards, including on `pointercancel`.

### Task 3: Dock — `dock` (port 5203)

**Files:** Create `web/src/desk/Dock.tsx`, `dock.css`, `lab/dock.lab.tsx`, `web/tests/desk-dock.spec.ts`.

**Produces:** `Dock(props: DockProps)`. Root `<section data-dock aria-label="<Left|Right|Bottom> dock">`. A `role="tablist"` of tab buttons (`role="tab"`, `data-panel`, `aria-selected`, label from `panelTitles`), roving tabindex with ArrowLeft/ArrowRight/Home/End, spread `tabProps?.(panel)` onto each. Clicking a tab dispatches `activate`. A collapse button dispatches `collapse`. Each tab has a "Move" menu button (also opens on the tab's context menu) listing the other docks in `allowedDocks[panel]` as "Move to left/right/bottom", dispatching `move`. Collapsed: left/right render a 36px vertical strip of icon tabs, bottom renders a 28px bar; clicking a tab expands. The body is `role="tabpanel"`, scrolls on its own, and renders `render(state.active)`. An empty dock renders nothing. Tabs that do not fit scroll horizontally without wrapping.

### Task 4: Tab dragging between docks — `dock-drag` (port 5204)

**Files:** Create `web/src/desk/tabDrag.ts`, `tab-drag.css`, `lab/dock-drag.lab.tsx`, `web/tests/desk-dock-drag.spec.ts`, `web/tests/desk-dock-drag.test.ts`.

**Produces:**
- `dropTarget(point: {x: number; y: number}, docks: {dock: DockId; rect: DOMRect; tabs: {panel: PanelId; rect: DOMRect}[]}[], panel: PanelId): {dock: DockId; index: number} | null` — pure; `null` when the dock is not in `allowedDocks[panel]`; `index` is the insertion point among that dock's tabs by pointer position (x for all tab strips).
- `useTabDrag(dispatch: LayoutDispatch): { tabProps: (panel: PanelId) => HTMLAttributes<HTMLElement>; dragging: PanelId | null }` — pointer-based (not HTML5 drag and drop). A drag starts after 5px of movement so clicks still activate. While dragging, a ghost label follows the pointer and the target dock gets `data-drop="ok"` or `data-drop="no"` with an insertion marker. Finds docks through the DOM contract (`[data-dock]`, `[data-panel]`). Drop dispatches `move`; Escape or `pointercancel` cancels with no dispatch. Collapsed and empty docks must still be droppable: when a dock has no rendered element, treat a 24px band on that window edge as its drop zone.

The lab builds its own minimal three-dock markup with the DOM contract and a local reducer; it does not import Task 1 or 3.

### Task 5: Layout menu — `layout-menu` (port 5205)

**Files:** Create `web/src/desk/LayoutMenu.tsx`, `layout-menu.css`, `lab/layout-menu.lab.tsx`, `web/tests/desk-layout-menu.spec.ts`.

**Produces:** `LayoutMenu(props: LayoutMenuProps)`. A top-bar button labelled with the current layout name ("Layout: Standard", with "•" when modified — take `modified?: boolean` as an extra optional prop). Opens a `role="menu"`: built-in layouts, then saved layouts (each with Rename and Delete), a separator, "Save layout as…" (inline text field in the menu, Enter saves, max 32 characters, rejects empty and preset names with an inline message), "Reset current layout". Current layout is `menuitemradio` with `aria-checked`. Arrow keys move, Escape and outside click close, focus returns to the button. The lab uses a small local reducer that covers apply/save/rename/delete/reset; it does not import Task 1.

### Task 6: Media and Project panels — `panels-media-project` (port 5206)

**Files:** Create `web/src/desk/panels/MediaPanel.tsx`, `ProjectPanel.tsx`, `panels-a.css`, `lab/panels-a.lab.tsx`, `web/tests/desk-panels-a.spec.ts`. Modify `web/src/Desktop.tsx`: only the `Media` and `Project` functions (replace their bodies with re-exports/imports of the new components; keep the names used by `Desktop()`).

**Produces:** `MediaPanel({app})`, `ProjectPanel({app})` with today's behaviour, minus the outer `dtPanel` heading (the dock tab is the heading). Both must lay out correctly from 200px to 560px wide and in a bottom dock 92–720px tall and full width (use container queries on the panel root; tile grid reflows by column count). The missing-media "Relink" rows and the vault `MediaLibrary` section move inside `MediaPanel`. Existing `web/tests/desktop-media.spec.ts` must still pass.

### Task 7: Scenes and Surfaces panels — `panels-scenes-surfaces` (port 5207)

**Files:** Create `web/src/desk/panels/ScenesPanel.tsx`, `SurfacesPanel.tsx`, `panels-b.css`, `lab/panels-b.lab.tsx`, `web/tests/desk-panels-b.spec.ts`. Modify `web/src/Desktop.tsx`: only the `Scenes` and `Surfaces` functions.

**Produces:** `ScenesPanel({app})`, `SurfacesPanel({app})`, same width/height range as Task 6. `ScenesPanel` absorbs the "Scene cues" popup from `Show.tsx` (read it, do not edit it): per scene — recall, add to timeline, rename (inline field), duplicate, delete, colour swatches; plus "Capture scene". A scene used by clips cannot be deleted: show the reason inline with the scene's **name** and clip count. The "About scenes" text becomes a collapsible inline help line.

### Task 8: Output bar — `output-bar` (port 5208)

**Files:** Create `web/src/desk/OutputBar.tsx`, `output-bar.css`, `lab/output-bar.lab.tsx`, `web/tests/desk-output-bar.spec.ts`. Modify `web/src/Desktop.tsx`: only the `Output` function.

**Produces:** `OutputBar` with the same props as today's `Output`. The bar keeps: display picker/connection state, output on/off, a one-line summary (`1920×1080 · 16:9 · 0°`). Canvas, Rotation and Render size move into one "Output settings" popover (`role="dialog"`, Escape and outside click close, focus returns). The free-tier watermark notice must never cover a control at 1024, 1180 or 1440px wide: it renders in normal flow inside the popover and as a short chip in the bar. Keep `#desktop-output` mount behaviour for native and web exactly as now. `web/tests/desktop-watermark.spec.ts` assertions that are about "notice does not cover controls" must still hold; update selectors there if the controls moved.

### Task 9: Edit while the show previews — `show-editing` (port 5209)

**Files:** Modify `web/src/store.ts`, and in `web/src/Desktop.tsx` only the `Inspector` function. Create `web/tests/desk-show-editing.test.ts`, `web/tests/desk-show-editing.spec.ts`.

**Problem:** Inspector tabs force `app.switchMode("Deck")`, and in Deck the preview ignores curves. `presentation()` in `timeline.ts` renders the scene of the clip under the playhead, while Tune/FX/Mixer edit `doc.play.slots`.

**Produces:**
- On desktop (`app.desktop`), opening Mixer/Tune/Crop/FX never changes `app.mode`. In Show, edits apply to the scene under the playhead and the preview shows the result with curves applied, live. Work out the smallest correct way from `syncBank`, `editingReturnTicks`, `presentation` and the "Open scene" flow in `Show.tsx`; write down what you chose and why in the report. Phone behaviour (`!app.desktop`) is unchanged.
- `restore()` (undo/redo) keeps `app.panel` on desktop.
- `app.togglePlay()`: starts playback with `isTimelinePreviewActive = true`; when the playhead is at or past the end it rewinds to 0 first; no-op with an empty timeline. `app.seek(ticks)`: clamps to `[0, total]`, sets preview active, refreshes.
- Unit tests for togglePlay/seek/undo-keeps-panel; a browser test that opens Tune in Show, moves a slider and sees mode still Show and the value applied to the scene under the playhead.

### Task 10: Keyframe engine and animate-from-slider — `animate` (port 5210)

**Files:** Create `web/src/desk/keys.ts`, `web/tests/desk-keys.test.ts`, `web/tests/desk-animate.spec.ts`. Modify `web/src/AnimateButton.tsx`, `web/src/Tune.tsx`, `web/src/Effects.tsx`, and in `web/src/Desktop.tsx` only the `Mixer` function.

**Produces (`keys.ts`, pure unless noted):**
- `targetOf(lane: AnyLane): LaneTarget`; `findLane(clip: Clip, t: LaneTarget): AnyLane | undefined`.
- `clipAt(app: Studio): {clip: Clip; time: number} | undefined` — the clip under the playhead if it shows the active scene, with `time` = 0…1 local position; otherwise undefined.
- `keyAt(lane, time, tolerance = 0.004): Keyframe | undefined`.
- `writeKey(lane, time, value): void` — updates the keyframe at `time` (within tolerance) or inserts one, keeping times sorted; value clamped 0…1.
- `moveKey(lane, keyID, time, value): void` — first and last keyframes keep their time (0 and 1); interior ones are clamped strictly between neighbours (gap ≥ 0.001); value clamped.
- `deleteKey(lane, keyID): boolean` — interior keyframes only.
- `neighbourKey(lane, time, dir: -1 | 1): Keyframe | undefined`.
- `animated(app, t: LaneTarget): {lane: AnyLane; clip: Clip; time: number; value: number} | undefined` — lane and current curve value under the playhead.
- `toggleKey(app, slot, t, label)` — store action: no lane → create it (two flat keyframes at 0 and 1 with the current value, as `laneFor`/`fxLaneFor` do) and, if the playhead is strictly inside the clip, a keyframe at the playhead; lane with a key at the playhead → delete that key (if interior); lane without → write a key at the playhead with the current curve value. If no clip shows the active scene, append a 3-second clip first (as `AnimateButton` does now). One `app.edit(..., true)`.
- `setAnimated(app, slot, t, value, label)` — when `animated()` is defined, `writeKey` at the playhead; otherwise fall through to the ordinary base-value edit the slider already performs.

**Behaviour:** `AnimateButton` calls `toggleKey`; it no longer calls `switchMode`, moves the playhead, sets `targetLane` or opens panels. `aria-pressed` is true when a key sits under the playhead; a second state `data-animated` marks "has a lane". Tune, Effects and the Mixer opacity slider show `animated().value` when defined and write through `setAnimated`. Update the existing `desktop-*-animate.spec.ts` files to the new behaviour.

### Task 11: Ruler — `ruler` (port 5211)

**Files:** Create `web/src/desk/timeline/Ruler.tsx`, `ruler.css`, `web/src/desk/timeline/ticks.ts`, `lab/ruler.lab.tsx`, `web/tests/desk-ruler.test.ts`, `web/tests/desk-ruler.spec.ts`.

**Produces:** `majorStep(scale: TimeScale): number` (seconds between labelled ticks, from 0.1, 0.5, 1, 2, 5, 10, 30, 60, 300 so labels are ≥ 64px apart) and `label(seconds: number, step: number): string` (`0:05`, `1:30`, `0:00.5`). `Ruler(props: RulerProps)`: `metrics.ruler` tall, width `ticksToPx(endTicks)` plus 240px tail, labelled major ticks and 4 minor ticks between, a playhead marker. It is the scrubber: pointer down seeks and drags with pointer capture; `role="slider"`, `aria-label="Playhead"`, `aria-valuetext` as timecode; ArrowLeft/Right move one frame (20 ticks), Shift one second, Home/End. Also export `Playhead({scale, playheadTicks, height})`: the 1px vertical line the timeline overlays across all rows.

### Task 12: Clip track — `clip-track` (port 5212)

**Files:** Create `web/src/desk/timeline/ClipTrack.tsx`, `clip-track.css`, `clipMath.ts`, `lab/clip-track.lab.tsx`, `web/tests/desk-clip-math.test.ts`, `web/tests/desk-clip-track.spec.ts`.

**Produces:**
- `clipMath.ts` (pure): `starts(clips): number[]`; `reorderIndex(clips, draggedIndex, centreTicks): number`; `trimEnd(clip, deltaTicks): {durationTicks}`; `trimStart(clip, deltaTicks): {durationTicks; sourceStartTicks}` (start trim moves `sourceStartTicks` by the same amount, floor 0); both keep `durationTicks ≥ 60` and whole ticks; `snap(ticks, candidates, thresholdTicks): number`.
- `ClipTrack(props: ClipTrackProps)`: `metrics.clip` tall; one button per clip positioned on the shared axis with the scene name, duration and scene colour. Click selects only (does not move the playhead); click on empty track clears selection. Drag the body past 4px to reorder with the other clips sliding out of the way and an insertion marker; drop commits one `app.edit`. 8px handles on both edges trim (`ew-resize`), snapping to the playhead and whole seconds within 6px; Alt disables snapping. Right-click or Shift+F10/ContextMenu key calls `onMenu`. Keyboard on a focused clip: Alt+ArrowLeft/Right reorder, Shift+ArrowLeft/Right trim the end by one frame. A trailing "+ Add <active scene>" button appends a 3-second clip.

### Task 13: Lane row — `lane-row` (port 5213)

**Files:** Create `web/src/desk/timeline/LaneRow.tsx`, `lane-row.css`, `laneGeometry.ts`, `lab/lane-row.lab.tsx`, `web/tests/desk-lane-geometry.test.ts`, `web/tests/desk-lane-row.spec.ts`.

**Produces:** `LaneRow(props: LaneRowProps)`, presentational (no store access; the lab supplies callbacks that mutate a lane). Positioned at `clipStartPx`, width = clip width at `scale`. Collapsed (`metrics.lane`): diamonds at each keyframe time. Expanded (`metrics.curve`): the curve as an SVG polyline plus round handles, value up. `laneGeometry.ts` (pure): `hitKey(point, keys, size, radius = 9)` picks the nearest keyframe by 2-D distance within the radius, else null; `toCurve(point, size)` → `{time, value}` clamped. Pointer down on a handle starts a drag from the handle's own position (no jump to the cursor); drag reports `onMoveKey`; Shift locks to one axis. Double-click on the curve or row calls `onAddKey`. Handles are focusable (`aria-label="Keyframe 2 of 4, 0.50 s, 180°"` using `format`): arrows nudge time by 0.01 and value by 0.01 (Shift ×10), Delete/Backspace call `onDeleteKey`. `onGesture("begin"|"end")` wraps every drag. While dragging, a tooltip shows time and formatted value.

### Task 14: Lane headers and value formatting — `lane-header` (port 5214)

**Files:** Create `web/src/desk/timeline/LaneHeader.tsx`, `lane-header.css`, `web/src/desk/laneFormat.ts`, `lab/lane-header.lab.tsx`, `web/tests/desk-lane-format.test.ts`, `web/tests/desk-lane-header.spec.ts`.

**Produces:**
- `laneFormat.ts`: `laneLabel(lane: AnyLane): string` — human names ("Opacity", "Speed", "Hue", "Glow Intensity"), never raw keys; `laneFormat(lane: AnyLane): (value: number) => string` — the same units and rounding the Tune and FX sliders display (read `Tune.tsx`, `Effects.tsx`, `catalog.ts`; e.g. hue in degrees, opacity in percent, speed as its signed range, dials via their `min`/`max`/unit).
- `LaneHeader(props: LaneHeaderProps)`: `metrics.header` wide, `metrics.lane` tall (stays that height when the row is expanded, aligned to the top): expand caret (`aria-expanded`), label, readout, previous-key / toggle-key diamond (`aria-pressed={keyed}`) / next-key buttons, and remove.

### Task 15: Context menu and clip actions — `clip-menu` (port 5215)

**Files:** Create `web/src/desk/ContextMenu.tsx`, `context-menu.css`, `web/src/desk/timeline/clipActions.ts`, `lab/clip-menu.lab.tsx`, `web/tests/desk-clip-actions.test.ts`, `web/tests/desk-clip-menu.spec.ts`.

**Produces:**
- `ContextMenu(props: ContextMenuProps)`: `role="menu"` at `(x, y)`, kept inside the viewport, first enabled item focused, ArrowUp/Down/Home/End, Enter/Space run, Escape/outside click/scroll/blur close, type-ahead by first letter, focus restored to the previously focused element.
- `clipActions(app: Studio, clipID: string): MenuItem[]` — Split at playhead (`S`; disabled unless the playhead is ≥ 60 ticks inside this clip), Duplicate (`⌘D`), Delete (`⌫`), separator, Open scene, Make unique (disabled when the scene is used by only this clip), separator, Move left, Move right. Port the behaviour from the clip row in `Show.tsx` (read only) using `split`, `fork`, `uid` from `timeline.ts`. Each is one `app.edit(..., true)`. Also export the individual functions (`splitAtPlayhead(app, clipID)`, `duplicateClip`, `deleteClip`, `makeUnique`, `moveClip(app, clipID, dir)`) for the shortcut layer.

### Task 16: Transport, timecode and duration field — `transport` (port 5216)

**Files:** Create `web/src/desk/Transport.tsx`, `transport.css`, `web/src/desk/timecode.ts`, `web/src/desk/timeline/DurationField.tsx`, `lab/transport.lab.tsx`, `web/tests/desk-timecode.test.ts`, `web/tests/desk-transport.spec.ts`.

**Produces:**
- `timecode.ts`: `formatTicks(ticks): string` (`0:03.00`, `1:02.50`); `parseDuration(text): number | null` — ticks from `3`, `3.5`, `3s`, `1:02`, `1:02.5`, `90f` (30 fps); null for junk, negatives and zero.
- `DurationField({ticks, min = 60, onCommit(ticks)})`: a text field showing seconds to two decimals; Enter or blur commits a valid parse (clamped to `min`), Escape or an invalid entry restores; ArrowUp/Down step one frame, Shift one second; `aria-invalid` while unparseable.
- `Transport(props: TransportProps)`: the only transport — restart, play/pause, loop (`Repeat2` icon, `aria-pressed`), then `current / total` timecode. Play uses `playFrom(app)` defined in this file: if the playhead is at or past the end, rewind to 0, then play with `isTimelinePreviewActive = true`; disabled with an empty timeline. Do not edit `store.ts`.

### Task 17: Keyboard shortcuts — `shortcuts` (port 5217)

**Files:** Create `web/src/desk/shortcuts.ts`, `web/tests/desk-shortcuts.test.ts`, `lab/shortcuts.lab.tsx`, `web/tests/desk-shortcuts.spec.ts`.

**Produces:**
- `type Command = "playPause" | "split" | "delete" | "duplicate" | "undo" | "redo" | "prevFrame" | "nextFrame" | "prevSecond" | "nextSecond" | "home" | "end" | "zoomIn" | "zoomOut" | "zoomFit" | "toggleKey" | "prevKey" | "nextKey" | "toggleLeft" | "toggleRight" | "toggleBottom" | "blackout" | "escape"`.
- `bindings: {command: Command; keys: string; label: string}[]` — Space, S, Delete/Backspace, ⌘/Ctrl+D, ⌘/Ctrl+Z, ⇧⌘/Ctrl+Z, ←/→, ⇧←/⇧→, Home, End, =, -, ⇧Z, K, J, L, ⌘/Ctrl+1, ⌘/Ctrl+2, ⌘/Ctrl+3, H, Escape.
- `match(e: Pick<KeyboardEvent, "key"|"code"|"metaKey"|"ctrlKey"|"shiftKey"|"altKey">, mac: boolean): Command | null` — pure.
- `isTyping(target: EventTarget | null): boolean` — true for input (except range, checkbox, radio, button types), textarea, select, contenteditable, and anything inside `[role="menu"]`, `[role="dialog"]` or `dialog`.
- `useShortcuts(handlers: Partial<Record<Command, () => void>>, enabled = true)` — one window `keydown` listener; ignores `isTyping`, `e.defaultPrevented` and auto-repeat for everything except frame/second stepping; `preventDefault` only when a handler ran. Space on a focused button still presses the button (do not hijack). The Stage arrow-key nudge in `main.tsx` keeps priority: take an optional `skip?: (e) => boolean`.
- `ShortcutSheet()`: a small table of `bindings` for a help popover.

### Task 18: Timeline viewport and zoom — `viewport` (port 5218)

**Files:** Create `web/src/desk/timeline/viewport.ts`, `ZoomBar.tsx`, `zoom-bar.css`, `lab/viewport.lab.tsx`, `web/tests/desk-viewport.test.ts`, `web/tests/desk-viewport.spec.ts`.

**Produces:**
- pure: `clampScale(s): TimeScale` (`zoomLimits`); `fitScale(endTicks, viewportPx, padPx = 48): TimeScale`; `zoomAround(scale, factor, anchorPx, scrollLeft): {scale; scrollLeft}` (the time under the anchor stays under it); `follow(playheadPx, scrollLeft, viewportPx, margin = 64): number` (new scrollLeft; pages forward when the playhead leaves the right margin, scrolls back when it leaves the left).
- `useViewport(ref: RefObject<HTMLElement | null>, endTicks: number, playheadTicks: number, playing: boolean): {scale; setScale; fit; onWheel}` — Ctrl/⌘+wheel and pinch zoom around the cursor (non-passive listener), plain wheel scrolls natively, follows the playhead only while playing; scale persists in `localStorage["mapper.timeline.scale"]`.
- `ZoomBar(props: ZoomBarProps)`: zoom out, slider (log scale, `aria-label="Timeline zoom"`), zoom in, "Fit".

### Task 19: Audio row — `audio-row` (port 5219)

**Files:** Create `web/src/desk/timeline/AudioRow.tsx`, `audio-row.css`, `lab/audio-row.lab.tsx`, `web/tests/desk-audio-row.spec.ts`.

**Produces:** `AudioRow(props: AudioRowProps)` and `AudioHeader({app})`. Port the audio import/remove/volume behaviour from `Show.tsx` (`importAudio`, `tracks` in `timeline.ts`; read only). Row: `metrics.audio` tall, a bar from 0 to `durationSeconds` on the shared axis showing the file's display name, hatched beyond the end of the show. Header (`metrics.header` wide): "Add audio" file button when empty; otherwise name, volume slider (`aria-label="Audio volume"`, one undo step per drag), remove. Errors (unsupported file, decode failure) surface through `app.toast`, never `alert`.

### Task 20: Non-blocking dialogs — `dialogs` (port 5220)

**Files:** Create `web/src/desk/Dialog.tsx`, `dialog.css`, `lab/dialogs.lab.tsx`, `web/tests/desk-dialogs.spec.ts`. Modify `web/src/Settings.tsx` and `web/src/Show.tsx` only at their `alert(`/`confirm(` call sites.

**Produces:** `notice(app, {title, body})` and `ask(app, {title, body, confirm, danger?}): Promise<boolean>` backed by a `<DialogHost app={app}/>` component that renders a native `<dialog>` (modal, focus trapped, Escape = cancel, focus restored). Requests queue in a module-level store that calls `app.refresh()`; rendering never blocks the projector loop. Replace every `alert()` and `confirm()` in `Settings.tsx` and `Show.tsx` with these; the scene-delete message names the scene, not its id. `DialogHost` is mounted by the lab now and by the integration pass later; so that the phone UI and existing specs keep working before integration, `notice`/`ask` fall back to `app.toast` + resolving `false` only when no host is mounted — and mount `<DialogHost>` yourself inside `Settings` and `Show` roots so the replaced call sites work today. Update any existing spec that accepted a native dialog.

---

## Integration pass (after all 20 are reviewed)

Done by the coordinator on `feat/desktop-workspace-v2`:

1. Merge the 20 `ws2/*` branches; resolve `Desktop.tsx` import-block conflicts.
2. `desk/Workspace.tsx`: CSS grid from `fit()`; three `Dock`s + `Splitter`s + preview; `useTabDrag`; `LayoutMenu` in the top bar; panel registry mapping `PanelId` → component; activating `tune`/`crop`/`fx` calls `app.open(...)`.
3. `desk/timeline/Timeline.tsx`: header column + one scroll area with `Ruler`, `ClipTrack`, `LaneHeader`/`LaneRow` per lane of each clip, `AudioRow`, `Playhead`, `ZoomBar`, `ContextMenu`; selection state; `useShortcuts`.
4. `Desktop.tsx`: replace `.dtBody` and `<Show docked>` with `Workspace`; one `Transport`; delete the `docked` branches from `Show.tsx` and the dead `dtTimeline` CSS; migrate `mapper.timeline.height` into the layout.
5. Rename workspaces consistently (owner's choice), fix "simulated" tooltips on desktop.
6. Rewrite `desktop-timeline-resize`, `desktop-animation` and `desktop.spec` for the new shell; full Playwright, unit, Electron smoke; CI.
