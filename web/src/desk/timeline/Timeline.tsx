// The desktop's one-axis timeline: a fixed header column beside one scroll
// area in which the ruler, clips, every animated parameter and the audio
// track share a TimeScale. The ruler is the only scrubber; the transport
// lives in the top bar. Selection is owned by the workspace so the shortcut
// layer can act on it while this panel is collapsed.
import {
  useEffect,
  useRef,
  useState,
  type CSSProperties,
  type RefObject,
} from "react";
import { EllipsisVertical } from "lucide-react";
import type { Clip } from "../../document";
import { clamp } from "../../geometry";
import type { Studio } from "../../store";
import {
  evaluate,
  isFX,
  lanesOf,
  total,
  uid,
  type AnyLane,
} from "../../timeline";
import { ContextMenu } from "../ContextMenu";
import {
  metrics,
  rowLimits,
  ticksToPx,
  type MenuItem,
  type Selection,
} from "../contracts";
import {
  bendKey,
  deleteKey,
  keyAt,
  moveKey,
  neighbourKey,
  writeKey,
} from "../keys";
import { laneFormat, laneLabel } from "../laneFormat";
import {
  automationRowsFor,
  pieceAt as rowPieceAt,
  stepTarget,
  type AutomationRow,
} from "./automationRows";
import { AudioHeader, AudioRow } from "./AudioRow";
import { ClipTrack } from "./ClipTrack";
import { clipActions, splitAtPlayhead } from "./clipActions";
import { starts } from "./clipMath";
import { DurationField } from "./DurationField";
import { LaneHeader } from "./LaneHeader";
import { LaneRow } from "./LaneRow";
import { Playhead, Ruler, rulerTail } from "./Ruler";
import { clipLoudness, followRange, traceSong } from "./songFollow";
import { clampScale, useViewport, ZOOM_STEP } from "./viewport";
import { waveformFor } from "./waveform";
import {
  loadWaveOverlay,
  saveWaveOverlay,
  type WaveOverlay,
} from "./waveOverlay";
import { ZoomBar } from "./ZoomBar";
import "./timeline.css";

/** Zoom commands the shortcut layer can reach while the timeline is mounted. */
export type TimelineControls = {
  zoomIn: () => void;
  zoomOut: () => void;
  fit: () => void;
};

export type TimelineProps = {
  app: Studio;
  selection: Selection;
  onSelection: (selection: Selection) => void;
  controls?: RefObject<TimelineControls | null>;
};

/** A lane with the clip that owns it and where that clip starts. */
export type LaneRef = { clip: Clip; lane: AnyLane; startTicks: number };

export function findLaneRef(app: Studio, laneID: string | null) {
  if (!laneID) return;
  const clips = app.doc.play.show.clips,
    at = starts(clips);
  for (let i = 0; i < clips.length; i++) {
    const lane = lanesOf(clips[i]).find((l) => l.id === laneID);
    if (lane) return { clip: clips[i], lane, startTicks: at[i] } as LaneRef;
  }
}

/** The playhead as a 0…1 time inside the clip, or null when it is outside. */
function inside(app: Studio, ref: LaneRef) {
  const local = app.playheadTicks - ref.startTicks;
  return local >= 0 && local <= ref.clip.durationTicks
    ? clamp(local / ref.clip.durationTicks)
    : null;
}

function rowForLane(app: Studio, laneID: string) {
  const show = app.doc.play.show,
    end = total(show.clips);
  const row = automationRowsFor(show.clips).find((r) =>
    r.entries.some((e) => e.lane.id === laneID),
  );
  if (!row) return;
  const entry = rowPieceAt(row.entries, app.playheadTicks, end, laneID);
  return {
    row,
    entry,
    index: row.entries.indexOf(entry),
    rawLocal: (app.playheadTicks - entry.startTicks) / entry.clip.durationTicks,
  };
}

/**
 * Selection after splitting a clip: moves to the new right half (where the
 * playhead now sits) and keeps the selected automation row on that right half.
 */
export function selectionAfterSplit(
  app: Studio,
  selection: Selection,
  rightClipID: string,
): Selection {
  if (!selection.laneID) return { clipID: rightClipID, laneID: null };
  const found = rowForLane(app, selection.laneID);
  const rightLane = found?.row.entries.find(
    (e) => e.clip.id === rightClipID,
  )?.lane;
  return { clipID: rightClipID, laneID: rightLane?.id ?? null };
}

