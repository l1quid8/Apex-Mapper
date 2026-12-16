// Projector output bar for the desktop workspace. The bar keeps what a show
// needs at a glance: the display picker (native) or output toggle (web), the
// connection state, Grid, a one-line summary and a short watermark chip.
// Canvas, Rotation and Render size live in the "Output settings" popover.
import {
  useEffect,
  useId,
  useReducer,
  useRef,
  useState,
  type CSSProperties,
  type FocusEvent,
  type RefObject,
} from "react";
import {
  ChevronRight,
  Grid2x2,
  Maximize2,
  MonitorPlay,
  Settings2,
  Unplug,
} from "lucide-react";
import type { Studio } from "../store";
import { Projector } from "../Projector";
import { FREE_TIER, type PaywallReason } from "../paywall";
import { minutes, noticeOverCap } from "../PaywallSheet";
import "./output-bar.css";

export type OutputBarProps = {
  app: Studio;
  screen: RefObject<HTMLCanvasElement | null>;
};

const aspects = ["16:9", "4:3", "1:1", "display"];
const rotations = ["Default", "Vertical Left", "Vertical Right", "Upside Down"];
const renderSizes = ["720p", "1080p", "4K"];
/** Clockwise quarter turns, in the order render.ts applies them. */
const turns = ["Default", "Vertical Right", "Upside Down", "Vertical Left"];

/** `1920×1080 · 16:9 · 0°` */
export function outputSummary(app: Studio) {
  const [w, h] = app.resolution,
    orientation = app.preferences.projectorOrientation,
    portrait = orientation.startsWith("Vertical"),
    degrees = Math.max(0, turns.indexOf(orientation)) * 90;
  return [
    portrait ? h + "×" + w : w + "×" + h,
    app.doc.mapping.projection.aspect,
    degrees + "°",
  ].join(" · ");
}

type Watermark = { chip: string; text: string; reason: PaywallReason };

/** The free-tier notice, in the same cases as the shared banner. */
function watermark(app: Studio): Watermark | null {
  const p = app.paywall,
    s = p.status;
  if (p.entitlement !== "free" || app.black) return null;
  if (s.kind === "locked") {
    const until = new Date(s.until * 1000).toLocaleTimeString([], {
      hour: "numeric",
      minute: "2-digit",
    });
    return {
      chip: "Watermark on",
      text: "Watermark on until " + until,
      reason: "outputLocked",
    };
  }
  if (app.isProjectOverCap)
    return {
      chip: "Watermark on",
      text: `Watermark on: more than ${FREE_TIER.shapeCap} shapes`,
      reason: "overCapProject",
    };
  if (p.live && s.remaining < 60)
    return {
      chip: minutes(s.remaining) + " left",
      text: minutes(s.remaining) + " of free projection left",
      reason: "manual",
    };
  return null;
}

function unlock(app: Studio, reason: PaywallReason) {
  if (reason === "overCapProject") return noticeOverCap(app);
  app.paywallReason = reason;
  app.refresh();
}

