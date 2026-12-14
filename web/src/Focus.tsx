import { Expand, Maximize, Redo2, Scan, Undo2 } from "lucide-react";
import { FocusPad } from "./FocusPad";
import { FocusSource } from "./FocusSource";
import { FocusHeader } from "./FocusHeader";
import { FocusMore } from "./FocusMore";
import { rename } from "./Settings";
import type { Props } from "./controls";
import "./focus.css";

function History({ app }: Props) {
  return (
    <>
      <button aria-label="Undo" disabled={!app.canUndo} onClick={app.undo}>
        <Undo2 />
      </button>
      <button aria-label="Redo" disabled={!app.canRedo} onClick={app.redo}>
        <Redo2 />
      </button>
    </>
  );
}

export function FocusUI({ app }: Props) {
  const play = app.mode === "Deck";
  const toggle = () => {
    if (app.monitor !== "Projector") app.monitor = "Projector";
    else app.closeUp = !app.closeUp;
    app.refresh();
  };
  const hide = () => {
    app.black = true;
    app.refresh();
  };
  if (app.panel === "FocusMore") return <FocusMore app={app} />;
  if (app.panel) return null;
  return (
    <>
      <div className="focusNav">
        <FocusHeader app={app} />
      </div>
      {play ? (
        <div className="focusLayout">
          <div className="focusScreen">
            <div className="focusImage" />
            <div className="focusActions">
              <History app={app} />
              <button
                className="focusFit"
                aria-pressed={app.closeUp && app.monitor === "Projector"}
                onClick={toggle}
                title={
                  app.monitor !== "Projector"
                    ? "Return to projected view"
                    : app.closeUp
                      ? "Show full output"
                      : "Fit mapped surfaces"
                }
              >
                {app.closeUp ? <Scan /> : <Maximize />}
                {app.monitor !== "Projector"
                  ? app.monitor
                  : app.closeUp
                    ? "Full frame"
                    : "Fit surfaces"}
              </button>
              <button aria-label="Hide HUD" onClick={hide}>
                <Expand />
              </button>
            </div>
          </div>
          <div className="focusControls">
            <div className="focusStrip">
              <FocusSource app={app} />
            </div>
            <div className="focusField">
              <FocusPad app={app} />
            </div>
            <label className="focusOpacity">
              Opacity
              <input
                type="range"
                min={0}
                max={100}
                value={Math.round(app.slot.opacity * 100)}
                aria-label="Opacity"
                onPointerDown={app.begin}
                onChange={(e) =>
                  app.edit("Opacity", () => {
                    app.slot.opacity = e.target.valueAsNumber / 100;
                  })
                }
              />
              <output>{Math.round(app.slot.opacity * 100)}%</output>
            </label>
          </div>
        </div>
      ) : (
        <div className={"focusTools " + app.mode}>
          {app.mode === "Stage" && <History app={app} />}
          <button aria-label="Hide HUD" onClick={hide}>
            <Expand />
          </button>
        </div>
      )}
      {app.preferences.showProjectNameInTopBar &&
        app.editingReturnTicks === null &&
        play && (
          <button className="focusName glass" onClick={() => rename(app)}>
            {app.doc.name}
          </button>
        )}
    </>
  );
}
