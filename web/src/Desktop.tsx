import {
  useEffect,
  useLayoutEffect,
  useReducer,
  useRef,
  useState,
} from "react";
import {
  ChevronDown,
  Clapperboard,
  Download,
  Eye,
  EyeOff,
  Focus,
  Keyboard,
  Layers3,
  LayoutGrid,
  Maximize2,
  Minus,
  Plus,
  Redo2,
  Smartphone,
  Sparkles,
  Trash2,
  Undo2,
  type LucideIcon,
} from "lucide-react";
import { createSlot, presets } from "./document";
import { clamp, fitted } from "./geometry";
import { resolve, total } from "./timeline";
import type { Studio } from "./store";
import { Projector } from "./Projector";
import { OutputBar } from "./desk/OutputBar";
import lockup from "../../ios/ApexMapper/Resources/Assets.xcassets/ApexMapperHorizontal.imageset/ApexMapperHorizontal@2x.png";
import mark from "../../ios/ApexMapper/Resources/Assets.xcassets/ApexMapperMark.imageset/ApexMapperMark@1x.png";
import { version } from "../../desktop/package.json";
import { Import, download, rename } from "./Settings";
import { Paywall, noticeOverCap } from "./PaywallSheet";
import { Stage } from "./Stage";
import { Deck } from "./Deck";
import { Tune } from "./Tune";
import { Crop } from "./Crop";
import { Effects } from "./Effects";
import { MediaPanel } from "./desk/panels/MediaPanel";
import { ProjectPanel } from "./desk/panels/ProjectPanel";
import { PhonesPanel } from "./desk/panels/PhonesPanel";
import "./desktop.css";
import "./desktop-mixer-animate.css";
import { AnimateButton } from "./AnimateButton";
import { ScenesPanel } from "./desk/panels/ScenesPanel";
import { SurfacesPanel } from "./desk/panels/SurfacesPanel";
import { animated, setAnimated } from "./desk/keys";
import "./desktop-fx.css";
import "./desktop-watermark.css";
import "./desktop-fx-animate.css";
import { dockIds, type PanelId, type Selection } from "./desk/contracts";
import { ask, DialogHost } from "./desk/Dialog";
import { LayoutMenu } from "./desk/LayoutMenu";
import { isModified } from "./desk/layout";
import { ShortcutSheet, useShortcuts } from "./desk/shortcuts";
import { FRAME } from "./desk/timecode";
import { Transport } from "./desk/Transport";
import { useLayout, Workspace } from "./desk/Workspace";
import {
  deleteClip,
  duplicateClip,
  splitAtPlayhead,
} from "./desk/timeline/clipActions";
import {
  findLaneRef,
  selectionAfterSplit,
  stepLaneKey,
  Timeline,
  toggleLaneKey,
  type TimelineControls,
} from "./desk/timeline/Timeline";

type Icon = LucideIcon;
/* ── Project menu and history ─────────────────────────────────────────── */

function ProjectMenu({ app }: { app: Studio }) {
  const [open, setOpen] = useState(false);
  const box = useRef<HTMLDivElement>(null);
  useEffect(() => {
    if (!open) return;
    const close = (e: Event) => {
      if (!box.current?.contains(e.target as Node)) setOpen(false);
    };
    document.addEventListener("pointerdown", close);
    return () => document.removeEventListener("pointerdown", close);
  }, [open]);
  return (
    <div className="dtMenuWrap" ref={box}>
      <button
        className="dtProject"
        aria-expanded={open}
        aria-haspopup="menu"
        onClick={() => setOpen(!open)}
      >
        <span>Project · {app.doc.name}</span>
        <ChevronDown />
      </button>
      {open && (
        <div className="dtMenu" role="menu">
          <button
            role="menuitem"
            onClick={() => {
              setOpen(false);
              rename(app);
            }}
          >
            <Sparkles />
            Rename project
          </button>
          <Import app={app} />
          <button
            role="menuitem"
            onClick={() => {
              setOpen(false);
              download(app);
            }}
          >
            <Download />
            Export project JSON
          </button>
          <button
            role="menuitem"
            onClick={() => {
              setOpen(false);
              void ask(app, {
                title: "Forget the recovery copy?",
                body: "The autosaved recovery copy is removed. The current project stays open.",
                confirm: "Forget it",
                danger: true,
              }).then((ok) => {
                if (!ok) return;
                app.clear();
                app.toast("Recovery copy removed");
              });
            }}
          >
            Forget recovery copy
          </button>
          <hr />
          {presets.map((name, i) => (
            <button
              role="menuitem"
              key={name}
              onClick={() => {
                setOpen(false);
                void ask(app, {
                  title: "Load " + name + "?",
                  body: "It replaces the project that is open. You can undo this.",
                  confirm: "Replace project",
                }).then((ok) => {
                  if (!ok) return;
                  app.replace(app.starter(i), "Loaded " + name);
                  noticeOverCap(app);
                });
              }}
            >
              <LayoutGrid />
              Starter · {name}
            </button>
          ))}
        </div>
      )}
    </div>
  );
}

