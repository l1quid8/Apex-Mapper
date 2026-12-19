import { exportDoc } from "./exportDoc";
import { requestName } from "./requestName";
import { useState } from "react";
import { Download, Upload, Settings2, Trash2 } from "lucide-react";
import { parse, preset, presets, style, type Appearance } from "./document";
import { accentPresets, defaultAccent, normalizeHex } from "./accent";
import { Pod, Ticks, type Props } from "./controls";
import { formatBytes } from "./media";
import type { Studio } from "./store";
import { noticeOverCap, UnlockRows } from "./PaywallSheet";
import { ask } from "./desk/Dialog";
import {
  frameRateNote,
  frameRateOptions,
  preferenceToggles,
} from "./preferencesSchema";
export function download(app: Studio): Promise<void> {
  const bridge = window.mapperDisplays;
  return exportDoc(
    app.doc.name + ".mapping.json",
    JSON.stringify(app.doc, null, 2),
    app.toast,
    bridge?.save?.bind(bridge),
  );
}
export function Import({ app }: Props) {
  return (
    <label className="file">
      <Upload />
      Import
      <input
        type="file"
        accept=".json,application/json"
        onChange={async (e) => {
          const f = e.target.files?.[0];
          e.target.value = "";
          if (f)
            try {
              const d = parse(await f.text());
              app.replace(d, "Imported " + d.name);
              noticeOverCap(app);
            } catch (error) {
              app.toast("Import failed · " + (error as Error).message);
            }
        }}
      />
    </label>
  );
}
export function rename(app: Studio) {
  requestName("Project name", app.doc.name, (name) =>
    app.edit("Rename project", () => (app.doc.name = name)),
  );
}
export function MediaLibrary({ app }: Props) {
  const rows = [...app.mediaEntries.values()].sort(
    (a, b) =>
      b.savedAt.localeCompare(a.savedAt) || a.name.localeCompare(b.name),
  );
  const total = rows.reduce((sum, r) => sum + r.size, 0);
  return (
    <details className="library" open>
      <summary>
        Media library · {rows.length} {rows.length === 1 ? "file" : "files"} ·{" "}
        {formatBytes(total)}
      </summary>
      <p>
        Imported files are kept on this device so a reopened project still
        plays. Clearing removes them from disk; projects keep the file names.
      </p>
      {app.mediaRestoring && <p role="status">Reading saved media…</p>}
      {!rows.length && !app.mediaRestoring && <p>Nothing saved yet.</p>}
      {rows.map((row) => {
        const problem = app.mediaErrors.get(row.name);
        return (
          <div className="row libraryRow" key={row.name}>
            <span>{row.name}</span>
            <code>{formatBytes(row.size)}</code>
            {problem ? (
              <span className="problem" role="status">
                {problem}
              </span>
            ) : (
              <span>{app.media.has(row.name) ? "Ready" : "Not loaded"}</span>
            )}
            <button
              aria-label={"Remove " + row.name + " from this device"}
              onClick={() => void app.forget(row.name)}
            >
              <Trash2 />
            </button>
          </div>
        );
      })}
      {!!rows.length && (
        <button
          onClick={async () => {
            if (
              await ask(app, {
                title: "Clear saved media?",
                body:
                  "Delete " +
                  rows.length +
                  " saved file(s) from this device? Projects keep their file names and will show as missing.",
                confirm: "Delete files",
                danger: true,
              })
            )
              void app.forgetAll();
          }}
        >
          <Trash2 />
          Clear saved media
        </button>
      )}
    </details>
  );
}
export function Settings(props: Props & { openBench?: () => void }) {
  return <Panel {...props} />;
}
function Panel({ app, openBench }: Props & { openBench?: () => void }) {
  const p = app.preferences,
    [external, set] = useState(false),
    key = external ? "externalMappingStyle" : "deviceMappingStyle",
    s = p[key];
  const aspect = app.doc.mapping.projection;
  const orientation = (
    <label>
      Orientation
      <select
        value={p.projectorOrientation}
        onChange={(e) => {
          p.projectorOrientation = e.target.value;
          app.savePrefs();
        }}
      >
        {["Default", "Vertical Left", "Vertical Right", "Upside Down"].map(
          (k) => (
            <option key={k}>{k}</option>
          ),
        )}
      </select>
    </label>
  );
  if (app.panel === "Project")
    return (
      <Pod app={app} title="Project vault" className="settings">
        <button
          className="projectName"
          title="Rename project"
          onClick={() => rename(app)}
        >
          {app.doc.name} ↗
        </button>
        <div className="row">
          <Import app={app} />
          <button onClick={() => download(app)}>
            <Download />
            Export
          </button>
        </div>
        <button onClick={() => app.open("Preferences")}>
          <Settings2 />
          Preferences
        </button>
        {app.hasVault && <MediaLibrary app={app} />}
        {app.focus && openBench && (
          <button onClick={openBench}>Workbench</button>
        )}
        <UnlockRows app={app} />
        <h4>Starter projects</h4>
        {presets.map((name, i) => (
          <button
            className="starter"
            key={name}
            onClick={async () => {
              if (
                await ask(app, {
                  title: "Replace this project with " + name + "?",
                  body: "You can undo this.",
                  confirm: "Replace",
                })
              ) {
                const project = app.starter(i);
                app.replace(project, "Loaded " + name);
                noticeOverCap(app);
              }
            }}
          >
            <svg width="58" height="42" viewBox="0 0 100 78">
              {preset(i).mapping.warpViews.map((w, k) => (
                <polygon
                  key={k}
                  points={w.points
                    .map((p) => p.x * 130 - 15 + "," + p.y * 78)
                    .join(" ")}
                  fill="#22d3ee21"
                  stroke="var(--cyan)"
                  strokeWidth="2"
                />
              ))}
            </svg>
            {name}
          </button>
        ))}
      </Pod>
    );
  if (app.panel === "Rig")
    return (
      <Pod app={app} title="Projector rig" className="settings">
        {!window.mapperDisplays && (
          <button
            className={app.connected ? "live" : ""}
            onClick={() => {
              app.connected = !app.connected;
              app.layout();
              app.refresh();
            }}
          >
            {app.connected ? "Disconnect" : "Connect"} simulated output
          </button>
        )}
        <label>
          Canvas
          <select
            value={aspect.aspect}
            onChange={(e) =>
              app.edit("Canvas aspect", () => (aspect.aspect = e.target.value))
            }
          >
            {["16:9", "4:3", "1:1", "display"].map((k) => (
              <option key={k}>{k}</option>
            ))}
          </select>
        </label>
        {orientation}
        <button
          className={app.grid ? "on" : ""}
          onClick={() => {
            app.grid = !app.grid;
            app.refresh();
          }}
        >
          Calibration grid
        </button>
        <h4>Nudge all surfaces</h4>
        <div className="row">
          {[1, 5, 20].map((k) => (
            <button
              key={k}
              className={k === app.step ? "on" : ""}
              onClick={() => {
                app.step = k;
                app.refresh();
              }}
            >
              {k} px
            </button>
          ))}
        </div>
        <Ticks app={app} whole />
        <button
          onClick={() => {
            set(true);
            app.open("Preferences");
          }}
        >
          Mapping design
        </button>
      </Pod>
    );
  if (app.panel === "Wall")
    return (
      <Pod app={app} title="Reference wall">
        <label className="file">
          <Upload />
          Choose image
          <input
            type="file"
            accept="image/*"
            onChange={(e) => {
              const f = e.target.files?.[0];
              e.target.value = "";
              if (!f) return;
              const img = new Image(),
                url = URL.createObjectURL(f);
              img.onload = () => {
                app.background = img;
                URL.revokeObjectURL(url);
                app.open("");
                app.toast("Reference · 45%");
              };
              img.onerror = () => {
                URL.revokeObjectURL(url);
                app.toast("Cannot read image");
              };
              img.src = url;
            }}
          />
        </label>
        <button
          disabled={!app.background}
          onClick={() => {
            app.background = null;
            app.open("");
          }}
        >
          <Trash2 />
          Clear background
        </button>
      </Pod>
    );
  if (app.panel !== "Preferences") return null;
  return (
    <Pod app={app} title="Preferences" className="settings">
      <h4>Appearance</h4>
      <AppearancePicker app={app} />
      <h4>Accent color</h4>
      <AccentPicker app={app} />
      {preferenceToggles.map(({ key, label }) => (
        <label key={key}>
          {label}
          <input
            type="checkbox"
            checked={p[key]}
            onChange={() => {
              p[key] = !p[key];
              app.savePrefs();
            }}
          />
        </label>
      ))}
      {orientation}
      <h4>Target frame rate</h4>
      <FrameRatePicker app={app} />
      <label>
        Resolution
        <select
          value={p.outputResolution}
          onChange={(e) => {
            p.outputResolution = e.target.value;
            app.savePrefs();
          }}
        >
          {["240p", "480p", "720p", "1080p", "4K"].map((k) => (
            <option key={k}>{k}</option>
          ))}
        </select>
      </label>
      <h4>Mapping design</h4>
      <div className="row">
        <button className={!external ? "on" : ""} onClick={() => set(false)}>
          Device
        </button>
        <button className={external ? "on" : ""} onClick={() => set(true)}>
          Projector
        </button>
      </div>
      <label>
        Pattern
        <select
          value={s.pattern}
          onChange={(e) => {
            s.pattern = e.target.value;
            app.savePrefs();
          }}
        >
          {["Fill", "Grid", "Checkerboard"].map((k) => (
            <option key={k}>{k}</option>
          ))}
        </select>
      </label>
      {(
        ["primaryColorHex", "secondaryColorHex", "borderColorHex"] as const
      ).map((k) => (
        <label key={k}>
          {k.replace("ColorHex", "")}{" "}
          <input
            type="color"
            value={s[k]}
            onChange={(e) => {
              s[k] = e.target.value;
              app.savePrefs();
            }}
          />
        </label>
      ))}
      {(["pinSize", "opacity", "checkerboardSections"] as const).map((k, i) => (
        <label key={k}>
          {["Pin size", "Opacity", "Sections"][i]} <code>{s[k]}</code>
          <input
            type="range"
            min={[20, 0.1, 2][i]}
            max={[56, 1, 16][i]}
            step={i === 1 ? 0.01 : 1}
            value={s[k]}
            onChange={(e) => {
              s[k] = +e.target.value;
              app.savePrefs();
            }}
          />
        </label>
      ))}
      <button
        onClick={() => {
          p[key] = style(external);
          app.savePrefs();
        }}
      >
        Restore design defaults
      </button>
    </Pod>
  );
}

