// Bench for the dock splitter: three docks around a stand-in preview, each
// resized by its own Splitter with the real dock limits.
import { useState, type CSSProperties } from "react";
import type { Studio } from "../../store";
import { dockIds, dockLimits, type DockId } from "../contracts";
import { Splitter } from "../Splitter";

const initialSizes = () =>
  Object.fromEntries(dockIds.map((d) => [d, dockLimits[d].initial])) as Record<
    DockId,
    number
  >;

export default function SplitterLab({ app }: { app: Studio }) {
  const [sizes, setSizes] = useState(initialSizes);
  const splitter = (dock: DockId) => (
    <Splitter
      dock={dock}
      size={sizes[dock]}
      {...dockLimits[dock]}
      label={`Resize ${dock} dock`}
      onResize={(size) => setSizes((s) => ({ ...s, [dock]: size }))}
    />
  );
  const pane = (dock: DockId, style: CSSProperties) => (
    <section
      data-testid={`pane-${dock}`}
      aria-label={`${dock} pane`}
      style={{ flex: "none", overflow: "auto", padding: 8, ...style }}
    >
      {dock} · {sizes[dock]}px
    </section>
  );
  return (
    <div
      style={{
        display: "flex",
        flexDirection: "column",
        flex: 1,
        minHeight: 0,
      }}
    >
      <div style={{ display: "flex", flex: 1, minHeight: 0 }}>
        {pane("left", { width: sizes.left, boxSizing: "border-box" })}
        {splitter("left")}
        <div style={{ flex: 1, minWidth: 0, padding: 8 }}>
          Preview · {app.doc.name} · select this text to check drags do not
        </div>
        {splitter("right")}
        {pane("right", { width: sizes.right, boxSizing: "border-box" })}
      </div>
      {splitter("bottom")}
      {pane("bottom", { height: sizes.bottom, boxSizing: "border-box" })}
    </div>
  );
}