function History({ app }: { app: Studio }) {
  return (
    <div className="dtSeg">
      <button
        title="Undo"
        aria-label="Undo"
        disabled={!app.canUndo}
        onClick={app.undo}
      >
        <Undo2 />
      </button>
      <button
        title="Redo"
        aria-label="Redo"
        disabled={!app.canRedo}
        onClick={app.redo}
      >
        <Redo2 />
      </button>
    </div>
  );
}

// The internal mode stays "Stage" (shared with iOS and saved projects); the
// desktop tab reads "Map" to match the phone app.
const workspaces: [string, string, Icon][] = [
  ["Stage", "Map", Focus],
  ["Deck", "Deck", Layers3],
  ["Show", "Show", Clapperboard],
];

// The store reports mode switches by internal name ("Stage") and a cleared
// panel as "Stage clear"; show the desktop's own wording in the status bar.
const statusWords: Record<string, string> = {
  Stage: "Map",
  "Stage clear": "Ready",
};
const statusText = (text: string) => statusWords[text] ?? text;

function Workspaces({ app }: { app: Studio }) {
  return (
    <div className="dtSeg dtWorkspaces" role="tablist" aria-label="Workspace">
      {workspaces.map(([mode, label, Icon]) => (
        <button
          key={mode}
          role="tab"
          aria-selected={app.mode === mode}
          className={app.mode === mode ? "on" : ""}
          onClick={() => app.switchMode(mode)}
        >
          <Icon />
          {label}
        </button>
      ))}
    </div>
  );
}

/* ── Projector output toolbar ─────────────────────────────────────────── */

function Output({
  app,
  screen,
}: {
  app: Studio;
  screen: React.RefObject<HTMLCanvasElement | null>;
}) {
  return <OutputBar app={app} screen={screen} />;
}

/* ── Media library ────────────────────────────────────────────────────── */

function Media({ app }: { app: Studio }) {
  return (
    <div className="dtPanel dkHost">
      <MediaPanel app={app} />
    </div>
  );
}

/* ── Scenes ───────────────────────────────────────────────────────────── */

function Scenes({ app }: { app: Studio }) {
  return (
    <section className="dtPanel" aria-label="Scenes">
      <header className="dtPanelHead">
        <h2>Scenes</h2>
        <span className="dtCount">{app.doc.play.show.scenes.length}</span>
      </header>
      <ScenesPanel app={app} />
    </section>
  );
}

/* ── Project settings ─────────────────────────────────────────────────── */

function Project({ app, onPhones }: { app: Studio; onPhones: () => void }) {
  return (
    <div className="dtPanel dkHost">
      <ProjectPanel app={app} onPhones={onPhones} />
    </div>
  );
}

/* ── Phones ───────────────────────────────────────────────────────────── */

function Phones() {
  return <PhonesPanel />;
}

/* ── Surfaces ─────────────────────────────────────────────────────────── */

function Surfaces({ app }: { app: Studio }) {
  return (
    <section className="dtPanel" aria-label="Surfaces">
      <header className="dtPanelHead">
        <h2>Surfaces</h2>
        <span className="dtCount">{app.warps.length}</span>
      </header>
      <SurfacesPanel app={app} />
    </section>
  );
}

/* ── Inspector ────────────────────────────────────────────────────────── */