export function OutputBar({ app, screen }: OutputBarProps) {
  const native = !!window.mapperDisplays;
  const [step, setStep] = useState(1),
    [open, setOpen] = useState(false),
    [settings, setSettings] = useState(false),
    [fps, setFps] = useState("–"),
    [, tick] = useReducer((n: number) => n + 1, 0);
  const wrap = useRef<HTMLDivElement>(null),
    trigger = useRef<HTMLButtonElement>(null),
    first = useRef<HTMLSelectElement>(null),
    dialogID = useId();
  useEffect(() => {
    const timer = window.setInterval(() => {
      const text = document.getElementById("dt-fps")?.textContent ?? "";
      setFps(text.replace(/\s*FPS$/, "") || "–");
      // Keeps the free-projection countdown in the chip current.
      tick();
    }, 500);
    return () => clearInterval(timer);
  }, []);

  function close(refocus: "always" | "if-lost") {
    setSettings(false);
    if (refocus === "always") trigger.current?.focus();
    else
      requestAnimationFrame(() => {
        const active = document.activeElement;
        if (!active || active === document.body) trigger.current?.focus();
      });
  }
  useEffect(() => {
    if (!settings) return;
    first.current?.focus();
    function down(e: PointerEvent) {
      if (!wrap.current?.contains(e.target as Node)) close("if-lost");
    }
    function key(e: KeyboardEvent) {
      // The paywall sheet owns Escape while it is open.
      if (e.key !== "Escape" || app.paywallReason || e.defaultPrevented) return;
      e.preventDefault();
      close("always");
    }
    document.addEventListener("pointerdown", down, true);
    document.addEventListener("keydown", key);
    return () => {
      document.removeEventListener("pointerdown", down, true);
      document.removeEventListener("keydown", key);
    };
  }, [settings]);
  // Tabbing out of the popover closes it without pulling focus back.
  function blur(e: FocusEvent) {
    const next = e.relatedTarget as Node | null;
    if (settings && next && !wrap.current?.contains(next)) setSettings(false);
  }

  const notice = watermark(app);
  return (
    <section className="dtOut dkOutBar" aria-label="Projector output">
      <div className="dtOutBar">
        {native ? (
          <div id="desktop-output" className="dtOutputMount">
            <Projector app={app} screen={screen} />
          </div>
        ) : (
          <button
            className="dtOutToggle"
            aria-expanded={open}
            onClick={() => setOpen(!open)}
          >
            <ChevronRight />
            Projector output
          </button>
        )}
        <span className={"dtChip " + (app.connected ? "live" : "")}>
          <i />
          {app.connected ? "Connected" : "Offline"}
        </span>
        <div className="dtOutControls">
          {!native && (
            <button
              className={app.connected ? "on" : ""}
              aria-pressed={app.connected}
              onClick={() => {
                app.connected = !app.connected;
                app.layout();
                app.refresh();
              }}
            >
              {app.connected ? <Unplug /> : <MonitorPlay />}
              {app.connected ? "Disconnect" : "Connect"}
            </button>
          )}
          <button
            className={app.grid ? "on" : ""}
            aria-pressed={app.grid}
            onClick={() => {
              app.grid = !app.grid;
              app.refresh();
            }}
          >
            <Grid2x2 />
            Grid
          </button>
        </div>
        {/* Mount point for desktop-host projector controls. */}
        {!native && <div id="desktop-output" className="dtOutputMount" />}
        {notice && (
          <button
            className="dkOutWatermark"
            title={notice.text + " · Unlock"}
            onClick={() => unlock(app, notice.reason)}
          >
            {notice.chip}
          </button>
        )}
        <div className="dkOutEnd">
          <output className="dkOutSummary" aria-label="Output summary">
            {outputSummary(app)}
          </output>
          <code className="dkOutFps">{fps} fps</code>
          <div className="dkOutSettings" ref={wrap} onBlur={blur}>
            <button
              ref={trigger}
              className={settings ? "on" : ""}
              aria-haspopup="dialog"
              aria-expanded={settings}
              aria-controls={settings ? dialogID : undefined}
              onClick={() => (settings ? close("always") : setSettings(true))}
            >
              <Settings2 />
              Output settings
            </button>
            {settings && (
              <div
                id={dialogID}
                className="dkOutPopover"
                role="dialog"
                aria-label="Output settings"
              >
                <label className="dtField">
                  Canvas
                  <select
                    ref={first}
                    value={app.doc.mapping.projection.aspect}
                    onChange={(e) =>
                      app.edit(
                        "Canvas aspect",
                        () =>
                          (app.doc.mapping.projection.aspect = e.target.value),
                      )
                    }
                  >
                    {aspects.map((k) => (
                      <option key={k}>{k}</option>
                    ))}
                  </select>
                </label>
                <label className="dtField">
                  Rotation
                  <select
                    value={app.preferences.projectorOrientation}
                    onChange={(e) => {
                      app.preferences.projectorOrientation = e.target.value;
                      app.savePrefs();
                    }}
                  >
                    {rotations.map((k) => (
                      <option key={k}>{k}</option>
                    ))}
                  </select>
                </label>
                <label className="dtField">
                  Render size
                  <select
                    value={app.preferences.outputResolution}
                    onChange={(e) => {
                      app.preferences.outputResolution = e.target.value;
                      app.savePrefs();
                    }}
                  >
                    {renderSizes.map((k) => (
                      <option key={k}>{k}</option>
                    ))}
                  </select>
                </label>
                {!native && (
                  <button
                    className={app.fullPixels ? "on" : ""}
                    aria-pressed={app.fullPixels}
                    title="Render the clean output canvas at full resolution"
                    onClick={() => {
                      app.fullPixels = !app.fullPixels;
                      app.refresh();
                    }}
                  >
                    <Maximize2 />
                    Full-res buffer
                  </button>
                )}
                {notice && (
                  <div className="dkOutNotice" role="note">
                    <span>{notice.text}</span>
                    <button onClick={() => unlock(app, notice.reason)}>
                      Unlock
                    </button>
                  </div>
                )}
              </div>
            )}
          </div>
        </div>
      </div>
      {/* The render loop paints the clean projector frame into the hidden
          screen canvas mounted by the desktop shell. */}
      {open && (
        <div className="dtOutScreen">
          <div
            className="dtOutFrame"
            style={{ aspectRatio: String(app.aspect) } as CSSProperties}
          >
            <span className="dtOutPlaceholder">
              Clean projector output — the desktop host renders this display.
            </span>
          </div>
        </div>
      )}
      {app.mode === "Stage" && (
        <div className="dtOutFoot">
          Nudge
          <div className="dtSeg" role="group" aria-label="Nudge step">
            {[1, 5, 20].map((k) => (
              <button
                key={k}
                className={k === step ? "on" : ""}
                aria-pressed={k === step}
                onClick={() => {
                  setStep(k);
                  app.step = k;
                  app.refresh();
                }}
              >
                {k} px
              </button>
            ))}
          </div>
        </div>
      )}
    </section>
  );
}
