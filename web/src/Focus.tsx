import { Expand, Maximize, Redo2, Scan, Undo2 } from "lucide-react";
import { focusView } from "./focusView";
import { fitted, pt } from "./geometry";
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

// Take a snapshot of the fitted camera. Re-fitting during a corner drag
// would move both the editing target and the pointer coordinate system.
function fitMap(app: Props["app"]) {
  const w = app.frame.clientWidth,
    h = app.frame.clientHeight;
  const full = fitted(w, h, app.aspect);
  if (app.zoom > 1) {
    app.zoom = 1;
  } else {
    const rail = app.frame.querySelector<HTMLElement>(".stageRail")!;
    const x = app.portrait ? 8 : rail.offsetLeft + rail.offsetWidth + 12;
    const y = 128;
    const bottom = app.portrait ? rail.offsetTop : h;
    let view = focusView(
      { x, y, w: Math.max(1, w - x - 8), h: Math.max(1, bottom - y - 12) },
      app.aspect,
      app.warps,
      true,
    );
    // Short landscape screens have more usable space between the two
    // tool groups than below them. Leave room for the rotation grip.
    if (!app.portrait) {
      const tools = app.frame.querySelector<HTMLElement>(".focusTools.Stage")!;
      const zoom = app.frame.querySelector<HTMLElement>(".zoom")!;
      const left = tools.offsetLeft + tools.offsetWidth + 16;
      const center = focusView(
        {
          x: left,
          y: 78,
          w: Math.max(1, zoom.offsetLeft - left - 46),
          h: Math.max(1, h - 90),
        },
        app.aspect,
        app.warps,
        true,
      );
      if (center.w > view.w) view = center;
    }
    app.zoom = Math.max(1, view.w / full.w);
    app.fittedMapSize = pt(w, h);
    app.offset = pt(view.x + (view.w - w) / 2, view.y + (view.h - h) / 2);
    if (app.zoom === 1) app.toast("Surfaces already fit");
  }
  app.layout();
  app.refresh();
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
          {app.mode === "Stage" && (
            <>
              <History app={app} />
              <button className="mapFit" onClick={() => fitMap(app)}>
                {app.zoom > 1 ? "Full frame" : "Fit surfaces"}
              </button>
            </>
          )}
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