function Mixer({ app }: { app: Studio }) {
  const slot = app.slot,
    p = app.doc.play;
  const target = {
    slotID: slot.slotID,
    kind: "param",
    param: "opacity",
  } as const;
  // Shows the curve under the playhead when opacity is animated.
  const opacity = animated(app, target)?.value ?? slot.opacity;
  return (
    <div className="dtMixer">
      <label className="dtField wide">
        Slot name
        <input
          key={slot.name}
          defaultValue={slot.name}
          onKeyDown={(e) => {
            if (e.key === "Enter") e.currentTarget.blur();
          }}
          onBlur={(e) => {
            const name = e.currentTarget.value.trim() || "Slot";
            e.currentTarget.value = name;
            if (name !== slot.name)
              app.edit("Rename slot", () => (slot.name = name));
          }}
        />
      </label>
      <div className="dtMixerParam">
        <label className="dtField wide">
          <span>
            Opacity <code>{Math.round(opacity * 100)}%</code>
          </span>
          <input
            type="range"
            min="0"
            max="1"
            step="0.01"
            onPointerDown={() => app.begin()}
            value={opacity}
            onChange={(e) =>
              setAnimated(
                app,
                slot,
                target,
                clamp(e.target.valueAsNumber),
                "Opacity",
              )
            }
          />
        </label>
        <AnimateButton
          app={app}
          slot={slot}
          target={target}
          label={slot.name + " Opacity"}
        />
      </div>
      <div className="dtRow">
        <button
          className={slot.isVisible ? "on" : ""}
          aria-pressed={slot.isVisible}
          onClick={() =>
            app.edit(
              "Slot visibility",
              () => (slot.isVisible = !slot.isVisible),
            )
          }
        >
          {slot.isVisible ? <Eye /> : <EyeOff />}
          {slot.isVisible ? "Visible" : "Hidden"}
        </button>
        <button
          onClick={() => {
            const s = createSlot(
              "Slot " + (p.slots.length + 1),
              slot.input.name,
            );
            app.edit("Add slot", () => {
              p.slots.push(s);
              p.activeSlotIndex = p.slots.length - 1;
            });
          }}
        >
          <Plus />
          Slot
        </button>
        <button
          className="dtDanger"
          aria-label="Remove slot"
          disabled={p.slots.length < 2}
          onClick={() =>
            app.edit("Remove slot", () => {
              p.slots.splice(p.activeSlotIndex, 1);
              p.activeSlotIndex = Math.max(
                0,
                Math.min(p.activeSlotIndex, p.slots.length - 1),
              );
            })
          }
        >
          <Trash2 />
        </button>
      </div>
      <div className="dtList">
        {p.slots.map((s, i) => (
          <button
            key={s.slotID}
            className={"dtSlot" + (i === p.activeSlotIndex ? " on" : "")}
            aria-pressed={i === p.activeSlotIndex}
            onClick={() => {
              p.activeSlotIndex = i;
              app.refresh();
            }}
          >
            <canvas data-slot={s.slotID} />
            <span>
              <strong>{s.name}</strong>
              <small>
                {s.input.kind} · {s.fxStack.length} FX
              </small>
            </span>
          </button>
        ))}
      </div>
    </div>
  );
}

