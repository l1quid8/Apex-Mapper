// The desktop workspace: three docks and their splitters around the preview.
// `useLayout` owns the persisted layout store; `Workspace` fits it to the
// window so the preview always keeps `minPreview`.
import {
  useCallback,
  useEffect,
  useLayoutEffect,
  useRef,
  useState,
  type CSSProperties,
  type ReactNode,
} from "react";
import type { Studio } from "../store";
import {
  dockIds,
  dockLimits,
  LAYOUT_KEY,
  minPreview,
  panelTitles,
  type DockId,
  type DockState,
  type Layout,
  type LayoutAction,
  type LayoutDispatch,
  type LayoutStore,
  type PanelId,
} from "./contracts";
import { Dock } from "./Dock";
import { fit, load, reduce, save } from "./layout";
import { Splitter } from "./Splitter";
import { useTabDrag } from "./tabDrag";
import "./splitter.css";
import "./tab-drag.css";
import "./workspace.css";

/** Inspector tools that also drive `app.panel` (crop view, Deck overlays). */
const tools: Partial<Record<PanelId, string>> = {
  tune: "Tune",
  crop: "Crop",
  fx: "FX",
};
const toolNames = Object.values(tools);

/** Tool panels on screen: the active tab of an expanded dock. */
function shownTools(layout: Layout): PanelId[] {
  return dockIds
    .map((id) => layout.docks[id])
    .filter((d) => !d.collapsed && d.active && tools[d.active])
    .map((d) => d.active!);
}

/** Height the phone-style docked timeline used to remember. */
const OLD_HEIGHT_KEY = "mapper.timeline.height";

function initial(): LayoutStore {
  const store = load();
  try {
    // First run of the dockable workspace: keep the timeline height the
    // person had already chosen.
    if (localStorage.getItem(LAYOUT_KEY) === null) {
      const old = Number(localStorage.getItem(OLD_HEIGHT_KEY));
      if (Number.isFinite(old) && old > 0)
        return reduce(store, { type: "resize", dock: "bottom", size: old });
    }
  } catch {
    /* storage blocked: start from the standard layout */
  }
  return store;
}

export function useLayout(app: Studio): {
  store: LayoutStore;
  dispatch: LayoutDispatch;
  close: (panel: PanelId) => void;
} {
  const [store, setStore] = useState(initial);
  const live = useRef(store);
  // The tool the person opened last wins when several are on screen.
  const lastTool = useRef<PanelId | null>(null);

  const dispatch = useCallback(
    (action: LayoutAction) => {
      const before = live.current,
        next = reduce(before, action);
      if (next === before) return;
      live.current = next;
      save(next);
      setStore(next);
      const was = shownTools(before.current),
        now = shownTools(next.current);
      // Moving a tool keeps focus on the moved tool instead of whatever tab
      // was uncovered in the dock it left.
      const moved =
        action.type === "move" &&
        tools[action.panel] &&
        now.includes(action.panel)
          ? action.panel
          : undefined;
      const opened = moved ?? now.find((p) => !was.includes(p));
      // Stage keeps `app.panel` clear (see below); the tool is remembered and
      // opens when the workspace changes.
      const stage = app.mode === "Stage";
      if (opened) {
        lastTool.current = opened;
        if (!stage && app.panel !== tools[opened]!) app.open(tools[opened]!);
      } else if (
        toolNames.includes(app.panel) &&
        !now.some((p) => tools[p] === app.panel)
      ) {
        lastTool.current = now[0] ?? null;
        app.open(now[0] && !stage ? tools[now[0]]! : "");
      } else if (lastTool.current && !now.includes(lastTool.current)) {
        lastTool.current = now[0] ?? null;
      }
    },
    [app],
  );

  // Close one specific tool panel: return to the Mixer if it shares a dock,
  // otherwise another non-tool tab, or fold a tools-only dock away.
  const close = useCallback(
    (panel: PanelId) => {
      const home = dockIds.find((id) =>
        live.current.current.docks[id].tabs.includes(panel),
      );
      if (!home) return;
      const dock = live.current.current.docks[home];
      if (dock.collapsed || dock.active !== panel) return;
      const tabs = dock.tabs,
        rest = tabs.includes("mixer") ? "mixer" : tabs.find((p) => !tools[p]);
      dispatch(
        rest
          ? { type: "activate", dock: home, panel: rest }
          : { type: "collapse", dock: home, collapsed: true },
      );
    },
    [dispatch],
  );

  // `app.panel` is also cleared from outside (Escape or a mode switch). Escape
  // closes the focused tool; a mode switch restores the visible tool unless
  // entering Stage, where an open panel swallows the first press on the canvas.
  const seen = useRef({ panel: app.panel, mode: app.mode });
  useEffect(() => {
    const before = seen.current;
    seen.current = { panel: app.panel, mode: app.mode };
    const now = shownTools(store.current);
    const closed =
      app.panel === "" &&
      before.mode === app.mode &&
      now.find((p) => tools[p] === before.panel);
    if (closed) {
      close(closed);
      return;
    }
    const wanted =
      lastTool.current && now.includes(lastTool.current)
        ? lastTool.current
        : now[0];
    const name = wanted && app.mode !== "Stage" ? tools[wanted]! : "";
    const stale =
      toolNames.includes(app.panel) && !now.some((p) => tools[p] === app.panel);
    if (stale || (app.panel === "" && name)) {
      if (app.panel === name) return;
      app.panel = name;
      seen.current.panel = name;
      app.refresh();
    }
  });

  return { store, dispatch, close };
}