/**
 * 30 or 60 fps target for the render loop, with a plain note on render cost.
 * Shared by mobile/web Preferences and the desktop Settings dialog.
 */
export function FrameRatePicker({
  app,
  segmented = false,
}: {
  app: Studio;
  segmented?: boolean;
}) {
  const p = app.preferences;
  return (
    <div className="fpsField" role="group" aria-label="Target frame rate">
      <div className={segmented ? "dtSeg" : "row"}>
        {frameRateOptions.map((fps) => (
          <button
            key={fps}
            type="button"
            className={p.targetFPS === fps ? "on" : ""}
            aria-pressed={p.targetFPS === fps}
            onClick={() => {
              p.targetFPS = fps;
              app.savePrefs();
            }}
          >
            {fps} fps
          </button>
        ))}
      </div>
      <p className="fpsNote">{frameRateNote}</p>
    </div>
  );
}

const appearanceOptions: { id: Appearance; label: string }[] = [
  { id: "light", label: "Light" },
  { id: "dark", label: "Dark" },
  { id: "system", label: "System" },
];

/**
 * Light, Dark or System for the editing interface. Shared by Preferences and the
 * desktop Project panel, and sits directly above the accent picker in both.
 */
export function AppearancePicker({ app }: { app: Studio }) {
  const p = app.preferences;
  return (
    <div
      className="row appearanceRow"
      role="radiogroup"
      aria-label="Appearance"
    >
      {appearanceOptions.map((option) => (
        <button
          key={option.id}
          type="button"
          role="radio"
          aria-checked={p.appearance === option.id}
          className={p.appearance === option.id ? "on" : ""}
          onClick={() => {
            p.appearance = option.id;
            app.savePrefs();
          }}
        >
          {option.label}
        </button>
      ))}
    </div>
  );
}

/** Preset swatches plus a free colour input. Shared by Preferences and the desktop Project panel. */
export function AccentPicker({ app }: { app: Studio }) {
  const p = app.preferences;
  const current = p.accentHex ?? defaultAccent;
  return (
    <div className="row accentRow" role="radiogroup" aria-label="Accent color">
      {accentPresets.map((hex) => (
        <button
          key={hex}
          role="radio"
          aria-checked={current === hex}
          aria-label={"Accent " + hex}
          className={"swatch" + (current === hex ? " on" : "")}
          style={{ background: hex }}
          onClick={() => {
            p.accentHex = hex === defaultAccent ? null : hex;
            app.savePrefs();
          }}
        />
      ))}
      <input
        type="color"
        aria-label="Custom accent color"
        value={current.toLowerCase()}
        onChange={(e) => {
          p.accentHex = normalizeHex(e.target.value);
          app.savePrefs();
        }}
      />
    </div>
  );
}
