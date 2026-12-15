import { requestName } from "./requestName";
import { useRef, useState, useEffect, type PointerEvent } from "react";
import {
  ChevronUp,
  ChevronDown,
  Undo2,
  Redo2,
  Repeat2,
  Play,
  Pause,
  SkipBack,
  Music2,
  Layers3,
  GripHorizontal,
} from "lucide-react";
import { type Scene, type Slot } from "./document";
import { dials, effects, type Dial, type Spec } from "./catalog";
import { clamp } from "./geometry";
import { Pod, type Props } from "./controls";
import { DialogHost, notice } from "./desk/Dialog";
import {
  params,
  laneFor,
  fxLaneFor,
  lanesOf,
  laneName,
  isFX,
  type AnyLane,
  evaluate,
  resolve,
  total,
  tracks,
  split,
  fork,
  uid,
} from "./timeline";
import "./show.css";
const colors = [
  "#8B5CF6",
  "#34D399",
  "#38BDF8",
  "#F59E0B",
  "#F43F5E",
  "#A78BFA",
  "#2DD4BF",
  "#FB7185",
];
const two = (n: number) => String(Math.floor(n)).padStart(2, "0");
const clock = (t: number) =>
  two(t / 36000) + ":" + two((t / 600) % 60) + "." + two((t % 600) / 6);
