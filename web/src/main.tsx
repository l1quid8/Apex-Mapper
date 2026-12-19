import {
  useEffect,
  useLayoutEffect,
  useReducer,
  useRef,
  useState,
  type PointerEvent,
} from "react";
import { createRoot } from "react-dom/client";
import {
  Aperture,
  Smartphone,
  Tablet,
  Maximize2,
  PanelRightOpen,
  Undo2,
  Redo2,
  Grid3x3,
  Eye,
  X,
  Focus,
  Layers3,
  Clapperboard,
} from "lucide-react";
import "@fontsource-variable/space-grotesk/index.css";
import "@fontsource/jetbrains-mono/latin-400.css";
import "./style.css";
import { connectRemote } from "./remote";
import { Studio } from "./store";
import { Stage } from "./Stage";
import { Deck } from "./Deck";
import { Show } from "./Show";
import { Renderer } from "./render";
import { Workbench, bindings } from "./Workbench";
import { Settings, rename } from "./Settings";
import { position, type Props } from "./controls";
import { fitted, dist, pt, sub, type Point } from "./geometry";
import { FocusUI } from "./Focus";
import { Paywall } from "./PaywallSheet";
import { DialogHost } from "./desk/Dialog";
import { focusView } from "./focusView";
import { nudge } from "./controls";
import { Desktop } from "./Desktop";
import { Lab } from "./desk/lab";
import { useStudioLoop } from "./loop";
import { LaunchSplash, wantsSplash } from "./Splash";
const desktopParam =
  typeof location !== "undefined" &&
  new URLSearchParams(location.search).has("desktop");
const app = new Studio();
if (app.mapPad) document.title = "Map Pad · Apex Mapper";
else if (app.focus) document.title = "Focus · Apex Mapper";
else if (desktopParam) document.title = "Apex Mapper Desktop";
const renderer = new Renderer();
function showFps(fps: number) {
  for (const id of ["fps", "dt-fps"]) {
    const node = document.getElementById(id);
    if (node) node.textContent = fps + " FPS";
  }
}
const devices = [
  ["Phone", 393, 852, Smartphone],
  ["Landscape", 852, 393, Smartphone],
  ["iPad", 1180, 820, Tablet],
  ["Fluid", 0, 0, Maximize2],
] as const;
const modes = ["Stage", "Deck", "Show"];
function Prism() {
  return (
    <svg
      width="34"
      height="32"
      viewBox="0 0 36 32"
      fill="none"
      strokeWidth="3"
      strokeLinejoin="round"
    >
      <path d="M3 28L18 3L33 28H25L18 16L11 28Z" stroke="var(--volt-surface)" />
      <path d="M13 29L18 21L23 29" stroke="var(--cyan-surface)" />
    </svg>
  );
}
function Orb({ app }: Props) {
  const start = useRef(pt(0, 0)),
    [hint, set] = useState(""),
    [offset, move] = useState(0);
  function action(d: Point) {
    if (Math.abs(d.x) > app.frame.clientWidth * 0.36 && Math.abs(d.y) < 70)
      return "Dock";
    if (Math.hypot(d.x, d.y) < 20) return "";
    return bindings[app.mode][
      d.y < -Math.abs(d.x) * 1.85
        ? 0
        : d.x > 0
          ? 3
          : d.y < -Math.abs(d.x) * 0.4
            ? 2
            : 1
    ];
  }
  return (
    <>
      {app.panel === "Ring" && (
        <div className={"modeRing " + (app.left ? "left" : "")}>
          <div className="ringArcs">
            {modes.map((name, i) => {
              const Icon = [Focus, Layers3, Clapperboard][i];
              return (
                <button
                  key={name}
                  className={app.mode === name ? "selected" : ""}
                  onClick={() => app.switchMode(name)}
                >
                  <Icon />
                  {name}
                </button>
              );
            })}
          </div>
          <div className="ringInner">
            <button
              aria-label="Undo"
              disabled={!app.canUndo}
              onClick={app.undo}
            >
              <Undo2 />
            </button>
            <button
              aria-label="Redo"
              disabled={!app.canRedo}
              onClick={app.redo}
            >
              <Redo2 />
            </button>
          </div>
        </div>
      )}
      <div
        className={"orbAnchor " + (app.left ? "left" : "")}
        style={{ transform: "translateX(" + offset + "px)" }}
      >
        {hint && <output className="glass">{hint}</output>}
        <button
          className="orb"
          title="Aperture · Switch workspace"
          aria-label="Aperture"
          onPointerDown={(e) => {
            e.currentTarget.setPointerCapture(e.pointerId);
            start.current = position(e, app.frame);
          }}
          onPointerMove={(e) => {
            if (!e.currentTarget.hasPointerCapture(e.pointerId)) return;
            const d = sub(position(e, app.frame), start.current),
              name = action(d);
            set(name);
            move(name === "Dock" ? d.x : 0);
          }}
          onPointerUp={(e) => {
            const d = sub(position(e, app.frame), start.current),
              name = action(d);
            if (name === "Dock") {
              app.left = d.x < 0;
              app.refresh();
            } else if (name) {
              app.open(name);
              app.event = "Orb flick → " + name;
            } else app.open(app.panel === "Ring" ? "" : "Ring");
            set("");
            move(0);
          }}
          onPointerCancel={() => {
            set("");
            move(0);
          }}
          onClick={(e) => {
            if (!e.detail) app.open(app.panel === "Ring" ? "" : "Ring");
          }}
        >
          <Aperture size={34} />
        </button>
        <small>{app.mode}</small>
      </div>
    </>
  );
}
const mockupParam =
  typeof location !== "undefined" &&
  (() => {
    const q = new URLSearchParams(location.search);
    return q.has("mockup") || q.has("workbench");
  })();
