// Bench for the layout menu. A small local reducer stands in for the real
// layout model (Task 1) and covers apply/save/rename/delete/reset only.
import { useReducer } from "react";
import type { Studio } from "../../store";
import {
  dockLimits,
  presetNames,
  type DockState,
  type Layout,
  type LayoutAction,
  type LayoutStore,
} from "../contracts";
import { LayoutMenu } from "../LayoutMenu";

const dock = (
  d: keyof typeof dockLimits,
  tabs: DockState["tabs"],
  collapsed = false,
): DockState => ({
  size: dockLimits[d].initial,
  collapsed,
  tabs,
  active: tabs[0] ?? null,
});
const preset = (name: string, collapsed: Partial<Record<string, boolean>>) => ({
  name,
  docks: {
    left: dock(
      "left",
      ["media", "surfaces", "scenes", "project"],
      collapsed.left,
    ),
    right: dock("right", ["mixer", "tune", "crop", "fx"], collapsed.right),
    bottom: dock("bottom", ["timeline"], collapsed.bottom),
  },
});
const presets: Layout[] = [
  preset("Standard", {}),
  preset("Edit", { left: true }),
  preset("Perform", { left: true, right: true }),
  preset("Mapping", { bottom: true }),
];

const copy = (layout: Layout, name = layout.name): Layout => ({
  ...structuredClone(layout),
  name,
});
const source = (s: LayoutStore, name: string) =>
  presets.find((l) => l.name === name) ?? s.saved.find((l) => l.name === name);
const isPreset = (name: string) =>
  (presetNames as readonly string[]).includes(name);

type LabAction = LayoutAction | { type: "toggleLeft" };

function reduce(s: LayoutStore, a: LabAction): LayoutStore {
  switch (a.type) {
    case "apply": {
      const from = source(s, a.name);
      return from ? { ...s, current: copy(from) } : s;
    }
    case "save": {
      const name = a.name.trim();
      if (!name || name.length > 32 || isPreset(name)) return s;
      const layout = copy(s.current, name);
      return {
        ...s,
        current: copy(layout),
        saved: [...s.saved.filter((l) => l.name !== name), layout],
      };
    }
    case "rename": {
      const to = a.to.trim();
      if (!to || isPreset(to) || isPreset(a.from)) return s;
      return {
        ...s,
        current: s.current.name === a.from ? copy(s.current, to) : s.current,
        saved: s.saved.map((l) => (l.name === a.from ? copy(l, to) : l)),
      };
    }
    case "delete":
      if (isPreset(a.name)) return s;
      return {
        ...s,
        current:
          s.current.name === a.name ? copy(s.current, "Standard") : s.current,
        saved: s.saved.filter((l) => l.name !== a.name),
      };
    case "reset":
      return {
        ...s,
        current: copy(source(s, s.current.name) ?? presets[0], s.current.name),
      };
    case "toggleLeft": {
      const left = s.current.docks.left;
      return {
        ...s,
        current: {
          ...s.current,
          docks: {
            ...s.current.docks,
            left: { ...left, collapsed: !left.collapsed },
          },
        },
      };
    }
    default:
      return s;
  }
}

export default function LayoutMenuLab(_: { app: Studio }) {
  const [store, dispatch] = useReducer(reduce, undefined, () => ({
    version: 1 as const,
    current: copy(presets[0]),
    saved: [],
  }));
  const from = source(store, store.current.name);
  const modified =
    !from || JSON.stringify(from.docks) !== JSON.stringify(store.current.docks);
  return (
    <div style={{ display: "grid", gap: 16, padding: 16 }}>
      <header className="dtTop">
        <LayoutMenu store={store} dispatch={dispatch} modified={modified} />
        <span className="dtGrow" />
        <button type="button" onClick={() => dispatch({ type: "toggleLeft" })}>
          {store.current.docks.left.collapsed ? "Expand" : "Collapse"} left dock
        </button>
      </header>
      <pre
        data-testid="layout-store"
        style={{ fontSize: 11, color: "var(--muted)", margin: 0 }}
      >
        {JSON.stringify(store)}
      </pre>
    </div>
  );
}