function Canvas({
  app,
  frame,
  stage,
}: {
  app: Studio;
  frame: React.RefObject<HTMLDivElement | null>;
  stage: React.RefObject<HTMLCanvasElement | null>;
}) {
  // frame and stage are owned by Desktop so one render loop paints both.
  const wrap = useRef<HTMLDivElement>(null),
    [box, setBox] = useState({ w: 0, h: 0 }),
    [zoom, setZoom] = useState(app.zoom);
  useLayoutEffect(() => {
    const node = wrap.current;
    if (!node) return;
    const fit = () => {
      const r = fitted(
        node.clientWidth - 24,
        node.clientHeight - 24,
        app.aspect,
      );
      setBox({
        w: Math.max(1, Math.round(r.w)),
        h: Math.max(1, Math.round(r.h)),
      });
    };
    const ro = new ResizeObserver(fit);
    ro.observe(node);
    fit();
    return () => ro.disconnect();
  }, [app.aspect]);
  const setView = (z: number) => {
    app.zoom = clamp(z, 1, 5);
    app.layout();
    app.refresh();
    setZoom(app.zoom);
  };
  useEffect(() => {
    const node = wrap.current!;
    function wheel(e: WheelEvent) {
      if (app.mode !== "Stage") return;
      e.preventDefault();
      setView(app.zoom * Math.exp(-e.deltaY * 0.002));
    }
    node.addEventListener("wheel", wheel, { passive: false });
    return () => node.removeEventListener("wheel", wheel);
  }, []);
  return (
    <div className="dtCenter">
      <div className="dtCanvasBar">
        {app.mode === "Deck" && (
          <button
            aria-pressed={app.panel === "Patch"}
            onClick={() => app.open(app.panel === "Patch" ? "" : "Patch")}
          >
            Patch
          </button>
        )}
        <span className="dtChip">
          <i className={app.mode === "Stage" ? "" : "live"} />
          {app.mode === "Stage"
            ? "Mapping canvas"
            : app.mode === "Show"
              ? "Show preview"
              : "Deck preview"}
        </span>
        <code>
          {box.w} × {box.h}
        </code>
        {app.mode === "Stage" && (
          <div className="dtSeg" role="group" aria-label="Canvas zoom">
            <button
              aria-label="Zoom out"
              onClick={() => setView(app.zoom / 1.2)}
            >
              <Minus />
            </button>
            <button
              aria-label="Reset zoom"
              onClick={() => {
                app.zoom = 1;
                app.offset = { x: 0, y: 0 };
                app.layout();
                app.refresh();
                setZoom(1);
              }}
            >
              <Maximize2 />
            </button>
            <button
              aria-label="Zoom in"
              onClick={() => setView(app.zoom * 1.2)}
            >
              <Plus />
            </button>
          </div>
        )}
        <code>{zoom.toFixed(2)}×</code>
        <button
          className="dtChipButton"
          onClick={() => {
            app.black = !app.black;
            app.refresh();
          }}
        >
          {app.black ? <EyeOff /> : <Eye />}
          {app.black ? "HUD hidden" : "Hide HUD"}
        </button>
      </div>
      <div className="dtStageWrap" ref={wrap}>
        <div
          ref={frame}
          className="dtFrame"
          style={
            box.w ? { width: box.w, height: box.h } : { visibility: "hidden" }
          }
          onPointerDownCapture={() => {
            app.interrupted = false;
            for (const v of app.media.values())
              if (v.dataset.blocked) delete v.dataset.blocked;
          }}
          onContextMenu={(e) => e.preventDefault()}
        >
          <canvas
            className="dtStage"
            ref={stage}
            aria-label="Projection preview"
          />
          {/* Restored Stage reads app.frame during render. The first fit
              completes after the frame ref has been attached. */}
          {box.w > 0 && !app.black && app.mode === "Stage" && (
            <Stage app={app} />
          )}
          {!app.black &&
            app.mode === "Deck" &&
            app.panel &&
            ![
              "Tune",
              "Crop",
              "FX",
              "Audio",
              "Scenes",
              "Duration",
              "Scene color",
              "Curves",
            ].includes(app.panel) && <Deck app={app} />}
          {app.black && (
            <button
              className="dtRestore"
              aria-label="Restore HUD"
              onClick={() => {
                app.black = false;
                app.refresh();
              }}
            />
          )}
        </div>
      </div>
    </div>
  );
}

/* ── Help ─────────────────────────────────────────────────────────────── */

function Help() {
  const [open, setOpen] = useState(false);
  const box = useRef<HTMLDivElement>(null);
  useEffect(() => {
    if (!open) return;
    const away = (e: Event) => {
      if (!box.current?.contains(e.target as Node)) setOpen(false);
    };
    const key = (e: KeyboardEvent) => {
      if (e.key !== "Escape") return;
      e.stopPropagation();
      setOpen(false);
    };
    document.addEventListener("pointerdown", away);
    window.addEventListener("keydown", key, true);
    return () => {
      document.removeEventListener("pointerdown", away);
      window.removeEventListener("keydown", key, true);
    };
  }, [open]);
  return (
    <div className="dkHelp" ref={box}>
      <button
        className="dtIcon"
        aria-label="Keyboard shortcuts"
        title="Keyboard shortcuts"
        aria-expanded={open}
        onClick={() => setOpen(!open)}
      >
        <Keyboard />
      </button>
      {open && (
        <div className="dkHelpSheet">
          <ShortcutSheet />
        </div>
      )}
    </div>
  );
}