export function Show({ app, docked = false }: Props & { docked?: boolean }) {
  const [height, resize] = useState(() => {
    if (docked) {
      try {
        const saved = Number(localStorage.getItem("mapper.timeline.height"));
        if (Number.isFinite(saved) && saved >= 92) return saved;
      } catch {
        /* Storage may be disabled. */
      }
    }
    return 246;
  });
  const timeline = useRef<HTMLElement>(null);
  const [fitCurves, setFitCurves] = useState(false);
  const changeHeight = (next: number) => {
    const h = clamp(next, 92, Math.max(92, innerHeight - 350));
    setFitCurves(false);
    resize(h);
    try {
      localStorage.setItem("mapper.timeline.height", String(h));
    } catch {
      /* Resizing still works without storage. */
    }
  };
  const p = app.doc.play,
    show = p.show,
    { clips, scenes } = show,
    t = app.playheadTicks,
    end = total(clips),
    hit = resolve(clips, t);
  const activeScene =
    scenes.find((s) => s.id === show.activeSceneID) ?? scenes[0];
  const [id, select] = useState(""),
    [slotID, slotSelect] = useState(""),
    [laneID, laneSelect] = useState(""),
    [detent, set] = useState(1),
    [zoom, scale] = useState(72),
    [duration, dur] = useState(3);
  const dockHeight = !detent
    ? 92
    : detent === 2 && fitCurves
      ? Math.max(height, 482)
      : height;
  const clip = clips.find((c) => c.id === id) ?? hit?.clip ?? clips[0],
    index = clips.indexOf(clip),
    start = total(clips.slice(0, index)),
    scene = scenes.find((s) => s.id === clip?.sceneID) ?? scenes[0],
    slot =
      scene.slots.find((s) => s.slotID === slotID) ??
      scene.slots[scene.activeSlotIndex];
  const lanes = (clip ? lanesOf(clip) : []).filter(
      (l) => l.slotID === slot.slotID,
    ),
    lane = lanes.find((l) => l.id === laneID) ?? lanes[0];
  const scroller = useRef<HTMLDivElement>(null),
    grip = useRef(0),
    drag = useRef({ x: 0, t: 0, time: 0 }),
    touch = useRef(new Map<number, [number, number]>()),
    pinched = useRef(false),
    ignoreClick = useRef(false),
    scrolling = useRef(false),
    initialScroll = useRef(0),
    pinch = useRef({ zoom, x: 0, y: 0 }),
    pointer = useRef("");
  const edit = (label: string, fn: () => void) =>
    app.edit(
      label,
      () => {
        app.isPlaying = false;
        fn();
        app.playheadTicks = Math.min(app.playheadTicks, total(clips));
      },
      true,
    );
  function seek(ticks: number) {
    app.isTimelinePreviewActive = true;
    app.playheadTicks = clamp(Math.round(ticks), 0, end);
    app.follow();
    app.refresh();
  }
  const scrubbing = (e: PointerEvent<HTMLElement>) => {
    const r = e.currentTarget.getBoundingClientRect();
    select("");
    seek(((e.clientX - r.left) / r.width) * end);
  };
  function cue(s: Scene) {
    p.slots = structuredClone(s.slots);
    p.activeSlotIndex = s.activeSlotIndex;
    show.activeSceneID = s.id;
  }
  function recall(s: Scene, back = false) {
    edit("Recall " + s.name, () => cue(s));
    app.editingReturnTicks = back ? t : null;
    app.switchMode("Deck");
  }
  function append(s: Scene) {
    const c = {
      id: uid(),
      sceneID: s.id,
      sourceStartTicks: 0,
      durationTicks: 1800,
      apexParamLanes: [],
    };
    edit("Add clip", () => clips.push(c));
    select(c.id);
    set(1);
    app.switchMode("Show");
    seek(end);
  }
  function addLane(param: (typeof params)[number], c = clip, s = slot) {
    let l = c.apexParamLanes.find(
      (l) => l.slotID === s.slotID && l.param === param,
    );
    if (!l) {
      l = laneFor(s, param);
      edit("Add " + param, () => c.apexParamLanes.push(l!));
    }
    laneSelect(l.id);
  }
  // Adds a curve for one effect dial. The scene is left unchanged: when the
  // slot lacks the effect, playback supplies it from the curve (see setFX).
  function addFXLane(e: Spec, d: Dial, c = clip, s = slot) {
    let l = c.apexFXLanes?.find(
      (l) => l.slotID === s.slotID && l.effect === e.kind && l.key === d.key,
    );
    if (!l) {
      const bank = scenes.find((x) => x.id === c.sceneID)!;
      edit("Animate " + e.label, () => {
        const target = bank.slots.find((v) => v.slotID === s.slotID);
        l = fxLaneFor(target ?? s, e, d);
        (c.apexFXLanes ??= []).push(l);
      });
    }
    if (l) laneSelect(l.id);
  }
  function expand(c = clip) {
    if (!c) {
      app.open("Scenes");
      return;
    }
    select(c.id);
    set(2);
    if (docked && detent !== 2) setFitCurves(true);
    const bank = scenes.find((s) => s.id === c.sceneID)!,
      v = bank.slots[bank.activeSlotIndex];
    // Opening a clip only shows its curves; nothing is added until one is picked.
    slotSelect(v.slotID);
  }
  useEffect(() => {
    if (app.panel === "Curves" || (docked && app.targetLane)) {
      if (hit) {
        expand(hit.clip);
        const last = lanesOf(hit.clip).find((l) => l.id === app.targetLane);
        app.targetLane = "";
        if (last) {
          slotSelect(last.slotID);
          laneSelect(last.id);
        }
        if (app.panel === "Curves") app.open("");
      } else app.open("Scenes");
    }
  }, [app.panel, app.targetLane]);
  useEffect(() => {
    app.refresh();
    if (docked && detent === 2)
      timeline.current
        ?.querySelector(".automation")
        ?.scrollIntoView({ block: "nearest" });
  }, [detent, laneID]);
  useEffect(() => {
    // Audio and empty track space can release outside the scroller.
    const release = (event: globalThis.PointerEvent) => {
      touch.current.delete(event.pointerId);
    };
    window.addEventListener("pointerup", release, true);
    window.addEventListener("pointercancel", release, true);
    return () => {
      window.removeEventListener("pointerup", release, true);
      window.removeEventListener("pointercancel", release, true);
    };
  }, []);
  useEffect(() => {
    const el = scroller.current;
    if (!el || !app.isPlaying) return;
    const x = (t / 600) * zoom;
    if (x > el.scrollLeft + el.clientWidth - 14 || x < el.scrollLeft)
      el.scrollLeft = Math.max(0, x - el.clientWidth * 0.25);
  }, [t, zoom]);
  function reorder<T>(items: T[], from: number, to: number) {
    if (from !== to && to >= 0 && to < items.length)
      edit("Reorder", () => items.splice(to, 0, items.splice(from, 1)[0]));
  }
  function swatches(s: Scene) {
    return (
      <div className="swatches">
        {colors.map((c) => (
          <button
            title={c}
            key={c}
            aria-pressed={s.color === c}
            onClick={() => edit("Scene color", () => (s.color = c))}
          >
            <i style={{ background: c }} />
          </button>
        ))}
      </div>
    );
  }
  function capture() {
    const current = app.current().play;
    const s = {
      id: uid(),
      name: "Scene " + (scenes.length + 1),
      color: colors[scenes.length % 8],
      slots: current.slots.map((v) => ({
        ...structuredClone(v),
        slotID: uid(),
      })),
      activeSlotIndex: current.activeSlotIndex,
    };
    edit("Capture scene", () => scenes.push(s));
    app.toast("Captured " + s.name);
  }
  function keyEdit(e: PointerEvent<SVGSVGElement>, down: boolean, l: AnyLane) {
    const r = e.currentTarget.getBoundingClientRect(),
      x = clamp((e.clientX - r.left) / r.width),
      y = clamp(1 - (e.clientY - r.top) / r.height),
      keys = l.keyframes;
    if (down) {
      e.currentTarget.setPointerCapture(e.pointerId);
      app.begin();
      const nearest = keys
        .slice()
        .sort((a, b) => Math.abs(a.time - x) - Math.abs(b.time - x))[0];
      if (Math.abs(nearest.time - x) * r.width < 18)
        pointer.current = nearest.id;
      else {
        const k = { id: uid(), time: clamp(x, 0.02, 0.98), value: y };
        pointer.current = k.id;
        edit("Insert keyframe", () => {
          keys.push(k);
          keys.sort((a, b) => a.time - b.time);
        });
      }
    }
    const i = keys.findIndex((k) => k.id === pointer.current);
    if (i < 0) return;
    edit("Keyframe", () => {
      if (i > 0 && i < keys.length - 1) {
        const lo = Math.max(0.02, keys[i - 1].time + 0.001),
          hi = Math.min(0.98, keys[i + 1].time - 0.001);
        if (lo <= hi) keys[i].time = clamp(x, lo, hi);
      }
      keys[i].value = y;
    });
    seek(start + keys[i].time * clip.durationTicks);
  }
  function importAudio(file: File) {
    const url = URL.createObjectURL(file),
      audio = new Audio(url);
    audio.onloadedmetadata = () => {
      if (!Number.isFinite(audio.duration))
        return app.toast("Audio duration unavailable");
      tracks.get(file.name)?.pause();
      tracks.set(file.name, audio);
      edit(
        "Import audio",
        () =>
          (show.apexAudioTrack = {
            fileName: file.name,
            displayName: file.name,
            durationSeconds: audio.duration,
            volume: 1,
          }),
      );
      app.toast("Added " + file.name);
    };
    audio.onerror = () => {
      URL.revokeObjectURL(url);
      app.toast("Cannot decode audio in this browser");
    };
  }
  const dragScale = () =>
    docked
      ? 1
      : app.frame.clientWidth / app.frame.getBoundingClientRect().width;
  const track = show.apexAudioTrack;
  const step =
    [0.5, 1, 2, 5, 10, 15, 30, 60, 120, 300].find((n) => n * zoom >= 60) ?? 300;
  const [scroll, setScroll] = useState(0);
  const width = (end * zoom) / 600;
  const first = Math.floor(scroll / zoom / step);
  return (
    <>
      <DialogHost app={app} />
      {app.mode === "Deck" &&
        app.editingReturnTicks !== null &&
        (!app.focus || !app.panel) && (
          <button
            className={docked ? "dtReturn" : "glass backShow"}
            onClick={() => {
              const saved = app.editingReturnTicks!;
              app.editingReturnTicks = null;
              app.switchMode("Show");
              seek(saved);
            }}
          >
            Return to timeline
          </button>
        )}
      {!docked && app.focus && app.mode === "Show" && !end && (
        <section className="sequence glass focusStart">
          <h2>Start your show</h2>
          <p>Arrange scenes in the order you want them to play.</p>
          <button className="addScene" onClick={() => append(activeScene)}>
            Add {activeScene.name} to timeline
          </button>
          <div className="row">
            <button onClick={() => app.open("Scenes")}>Choose scene</button>
            <button disabled={!app.canUndo} onClick={app.undo}>
              Undo
            </button>
            <button disabled={!app.canRedo} onClick={app.redo}>
              Redo
            </button>
          </div>
        </section>
      )}
      {(docked || (app.mode === "Show" && (!app.focus || end > 0))) && (
        <>
          {!docked && (
            <button
              className="glass sceneCue"
              onClick={() => app.open("Scenes")}
            >
              <Layers3 />
              {scenes.find((s) => s.id === hit?.clip.sceneID)?.name ?? "Scenes"}
            </button>
          )}
          <section
            ref={timeline}
            aria-label={docked ? "Timeline" : undefined}
            style={docked ? { height: dockHeight } : undefined}
            className={docked ? "dtTimeline" : "glass sequence detent" + detent}
          >
            {docked && (
              <div
                role="separator"
                aria-label="Resize timeline"
                aria-orientation="horizontal"
                aria-valuenow={Math.min(
                  dockHeight,
                  Math.max(92, innerHeight - 350),
                )}
                aria-valuemin={92}
                aria-valuemax={Math.max(92, innerHeight - 350)}
                tabIndex={0}
                className="dtTimelineResize"
                onPointerDown={(e) => {
                  grip.current = e.clientY + timeline.current!.clientHeight;
                  e.currentTarget.setPointerCapture(e.pointerId);
                }}
                onPointerMove={(e) => {
                  if (!e.currentTarget.hasPointerCapture(e.pointerId)) return;
                  if (!detent) set(1);
                  changeHeight(grip.current - e.clientY);
                }}
                onKeyDown={(e) => {
                  if (e.key !== "ArrowUp" && e.key !== "ArrowDown") return;
                  e.preventDefault();
                  e.stopPropagation();
                  if (!detent) set(1);
                  changeHeight(
                    timeline.current!.clientHeight +
                      (e.key === "ArrowUp" ? 24 : -24),
                  );
                }}
              />
            )}
            <div className="row">
              {docked && (
                <>
                  <strong>Timeline</strong>
                  <button
                    title={detent ? "Collapse timeline" : "Expand timeline"}
                    onClick={() => {
                      set(detent ? 0 : 1);
                    }}
                  >
                    {detent ? <ChevronDown /> : <ChevronUp />}
                  </button>
                  <button onClick={() => app.open("Scenes")}>Scenes</button>
                  {end > 0 && (
                    <button onClick={() => append(activeScene)}>
                      + Add {activeScene.name}
                    </button>
                  )}
                </>
              )}
              <button title="Restart" disabled={!end} onClick={() => seek(0)}>
                <SkipBack />
              </button>
              <button
                title={app.isPlaying ? "Pause" : "Play"}
                className="on"
                disabled={!end}
                onClick={() => {
                  if (t >= end) seek(0);
                  app.isPlaying = !app.isPlaying;
                  app.isTimelinePreviewActive = true;
                  app.follow();
                  app.refresh();
                }}
              >
                {app.isPlaying ? <Pause /> : <Play />}
              </button>
              <button
                title="Loop"
                className={app.isLooping ? "on" : ""}
                onClick={() => {
                  app.isLooping = !app.isLooping;
                  app.refresh();
                }}
              >
                <Repeat2 />
              </button>
              <code>
                {clock(t)} / {clock(end)}
              </code>
              {!docked && (
                <button
                  title="Resize timeline"
                  style={{ touchAction: "none" }}
                  onPointerDown={(e) => {
                    grip.current = e.clientY;
                    e.currentTarget.setPointerCapture(e.pointerId);
                  }}
                  onPointerUp={(e) => {
                    const dy = e.clientY - grip.current;
                    set(
                      Math.abs(dy) < 20
                        ? (detent + 1) % 3
                        : clamp(detent - Math.sign(dy), 0, 2),
                    );
                  }}
                  onClick={(e) => {
                    if (!e.detail) set((detent + 1) % 3);
                  }}
                >
                  <GripHorizontal />
                </button>
              )}
            </div>
            <input
              aria-label="Scrub show"
              type="range"
              min={0}
              max={end}
              value={t}
              onChange={(e) => {
                select("");
                seek(+e.target.value);
              }}
            />
            {detent > 0 && (
              <>
                <div className="row transport">
                  {docked ? null : (
                    <>
                      <button
                        title="Timeline undo"
                        disabled={!app.canUndo}
                        onClick={app.undo}
                      >
                        <Undo2 />
                      </button>
                      <button
                        title="Timeline redo"
                        disabled={!app.canRedo}
                        onClick={app.redo}
                      >
                        <Redo2 />
                      </button>
                      <button onClick={() => app.open("Scenes")}>
                        + Scene
                      </button>
                    </>
                  )}
                  <button title="Audio" onClick={() => app.open("Audio")}>
                    <Music2 />
                  </button>
                  {docked && <code>Zoom</code>}
                  <input
                    aria-label="Timeline zoom"
                    type="range"
                    min={12}
                    max={480}
                    value={zoom}
                    onChange={(e) => scale(+e.target.value)}
                  />
                  <button
                    title={detent === 2 ? "Collapse" : "Expand"}
                    onClick={() => (detent === 2 ? set(1) : expand())}
                  >
                    {detent === 2 ? <ChevronDown /> : <ChevronUp />}
                  </button>
                </div>
                {end > 0 ? (
                  <div
                    ref={scroller}
                    className="timeScroll"
                    style={
                      docked ? { backgroundSize: zoom + "px 100%" } : undefined
                    }
                    onScroll={(e) => setScroll(e.currentTarget.scrollLeft)}
                    onWheel={(e) => {
                      if (
                        (!docked || e.ctrlKey) &&
                        Math.abs(e.deltaY) > Math.abs(e.deltaX)
                      )
                        scale(
                          clamp(zoom * Math.exp(-e.deltaY * 0.002), 12, 480),
                        );
                    }}
                    onPointerDownCapture={(e) => {
                      const m = touch.current;
                      if (!m.size) {
                        pinched.current = false;
                        ignoreClick.current = false;
                        scrolling.current = false;
                        initialScroll.current = e.currentTarget.scrollLeft;
                      }
                      m.set(e.pointerId, [e.clientX, e.clientY]);
                      if (m.size === 2) {
                        // Keep the second contact even if zoom recycles its ruler tick.
                        e.currentTarget.setPointerCapture(e.pointerId);
                        pinched.current = true;
                        ignoreClick.current = true;
                        e.stopPropagation();
                        const [a, b] = [...m.values()];
                        const id = (e.target as Element).closest<HTMLElement>(
                          "[data-clip]",
                        )?.dataset.clip;
                        if (id != null) select(clips[+id].id);
                        pinch.current = {
                          zoom,
                          x: Math.abs(a[0] - b[0]),
                          y: Math.abs(a[1] - b[1]),
                        };
                      }
                    }}
                    onPointerMoveCapture={(e) => {
                      const m = touch.current;
                      if (!pinched.current) return;
                      e.stopPropagation();
                      if (m.size !== 2 || !m.has(e.pointerId)) return;
                      m.set(e.pointerId, [e.clientX, e.clientY]);
                      const [a, b] = [...m.values()],
                        q = pinch.current;
                      if (Math.abs(a[1] - b[1]) > q.y + 45) {
                        if (detent !== 2) expand();
                      } else if (q.x > 10)
                        scale(
                          clamp(
                            (q.zoom * Math.abs(a[0] - b[0])) / q.x,
                            12,
                            480,
                          ),
                        );
                    }}
                    onClickCapture={(e) => {
                      if (e.detail && ignoreClick.current) e.stopPropagation();
                    }}
                  >
                    <div style={{ width, position: "relative" }}>
                      <div
                        className={docked ? "ruler dtRuler" : "ruler"}
                        style={{ backgroundSize: (step * zoom) / 5 + "px 9px" }}
                        onPointerDown={(e) => {
                          e.currentTarget.setPointerCapture(e.pointerId);
                          scrubbing(e);
                        }}
                        onPointerMove={(e) => {
                          if (e.currentTarget.hasPointerCapture(e.pointerId))
                            scrubbing(e);
                        }}
                      >
                        {Array.from(
                          {
                            length:
                              Math.ceil(
                                (scroller.current?.clientWidth ||
                                  app.frame?.clientWidth ||
                                  1200) /
                                  (zoom * step),
                              ) + 2,
                          },
                          (_, j) => j + first,
                        )
                          .filter((j) => j * step * 600 < end)
                          .map((j) => (
                            <code key={j} style={{ left: j * step * zoom }}>
                              {j * step}s
                            </code>
                          ))}
                      </div>
                      <div style={{ display: "flex" }}>
                        {clips.map((c, i) => {
                          const s = scenes.find((s) => s.id === c.sceneID)!;
                          return (
                            <div
                              key={c.id}
                              className={
                                (docked ? "clip dtClip " : "clip ") +
                                (c === clip ? "chosen" : "")
                              }
                              style={{
                                width: (c.durationTicks / 600) * zoom,
                                borderTopColor: s.color,
                                background: s.color + "38",
                              }}
                              data-clip={i}
                            >
                              <button
                                onPointerDown={(e) => {
                                  e.currentTarget.setPointerCapture(
                                    e.pointerId,
                                  );
                                  drag.current = {
                                    x: e.clientX,
                                    t: c.durationTicks,
                                    time: performance.now(),
                                  };
                                }}
                                onPointerMove={(e) => {
                                  if (
                                    !e.currentTarget.hasPointerCapture(
                                      e.pointerId,
                                    )
                                  )
                                    return;
                                  const dx = e.clientX - drag.current.x;
                                  if (
                                    Math.abs(dx) > 7 &&
                                    performance.now() - drag.current.time < 350
                                  )
                                    scrolling.current = true;
                                  if (scrolling.current && scroller.current) {
                                    ignoreClick.current = true;
                                    scroller.current.scrollLeft =
                                      initialScroll.current - dx * dragScale();
                                  }
                                }}
                                onPointerUp={(e) => {
                                  if (pinched.current || scrolling.current)
                                    return;
                                  if (
                                    performance.now() - drag.current.time >
                                    350
                                  ) {
                                    const to = document
                                      .elementFromPoint(e.clientX, e.clientY)
                                      ?.closest<HTMLElement>("[data-clip]")
                                      ?.dataset.clip;
                                    if (to != null && +to !== i) {
                                      ignoreClick.current = true;
                                      reorder(clips, i, +to);
                                    }
                                  }
                                }}
                                onClick={() => {
                                  select(c.id);
                                  seek(total(clips.slice(0, clips.indexOf(c))));
                                  if (detent === 2) expand(c);
                                }}
                                onDoubleClick={() => expand(c)}
                              >
                                {s.name}
                              </button>
                              <button
                                className="trim"
                                title="Trim"
                                onPointerDown={(e) => {
                                  app.begin();
                                  e.currentTarget.setPointerCapture(
                                    e.pointerId,
                                  );
                                  drag.current = {
                                    x: e.clientX,
                                    t: c.durationTicks,
                                    time: performance.now(),
                                  };
                                }}
                                onPointerMove={(e) => {
                                  if (
                                    e.currentTarget.hasPointerCapture(
                                      e.pointerId,
                                    )
                                  )
                                    edit(
                                      "Trim",
                                      () =>
                                        (c.durationTicks = Math.max(
                                          60,
                                          Math.round(
                                            drag.current.t +
                                              ((e.clientX - drag.current.x) *
                                                dragScale() *
                                                600) /
                                                zoom,
                                          ),
                                        )),
                                    );
                                }}
                              >
                                Ⅱ
                              </button>
                            </div>
                          );
                        })}
                      </div>
                      <button
                        className="audioRow"
                        onClick={() => app.open("Audio")}
                      >
                        <Music2 size={16} />
                        {track?.displayName ?? "Add audio"}
                      </button>
                      <i className="head" style={{ left: (t * zoom) / 600 }} />
                    </div>
                  </div>
                ) : (
                  <button
                    className="addScene"
                    onClick={() => append(docked ? activeScene : scene)}
                  >
                    + Add {docked ? activeScene.name : scene.name} to timeline
                  </button>
                )}
                {clip && (
                  <div className="row clipActions">
                    <select
                      aria-label="Selected clip"
                      value={clip.id}
                      onChange={(e) => {
                        const n = clips.findIndex(
                          (c) => c.id === e.target.value,
                        );
                        select(e.target.value);
                        seek(total(clips.slice(0, n)));
                        if (detent === 2) expand(clips[n]);
                      }}
                    >
                      {clips.map((c, i) => (
                        <option key={c.id} value={c.id}>
                          Clip {i + 1}
                        </option>
                      ))}
                    </select>
                    <button onClick={() => expand()}>Curves</button>
                    <button
                      onClick={() => {
                        dur(
                          clamp(Math.round(clip.durationTicks / 600), 1, 35999),
                        );
                        app.open("Duration");
                      }}
                    >
                      {(clip.durationTicks / 600).toFixed(2)}s
                    </button>
                    <button
                      disabled={
                        t - start < 60 || start + clip.durationTicks - t < 60
                      }
                      onClick={() =>
                        edit("Split", () =>
                          clips.splice(index + 1, 0, split(clip, t - start)!),
                        )
                      }
                    >
                      Split
                    </button>
                    <button
                      onClick={() =>
                        edit("Duplicate clip", () => {
                          const copy = structuredClone(clip);
                          copy.id = uid();
                          for (const l of lanesOf(copy)) {
                            l.id = uid();
                            l.keyframes.forEach((k) => (k.id = uid()));
                          }
                          clips.splice(index + 1, 0, copy);
                        })
                      }
                    >
                      Duplicate
                    </button>
                    <button onClick={() => recall(scene, true)}>
                      Open scene
                    </button>
                    <button
                      onClick={() =>
                        edit("Make unique", () =>
                          scenes.push(fork(scene, clip)),
                        )
                      }
                    >
                      Make unique
                    </button>
                    <button onClick={() => app.open("Scene color")}>
                      Color
                    </button>
                    <button
                      disabled={!index}
                      onClick={() => reorder(clips, index, index - 1)}
                    >
                      Left
                    </button>
                    <button
                      disabled={index === clips.length - 1}
                      onClick={() => reorder(clips, index, index + 1)}
                    >
                      Right
                    </button>
                    <button
                      className="danger"
                      onClick={() =>
                        edit("Delete clip", () => clips.splice(index, 1))
                      }
                    >
                      Delete
                    </button>
                  </div>
                )}
                {detent === 2 && clip && (
                  <div
                    className={
                      docked ? "automation dtCurveEditor" : "automation"
                    }
                  >
                    <div className="row">
                      <select
                        aria-label="Visual track"
                        value={slot.slotID}
                        onChange={(e) => {
                          const v = scene.slots.find(
                            (s) => s.slotID === e.target.value,
                          )!;
                          slotSelect(v.slotID);
                        }}
                      >
                        {scene.slots.map((v) => (
                          <option key={v.slotID} value={v.slotID}>
                            {v.name}
                          </option>
                        ))}
                      </select>
                      <select
                        aria-label="Add parameter curve"
                        value=""
                        onChange={(e) =>
                          addLane(e.target.value as (typeof params)[number])
                        }
                      >
                        <option value="" disabled>
                          + Parameter
                        </option>
                        {params.map((k) => (
                          <option key={k}>{k}</option>
                        ))}
                      </select>
                      <select
                        aria-label="Add effect curve"
                        value=""
                        onChange={(ev) => {
                          const [kind, key] = ev.target.value.split("|"),
                            e = effects.find((x) => x.kind === kind)!;
                          addFXLane(
                            e,
                            dials(e).find((d) => d.key === key)!,
                          );
                        }}
                      >
                        <option value="" disabled>
                          + Effect
                        </option>
                        {effects.map((e) => (
                          <optgroup key={e.kind} label={e.label}>
                            {dials(e).map((d) => (
                              <option key={d.key} value={e.kind + "|" + d.key}>
                                {e.label} {d.label}
                              </option>
                            ))}
                          </optgroup>
                        ))}
                      </select>
                      <button onClick={() => set(1)}>Done</button>
                      {docked && lane && (
                        <small>
                          Click to add a keyframe. Drag to adjust. Delete
                          removes an interior keyframe.
                        </small>
                      )}
                    </div>
                    <div className="row">
                      {lanes.map((l) => (
                        <button
                          key={l.id}
                          className={l === lane ? "on" : ""}
                          onClick={() => laneSelect(l.id)}
                        >
                          {laneName(l)}
                        </button>
                      ))}
                    </div>
                    {lane && (
                      <>
                        <svg
                          width="100%"
                          height="112"
                          onPointerDown={(e) => keyEdit(e, true, lane)}
                          onPointerMove={(e) => {
                            if (e.currentTarget.hasPointerCapture(e.pointerId))
                              keyEdit(e, false, lane);
                          }}
                        >
                          {docked && (
                            <line
                              x1={
                                clamp((t - start) / clip.durationTicks) * 100 +
                                "%"
                              }
                              x2={
                                clamp((t - start) / clip.durationTicks) * 100 +
                                "%"
                              }
                              y1="0"
                              y2="100%"
                              stroke="var(--volt)"
                            />
                          )}
                          {lane.keyframes.map((k, i, a) => (
                            <g key={k.id}>
                              {i > 0 && (
                                <line
                                  x1={a[i - 1].time * 100 + "%"}
                                  y1={(1 - a[i - 1].value) * 100 + "%"}
                                  x2={k.time * 100 + "%"}
                                  y2={(1 - k.value) * 100 + "%"}
                                  stroke="var(--cyan)"
                                  strokeWidth="2"
                                />
                              )}
                              <circle
                                data-keyframe={k.id}
                                tabIndex={docked ? 0 : undefined}
                                aria-label={
                                  docked ? "Keyframe " + (i + 1) : undefined
                                }
                                onKeyDown={(e) => {
                                  if (
                                    !docked ||
                                    !["Backspace", "Delete"].includes(e.key)
                                  )
                                    return;
                                  e.stopPropagation();
                                  e.preventDefault();
                                  if (i > 0 && i < a.length - 1)
                                    edit("Delete keyframe", () =>
                                      a.splice(i, 1),
                                    );
                                }}
                                cx={k.time * 100 + "%"}
                                cy={(1 - k.value) * 100 + "%"}
                                r="6"
                                fill="var(--cyan)"
                              />
                            </g>
                          ))}
                        </svg>
                        <div className="row">
                          <code>
                            {evaluate(
                              lane,
                              clamp((t - start) / clip.durationTicks),
                            ).toFixed(3)}
                          </code>
                          <button
                            onClick={() =>
                              edit("Flatten", () => {
                                const v = evaluate(
                                  lane,
                                  clamp((t - start) / clip.durationTicks),
                                );
                                lane.keyframes = [0, 1].map((time) => ({
                                  id: uid(),
                                  time,
                                  value: v,
                                }));
                              })
                            }
                          >
                            Flatten
                          </button>
                          <button
                            onClick={() =>
                              edit("Delete curve", () => {
                                const list: AnyLane[] = isFX(lane)
                                  ? clip.apexFXLanes!
                                  : clip.apexParamLanes;
                                list.splice(list.indexOf(lane), 1);
                              })
                            }
                          >
                            Delete curve
                          </button>
                        </div>
                      </>
                    )}
                  </div>
                )}
              </>
            )}
          </section>
        </>
      )}
      {app.panel === "Scenes" && (
        <Pod app={app} title="Scene cues" className="scenes">
          <div className="row">
            <button onClick={capture}>Capture new scene</button>
            <button
              onClick={() =>
                void notice(app, {
                  title: "About scenes",
                  body: "Scenes remember visual slots. Surfaces are shared across all scenes. Repeated clips reference the same scene until you make one unique.",
                })
              }
            >
              About scenes
            </button>
          </div>
          <div className="sceneCards">
            {scenes.map((s, i) => {
              const count = clips.filter((c) => c.sceneID === s.id).length;
              return (
                <article
                  key={s.id}
                  style={{ borderTop: "3px solid " + s.color }}
                >
                  <canvas data-scene={s.id} />
                  <h3>{s.name}</h3>
                  <code>
                    {s.slots.length} visuals · {app.warps.length} shapes · ×
                    {count}
                  </code>
                  <div className="row">
                    <button className="on" onClick={() => recall(s)}>
                      Recall
                    </button>
                    <button onClick={() => append(s)}>Add to timeline</button>
                  </div>
                  {swatches(s)}
                  <div className="row">
                    <button
                      onClick={() => {
                        requestName("Scene name", s.name, (n) =>
                          edit("Rename", () => (s.name = n)),
                        );
                      }}
                    >
                      Rename
                    </button>
                    <button
                      onClick={() =>
                        edit("Duplicate scene", () =>
                          scenes.splice(i + 1, 0, fork(s)),
                        )
                      }
                    >
                      Duplicate
                    </button>
                  </div>
                  <div className="row">
                    <button
                      disabled={!i}
                      onClick={() => reorder(scenes, i, i - 1)}
                    >
                      Left
                    </button>
                    <button
                      disabled={i === scenes.length - 1}
                      onClick={() => reorder(scenes, i, i + 1)}
                    >
                      Right
                    </button>
                    <button
                      className="danger"
                      onClick={() => {
                        if (count || scenes.length === 1)
                          return void notice(app, {
                            title: "Cannot delete scene",
                            body:
                              scenes.length === 1
                                ? "Cannot delete the last remaining scene."
                                : s.name +
                                  " is still used by " +
                                  count +
                                  " timeline " +
                                  (count === 1 ? "clip." : "clips."),
                          });
                        edit("Delete scene", () => {
                          scenes.splice(i, 1);
                          if (show.activeSceneID === s.id) cue(scenes[0]);
                        });
                      }}
                    >
                      Delete
                    </button>
                  </div>
                </article>
              );
            })}
          </div>
        </Pod>
      )}
      {app.panel === "Duration" && clip && (
        <Pod app={app} title="Duration">
          <div className="row">
            {[3600, 60, 1].map((unit, i) => (
              <label key={unit}>
                {["Hours", "Minutes", "Seconds"][i]}
                <select
                  value={Math.floor(duration / unit) % 60}
                  onChange={(e) =>
                    dur(
                      duration +
                        (+e.target.value - (Math.floor(duration / unit) % 60)) *
                          unit,
                    )
                  }
                >
                  {Array.from({ length: i ? 60 : 10 }, (_, j) => (
                    <option key={j}>{j}</option>
                  ))}
                </select>
              </label>
            ))}
          </div>
          <button
            onClick={() => {
              edit(
                "Duration",
                () => (clip.durationTicks = Math.max(1, duration) * 600),
              );
              app.open("");
            }}
          >
            Apply
          </button>
        </Pod>
      )}
      {app.panel === "Scene color" && (
        <Pod app={app} title="Scene color">
          {swatches(scene)}
        </Pod>
      )}
      {app.panel === "Audio" && (
        <Pod app={app} title="Audio track">
          <label>
            Import audio
            <input
              type="file"
              accept=".mp3,.wav,.aiff,.m4a,audio/*"
              onChange={(e) => {
                const f = e.target.files?.[0];
                e.target.value = "";
                if (f) importAudio(f);
              }}
            />
          </label>
          {track && (
            <>
              <p>
                {track.displayName} · {track.durationSeconds.toFixed(2)}s{" "}
                {tracks.has(track.fileName) ? "" : "· Reimport to play"}
              </p>
              <label>
                Volume
                <input
                  type="range"
                  min="0"
                  max="1"
                  step=".01"
                  value={track.volume}
                  onPointerDown={app.begin}
                  onChange={(e) =>
                    edit("Volume", () => (track.volume = +e.target.value))
                  }
                />
              </label>
              <button
                onClick={() =>
                  edit("Remove audio", () => delete show.apexAudioTrack)
                }
              >
                Remove
              </button>
            </>
          )}
        </Pod>
      )}
    </>
  );
}
