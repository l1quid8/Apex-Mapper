# Studio implementation plan

Baseline eaac66f, iOS 17+. First test on a phone should let someone map a wall once, capture two looks, switch live and edit a timed show without moving the mapping.

## Pass 1 • Screen evidence

The bundled survey_no_projector_demo.mp4 shows a portrait phone. Use the following proportions as guides, measured from the demo. Use original Apex artwork, controls and copy. Keep reference media out of the app.

| Surface | M3 and Blackout gap | Build |
| --- | --- | --- |
| Map | M3 stacks controls. Blackout permanently reserves a tray for layers. | Give roughly 3/4 of the height to a near-black workspace. Center a fitted grid with generous zoom space. Put project and output actions and a white Play button above it, history and zoom inside the top right. Anchor a shape thumbnail strip and violet plus below. Show a scrolling tool row only on selection. |
| Selection | A list and corner pad alone miss the direct transforms. | White rings, separate violet rotation and scale grips, duplicate, delete, hide and precision tools. Put layers, reordering and nudge behind contextual controls. Keep the stage transform local to the editor. |
| Visuals | A two-column Source panel under the preview limits browsing. | Open a full-screen browser from add or replace. Use category filters, horizontal thumbnail shelves and expanded category grids. Show only available shaders, demo and local media. |
| Play | A fixed Map/Play switch and Source/Crop/FX miss scene access and shape assignment. | Header with active scene chip and return to Map. Inset black preview about a quarter of phone height, divider grip, assignment strip, contextual controls, Shapes / Adjust / Effects above bottom slot thumbnails and add. Preserve replace, reset, opacity, glow, direct crop and ordered FX across the crop boundary. |

Use charcoal panels, lighter square controls, white labels, violet actions, mint active tab and red destructive actions. Keep Blackout's 44 pt targets, monospaced numbers, real thumbnails, gallery and landscape inspector. Keep M3 Output, Grid and projector settings reachable. No UI on the wall. Depth and freehand tools visible in reference material need separate engine work. Do not ship inert buttons.

## Pass 2 • Scenes and timeline

The walkthrough shows Scene 1. In the original IPA, en.lproj/Play.strings keys PLAY_SCENES_INFO_BODY, PLAY_ADD_TO_TIMELINE, PLAY_TIMELINE_SPLIT_CLIP_ERROR, PLAY_TRANSITION_*, PLAY_TIMELINE_IMPORT_AUDIO, PLAY_TIMELINE_ADD_PARAMETER and PLAY_EXPORT_TIMELINE support scene snapshots, live recall, music, splits, transitions, parameter editing and video export. The exact timeline view and gestures are unverified. The interaction below is an Apex proposal. M3 PlaySection has one slot bank. Neither M3 nor Blackout provides a show clock or scene editor.

1. Tap the scene chip to open Scenes. Capture current visuals, duplicate, rename, color, reorder or recall with one tap. Edits update the active scene. Display its name and thumbnail. Keep all geometry shared.
2. Add a scene to Timeline, including repeated uses. Keep the preview above a scrollable time ruler with a playhead, colored clips, transport and timecode. Tap to seek, drag to scrub, move clips to reorder, drag edges to trim, split at playhead, duplicate, remove and undo. Open a clip's scene to edit visuals and return at the same time. Show how many uses will change and offer Make Unique.
3. Play, pause, restart and loop the sequence. Ship cuts first. Follow with fade through black and dissolve, soundtrack import and waveform sync, parameter tracks and offline video export. Track these separately from the first playable test. Project JSON export remains available throughout.

## Ownership and integration

Start both teams from current M3 main. Each lead integrates its workers in its own branch, builds and requests independent review. Exchange exact commits before integration. No cross-team file edits.

| Lead | Parallel owners |
| --- | --- |
| Negron / Carbon | ApexCore show types and coding, timeline operations and tests, ProjectStore history and scene mutations, clock and media seeking, shared render state and projection tests, thumbnail service, local recovery. Own App and Packages, including ProjectStore+M2 and all document changes. |
| Opussy / Opus 5.5 | Theme and shell, Map canvas and transforms, layers and precision, Play and assignment, visual browser and gallery, crop and FX, scene browser, timeline and transport, projector styling and accessibility tests. Own Views including RootEditorView and ExternalProjectionView. |

Carbon publishes Swift signatures first. Opus builds views with value inputs and closures against fixtures while waiting. Only the shell owner binds the store and integrates the Carbon commit. Keep fixtures in previews or tests. Preserve existing store actions. Add a scene chip and timeline before any optional tools.

- Carbon exposes ShowScene(id, name, color, slots, activeSlotIndex) and ShowClip(id, sceneID, sourceStartTicks, durationTicks) with stable String IDs, Int64 ticks at 600/s. Store ordered scenes, active ID and ordered clips in a versioned optional play.show. Keep play.slots and activeSlotIndex as the active editable bank for legacy readers. Synchronize on mutation, switch, undo and export. Migrate old files to one scene and empty timeline. Preserve unknown fields. Validate IDs, references and time bounds on import.
- One main-actor store publishes scenes, clips, activeSceneID, playheadTicks, isPlaying, isLooping and presentationDocument. Expose capture, recall, update, duplicate, remove, append, move, trim, split, makeUnique, seek and transport commands by ID. Block deletion of referenced or last scene with a reason. On warp deletion clean assignments and masks across all scenes. Give duplicated slots fresh identities. Resolve async imports by scene and slot ID.
- Clips are contiguous half-open intervals. Reject zero length and boundary splits. Splitting preserves right-hand media offset. A gesture creates one undo entry. Pause before timeline edits. Clamp time after shortening. Keep transport transient. Autosave edits atomically to local recovery storage. Surface missing media and keep projects editable.
- Derive both views from one clock and presentationDocument. Playback never writes undo or overwrites the active bank. Seek videos and procedural time to clip-local offsets. Hold the last frame at end, wrap at loop, pause on interruption. Keep M3 calibration independent. Render still thumbnails serially on a dedicated offscreen renderer with matching stencil and bounded content/size cache.

## Acceptance gates

1. Open all M3 presets and an old JSON, edit, save, relaunch and round-trip. Verify unknown fields, assignment IDs, active scene and clip timing. Test malformed IDs, overflow, missing files and interrupted writes.
2. Map a quad, create A and B with distinct assignments, crop and FX. Recall A/B ten times. Geometry stays fixed. Move a corner once and verify both scenes. Delete a warp, undo and check masks and selections.
3. Sequence A 3s, B 2s, A 3s. At ticks 1799/1800/3000 expect A/B/A. Split B at 2400 and verify second offset 600. Trim, reorder, undo, edit both A uses then isolate one. Scrub backward, pause video, resume, loop at 4800 and compare phone and output frames.
4. Capture portrait and landscape Map, browser, Play, Scenes and Timeline on compact and large phones. Check safe areas, VoiceOver actions, large text, hit targets, rotation and gesture conflicts. Confirm no placeholder actions.
5. Run Core, Media, Render, converter, generated-project build and UI smoke tests. Separately record physical HDMI and AirPlay checks for clean output, grid, disconnect/reconnect, timing and memory during repeated playback. Report untested hardware explicitly.