/** Width of a collapsed side strip and height of the collapsed bottom bar. */
const STRIP = 36,
  BAR = 28,
  HANDLE = 6;

export function Workspace({
  store,
  dispatch,
  render,
  children,
}: {
  store: LayoutStore;
  dispatch: LayoutDispatch;
  /** Body of a panel; only active panels of expanded docks are mounted. */
  render: (panel: PanelId) => ReactNode;
  /** The preview, which takes whatever the docks leave. */
  children: ReactNode;
}) {
  const root = useRef<HTMLDivElement>(null);
  const [box, setBox] = useState(() => ({
    w: typeof innerWidth === "number" ? innerWidth : 1280,
    h: typeof innerHeight === "number" ? innerHeight - 140 : 720,
  }));
  useLayoutEffect(() => {
    const node = root.current;
    if (!node) return;
    const measure = () =>
      setBox((b) =>
        b.w === node.clientWidth && b.h === node.clientHeight
          ? b
          : { w: node.clientWidth, h: node.clientHeight },
      );
    const ro = new ResizeObserver(measure);
    ro.observe(node);
    measure();
    return () => ro.disconnect();
  }, []);
  const drag = useTabDrag(dispatch);
  // The title names a tab a narrow dock shows as an icon.
  const tabProps = (panel: PanelId) => ({
    ...drag.tabProps(panel),
    title: panelTitles[panel],
  });

  const layout = store.current;
  const state = (id: DockId) => layout.docks[id];
  const open = (id: DockId) =>
    !state(id).collapsed && state(id).tabs.length > 0;
  const chrome = (id: DockId, strip: number) =>
    state(id).tabs.length === 0 ? 0 : open(id) ? HANDLE : strip;
  // Room the docks and the preview share, less strips and handles.
  const across = box.w - chrome("left", STRIP) - chrome("right", STRIP),
    down = box.h - chrome("bottom", BAR);
  const sizes = fit(layout, across, down);
  // A dock with no room left shows as its collapsed strip.
  const shown = (id: DockId): DockState =>
    open(id) && sizes[id] === 0 ? { ...state(id), collapsed: true } : state(id);
  const most = (id: DockId) => {
    const room =
      id === "bottom"
        ? down - minPreview.height
        : across - minPreview.width - sizes[id === "left" ? "right" : "left"];
    return Math.max(dockLimits[id].min, Math.min(dockLimits[id].max, room));
  };

  const dock = (id: DockId) => (
    <div
      className="dkFit"
      style={
        (sizes[id] > 0 ? { "--dkFit": sizes[id] + "px" } : {}) as CSSProperties
      }
    >
      <Dock
        dock={id}
        state={shown(id)}
        dispatch={dispatch}
        render={render}
        tabProps={tabProps}
      />
    </div>
  );
  const handle = (id: DockId) =>
    sizes[id] > 0 && (
      <Splitter
        dock={id}
        size={sizes[id]}
        min={dockLimits[id].min}
        max={most(id)}
        initial={Math.min(dockLimits[id].initial, most(id))}
        label={"Resize " + id + " dock"}
        onResize={(size) => dispatch({ type: "resize", dock: id, size })}
      />
    );

  return (
    <div className="dkWorkspace" ref={root} data-layout={layout.name}>
      <div className="dkWsRow">
        {dock("left")}
        {handle("left")}
        <div className="dtMain">{children}</div>
        {handle("right")}
        {dock("right")}
      </div>
      {handle("bottom")}
      {dock("bottom")}
    </div>
  );
}
