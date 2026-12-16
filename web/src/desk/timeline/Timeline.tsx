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
import { evaluate, isFX, lanesOf, total, type AnyLane } from "../../timeline";
import { ContextMenu } from "../ContextMenu";
import {
  metrics,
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
import { AudioHeader, AudioRow } from "./AudioRow";
import { ClipTrack } from "./ClipTrack";
import { clipActions } from "./clipActions";
import { starts } from "./clipMath";
import { DurationField } from "./DurationField";
import { LaneHeader } from "./LaneHeader";
import { LaneRow } from "./LaneRow";
import { Playhead, Ruler, rulerTail } from "./Ruler";
import { clampScale, useViewport, ZOOM_STEP } from "./viewport";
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

/** Adds a keyframe under the playhead, or removes the interior one there. */
export function toggleLaneKey(app: Studio, ref: LaneRef) {
  const time = inside(app, ref),
    name = laneLabel(ref.lane);
  if (time === null) {
    app.toast("Move the playhead over this clip to add a keyframe");
    return;
  }
  const key = keyAt(ref.lane, time);
  if (!key) {
    app.edit(
      "Add keyframe · " + name,
      () => writeKey(ref.lane, time, evaluate(ref.lane, time)),
      true,
    );
    return;
  }
  const i = ref.lane.keyframes.indexOf(key);
  if (i === 0 || i === ref.lane.keyframes.length - 1) {
    app.toast("The first and last keyframes stay");
    return;
  }
  app.edit(
    "Remove keyframe · " + name,
    () => deleteKey(ref.lane, key.id),
    true,
  );
}

/** Moves the playhead to the lane's previous (-1) or next (1) keyframe. */
export function stepLaneKey(app: Studio, ref: LaneRef, dir: -1 | 1) {
  const local = (app.playheadTicks - ref.startTicks) / ref.clip.durationTicks;
  const key = neighbourKey(ref.lane, local, dir);
  if (key)
    app.seek(ref.startTicks + Math.round(key.time * ref.clip.durationTicks));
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
  const [expanded, setExpanded] = useState<ReadonlySet<string>>(new Set());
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

  const named = clips.flatMap((clip, i) => {
    const scene = sceneOf(clip),
      many = (scene?.slots.length ?? 0) > 1;
    return lanesOf(clip).map((lane) => {
      const slot = scene?.slots.find((s) => s.slotID === lane.slotID);
      return {
        ref: { clip, lane, startTicks: at[i] } as LaneRef,
        name: (many && slot ? slot.name + " " : "") + laneLabel(lane),
        index: i,
        open: expanded.has(lane.id),
      };
    });
  });
  // The clip number is added only where two clips animate the same thing.
  const rows = named.map((row) => ({
    ...row,
    label: named.some((r) => r.name === row.name && r.index !== row.index)
      ? row.name + " · " + (row.index + 1)
      : row.name,
  }));
  const rowsHeight =
    metrics.clip +
    rows.reduce((h, r) => h + (r.open ? metrics.curve : metrics.lane), 0) +
    metrics.audio;
  const track = show.apexAudioTrack;
  const width = Math.max(
    Math.ceil(ticksToPx(end, scale)) + rulerTail,
    track ? Math.ceil(ticksToPx(track.durationSeconds * 600, scale)) : 0,
  );

  const select = (clipID: string | null, laneID: string | null = null) =>
    onSelection({ clipID, laneID });
  const toggle = (id: string) =>
    setExpanded((set) => {
      const next = new Set(set);
      if (!next.delete(id)) next.add(id);
      return next;
    });

  // On the desktop a scene is edited where it plays: "Open scene" brings the
  // playhead onto the clip, which recalls its scene into the Inspector.
  const items = (clipID: string): MenuItem[] =>
    clipActions(app, clipID).map((item) =>
      item.id === "open" && !("separator" in item)
        ? {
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
          }
        : item,
    );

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
            {rows.map(({ ref, label, open }) => {
              const time = inside(app, ref),
                format = laneFormat(ref.lane);
              const local = clamp(
                (app.playheadTicks - ref.startTicks) / ref.clip.durationTicks,
              );
              return (
                <div
                  key={ref.lane.id}
                  className="dkTlHeadCell"
                  style={{ height: open ? metrics.curve : metrics.lane }}
                >
                  <LaneHeader
                    label={label}
                    readout={format(evaluate(ref.lane, local))}
                    expanded={open}
                    selected={selection.laneID === ref.lane.id}
                    keyed={time !== null && !!keyAt(ref.lane, time)}
                    onToggleExpand={() => toggle(ref.lane.id)}
                    onToggleKey={() => toggleLaneKey(app, ref)}
                    onPrevKey={() => stepLaneKey(app, ref, -1)}
                    onNextKey={() => stepLaneKey(app, ref, 1)}
                    onRemove={() => {
                      if (selection.laneID === ref.lane.id)
                        select(selection.clipID);
                      removeLane(app, ref);
                    }}
                    onSelect={() => select(ref.clip.id, ref.lane.id)}
                  />
                </div>
              );
            })}
            <AudioHeader app={app} />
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
                  select(clipID);
                  setMenu({ clipID, x, y });
                }}
              />
              {rows.map(({ ref, open }) => (
                <LaneRow
                  key={ref.lane.id}
                  clip={ref.clip}
                  lane={ref.lane}
                  clipStartPx={ticksToPx(ref.startTicks, scale)}
                  scale={scale}
                  expanded={open}
                  selected={selection.laneID === ref.lane.id}
                  format={laneFormat(ref.lane)}
                  onAddKey={(time, value) =>
                    app.edit(
                      "Add keyframe · " + laneLabel(ref.lane),
                      () => writeKey(ref.lane, time, value),
                      true,
                    )
                  }
                  onMoveKey={(id, time, value) =>
                    app.edit(
                      "Move keyframe · " + laneLabel(ref.lane),
                      () => moveKey(ref.lane, id, time, value),
                      true,
                    )
                  }
                  onDeleteKey={(id) => {
                    const i = ref.lane.keyframes.findIndex((k) => k.id === id);
                    if (i <= 0 || i === ref.lane.keyframes.length - 1) {
                      app.toast("The first and last keyframes stay");
                      return;
                    }
                    app.edit(
                      "Remove keyframe · " + laneLabel(ref.lane),
                      () => deleteKey(ref.lane, id),
                      true,
                    );
                  }}
                  onBendKey={(id, bend) =>
                    app.edit(
                      "Bend curve · " + laneLabel(ref.lane),
                      () => bendKey(ref.lane, id, bend),
                      true,
                    )
                  }
                  onGesture={(phase) =>
                    phase === "begin" ? app.begin() : app.end()
                  }
                  onSelect={() => select(ref.clip.id, ref.lane.id)}
                />
              ))}
              <AudioRow app={app} scale={scale} />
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
