// The clip row of the one-axis timeline. Clips sit back to back on the shared
// TimeScale; the track starts at tick 0 (the header column is the caller's).
import {
  useEffect,
  useLayoutEffect,
  useRef,
  useState,
  type CSSProperties,
  type KeyboardEvent,
  type PointerEvent,
} from "react";
import type { Clip } from "../../document";
import { total, uid } from "../../timeline";
import {
  TICKS,
  metrics,
  pxToTicks,
  ticksToPx,
  type ClipTrackProps,
} from "../contracts";
import { reorderIndex, snap, starts, trimEnd, trimStart } from "./clipMath";
import "./clip-track.css";

/** One frame at 30 fps, as the ruler steps. */
const FRAME = 20;
/** Pointer travel before a press on a clip becomes a reorder drag. */
const DRAG_SLOP = 4;
/** Trim edges snap to the playhead and whole seconds within this distance. */
const SNAP_PX = 6;
/** Room after the last clip for the add button and a click-to-deselect gap. */
const TAIL_PX = 240;
/** Length of a clip added from the trailing button. */
const NEW_CLIP_TICKS = 3 * TICKS;

type Move = {
  kind: "move";
  id: string;
  pointer: number;
  x: number;
  dx: number;
  active: boolean;
};
type Trim = {
  kind: "trim";
  id: string;
  pointer: number;
  edge: "start" | "end";
  x: number;
  /** Axis position of the dragged edge when the drag began. */
  base: number;
  durationTicks: number;
  sourceStartTicks: number;
};

const seconds = (ticks: number) => (ticks / TICKS).toFixed(2) + "s";

