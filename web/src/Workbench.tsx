import { useEffect, useRef, useState, type RefObject } from "react";
import {
  Activity,
  ChevronDown,
  ChevronUp,
  GripHorizontal,
  CodeXml,
  Download,
  Eye,
  Grid3x3,
  Monitor,
  Redo2,
  Undo2,
  X,
  HelpCircle,
  Power,
} from "lucide-react";
import { Import, download } from "./Settings";
import { parse } from "./document";
import type { Props } from "./controls";
export const bindings: Record<string, string[]> = {
  Stage: ["Forge", "Layers", "Precision", "Wall"],
  Deck: ["Vault", "Tune", "Crop", "FX"],
  Show: ["Scenes", "Curves", "Curves", "Audio"],
};
export function Workbench({
  app,
  screen,
  close,
}: Props & { screen: RefObject<HTMLCanvasElement | null>; close: () => void }) {
  const [editor, write] = useState<string | null>(null),
    [error, setError] = useState(""),
    [spot, place] = useState<[number, number] | null>(null),
    [folded, fold] = useState(false),
    box = useRef<HTMLElement>(null),
    grab = useRef<{ x: number; y: number; left: number; top: number } | null>(
      null,
    );
  // Keep at least the header on screen so the window can always be dragged back.
  const clamp = (left: number, top: number): [number, number] => {
    const w = box.current?.offsetWidth ?? 340;
    return [
      Math.min(Math.max(left, 8 - w + 120), innerWidth - 120),
      Math.min(Math.max(top, 8), innerHeight - 56),
    ];
  };
  const settle = (left: number, top: number) => place(clamp(left, top));
  // A browser resize can strand a dragged window off-screen; pull it back.
  useEffect(() => {
    const onResize = () => place((p) => p && clamp(p[0], p[1]));
    addEventListener("resize", onResize);
    return () => removeEventListener("resize", onResize);
  }, []);
  const update = (
    key: "connected" | "grid" | "holiday" | "black" | "missingTest",
  ) => {
    app[key] = !app[key];
    app.dismissed = "";
    app.layout();
    app.refresh();
  };
  return (
    <aside
      ref={box}
      className={"glass bench" + (folded ? " folded" : "")}
      style={
        spot
          ? {
              left: spot[0],
              top: spot[1],
              right: "auto",
              // Grow only to the screen bottom from wherever it was dropped,
              // so the lower sections stay reachable by scrolling.
              maxHeight: `max(56px, calc(100dvh - ${spot[1] + 16}px))`,
            }
          : undefined
      }
    >
      <header
        className="row"
        title="Drag to move"
        onPointerDown={(e) => {
          if ((e.target as Element).closest("button") || !box.current) return;
          const r = box.current.getBoundingClientRect();
          grab.current = { x: e.clientX, y: e.clientY, left: r.left, top: r.top };
          e.currentTarget.setPointerCapture(e.pointerId);
        }}
        onPointerMove={(e) => {
          const g = grab.current;
          if (g) settle(g.left + e.clientX - g.x, g.top + e.clientY - g.y);
        }}
        onPointerUp={() => (grab.current = null)}
        onPointerCancel={() => (grab.current = null)}
      >
        <GripHorizontal className="grip" />
        <h2>Workbench</h2>
        <button
          title={folded ? "Expand workbench" : "Collapse workbench"}
          onClick={() => fold(!folded)}
        >
          {folded ? <ChevronDown /> : <ChevronUp />}
        </button>
        <button title="Hide workbench" onClick={close}>
          <X />
        </button>
      </header>
      <div className="benchBody">
      <section>
        <header className="row">
          <strong>
            <Monitor />
            Projector
          </strong>
          <button
            title="Connect or disconnect"
            className={app.connected ? "live" : ""}
            onClick={() => update("connected")}
          >
            <Power />
            {app.connected ? "Live" : "Offline"}
          </button>
        </header>
        <canvas
          ref={screen}
          id="projector"
          style={{ aspectRatio: app.resolution.join("/") }}
          aria-label="Simulated projector"
        />
        <div className="row">
          <select
            aria-label="Projector resolution"
            value={app.resolution.join("×")}
            onChange={(e) => {
              app.resolution = e.target.value.split("×").map(Number);
              app.layout();
              app.refresh();
            }}
          >
            {["1920×1080", "3840×2160", "1280×800", "1024×768"].map((k) => (
              <option key={k}>{k}</option>
            ))}
          </select>
          <button
            title="Test grid"
            className={app.grid ? "on" : ""}
            onClick={() => update("grid")}
          >
            <Grid3x3 />
          </button>
          <button onClick={() => app.open("Rig")}>Rig</button>
        </div>
        <label className="row">
          <span>Full-resolution buffer</span>
          <input
            type="checkbox"
            checked={app.fullPixels}
            onChange={() => {
              app.fullPixels = !app.fullPixels;
              app.refresh();
            }}
          />
        </label>
      </section>
      <section>
        <strong>
          <Activity />
          Gesture monitor
        </strong>
        <output className="event">{app.event}</output>
        <div className="row">
          <button
            title="2-finger undo"
            disabled={!app.canUndo}
            onClick={app.undo}
          >
            <Undo2 />
            {app.undoStack.length}
          </button>
          <button
            title="2-finger redo"
            disabled={!app.canRedo}
            onClick={app.redo}
          >
            <Redo2 />
            {app.redoStack.length}
          </button>
          <button
            className={app.black ? "on" : ""}
            onClick={() => update("black")}
          >
            <Eye />
            HUD
          </button>
        </div>
      </section>
      <details open>
        <summary>
          <HelpCircle />
          Gesture coach
          <ChevronDown />
        </summary>
        <p>
          Tap the orb to change workspace. Flick from its center or try a
          shortcut here.
        </p>
        <div className="coach">
          {bindings[app.mode].map((name, i) =>
            app.mode === "Show" && i === 2 ? null : (
              <button key={i} onClick={() => app.open(name)}>
                <b>{["↑", "←", "↖", "→"][i]}</b>
                {name}
              </button>
            ),
          )}
        </div>
        <p>
          {app.mode === "Stage"
            ? "Double-tap an edge to add a point. Hold to bend. Pinch inside to transform or outside to zoom."
            : app.mode === "Deck"
              ? app.portrait
                ? "Tap the capsule to see slots and actions. Swipe to switch slots. Drag up to patch a surface or drop on the frame for background fill."
                : "Drag a slot onto a surface to patch it. Hold a Vault tile to audition."
              : "Pull the grip to resize. Double-tap a clip to edit its curves."}
        </p>
        <p>
          Swipe with two fingers to undo or redo. Double-tap with two fingers or
          press H to hide the HUD.
        </p>
      </details>
      <details>
        <summary>
          <CodeXml />
          Document & history
          <ChevronDown />
        </summary>
        <div className="row">
          <Import app={app} />
          <button onClick={() => download(app)}>
            <Download />
            Export
          </button>
        </div>
        <textarea
          aria-label="Mapping JSON"
          value={editor ?? JSON.stringify(app.doc, null, 2)}
          onChange={(e) => write(e.target.value)}
          spellCheck={false}
        />
        <div className="row">
          <button
            disabled={editor === null}
            onClick={() => {
              try {
                const next = parse(editor!, app.doc);
                app.replace(next, "Applied JSON");
                write(null);
                setError("");
              } catch (e) {
                setError(String(e));
              }
            }}
          >
            Apply JSON
          </button>
          <button
            onClick={() => {
              write(null);
              setError("");
            }}
            disabled={editor === null}
          >
            Revert
          </button>
        </div>
        <p className="danger">{error}</p>
        {[app.undoStack, app.redoStack].map((stack, i) => (
          <div key={i}>
            <h4>
              {i ? "Redo" : "Undo"} · {stack.length} / 30
            </h4>
            {[...stack].reverse().map((snap, j) => (
              <p key={j}>
                {snap.isTimelineEdit ? "Timeline" : "Project"} · {snap.label}
              </p>
            ))}
          </div>
        ))}
      </details>
      <details>
        <summary>
          <Activity />
          Simulations & recovery
          <ChevronDown />
        </summary>
        <button onClick={app.interrupt}>Background / interrupt audio</button>
        <button
          className={app.missingTest ? "on" : ""}
          onClick={() => update("missingTest")}
        >
          Simulate missing video
        </button>
        <button
          className={app.holiday ? "on" : ""}
          onClick={() => update("holiday")}
        >
          Season · {app.holiday ? "Dec 20" : "Normal"}
        </button>
        <button
          onClick={() => {
            app.flush();
            app.toast("Recovery saved");
          }}
        >
          Flush recovery
        </button>
        <button onClick={app.clear}>Clear recovery</button>
        <button onClick={app.corrupt}>Simulate corrupt recovery</button>
      </details>
      <footer>Simulated HDMI / AirPlay · Local session</footer>
      </div>
    </aside>
  );
}
