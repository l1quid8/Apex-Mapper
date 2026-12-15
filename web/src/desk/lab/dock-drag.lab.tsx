// Bench for tab dragging: three minimal docks that follow the DOM contract
// ([data-dock] roots, [role="tab"][data-panel] tabs) and a local reducer, so
// useTabDrag can be exercised without the real Dock or layout model.
import { useReducer, useState, type CSSProperties } from "react";
import type { Studio } from "../../store";
import {
  allowedDocks,
  dockIds,
  panelTitles,
  type DockId,
  type DockState,
  type LayoutAction,
  type PanelId,
} from "../contracts";
import { useTabDrag } from "../tabDrag";

type Docks = Record<DockId, DockState>;

const initial: Docks = {
  left: {
    size: 340,
    collapsed: false,
    tabs: ["media", "surfaces", "scenes", "project"],
    active: "media",
  },
  right: {
    size: 340,
    collapsed: false,
    tabs: ["mixer", "tune", "crop", "fx"],
    active: "mixer",
  },
  bottom: {
    size: 220,
    collapsed: false,
    tabs: ["timeline"],
    active: "timeline",
  },
};

function reduce(docks: Docks, action: LayoutAction): Docks {
  if (action.type === "activate") {
    const d = docks[action.dock];
    if (!d.tabs.includes(action.panel)) return docks;
    return { ...docks, [action.dock]: { ...d, active: action.panel } };
  }
  if (action.type === "collapse") {
    const d = docks[action.dock];
    return { ...docks, [action.dock]: { ...d, collapsed: action.collapsed } };
  }
  if (action.type !== "move" || !allowedDocks[action.panel].includes(action.to))
    return docks;
  const next = { ...docks };
  for (const id of dockIds) {
    const d = docks[id];
    if (!d.tabs.includes(action.panel)) continue;
    const tabs = d.tabs.filter((p) => p !== action.panel);
    next[id] = {
      ...d,
      tabs,
      active: d.active === action.panel ? (tabs[0] ?? null) : d.active,
    };
  }
  const to = next[action.to];
  const tabs = [...to.tabs];
  tabs.splice(action.index ?? tabs.length, 0, action.panel);
  next[action.to] = { ...to, tabs, active: action.panel, collapsed: false };
  return next;
}

const names: Record<DockId, string> = {
  left: "Left",
  right: "Right",
  bottom: "Bottom",
};

export default function DockDragLab({ app }: { app: Studio }) {
  const [log, setLog] = useState<LayoutAction[]>([]);
  const [docks, apply] = useReducer(reduce, initial);
  const dispatch = (action: LayoutAction) => {
    setLog((l) => [...l, action]);
    apply(action);
  };
  const { tabProps, dragging } = useTabDrag(dispatch);

  const renderDock = (id: DockId) => {
    const d = docks[id];
    if (d.tabs.length === 0) return null;
    const vertical = id !== "bottom" && d.collapsed;
    const style: CSSProperties =
      id === "bottom"
        ? { gridArea: id, height: d.collapsed ? 28 : d.size }
        : { gridArea: id, width: d.collapsed ? 36 : d.size };
    return (
      <section
        key={id}
        data-dock={id}
        data-collapsed={d.collapsed}
        aria-label={`${names[id]} dock`}
        style={{
          ...style,
          display: "flex",
          flexDirection: "column",
          minHeight: 0,
          border: "1px solid var(--line)",
          background: "#0d1118",
        }}
      >
        <div
          role="tablist"
          aria-label={`${names[id]} dock tabs`}
          aria-orientation={vertical ? "vertical" : "horizontal"}
          style={{
            display: "flex",
            flexDirection: vertical ? "column" : "row",
            gap: 8,
            padding: 4,
            overflow: "hidden",
          }}
        >
          {d.tabs.map((p) => (
            <button
              key={p}
              type="button"
              role="tab"
              data-panel={p}
              aria-selected={d.active === p}
              tabIndex={d.active === p ? 0 : -1}
              {...tabProps(p)}
              onClick={() => dispatch({ type: "activate", dock: id, panel: p })}
              style={{
                width: vertical ? 28 : 72,
                padding: 0,
                overflow: "hidden",
                background: d.active === p ? "#1b2330" : "transparent",
                color: "inherit",
                border: "1px solid var(--line)",
              }}
            >
              {vertical ? panelTitles[p].slice(0, 1) : panelTitles[p]}
            </button>
          ))}
        </div>
        {!d.collapsed && d.active && (
          <div role="tabpanel" style={{ padding: 10, color: "var(--muted)" }}>
            {panelTitles[d.active]} panel
          </div>
        )}
      </section>
    );
  };

  return (
    <div
      style={{
        flex: 1,
        minHeight: 0,
        display: "grid",
        gridTemplateColumns: "auto 1fr auto",
        gridTemplateRows: "1fr auto",
        gridTemplateAreas: '"left preview right" "bottom bottom bottom"',
      }}
    >
      {renderDock("left")}
      <div style={{ gridArea: "preview", padding: 16, overflow: "auto" }}>
        <p>
          Tab drag bench · {app.doc.name} · dragging{" "}
          <code data-testid="dragging">{dragging ?? "none"}</code>
        </p>
        <button
          type="button"
          onClick={() =>
            dispatch({
              type: "collapse",
              dock: "left",
              collapsed: !docks.left.collapsed,
            })
          }
        >
          Collapse left dock
        </button>{" "}
        <button
          type="button"
          onClick={() => {
            for (const p of docks.right.tabs)
              dispatch({ type: "move", panel: p, to: "bottom" });
          }}
        >
          Empty right dock
        </button>
        <ol aria-label="Actions">
          {log.map((a, i) => (
            <li key={i}>
              <code>{JSON.stringify(a)}</code>
            </li>
          ))}
        </ol>
      </div>
      {renderDock("right")}
      {renderDock("bottom")}
    </div>
  );
}