export function ClipTrack({
  app,
  scale,
  selectedID,
  onSelect,
  onMenu,
}: ClipTrackProps) {
  const show = app.doc.play.show,
    clips = show.clips,
    scenes = show.scenes;
  const [drag, setDrag] = useState<Move | Trim | null>(null);
  const dragRef = useRef<Move | Trim | null>(null);
  const swallowClick = useRef(false);
  const keyMenuAt = useRef(-Infinity);
  const refocus = useRef<string | null>(null);
  const buttons = useRef(new Map<string, HTMLButtonElement>());

  // Reordering moves DOM nodes, which drops focus; put it back on the clip.
  useLayoutEffect(() => {
    if (!refocus.current) return;
    buttons.current.get(refocus.current)?.focus();
    refocus.current = null;
  });

  const update = (next: Move | Trim | null) => {
    dragRef.current = next;
    setDrag(next);
  };
  const sceneOf = (c: Clip) => scenes.find((s) => s.id === c.sceneID);
  const indexOf = (id: string) => clips.findIndex((c) => c.id === id);
  const at = starts(clips);
  const end = total(clips);

  /* ── Reorder ─────────────────────────────────────────────────────────── */

  const target = (m: Move) => {
    const i = indexOf(m.id);
    if (i < 0) return -1;
    const centre = at[i] + clips[i].durationTicks / 2 + pxToTicks(m.dx, scale);
    return reorderIndex(clips, i, centre);
  };
  const moveTo = (id: string, to: number, label: string) => {
    const from = indexOf(id);
    if (from < 0 || to < 0 || to >= clips.length || from === to) return;
    refocus.current =
      document.activeElement === buttons.current.get(id) ? id : null;
    app.edit(
      label,
      () => {
        const list = app.doc.play.show.clips;
        const i = list.findIndex((c) => c.id === id);
        list.splice(to, 0, list.splice(i, 1)[0]);
      },
      true,
    );
  };

  const bodyDown = (e: PointerEvent<HTMLButtonElement>, c: Clip) => {
    if (e.button !== 0 || dragRef.current) return;
    swallowClick.current = false;
    e.currentTarget.setPointerCapture(e.pointerId);
    update({
      kind: "move",
      id: c.id,
      pointer: e.pointerId,
      x: e.clientX,
      dx: 0,
      active: false,
    });
  };
  const bodyMove = (e: PointerEvent<HTMLButtonElement>) => {
    const m = dragRef.current;
    if (m?.kind !== "move" || m.pointer !== e.pointerId) return;
    const dx = e.clientX - m.x;
    if (!m.active && Math.abs(dx) <= DRAG_SLOP) return;
    update({ ...m, dx, active: true });
  };
  const bodyUp = (e: PointerEvent<HTMLButtonElement>) => {
    const m = dragRef.current;
    if (m?.kind !== "move" || m.pointer !== e.pointerId) return;
    update(null);
    if (!m.active) return;
    swallowClick.current = true;
    moveTo(m.id, target(m), "Reorder clip");
    onSelect(m.id);
  };
  const cancel = () => {
    const d = dragRef.current;
    if (!d) return;
    if (d.kind === "move") swallowClick.current = d.active;
    else {
      // An abandoned trim puts the clip back as it was when the drag began.
      const clip = app.doc.play.show.clips.find((c) => c.id === d.id);
      if (clip)
        app.edit(
          "Trim clip",
          () =>
            Object.assign(clip, {
              durationTicks: d.durationTicks,
              sourceStartTicks: d.sourceStartTicks,
            }),
          true,
        );
      app.end();
    }
    update(null);
  };

  // Escape abandons a reorder or trim drag wherever focus is.
  const dragging = !!drag;
  useEffect(() => {
    if (!dragging) return;
    const onKey = (e: globalThis.KeyboardEvent) => {
      if (e.key !== "Escape" || !dragRef.current) return;
      e.preventDefault();
      e.stopPropagation();
      cancel();
    };
    window.addEventListener("keydown", onKey, true);
    return () => window.removeEventListener("keydown", onKey, true);
  }, [dragging]);

  /* ── Trim ────────────────────────────────────────────────────────────── */

  const trimDown = (
    e: PointerEvent<HTMLSpanElement>,
    c: Clip,
    edge: "start" | "end",
  ) => {
    if (e.button !== 0 || dragRef.current) return;
    e.preventDefault();
    e.stopPropagation();
    e.currentTarget.setPointerCapture(e.pointerId);
    const i = indexOf(c.id);
    app.begin();
    update({
      kind: "trim",
      id: c.id,
      pointer: e.pointerId,
      edge,
      x: e.clientX,
      base: edge === "start" ? at[i] : at[i] + c.durationTicks,
      durationTicks: c.durationTicks,
      sourceStartTicks: c.sourceStartTicks,
    });
  };
  const trimMove = (e: PointerEvent<HTMLSpanElement>) => {
    const t = dragRef.current;
    if (t?.kind !== "trim" || t.pointer !== e.pointerId) return;
    const raw = t.base + pxToTicks(e.clientX - t.x, scale);
    const edge = e.altKey
      ? raw
      : snap(
          raw,
          [app.playheadTicks, Math.round(raw / TICKS) * TICKS],
          pxToTicks(SNAP_PX, scale),
        );
    const live = findClip(t.id);
    // Undo or a project load can take the clip away mid-drag.
    if (!live) return;
    const original = {
      ...live,
      durationTicks: t.durationTicks,
      sourceStartTicks: t.sourceStartTicks,
    };
    const next =
      t.edge === "end"
        ? trimEnd(original, edge - t.base)
        : trimStart(original, edge - t.base);
    app.edit("Trim clip", () => Object.assign(findClip(t.id)!, next), true);
  };
  const trimUp = (e: PointerEvent<HTMLSpanElement>) => {
    const t = dragRef.current;
    if (t?.kind !== "trim" || t.pointer !== e.pointerId) return;
    app.end();
    update(null);
  };
  const findClip = (id: string) =>
    app.doc.play.show.clips.find((c) => c.id === id);

  /* ── Keyboard and menu ───────────────────────────────────────────────── */

  const menuFromKeys = (el: HTMLElement, c: Clip) => {
    const r = el.getBoundingClientRect();
    keyMenuAt.current = performance.now();
    onMenu(c.id, r.left + Math.min(16, r.width / 2), r.bottom);
  };
  const keyDown = (e: KeyboardEvent<HTMLButtonElement>, c: Clip) => {
    if ((e.shiftKey && e.key === "F10") || e.key === "ContextMenu") {
      e.preventDefault();
      menuFromKeys(e.currentTarget, c);
      return;
    }
    const step = e.key === "ArrowLeft" ? -1 : e.key === "ArrowRight" ? 1 : 0;
    if (!step || e.metaKey || e.ctrlKey) return;
    if (e.altKey && !e.shiftKey) {
      e.preventDefault();
      moveTo(c.id, indexOf(c.id) + step, "Move clip");
    } else if (e.shiftKey && !e.altKey) {
      e.preventDefault();
      const next = trimEnd(c, step * FRAME);
      if (next.durationTicks !== c.durationTicks)
        app.edit("Trim clip", () => Object.assign(findClip(c.id)!, next), true);
    }
  };

  const add = () => {
    const scene = scenes.find((s) => s.id === show.activeSceneID) ?? scenes[0];
    if (!scene) return;
    const c: Clip = {
      id: uid(),
      sceneID: scene.id,
      durationTicks: NEW_CLIP_TICKS,
      sourceStartTicks: 0,
      apexParamLanes: [],
    };
    app.edit("Add clip", () => app.doc.play.show.clips.push(c), true);
    onSelect(c.id);
  };

  /* ── Layout ──────────────────────────────────────────────────────────── */

  // While a reorder drag is live, the other clips take the places they would
  // have after the drop and the dragged one follows the pointer.
  const moving = drag?.kind === "move" && drag.active ? drag : null;
  const left = new Map<string, number>();
  let marker: number | null = null;
  if (moving) {
    const from = indexOf(moving.id),
      to = target(moving);
    const preview = clips.slice();
    preview.splice(to, 0, preview.splice(from, 1)[0]);
    starts(preview).forEach((s, i) => left.set(preview[i].id, s));
    marker = left.get(moving.id)!;
  } else clips.forEach((c, i) => left.set(c.id, at[i]));
  const activeScene =
    scenes.find((s) => s.id === show.activeSceneID) ?? scenes[0];

  return (
    <div
      className={
        "dkClipTrack" +
        (drag ? " dkClipTrackBusy" : "") +
        (moving ? " dkClipTrackMoving" : "")
      }
      role="group"
      aria-label="Clips"
      style={{ height: metrics.clip, width: ticksToPx(end, scale) + TAIL_PX }}
      onClick={(e) => {
        if (e.target === e.currentTarget) onSelect(null);
      }}
    >
      {clips.map((c, i) => {
        const scene = sceneOf(c);
        const name = scene?.name ?? "Missing scene";
        const dragged = moving?.id === c.id;
        const x =
          ticksToPx(dragged ? at[i] : left.get(c.id)!, scale) +
          (dragged ? moving!.dx : 0);
        const selected = c.id === selectedID;
        return (
          <div
            key={c.id}
            className={
              "dkClip" +
              (selected ? " dkClipSelected" : "") +
              (dragged ? " dkClipDragging" : "")
            }
            data-clip-id={c.id}
            style={
              {
                left: x,
                width: ticksToPx(c.durationTicks, scale),
                "--dk-scene": scene?.color ?? "var(--muted)",
              } as CSSProperties
            }
          >
            <button
              type="button"
              ref={(el) => {
                if (el) buttons.current.set(c.id, el);
                else buttons.current.delete(c.id);
              }}
              className="dkClipBody"
              aria-pressed={selected}
              aria-label={
                name +
                ", " +
                seconds(c.durationTicks) +
                ", clip " +
                (i + 1) +
                " of " +
                clips.length
              }
              onPointerDown={(e) => bodyDown(e, c)}
              onPointerMove={bodyMove}
              onPointerUp={bodyUp}
              onPointerCancel={cancel}
              onLostPointerCapture={(e) => {
                const m = dragRef.current;
                if (m?.kind === "move" && m.pointer === e.pointerId)
                  update(null);
              }}
              onClick={() => {
                if (swallowClick.current) {
                  swallowClick.current = false;
                  return;
                }
                onSelect(c.id);
              }}
              onContextMenu={(e) => {
                e.preventDefault();
                // The menu keys already opened it; skip the browser's echo.
                if (performance.now() - keyMenuAt.current < 400) return;
                onMenu(c.id, e.clientX, e.clientY);
              }}
              onKeyDown={(e) => keyDown(e, c)}
            >
              <span className="dkClipName">{name}</span>
              <span className="dkClipTime">{seconds(c.durationTicks)}</span>
            </button>
            {(["start", "end"] as const).map((edge) => (
              <span
                key={edge}
                className="dkClipTrim"
                data-trim={edge}
                title={edge === "start" ? "Trim start" : "Trim end"}
                aria-hidden="true"
                onPointerDown={(e) => trimDown(e, c, edge)}
                onPointerMove={trimMove}
                onPointerUp={trimUp}
                onPointerCancel={cancel}
                onLostPointerCapture={trimUp}
              />
            ))}
          </div>
        );
      })}
      {marker !== null && (
        <i
          className="dkClipMarker"
          aria-hidden="true"
          style={{ left: ticksToPx(marker, scale) }}
        />
      )}
      {activeScene && (
        <button
          type="button"
          className="dkClipAdd"
          style={{ left: ticksToPx(end, scale) + 8 }}
          onClick={add}
        >
          + Add {activeScene.name}
        </button>
      )}
    </div>
  );
}