/** Adds a keyframe under the playhead, or removes the interior one there. */
export function toggleLaneKey(app: Studio, ref: LaneRef) {
  // On a shared row the piece under the playhead wins, so a key lands on the
  // half the playhead is really over: after a split the playhead sits on the
  // cut, where the selected left half has only its end key left.
  const active = rowForLane(app, ref.lane.id)?.entry ?? ref;
  const time = inside(app, active),
    name = laneLabel(active.lane);
  if (time === null) {
    app.toast("Move the playhead over this clip to add a keyframe");
    return;
  }
  const key = keyAt(active.lane, time);
  if (!key) {
    app.edit(
      "Add keyframe · " + name,
      () => writeKey(active.lane, time, evaluate(active.lane, time)),
      true,
    );
    return;
  }
  const i = active.lane.keyframes.indexOf(key);
  if (i === 0 || i === active.lane.keyframes.length - 1) {
    app.toast("The first and last keyframes stay");
    return;
  }
  app.edit(
    "Remove keyframe · " + name,
    () => deleteKey(active.lane, key.id),
    true,
  );
}

/** Moves the playhead to the row's previous (-1) or next (1) keyframe. */
export function stepLaneKey(app: Studio, ref: LaneRef, dir: -1 | 1) {
  const found = rowForLane(app, ref.lane.id);
  if (found) {
    const ticks = stepTarget(
      found.row.entries,
      found.index,
      found.rawLocal,
      dir,
    );
    if (ticks !== undefined) app.seek(ticks);
    return;
  }
  const local = (app.playheadTicks - ref.startTicks) / ref.clip.durationTicks;
  const key = neighbourKey(ref.lane, local, dir);
  if (key)
    app.seek(ref.startTicks + Math.round(key.time * ref.clip.durationTicks));
}

/**
 * Replaces every piece of a curve row with keyframes traced from the song's
 * loudness, as one undoable edit. All pieces share one value range and one
 * loudness scale, so the halves of a split still meet at the cut.
 */
export function followSong(
  app: Studio,
  row: AutomationRow,
  peaks: readonly number[],
  trackSeconds: number,
) {
  const first = row.entries[0]?.lane;
  if (!first) return;
  const range = followRange(
      row.entries.flatMap((e) => e.lane.keyframes.map((k) => k.value)),
      isFX(first) ? undefined : first.param,
    ),
    spans = row.entries.map((e) => ({
      lane: e.lane,
      start: e.startTicks / 600,
      seconds: e.clip.durationTicks / 600,
    })),
    loudest = Math.max(
      0,
      ...spans.map((s) =>
        clipLoudness(peaks, trackSeconds, s.start, s.seconds),
      ),
    );
  if (loudest <= 1e-6) {
    app.toast("The song is silent under this curve");
    return;
  }
  app.edit(
    "Follow song · " + row.label,
    () => {
      for (const s of spans) {
        const keys = traceSong(
          peaks,
          trackSeconds,
          s.start,
          s.seconds,
          range,
          loudest,
        );
        if (keys.length >= 2)
          s.lane.keyframes = keys.map((k) => ({ id: uid(), ...k }));
      }
    },
    true,
  );
}

function removeLane(app: Studio, ref: LaneRef) {
  app.edit(
    "Remove animation · " + laneLabel(ref.lane),
    () => {
      const c = ref.clip;
      if (isFX(ref.lane))
        c.apexFXLanes = c.apexFXLanes?.filter((l) => l.id !== ref.lane.id);
      else
        c.apexParamLanes = c.apexParamLanes.filter((l) => l.id !== ref.lane.id);
    },
    true,
  );
}

type Menu = { clipID: string; x: number; y: number };

