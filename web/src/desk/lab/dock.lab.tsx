// Lab for Dock: three docks around a stand-in preview, driven by a small
// local reducer for the actions a dock dispatches (activate, collapse, move).
import { useReducer } from "react";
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
import { Dock } from "../Dock";

type Docks = Record<DockId, DockState>;

const start: Docks = {
  // Narrow on purpose so the left tab strip overflows and scrolls.
  left: {
    size: 200,
    collapsed: false,
    tabs: ["media", "surfaces", "scenes", "project"],
    active: "media",
  },
  right: {
    size: 320,
    collapsed: false,
    tabs: ["mixer", "tune", "crop", "fx"],
    active: "mixer",
  },
  bottom: {
    size: 240,
    collapsed: false,
    tabs: ["timeline"],
    active: "timeline",
  },
};

function reduce(docks: Docks, action: LayoutAction): Docks {
  switch (action.type) {
    case "activate": {
      const d = docks[action.dock];
      if (!d.tabs.includes(action.panel)) return docks;
      if (d.collapsed)
        return {
          ...docks,
          [action.dock]: { ...d, collapsed: false, active: action.panel },
        };
      if (d.active === action.panel)
        return { ...docks, [action.dock]: { ...d, collapsed: true } };
      return { ...docks, [action.dock]: { ...d, active: action.panel } };
    }
    case "collapse": {
      const d = docks[action.dock];
      if (d.collapsed === action.collapsed) return docks;
      return { ...docks, [action.dock]: { ...d, collapsed: action.collapsed } };
    }
    case "resize":
      return {
        ...docks,
        [action.dock]: { ...docks[action.dock], size: action.size },
      };
    case "move": {
      const { panel, to } = action;
      if (!allowedDocks[panel].includes(to)) return docks;
      const from = dockIds.find((id) => docks[id].tabs.includes(panel));
      if (!from || from === to) return docks;
      const old = docks[from];
      const rest = old.tabs.filter((p) => p !== panel);
      const target = docks[to];
      const tabs = [...target.tabs];
      tabs.splice(action.index ?? tabs.length, 0, panel);
      return {
        ...docks,
        [from]: {
          ...old,
          tabs: rest,
          active: old.active === panel ? (rest[0] ?? null) : old.active,
        },
        [to]: { ...target, tabs, active: panel, collapsed: false },
      };
    }
    default:
      return docks;
  }
}

function Body({ app, panel }: { app: Studio; panel: PanelId }) {
  const show = app.doc.play.show;
  const rows: string[] =
    panel === "scenes"
      ? show.scenes.map((s) => s.name)
      : panel === "surfaces"
        ? app.doc.mapping.warpViews.map(
            (w, i) => w.apexFaceName || `Surface ${i + 1}`,
          )
        : panel === "project"
          ? [app.doc.name, `${show.clips.length} clips`]
          : [];
  // Pad with filler so every body is tall enough to scroll.
  const filler = Array.from(
    { length: 40 },
    (_, i) => `${panelTitles[panel]} row ${i + 1}`,
  );
  return (
    <div style={{ padding: 12 }}>
      <h3 style={{ margin: "0 0 8px" }}>{panelTitles[panel]} panel</h3>
      <ul style={{ margin: 0, paddingLeft: 18, lineHeight: 1.8 }}>
        {[...rows, ...filler].map((row, i) => (
          <li key={i}>{row}</li>
        ))}
      </ul>
    </div>
  );
}

export default function DockLab({ app }: { app: Studio }) {
  const [docks, dispatch] = useReducer(reduce, start);
  const render = (panel: PanelId) => <Body app={app} panel={panel} />;
  const tabProps = (panel: PanelId) => ({ "data-lab-tab": panel }) as object;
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
        <Dock
          dock="left"
          state={docks.left}
          dispatch={dispatch}
          render={render}
          tabProps={tabProps}
        />
        <div
          style={{
            flex: 1,
            minWidth: 0,
            display: "grid",
            placeItems: "center",
            color: "var(--muted)",
          }}
        >
          Preview
        </div>
        <Dock
          dock="right"
          state={docks.right}
          dispatch={dispatch}
          render={render}
          tabProps={tabProps}
        />
      </div>
      <Dock
        dock="bottom"
        state={docks.bottom}
        dispatch={dispatch}
        render={render}
        tabProps={tabProps}
      />
    </div>
  );
}