const isCoarsePointer = () =>
  typeof matchMedia === "function" && matchMedia("(pointer: coarse)").matches;
function Frame() {
  const frame = useRef<HTMLDivElement>(null),
    stage = useRef<HTMLCanvasElement>(null),
    screen = useRef<HTMLCanvasElement>(null),
    area = useRef<HTMLDivElement>(null);
  const [controls, showControls] = useState(mockupParam),
    [device, choose] = useState(
      innerWidth > 850 && innerHeight > 650 && !isCoarsePointer() ? 0 : 3,
    ),
    [bench, work] = useState(false),
    [size, resize] = useState([innerWidth, innerHeight]),
    [failure, fail] = useState("");
  const [, refresh] = useReducer((n: number) => n + 1, 0);
  app.refresh = refresh;
  const activeDevice = controls
      ? device
      : size[0] <= 850 || size[1] <= 650 || isCoarsePointer()
        ? 3
        : 0,
    [, width, height] = devices[activeDevice],
    factor = width
      ? Math.min(1, (size[0] - 20) / width, (size[1] - 20) / height)
      : 1;
  const contacts = useRef(new Map<number, { start: Point; end: Point }>()),
    lastTap = useRef(-Infinity),
    chordStart = useRef(0),
    reserved = useRef(false),
    two = useRef(false);
  function up(e: PointerEvent) {
    const m = contacts.current,
      a = m.get(e.pointerId);
    if (!a) return;
    a.end = position(e, app.frame);
    if (two.current && m.size === 2) {
      const [first, second] = [...m.values()],
        u = sub(first.end, first.start),
        v = sub(second.end, second.start);
      if (
        !reserved.current &&
        Math.abs(u.x) > 64 &&
        Math.abs(u.x - v.x) < 30 &&
        Math.abs(u.y) < 32 &&
        Math.abs(v.y) < 32 &&
        (app.mode !== "Stage" || app.zoom === 1)
      ) {
        u.x < 0 ? app.undo() : app.redo();
      } else if (dist(u, pt(0, 0)) < 14 && dist(v, pt(0, 0)) < 14) {
        // Measure the gap from the previous release, excluding press duration.
        if (e.timeStamp - chordStart.current > 420) lastTap.current = -Infinity;
        else if (chordStart.current - lastTap.current < 500) {
          app.black = !app.black;
          app.refresh();
          lastTap.current = -Infinity;
          contacts.current.clear();
          two.current = false;
          app.end();
        } else lastTap.current = e.timeStamp;
      }
    } else if (
      !two.current &&
      a.start.y < 28 &&
      a.end.y - a.start.y > 65 &&
      app.mode === "Show"
    )
      app.open("Scenes");
    m.delete(e.pointerId);
    if (!m.size) two.current = false;
  }
  useLayoutEffect(() => {
    app.frame = frame.current!;
    const tiles = new MutationObserver(() => renderer.refreshTiles(app.frame));
    tiles.observe(app.frame, { subtree: true, childList: true });
    const ro = new ResizeObserver(() => {
      resize([area.current!.clientWidth, area.current!.clientHeight]);
      app.layout();
      refresh();
    });
    ro.observe(area.current!);
    ro.observe(app.frame);
    app.layout();
    refresh();
    return () => {
      ro.disconnect();
      tiles.disconnect();
      renderer.observer.disconnect();
    };
  }, []);
  useLayoutEffect(() => {
    app.layout();
    const previous = app.displayRect;
    app.displayRect = null;
    app.previewClip = null;
    if (app.mapPad && app.mode === "Stage" && !app.black) {
      const area = app.frame.querySelector(".mapImage");
      if (area) {
        const bounds = area.getBoundingClientRect();
        const a = position(
          { clientX: bounds.left, clientY: bounds.top },
          app.frame,
        );
        const b = position(
          { clientX: bounds.right, clientY: bounds.bottom },
          app.frame,
        );
        const box = {
          ...a,
          w: Math.max(1, b.x - a.x),
          h: Math.max(1, b.y - a.y),
        };
        if (
          JSON.stringify(box) !== JSON.stringify(app.mapBox) ||
          app.mapAspect !== app.aspect
        ) {
          app.mapBox = box;
          app.fitPad(app.mapClose);
        }
      }
      app.previewClip = app.mapBox;
      return;
    }
    const preview =
      app.focus && app.frame.querySelector<HTMLElement>(".focusImage");
    if (preview) {
      const box = preview.getBoundingClientRect();
      const a = position({ clientX: box.left, clientY: box.top }, app.frame);
      const b = position(
        { clientX: box.right, clientY: box.bottom },
        app.frame,
      );
      app.previewClip = {
        ...a,
        w: Math.max(1, b.x - a.x),
        h: Math.max(1, b.y - a.y),
      };
      app.displayRect = focusView(
        app.previewClip,
        app.aspect,
        app.warps,
        app.closeUp && app.monitor === "Projector",
      );
      if (
        app.monitor === "Split" &&
        JSON.stringify(previous) !== JSON.stringify(app.displayRect)
      )
        refresh();
      return;
    }
    // Keep the mapped image visible when an editing surface covers its center.
    const panel = app.frame.querySelector<HTMLElement>(
      ".sequence,.tuner,.effects,.precision,.portrait .slotPanel",
    );
    if (
      !panel ||
      app.black ||
      app.mode === "Stage" ||
      panel.classList.contains("detent0")
    )
      return;
    const box = panel.getBoundingClientRect(),
      a = position({ clientX: box.left, clientY: box.top }, app.frame),
      b = position({ clientX: box.right, clientY: box.bottom }, app.frame);
    const w = app.frame.clientWidth,
      h = app.frame.clientHeight;
    const regions = [
      [0, 0, w, a.y],
      [0, b.y, w, h - b.y],
      [0, 0, a.x, h],
      [b.x, 0, w - b.x, h],
    ];
    const free = regions
      .map(([x, y, width, height]) => {
        // Reserve the navigation and scene controls above the Show preview.
        const inset =
          app.focus && app.mode === "Show" && !y
            ? panel.classList.contains("focusStart")
              ? 60
              : 112
            : 0;
        const box = {
          x,
          y: y + inset,
          w: Math.max(1, width),
          h: Math.max(1, height - inset),
        };
        const rect = fitted(box.w, box.h, app.aspect);
        rect.x += box.x;
        rect.y += box.y;
        return { box, rect };
      })
      .sort((u, v) => v.rect.w - u.rect.w)[0];
    if (app.focus && app.closeUp && app.monitor === "Projector") {
      app.previewClip = free.box;
      app.displayRect = focusView(free.box, app.aspect, app.warps, true);
      return;
    }
    app.displayRect = free.rect;
    if (
      app.monitor === "Split" &&
      JSON.stringify(previous) !== JSON.stringify(free.rect)
    )
      refresh();
  });
  useStudioLoop(app, renderer, stage, screen, showFps, fail);
  useEffect(() => {
    const end = (event: globalThis.PointerEvent) => {
        // A control may disappear before its touch ends outside the frame.
        if (contacts.current.delete(event.pointerId)) two.current = false;
        if (!contacts.current.size) app.end();
      },
      space = () => app.frame.classList.remove("space");
    window.addEventListener("keyup", space);
    window.addEventListener("pointerup", end);
    window.addEventListener("pointercancel", end);
    return () => {
      window.removeEventListener("keyup", space);
      window.removeEventListener("pointerup", end);
      window.removeEventListener("pointercancel", end);
    };
  }, []);
  useEffect(() => {
    function key(e: KeyboardEvent) {
      // The paywall sheet is modal: only Escape, which closes it.
      if (app.paywallReason) {
        if (e.key === "Escape") {
          app.paywallReason = null;
          app.refresh();
        }
        return;
      }
      if (
        e.target instanceof HTMLElement &&
        e.target.closest("input,textarea,select")
      )
        return;
      if (e.key === "Escape") {
        app.black = false;
        app.open("");
      }
      if ((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === "z") {
        e.preventDefault();
        e.shiftKey ? app.redo() : app.undo();
      }
      if (e.key.toLowerCase() === "h") {
        app.black = !app.black;
        app.refresh();
      }
      if (
        e.key === "M" &&
        e.shiftKey &&
        !e.metaKey &&
        !e.ctrlKey &&
        !e.altKey
      ) {
        showControls((on) => {
          if (on) work(false);
          return !on;
        });
      }
      if (e.code === "Space" && app.mode === "Stage") {
        app.frame.classList.add("space");
        e.preventDefault();
      }
    }
    window.addEventListener("keydown", key);
    return () => window.removeEventListener("keydown", key);
  }, []);
  const missing = app.missingTest
    ? "tour-loop.mov"
    : app.missing.map((s) => s.input.name).join(", ");
  useEffect(() => {
    if (missing !== app.dismissed) app.dismissed = "";
  }, [missing]);
  const vault = ["Vault", "Add slot"].includes(app.panel);
  return (
    <main
      className={
        (app.focus ? "focus " : "") +
        (!controls ? "clean " : "") +
        (app.preferences.disableAppAnimations ? "still" : "")
      }
    >
      <div className="workspace">
        {controls && (
          <nav>
            <strong>
              <Prism />
              Apex Mapper
            </strong>
            <div className="row">
              {devices.map(([label, , , Icon], i) => (
                <button
                  key={label}
                  title={label}
                  className={i === device ? "on" : ""}
                  onClick={() => choose(i)}
                >
                  <Icon
                    style={i === 1 ? { transform: "rotate(90deg)" } : undefined}
                  />
                  <span>{label}</span>
                </button>
              ))}
            </div>
            <button
              title="Workbench"
              className={bench ? "on" : ""}
              onClick={() => work(!bench)}
            >
              <PanelRightOpen />
              <span>Workbench</span>
            </button>
          </nav>
        )}
        <div ref={area} className="area">
          <div
            ref={frame}
            className={
              "frame " +
              (activeDevice !== 3 ? "device" : "") +
              (app.portrait ? " portrait" : "")
            }
            style={
              width ? { width, height, transform: "scale(" + factor + ")" } : {}
            }
            onPointerDownCapture={(e) => {
              app.interrupted = false;
              for (const v of app.media.values())
                if (v.dataset.blocked) delete v.dataset.blocked;
              if (e.pointerType !== "touch") return;
              const a = position(e, app.frame);
              if (!contacts.current.size) reserved.current = false;
              // Keep global history gestures off controls and the mapped editing area.
              const r = app.rect;
              if (
                app.panel ||
                (e.target as Element).closest(
                  "button,input,.sequence,.pod,.layers,.focusControls",
                ) ||
                (app.mode === "Stage" &&
                  a.x >= r.x &&
                  a.x <= r.x + r.w &&
                  a.y >= r.y &&
                  a.y <= r.y + r.h)
              )
                reserved.current = true;
              contacts.current.set(e.pointerId, { start: a, end: a });
              if (contacts.current.size === 2) {
                two.current = true;
                chordStart.current = e.timeStamp;
              }
            }}
            onPointerMoveCapture={(e) => {
              const a = contacts.current.get(e.pointerId);
              if (a) a.end = position(e, app.frame);
            }}
            onPointerUpCapture={up}
            onPointerCancelCapture={(e) => {
              contacts.current.delete(e.pointerId);
              two.current = false;
            }}
          >
            <canvas className="stage" ref={stage} aria-label="Editor stage" />
            {app.black ? (
              <button
                className="restore"
                aria-label="Restore HUD"
                onClick={() => {
                  app.black = false;
                  refresh();
                }}
              />
            ) : (
              <>
                {app.frame && app.mode === "Stage" && <Stage app={app} />}
                {app.frame && app.mode === "Deck" && <Deck app={app} />}
                {app.frame &&
                  (app.mode === "Show" || app.editingReturnTicks !== null) && (
                    <Show app={app} />
                  )}
                {!vault && (
                  <>
                    {app.focus ? (
                      <FocusUI app={app} />
                    ) : (
                      <>
                        <div className="topLeft glass">
                          <button
                            aria-label="Project vault"
                            onClick={() => app.open("Project")}
                          >
                            <Prism />
                          </button>
                          {app.preferences.showProjectNameInTopBar && (
                            <button onClick={() => rename(app)}>
                              {app.doc.name}
                            </button>
                          )}
                        </div>
                        <div
                          className="topRight glass"
                          title={
                            app.connected
                              ? "Edits live on simulated projector"
                              : "Output offline"
                          }
                        >
                          <button
                            title="Projector output"
                            onClick={() => app.open("Rig")}
                          >
                            <i className={app.connected ? "lit" : ""} />
                            {app.connected
                              ? app.resolution.join("×")
                              : "Offline"}
                          </button>
                          {app.connected && (
                            <button
                              title="Grid"
                              className={app.grid ? "on" : ""}
                              onClick={() => {
                                app.grid = !app.grid;
                                refresh();
                              }}
                            >
                              <Grid3x3 />
                            </button>
                          )}
                        </div>
                        {app.mode !== "Show" && !app.panel && (
                          <div
                            className={
                              "corner " +
                              (app.left ? "opposite " : "") +
                              (app.mode === "Deck" ? "deckCorner" : "")
                            }
                          >
                            <button
                              className="glass"
                              title="Hide HUD"
                              onClick={() => {
                                app.black = true;
                                refresh();
                              }}
                            >
                              <Eye />
                            </button>
                            <div>
                              <small>
                                {app.mode === "Stage"
                                  ? "Mapping"
                                  : app.slot.input.kind}
                              </small>
                              <strong>
                                {app.mode === "Stage"
                                  ? app.selected.kind
                                  : app.slot.name}
                              </strong>
                            </div>
                          </div>
                        )}
                        {!(app.portrait && app.panel === "Slot") && (
                          <Orb app={app} />
                        )}
                      </>
                    )}
                    <Settings
                      app={app}
                      openBench={
                        controls
                          ? () => {
                              app.open("");
                              work(true);
                            }
                          : undefined
                      }
                    />
                    {missing && missing !== app.dismissed && (
                      <div className="glass missing row">
                        <span>Missing · {missing}</span>
                        <button
                          onClick={() => {
                            app.switchMode("Deck");
                            const v = app.missing[0];
                            if (v)
                              app.edit(
                                "Select missing",
                                () =>
                                  (app.doc.play.activeSlotIndex =
                                    app.doc.play.slots.indexOf(v)),
                              );
                            app.open("Vault");
                          }}
                        >
                          Replace
                        </button>
                        <button
                          aria-label="Dismiss missing"
                          onClick={() => {
                            app.dismissed = missing;
                            refresh();
                          }}
                        >
                          <X />
                        </button>
                      </div>
                    )}
                  </>
                )}
                {app.status && !app.padHistory && (
                  <button
                    className="glass toast"
                    role="status"
                    onClick={() => {
                      app.status = "";
                      refresh();
                    }}
                  >
                    {app.status}
                  </button>
                )}
              </>
            )}
            <Paywall app={app} />
            <DialogHost app={app} />
            {failure && <pre role="alert">{failure}</pre>}
          </div>
        </div>
        {controls && (
          <footer className="row">
            <span>{app.focus ? "Focus" : "Aperture"}</span>
            <code>
              {width || size[0]} × {height || size[1]}
            </code>
            <code id="fps">— FPS</code>
          </footer>
        )}
      </div>
      {controls && bench && (
        <Workbench app={app} screen={screen} close={() => work(false)} />
      )}
    </main>
  );
}
function DesktopRoot() {
  useEffect(() => connectRemote(app, window.mapperRemote, renderer), []);
  const stage = useRef<HTMLCanvasElement>(null),
    screen = useRef<HTMLCanvasElement>(null),
    [failure, fail] = useState("");
  useStudioLoop(app, renderer, stage, screen, showFps, fail);
  useEffect(() => {
    const end = () => app.end();
    function key(e: KeyboardEvent) {
      if (
        app.paywallReason ||
        app.grouping ||
        e.defaultPrevented ||
        (e.target instanceof HTMLElement &&
          e.target.closest("input,textarea,select,dialog,[contenteditable]"))
      )
        return;
      // Undo, Escape, H and the rest live in the workspace shortcut layer.
      if (e.metaKey || e.altKey || e.ctrlKey) return;
      if (
        app.mode === "Stage" &&
        app.selected &&
        /^Arrow(Left|Right|Up|Down)$/.test(e.key)
      ) {
        e.preventDefault();
        nudge(
          app,
          pt(
            (Number(e.key === "ArrowRight") - Number(e.key === "ArrowLeft")) *
              app.step,
            (Number(e.key === "ArrowDown") - Number(e.key === "ArrowUp")) *
              app.step,
          ),
        );
      }
    }
    window.addEventListener("pointerup", end, true);
    // Bubble phase lets target cancel handlers (like ClipTrack trim) run
    // app.abandon() before the window fallback commits the gesture.
    window.addEventListener("pointercancel", end);
    window.addEventListener("blur", end);
    window.addEventListener("keydown", key);
    return () => {
      window.removeEventListener("pointerup", end, true);
      window.removeEventListener("pointercancel", end);
      window.removeEventListener("blur", end);
      window.removeEventListener("keydown", key);
    };
  }, []);
  return (
    <>
      <Desktop
        app={app}
        stage={stage}
        screen={screen}
        onTiles={() => renderer.refreshTiles(app.frame.closest("main")!)}
      />
      {failure && (
        <pre className="dtFailure" role="alert">
          {failure}
        </pre>
      )}
    </>
  );
}
// Development bench for one desktop module at a time: /?desktop&lab=<name>.
const labParam = import.meta.env.DEV
  ? new URLSearchParams(location.search).get("lab")
  : null;
const splashOnLoad =
  !(desktopParam && labParam) &&
  wantsSplash(app.mapPad, location.search, navigator.webdriver);
function Root() {
  const [splash, setSplash] = useState(splashOnLoad);
  return (
    <>
      {desktopParam && labParam ? (
        <Lab app={app} name={labParam} />
      ) : desktopParam && !mockupParam ? (
        <DesktopRoot />
      ) : (
        <Frame />
      )}
      {splash && (
        <LaunchSplash
          animate={!app.preferences.disableAppAnimations}
          onFinished={() => setSplash(false)}
        />
      )}
    </>
  );
}
createRoot(document.getElementById("root")!).render(<Root />);
