// Project dock panel: name, frame rate, preferences, import/export and the
// free-tier rows. The dock tab is its heading.
import { Download } from "lucide-react";
import type { Studio } from "../../store";
import {
  AccentPicker,
  AppearancePicker,
  Import,
  download,
} from "../../Settings";
import { FreeTierBench, UnlockRows } from "../../PaywallSheet";
import "../panels-a.css";

const bools = [
  ["showBorder", "Outer border"],
  ["miniMapThumbnails", "Mini map thumbnails"],
  ["showProjectNameInTopBar", "Project name in HUD"],
  ["showShapeOutlineInCrop", "Crop outline"],
  ["muteImportedVideos", "Mute imported videos"],
  ["invertedLayerOrder", "Invert layer order"],
  ["disableAppAnimations", "Disable animations"],
] as const;

export function ProjectPanel({
  app,
  onPhones,
}: {
  app: Studio;
  /** Reveals the Phones tab; omitted when the panel is used on its own. */
  onPhones?: () => void;
}) {
  const p = app.preferences;
  return (
    <section className="dkPanel dkProject" aria-label="Project settings">
      <div className="dkProjectBody">
        <div className="dkProjectGroup">
          <label className="dtField wide">
            Name
            <input
              key={app.doc.name}
              defaultValue={app.doc.name}
              onKeyDown={(e) => {
                if (e.key === "Enter") e.currentTarget.blur();
              }}
              onBlur={(e) => {
                const name = e.currentTarget.value.trim() || "Untitled";
                e.currentTarget.value = name;
                if (name !== app.doc.name)
                  app.edit("Rename project", () => (app.doc.name = name));
              }}
            />
          </label>
          <div
            className="dtField wide"
            role="group"
            aria-label="Target frame rate"
          >
            <span>Target frame rate</span>
            <div className="dtSeg">
              {[30, 60].map((k) => (
                <button
                  key={k}
                  className={p.targetFPS === k ? "on" : ""}
                  aria-pressed={p.targetFPS === k}
                  onClick={() => {
                    p.targetFPS = k;
                    app.savePrefs();
                  }}
                >
                  {k} fps
                </button>
              ))}
            </div>
          </div>
        </div>
        <div className="dtField wide">
          <span>Appearance</span>
          <AppearancePicker app={app} />
        </div>
        <div className="dtField wide">
          <span>Accent color</span>
          <AccentPicker app={app} />
        </div>
        {onPhones && (
          <div className="dtField wide">
            <span>Phones</span>
            <button className="dkProjectPhones" onClick={onPhones}>
              Pair a phone or manage remotes
            </button>
          </div>
        )}
        <div className="dtChecks dkProjectChecks">
          {bools.map(([key, label]) => (
            <label key={key}>
              <input
                type="checkbox"
                checked={p[key]}
                onChange={() => {
                  p[key] = !p[key];
                  app.savePrefs();
                }}
              />
              {label}
            </label>
          ))}
        </div>
        <div className="dtImport dkProjectFiles">
          <Import app={app} />
          <button onClick={() => download(app)}>
            <Download />
            Export
          </button>
        </div>
        <div className="dtFreeTier">
          <UnlockRows app={app} />
          <FreeTierBench app={app} />
        </div>
      </div>
    </section>
  );
}
