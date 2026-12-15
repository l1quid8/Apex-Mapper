import { useState, type RefObject } from "react";
import {
  Activity,
  ChevronDown,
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
import { FreeTierBench, noticeOverCap } from "./PaywallSheet";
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
    [error, setError] = useState("");
  const update = (
    key: "connected" | "grid" | "holiday" | "black" | "missingTest",
  ) => {
    app[key] = !app[key];
    app.dismissed = "";
    app.layout();
    app.refresh();
  };
  return (
    <aside>
      <header className="row">
        <h2>Workbench</h2>
        <button title="Hide workbench" onClick={close}>
          <X />
        </button>
      </header>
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
      <FreeTierBench app={app} />
      <details open>
        <summary>
          <HelpCircle />
          Gesture coach
          <ChevronDown />
        </summary>
        <p>
          {app.focus
            ? "Choose Map, Play or Show above the preview, or try a shortcut here."
            : "Tap the orb to change workspace. Flick from its center or try a shortcut here."}
        </p>
        <div className="coach">
          {bindings[app.mode].map((name, i) =>
            app.mode === "Show" && i === 2 ? null : (
              <button key={i} onClick={() => app.open(name)}>
                {!app.focus && <b>{["↑", "←", "↖", "→"][i]}</b>}
                {name}
              </button>
            ),
          )}
        </div>
        <p>
          {app.mode === "Stage"
            ? "Double-tap an edge to add a point. Hold to bend. Pinch inside to transform or outside to zoom."
            : app.mode === "Deck"
              ? app.focus
                ? "Drag horizontally and vertically on the pad to adjust two settings. Tap the visual to replace it. Find routing under More."
                : app.portrait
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
                noticeOverCap(app);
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
    </aside>
  );
}
