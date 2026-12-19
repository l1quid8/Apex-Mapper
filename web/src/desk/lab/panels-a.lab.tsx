// Bench for the Media dock panel: give it any dock size, from a 200px side
// dock to a 92px-high full-width bottom dock.
import { useState } from "react";
import type { Studio } from "../../store";
import { MediaPanel } from "../panels/MediaPanel";

export default function PanelsALab({ app }: { app: Studio }) {
  const [width, setWidth] = useState(288),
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
        <MediaPanel app={app} />
      </div>
    </>
  );
}
