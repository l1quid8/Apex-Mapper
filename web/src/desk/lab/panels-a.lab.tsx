// Bench for the Media and Project dock panels: pick a panel and give it any
// dock size, from a 200px side dock to a 92px-high full-width bottom dock.
import { useState } from "react";
import type { Studio } from "../../store";
import { MediaPanel } from "../panels/MediaPanel";
import { ProjectPanel } from "../panels/ProjectPanel";

const panels = ["Media", "Project"] as const;

export default function PanelsALab({ app }: { app: Studio }) {
  const [panel, setPanel] = useState<(typeof panels)[number]>("Media"),
    [width, setWidth] = useState(288),
    [height, setHeight] = useState(900);
  const size = (label: string, value: number, set: (n: number) => void) => (
    <label className="dtField">
      {label}
      <input
        type="number"
        min={1}
        value={value}
        onChange={(e) => set(Math.max(1, Number(e.target.value) || 1))}
      />
    </label>
  );
  return (
    <>
      <div
        style={{ display: "flex", gap: 12, padding: "4px 8px", flex: "none" }}
      >
        <fieldset
          style={{ display: "flex", gap: 8, border: 0, margin: 0, padding: 0 }}
        >
          <legend className="srOnly">Panel</legend>
          {panels.map((name) => (
            <label key={name} className="dtField">
              <input
                type="radio"
                name="panel"
                checked={panel === name}
                onChange={() => setPanel(name)}
              />
              {name}
            </label>
          ))}
        </fieldset>
        {size("Panel width", width, setWidth)}
        {size("Panel height", height, setHeight)}
      </div>
      <div
        data-testid="panel-frame"
        style={{
          width,
          height,
          flex: "none",
          display: "flex",
          overflow: "hidden",
          outline: "1px solid var(--line)",
        }}
      >
        {panel === "Media" ? (
          <MediaPanel app={app} />
        ) : (
          <ProjectPanel app={app} />
        )}
      </div>
    </>
  );
}