export function Timeline({
  app,
  selection,
  onSelection,
  controls,
}: TimelineProps) {
  const show = app.doc.play.show,
    clips = show.clips,
    at = starts(clips),
    end = total(clips);
  const scroll = useRef<HTMLDivElement>(null),
    heads = useRef<HTMLDivElement>(null);
  // Row heights are owned here so the header column, the rows and the
  // playhead always agree. A missing entry means the default 26px row; a
  // taller entry is an expanded row. The audio row is always present.
  const [rowHeights, setRowHeights] = useState<ReadonlyMap<string, number>>(
    new Map(),
  );
  const [audioHeight, setAudioHeight] = useState<number>(metrics.audio);
  // The curve-on-waveform option is a viewing preference, remembered across
  // reloads; the selected row supplies the curve whenever there is one.
  const [overlayOn, setOverlayOn] = useState<boolean>(() => loadWaveOverlay());
  const [menu, setMenu] = useState<Menu | null>(null);
  const { scale, setScale, fit } = useViewport(
    scroll,
    end,
    app.playheadTicks,
    app.isPlaying && app.isTimelinePreviewActive,
  );

  useEffect(() => {
    if (!controls) return;
    controls.current = {
      zoomIn: () => setScale(clampScale(scale.pxPerSecond * ZOOM_STEP)),
      zoomOut: () => setScale(clampScale(scale.pxPerSecond / ZOOM_STEP)),
      fit,
    };
    return () => {
      controls.current = null;
    };
  }, [controls, scale, setScale, fit]);

  const selected = clips.find((c) => c.id === selection.clipID);
  const sceneOf = (c: Clip) => show.scenes.find((s) => s.id === c.sceneID);

  // One row per animated target and slot across all clips, so a split shows
  // the two halves side by side on one row instead of stacking a second row
  // below, while two different slots never share a row — even two slots with
  // the same name, which the row numbers apart. Rows are named for the
  // parameter or effect alone, never the visual slot they drive.
  const rows = automationRowsFor(clips);
  const laneIDs = (row: AutomationRow) => row.entries.map((e) => e.lane.id);
  // Expansion is keyed by the row, not by lane ids, so it survives a split,
  // an undo or deleting one half: the target keeps its row.
  const rowHeight = (row: AutomationRow) =>
    rowHeights.get(row.key) ?? metrics.lane;
  const isOpen = (row: AutomationRow) => rowHeight(row) > metrics.lane;
  const isRowSelected = (row: AutomationRow) =>
    laneIDs(row).some((id) => id === selection.laneID);
  /** The piece a header action acts on, and the playhead as 0…1 inside it. */
  const pieceAt = (row: AutomationRow) => {
    const entry = rowPieceAt(
      row.entries,
      app.playheadTicks,
      end,
      selection.laneID,
    );
    const rawLocal =
      (app.playheadTicks - entry.startTicks) / entry.clip.durationTicks;
    return {
      ref: {
        clip: entry.clip,
        lane: entry.lane,
        startTicks: entry.startTicks,
      } as LaneRef,
      index: row.entries.indexOf(entry),
      local: clamp(rawLocal),
      rawLocal,
    };
  };
  const rowsHeight =
    metrics.clip + rows.reduce((h, r) => h + rowHeight(r), 0) + audioHeight;
  const track = show.apexAudioTrack;
  const width = Math.max(
    Math.ceil(ticksToPx(end, scale)) + rulerTail,
    track ? Math.ceil(ticksToPx(track.durationSeconds * 600, scale)) : 0,
  );

  const select = (clipID: string | null, laneID: string | null = null) =>
    onSelection({ clipID, laneID });
  // Expanding a row opens every piece on it, so both halves of a split stay
  // visible and the row keeps one height. Dragging the bottom edge sets any
  // height in between; toggling resets to the default collapsed/expanded size.
  const toggle = (key: string) =>
    setRowHeights((set) => {
      const next = new Map(set);
      const current = next.get(key) ?? metrics.lane;
      if (current > metrics.lane) next.delete(key);
      else next.set(key, rowLimits.lane.expanded);
      return next;
    });
  const resizeRow = (key: string, height: number) =>
    setRowHeights((set) => {
      const next = new Map(set);
      if (height <= metrics.lane) next.delete(key);
      else next.set(key, height);
      return next;
    });
  const laneClip = (row: AutomationRow, lane: AnyLane) =>
    row.entries.find((e) => e.lane === lane)?.clip.id ?? selection.clipID;
  const selectedRow = selection.laneID
    ? rows.find((row) => laneIDs(row).some((id) => id === selection.laneID))
    : undefined;
  // With the option on, the selected row's curve is drawn; before any row is
  // picked (or after a reload with the option still on) the first row stands in.
  const overlayRow = overlayOn ? (selectedRow ?? rows[0]) : undefined;
  const overlay: WaveOverlay | null = overlayRow
    ? {
        label: overlayRow.label,
        entries: overlayRow.entries.map((e) => ({
          lane: e.lane,
          startTicks: e.startTicks,
          durationTicks: e.clip.durationTicks,
        })),
      }
    : null;
  const peaks = track
    ? waveformFor(track.fileName, track.durationSeconds)
    : undefined;
  const follow = {
    disabled: !selectedRow || !peaks?.length,
    title: !selectedRow
      ? "Select a curve to make it follow the song"
      : !peaks?.length
        ? "Reimport the audio so the song can be read"
        : "Make the " + selectedRow.label + " curve follow the song",
    onFollow: () => {
      if (selectedRow && track && peaks?.length)
        followSong(app, selectedRow, peaks, track.durationSeconds);
    },
  };
  const toggleOverlay = () => {
    const on = !overlayOn;
    setOverlayOn(on);
    saveWaveOverlay(on);
    if (!on || selectedRow || !rows.length) return;
    // Picking nothing yet: select the piece under the playhead so the toggle
    // immediately shows a curve instead of an empty card.
    const picked = pieceAt(rows[0]);
    select(picked.ref.clip.id, picked.ref.lane.id);
  };

  // On the desktop a scene is edited where it plays: "Open scene" brings the
  // playhead onto the clip, which recalls its scene into the Inspector.
  const items = (clipID: string): MenuItem[] =>
    clipActions(app, clipID).map((item) => {
      if ("separator" in item) return item;
      if (item.id === "split")
        return {
          ...item,
          run: () => {
            const right = splitAtPlayhead(app, clipID);
            if (right) onSelection(selectionAfterSplit(app, selection, right));
          },
        };
      if (item.id === "open")
        return {
          ...item,
          run: () => {
            const i = clips.findIndex((c) => c.id === clipID);
            if (i < 0) return;
            // Stage neither previews the timeline nor follows the playhead.
            if (app.mode === "Stage") app.switchMode("Show");
            const local = app.playheadTicks - at[i];
            if (local < 0 || local >= clips[i].durationTicks) app.seek(at[i]);
            else app.seek(app.playheadTicks);
            select(clipID);
          },
        };
      return item;
    });

  return (
    <section className="dkTimeline" aria-label="Timeline">
      <div className="dkTlBar">
        {selected ? (
          <div className="dkTlClip" role="group" aria-label="Selected clip">
            <strong>{sceneOf(selected)?.name ?? "Missing scene"}</strong>
            <DurationField
              ticks={selected.durationTicks}
              label="Clip duration"
              onCommit={(ticks) =>
                app.edit(
                  "Clip duration",
                  () => {
                    selected.durationTicks = ticks;
                    app.playheadTicks = Math.min(
                      app.playheadTicks,
                      total(app.doc.play.show.clips),
                    );
                  },
                  true,
                )
              }
            />
            <button
              type="button"
              className="dkTlMore"
              aria-label="Clip actions"
              aria-haspopup="menu"
              title="Clip actions"
              onClick={(e) => {
                const r = e.currentTarget.getBoundingClientRect();
                setMenu({ clipID: selected.id, x: r.left, y: r.bottom + 4 });
              }}
            >
              <EllipsisVertical aria-hidden />
            </button>
          </div>
        ) : (
          <span className="dkTlHint">
            {clips.length
              ? "Select a clip to edit it · right-click for more"
              : "Add a scene to start the show"}
          </span>
        )}
        <span className="dkTlGrow" />
        <ZoomBar scale={scale} onScale={setScale} onFit={fit} />
      </div>
      <div className="dkTlGrid">
        <div
          className="dkTlHeads"
          style={{ width: metrics.header } as CSSProperties}
        >
          <div className="dkTlCorner" style={{ height: metrics.ruler }} />
          <div className="dkTlHeadRows" ref={heads}>
            <div className="dkTlHead" style={{ height: metrics.clip }}>
              Clips <code>{clips.length}</code>
            </div>
            {rows.map((row) => {
              const { ref, index, local, rawLocal } = pieceAt(row);
              const open = isOpen(row),
                height = rowHeight(row),
                time = inside(app, ref);
              return (
                <div key={row.key} className="dkTlHeadCell" style={{ height }}>
                  <LaneHeader
                    label={row.label}
                    readout={laneFormat(ref.lane)(evaluate(ref.lane, local))}
                    expanded={open}
                    selected={isRowSelected(row)}
                    keyed={time !== null && !!keyAt(ref.lane, time)}
                    onToggleExpand={() => toggle(row.key)}
                    onToggleKey={() => toggleLaneKey(app, ref)}
                    onPrevKey={() => {
                      const ticks = stepTarget(
                        row.entries,
                        index,
                        rawLocal,
                        -1,
                      );
                      if (ticks !== undefined) app.seek(ticks);
                    }}
                    onNextKey={() => {
                      const ticks = stepTarget(row.entries, index, rawLocal, 1);
                      if (ticks !== undefined) app.seek(ticks);
                    }}
                    onRemove={() => {
                      // Clear the selection only if it pointed at this piece,
                      // so removing one half of a split leaves no stale lane.
                      if (selection.laneID === ref.lane.id) select(ref.clip.id);
                      removeLane(app, ref);
                    }}
                    onSelect={() => select(ref.clip.id, ref.lane.id)}
                  />
                </div>
              );
            })}
            <AudioHeader
              app={app}
              height={audioHeight}
              overlay={{
                on: overlayOn,
                disabled: rows.length === 0,
                label: (overlayRow ?? selectedRow)?.label,
                onToggle: toggleOverlay,
              }}
              follow={rows.length ? follow : undefined}
            />
          </div>
        </div>
        <div
          className="dkTlScroll"
          ref={scroll}
          onScroll={(e) => {
            if (heads.current)
              heads.current.scrollTop = e.currentTarget.scrollTop;
          }}
        >
          <div className="dkTlContent" style={{ width }}>
            <div className="dkTlRulerRow">
              <Ruler
                scale={scale}
                endTicks={end}
                playheadTicks={app.playheadTicks}
                onSeek={app.seek}
              />
            </div>
            <div className="dkTlRows">
              <ClipTrack
                app={app}
                scale={scale}
                selectedID={selection.clipID}
                onSelect={(id) => select(id)}
                onMenu={(clipID, x, y) => {
                  // Keep a curve of the right-clicked clip selected, so Split
                  // from the menu carries that lane to the right half just as
                  // the S shortcut does; another clip's curve is cleared.
                  select(
                    clipID,
                    selection.clipID === clipID ? selection.laneID : null,
                  );
                  setMenu({ clipID, x, y });
                }}
              />
              {rows.map((row) => (
                <LaneRow
                  key={row.key}
                  entries={row.entries}
                  label={row.label}
                  scale={scale}
                  expanded={isOpen(row)}
                  height={rowHeight(row)}
                  onResize={(height) => resizeRow(row.key, height)}
                  selected={isRowSelected(row)}
                  format={laneFormat(row.entries[0].lane)}
                  onAddKey={(lane, time, value) =>
                    app.edit(
                      "Add keyframe · " + laneLabel(lane),
                      () => writeKey(lane, time, value),
                      true,
                    )
                  }
                  onMoveKey={(lane, id, time, value) =>
                    app.edit(
                      "Move keyframe · " + laneLabel(lane),
                      () => moveKey(lane, id, time, value),
                      true,
                    )
                  }
                  onDeleteKey={(lane, id) => {
                    const i = lane.keyframes.findIndex((k) => k.id === id);
                    if (i <= 0 || i === lane.keyframes.length - 1) {
                      app.toast("The first and last keyframes stay");
                      return;
                    }
                    app.edit(
                      "Remove keyframe · " + laneLabel(lane),
                      () => deleteKey(lane, id),
                      true,
                    );
                  }}
                  onBendKey={(lane, id, bend) =>
                    app.edit(
                      "Bend curve · " + laneLabel(lane),
                      () => bendKey(lane, id, bend),
                      true,
                    )
                  }
                  onGesture={(phase) =>
                    phase === "begin" ? app.begin() : app.end()
                  }
                  onSelect={(lane) => select(laneClip(row, lane), lane.id)}
                />
              ))}
              <AudioRow
                app={app}
                scale={scale}
                height={audioHeight}
                onResize={setAudioHeight}
                overlay={overlay}
              />
              {end > 0 && (
                <Playhead
                  scale={scale}
                  playheadTicks={Math.min(app.playheadTicks, end)}
                  height={rowsHeight}
                />
              )}
            </div>
          </div>
        </div>
      </div>
      {menu && (
        <ContextMenu
          items={items(menu.clipID)}
          x={menu.x}
          y={menu.y}
          label="Clip actions"
          onClose={() => setMenu(null)}
        />
      )}
    </section>
  );
}