/* ── Desktop workspace ────────────────────────────────────────────────── */

const noSelection: Selection = { clipID: null, laneID: null };

export function Desktop({
  app,
  stage,
  screen,
  onTiles,
}: {
  app: Studio;
  stage: React.RefObject<HTMLCanvasElement | null>;
  screen: React.RefObject<HTMLCanvasElement | null>;
  onTiles: () => void;
}) {
  const frame = useRef<HTMLDivElement>(null),
    [, bump] = useReducer((n: number) => n + 1, 0),
    [picked, setSelection] = useState<Selection>(noSelection),
    zoom = useRef<TimelineControls | null>(null);
  // The store talks back through app.refresh; in the desktop shell that is a
  // re-render of this component, exactly like the phone shell does it.
  app.refresh = bump;
  const { store, dispatch, close } = useLayout(app);
  useLayoutEffect(() => {
    app.frame = frame.current!;
    const ro = new ResizeObserver(() => {
      app.layout();
      bump();
    });
    ro.observe(frame.current!);
    app.layout();
    return () => {
      ro.disconnect();
      app.layout();
    };
  }, []);
  useLayoutEffect(() => {
    onTiles();
  });
  useEffect(() => {
    // The paywall sheet is modal: Escape closes it and nothing else reacts.
    function key(e: KeyboardEvent) {
      if (!app.paywallReason || e.key !== "Escape") return;
      e.stopPropagation();
      app.paywallReason = null;
      app.refresh();
    }
    window.addEventListener("keydown", key, true);
    return () => window.removeEventListener("keydown", key, true);
  }, []);

  // A selection outlives undo, delete and project loads only while its clip
  // and lane still exist.
  const clips = app.doc.play.show.clips,
    end = total(clips),
    clipID = clips.some((c) => c.id === picked.clipID) ? picked.clipID : null,
    lane = clipID ? findLaneRef(app, picked.laneID) : undefined,
    selection: Selection = { clipID, laneID: lane ? picked.laneID : null };
  const toggleDock = (dock: "left" | "right" | "bottom") =>
    dispatch({
      type: "collapse",
      dock,
      collapsed: !store.current.docks[dock].collapsed,
    });
  // Phones lives in a dock already, so the top-bar button only reveals its tab
  // and opens the dock if it was folded away.
  const showPhones = () => {
    const dock = dockIds.find((id) =>
      store.current.docks[id].tabs.includes("phones"),
    );
    if (!dock) return;
    const state = store.current.docks[dock];
    // `activate` folds an already-active tab away; the top-bar button should
    // only ever reveal Phones, never hide it.
    if (state.collapsed) dispatch({ type: "collapse", dock, collapsed: false });
    if (state.active !== "phones")
      dispatch({ type: "activate", dock, panel: "phones" });
  };
  // Stepping the playhead previews the show; Stage keeps its handles instead.
  const go = (ticks: number) => {
    if (end && app.mode !== "Stage") app.seek(ticks);
  };
  useShortcuts(
    {
      playPause: app.togglePlay,
      split: () => {
        const atPlayhead = resolve(clips, app.playheadTicks)?.clip.id;
        const id = selection.clipID ?? atPlayhead;
        const right =
          (id && splitAtPlayhead(app, id)) ||
          (atPlayhead && atPlayhead !== id
            ? splitAtPlayhead(app, atPlayhead)
            : null);
        if (right) {
          setSelection(selectionAfterSplit(app, selection, right));
          return;
        }
        if (id || atPlayhead)
          app.toast("Move the playhead inside the clip to split it");
      },
      delete: () => {
        if (!selection.clipID || selection.laneID) return;
        deleteClip(app, selection.clipID);
        setSelection(noSelection);
      },
      duplicate: () => {
        if (!selection.clipID) return;
        const copy = duplicateClip(app, selection.clipID);
        if (copy) setSelection({ clipID: copy, laneID: null });
      },
      undo: app.undo,
      redo: app.redo,
      prevFrame: () => go(app.playheadTicks - FRAME),
      nextFrame: () => go(app.playheadTicks + FRAME),
      prevSecond: () => go(app.playheadTicks - 600),
      nextSecond: () => go(app.playheadTicks + 600),
      home: () => go(0),
      end: () => go(end),
      zoomIn: () => zoom.current?.zoomIn(),
      zoomOut: () => zoom.current?.zoomOut(),
      zoomFit: () => zoom.current?.fit(),
      toggleKey: () => lane && toggleLaneKey(app, lane),
      prevKey: () => lane && stepLaneKey(app, lane, -1),
      nextKey: () => lane && stepLaneKey(app, lane, 1),
      toggleLeft: () => toggleDock("left"),
      toggleRight: () => toggleDock("right"),
      toggleBottom: () => toggleDock("bottom"),
      blackout: () => {
        app.black = !app.black;
        app.refresh();
      },
      escape: () => {
        if (selection.clipID) setSelection(noSelection);
        else app.open("");
      },
    },
    true,
    // The paywall is modal, an active gesture owns the document, and arrows
    // nudge the selected surface in Stage.
    (e) =>
      !!app.paywallReason ||
      (app.grouping && e.key !== "Escape") ||
      (app.mode === "Stage" && !!app.selected && e.key.startsWith("Arrow")),
  );

  const panel = (id: PanelId) => {
    switch (id) {
      case "media":
        return <Media app={app} />;
      case "surfaces":
        return <Surfaces app={app} />;
      case "scenes":
        return <Scenes app={app} />;
      case "project":
        return (
          <>
            <Project app={app} onPhones={showPhones} />
            <footer className="dtBrandFooter">
              <img src={lockup} alt="Apex Mapper" height="40" />
              <code>Version {version}</code>
            </footer>
          </>
        );
      case "phones":
        return <Phones />;
      case "mixer":
        return (
          <div className="dtInspectorBody">
            <Mixer app={app} />
          </div>
        );
      case "tune":
        return (
          <div className="dtInspectorBody">
            <Tune app={app} animate onClose={() => close("tune")} />
          </div>
        );
      case "crop":
        return (
          <div className="dtInspectorBody">
            <Crop app={app} onClose={() => close("crop")} />
          </div>
        );
      case "fx":
        return (
          <div className="dtInspectorBody">
            <Effects app={app} animate onClose={() => close("fx")} />
          </div>
        );
      case "timeline":
        return (
          <Timeline
            app={app}
            selection={selection}
            onSelection={setSelection}
            controls={zoom}
          />
        );
    }
  };

  const missing = app.missingTest
    ? "tour-loop.mov"
    : app.missing.map((s) => s.input.name).join(", ");
  return (
    <main className="dtRoot" data-mode={app.mode.toLowerCase()}>
      <header className="dtTop">
        <picture className="dtBrand">
          <source media="(max-width: 1180px)" srcSet={mark} />
          <img src={lockup} alt="Apex Mapper" height="36" />
        </picture>
        <ProjectMenu app={app} />
        <History app={app} />
        <Workspaces app={app} />
        <span className="dtGrow" />
        <Transport app={app} />
        <span className="dtGrow" />
        <button
          className="dtIcon dtPhones"
          aria-label="Phones"
          title="Phones"
          onClick={showPhones}
        >
          <Smartphone />
        </button>
        <LayoutMenu
          store={store}
          dispatch={dispatch}
          modified={isModified(store)}
        />
        <Help />
      </header>
      <Output app={app} screen={screen} />
      <Workspace store={store} dispatch={dispatch} render={panel}>
        <Canvas app={app} frame={frame} stage={stage} />
      </Workspace>
      {/* Clean projector output target for the desktop host. */}
      {!window.mapperDisplays && (
        <canvas ref={screen} className="dtClean" aria-hidden="true" />
      )}
      <Paywall app={app} />
      <DialogHost app={app} />
      <footer className="dtStatus" role="status">
        <span>{statusText(app.event)}</span>
        {!!app.status && app.status !== app.event && (
          <span>{statusText(app.status)}</span>
        )}
        {!!missing && missing !== app.dismissed && (
          <>
            <span className="dtMissing">Missing media · {missing}</span>
            <button
              onClick={() => {
                app.dismissed = missing;
                bump();
              }}
            >
              Dismiss
            </button>
          </>
        )}
        <code id="dt-fps">– FPS</code>
      </footer>
    </main>
  );
}
