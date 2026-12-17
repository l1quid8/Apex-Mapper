// Layout model for the desktop workspace: built-in layouts, the pure
// reducer behind every dock change, repair of whatever localStorage holds,
// and fitting dock sizes to the window so the preview keeps minPreview.
// Plan: docs/superpowers/plans/2026-12-15-desktop-workspace-v2.md (Task 1)
import {
  allowedDocks,
  dockIds,
  dockLimits,
  LAYOUT_KEY,
  minPreview,
  panelIds,
  presetNames,
  type DockId,
  type DockState,
  type Layout,
  type LayoutAction,
  type LayoutStore,
  type PanelId,
} from "./contracts";

type PresetName = (typeof presetNames)[number];

/** Longest name a saved layout may have, after trimming. */
const MAX_NAME = 32;

const dock = (
  id: DockId,
  tabs: PanelId[],
  extra: Partial<DockState> = {},
): DockState => ({
  size: dockLimits[id].initial,
  collapsed: false,
  tabs,
  active: tabs[0] ?? null,
  ...extra,
});

const standardTabs: Record<DockId, PanelId[]> = {
  left: ["media", "surfaces", "scenes", "project", "phones"],
  right: ["mixer", "tune", "crop", "fx"],
  bottom: ["timeline"],
};

const standard = (
  name: string,
  extra: Partial<Record<DockId, Partial<DockState>>> = {},
): Layout => ({
  name,
  docks: {
    left: dock("left", [...standardTabs.left], extra.left),
    right: dock("right", [...standardTabs.right], extra.right),
    bottom: dock("bottom", [...standardTabs.bottom], extra.bottom),
  },
});

const freeze = <T>(value: T): T => {
  if (value && typeof value === "object") {
    for (const child of Object.values(value)) freeze(child);
    Object.freeze(value);
  }
  return value;
};

/** Built-in layouts. Frozen: always hand out copies. */
export const presets: Record<PresetName, Layout> = freeze({
  Standard: standard("Standard"),
  Edit: standard("Edit", { left: { collapsed: true }, bottom: { size: 420 } }),
  Perform: standard("Perform", {
    left: { collapsed: true },
    right: { collapsed: true },
    bottom: { size: 160 },
  }),
  Mapping: {
    name: "Mapping",
    docks: {
      left: dock("left", ["surfaces", "media", "project", "phones"]),
      right: dock("right", ["mixer", "tune", "crop", "fx", "scenes"]),
      bottom: dock("bottom", ["timeline"], { collapsed: true }),
    },
  },
});

/** Which dock each panel goes back to when a saved layout has lost it. */
const homeDock = Object.fromEntries(
  dockIds.flatMap((id) => standardTabs[id].map((panel) => [panel, id])),
) as Record<PanelId, DockId>;

const isPreset = (name: string): name is PresetName =>
  (presetNames as readonly string[]).includes(name);

const isPanel = (value: unknown): value is PanelId =>
  typeof value === "string" && (panelIds as readonly string[]).includes(value);

const copyLayout = (layout: Layout, name = layout.name): Layout => ({
  name,
  docks: {
    left: { ...layout.docks.left, tabs: [...layout.docks.left.tabs] },
    right: { ...layout.docks.right, tabs: [...layout.docks.right.tabs] },
    bottom: { ...layout.docks.bottom, tabs: [...layout.docks.bottom.tabs] },
  },
});

const sameDock = (a: DockState, b: DockState) =>
  a.size === b.size &&
  a.collapsed === b.collapsed &&
  a.active === b.active &&
  a.tabs.length === b.tabs.length &&
  a.tabs.every((tab, i) => tab === b.tabs[i]);

/** Same docks; the name is not compared. */
const sameDocks = (a: Layout, b: Layout) =>
  dockIds.every((id) => sameDock(a.docks[id], b.docks[id]));

const clamp = (value: number, min: number, max: number) =>
  Math.min(max, Math.max(min, value));

const clampSize = (id: DockId, size: number) =>
  clamp(size, dockLimits[id].min, dockLimits[id].max);

/** A trimmed name that may be used for a saved layout, or null. */
const validName = (raw: string): string | null => {
  const name = typeof raw === "string" ? raw.trim() : "";
  if (!name || name.length > MAX_NAME || isPreset(name)) return null;
  return name;
};

const find = (store: LayoutStore, name: string): Layout | undefined =>
  isPreset(name) ? presets[name] : store.saved.find((l) => l.name === name);

export function initialStore(): LayoutStore {
  return { version: 1, current: copyLayout(presets.Standard), saved: [] };
}

/** `current` differs from the preset or saved layout it is named after
 * (true when there is no such layout any more). */
export function isModified(store: LayoutStore): boolean {
  const reference = find(store, store.current.name);
  return !reference || !sameDocks(store.current, reference);
}

const withDock = (
  store: LayoutStore,
  id: DockId,
  patch: Partial<DockState>,
): LayoutStore => {
  const before = store.current.docks[id];
  const after = { ...before, ...patch };
  if (sameDock(before, after)) return store;
  return {
    ...store,
    current: {
      ...store.current,
      docks: { ...store.current.docks, [id]: after },
    },
  };
};

const move = (
  store: LayoutStore,
  panel: PanelId,
  to: DockId,
  index?: number,
): LayoutStore => {
  if (!isPanel(panel) || !allowedDocks[panel].includes(to)) return store;
  const from = dockIds.find((id) =>
    store.current.docks[id].tabs.includes(panel),
  );
  const docks = { ...store.current.docks };
  if (from) {
    const source = docks[from];
    const at = source.tabs.indexOf(panel);
    const tabs = source.tabs.filter((tab) => tab !== panel);
    const active =
      source.active !== panel && source.active && tabs.includes(source.active)
        ? source.active
        : (tabs[Math.max(0, at - 1)] ?? null);
    docks[from] = { ...source, tabs, active };
  }
  const target = docks[to];
  const tabs = [...target.tabs];
  const at =
    index === undefined || !Number.isFinite(index)
      ? tabs.length
      : clamp(Math.trunc(index), 0, tabs.length);
  tabs.splice(at, 0, panel);
  docks[to] = { ...target, tabs, active: panel, collapsed: false };
  const next: Layout = { ...store.current, docks };
  if (sameDocks(next, store.current)) return store;
  return { ...store, current: next };
};

/** The single reducer for every layout change. Pure; returns `store` itself
 * when nothing changes. */
export function reduce(store: LayoutStore, action: LayoutAction): LayoutStore {
  switch (action.type) {
    case "resize": {
      if (!Number.isFinite(action.size)) return store;
      return withDock(store, action.dock, {
        size: clampSize(action.dock, action.size),
      });
    }
    case "collapse":
      return withDock(store, action.dock, { collapsed: action.collapsed });
    case "activate": {
      const state = store.current.docks[action.dock];
      if (!state.tabs.includes(action.panel)) return store;
      if (state.collapsed)
        return withDock(store, action.dock, {
          collapsed: false,
          active: action.panel,
        });
      if (state.active === action.panel)
        return withDock(store, action.dock, { collapsed: true });
      return withDock(store, action.dock, { active: action.panel });
    }
    case "move":
      return move(store, action.panel, action.to, action.index);
    case "apply": {
      const layout = find(store, action.name);
      if (!layout) return store;
      if (
        store.current.name === layout.name &&
        sameDocks(store.current, layout)
      )
        return store;
      return { ...store, current: copyLayout(layout) };
    }
    case "reset": {
      const layout = find(store, store.current.name) ?? presets.Standard;
      if (
        store.current.name === layout.name &&
        sameDocks(store.current, layout)
      )
        return store;
      return { ...store, current: copyLayout(layout) };
    }
    case "save": {
      const name = validName(action.name);
      if (!name) return store;
      const existing = store.saved.findIndex((l) => l.name === name);
      if (
        existing >= 0 &&
        store.current.name === name &&
        sameDocks(store.current, store.saved[existing])
      )
        return store;
      const copy = copyLayout(store.current, name);
      const saved =
        existing >= 0
          ? store.saved.map((l, i) => (i === existing ? copy : l))
          : [...store.saved, copy];
      return {
        ...store,
        current: copyLayout(store.current, name),
        saved,
      };
    }
    case "rename": {
      const to = validName(action.to);
      if (!to || isPreset(action.from) || to === action.from) return store;
      const at = store.saved.findIndex((l) => l.name === action.from);
      if (at < 0 || store.saved.some((l) => l.name === to)) return store;
      return {
        ...store,
        current:
          store.current.name === action.from
            ? { ...store.current, name: to }
            : store.current,
        saved: store.saved.map((l, i) => (i === at ? { ...l, name: to } : l)),
      };
    }
    case "delete": {
      if (isPreset(action.name)) return store;
      const saved = store.saved.filter((l) => l.name !== action.name);
      if (saved.length === store.saved.length) return store;
      return { ...store, saved };
    }
    default:
      return store;
  }
}

/* ── Persistence ──────────────────────────────────────────────────────── */

const isObject = (value: unknown): value is Record<string, unknown> =>
  !!value && typeof value === "object" && !Array.isArray(value);

/** Repairs one layout, or null when it is not recognisably a layout. */
const repair = (raw: unknown, fallbackName: string | null): Layout | null => {
  if (!isObject(raw) || !isObject(raw.docks)) return null;
  const rawDocks = raw.docks;
  let name = typeof raw.name === "string" ? raw.name.trim() : "";
  if (!name) {
    if (fallbackName === null) return null;
    name = fallbackName;
  }
  const seen = new Set<PanelId>();
  const docks = {} as Record<DockId, DockState>;
  const actives = {} as Record<DockId, unknown>;
  for (const id of dockIds) {
    const entry = isObject(rawDocks[id]) ? rawDocks[id] : {};
    const tabs: PanelId[] = [];
    for (const tab of Array.isArray(entry.tabs) ? entry.tabs : []) {
      if (!isPanel(tab) || seen.has(tab) || !allowedDocks[tab].includes(id))
        continue;
      seen.add(tab);
      tabs.push(tab);
    }
    const size =
      typeof entry.size === "number" && Number.isFinite(entry.size)
        ? clampSize(id, entry.size)
        : dockLimits[id].initial;
    docks[id] = {
      size,
      collapsed: entry.collapsed === true,
      tabs,
      active: null,
    };
    actives[id] = entry.active;
  }
  for (const panel of panelIds)
    if (!seen.has(panel)) docks[homeDock[panel]].tabs.push(panel);
  for (const id of dockIds) {
    const { tabs } = docks[id];
    const active = actives[id];
    docks[id].active =
      isPanel(active) && tabs.includes(active) ? active : (tabs[0] ?? null);
  }
  return { name, docks };
};

/** Reads a stored layout store. Never throws; anything unusable yields
 * initialStore(), and repairable damage is repaired. */
export function parse(raw: string | null): LayoutStore {
  try {
    if (!raw) return initialStore();
    const data: unknown = JSON.parse(raw);
    if (!isObject(data) || data.version !== 1) return initialStore();
    const current = repair(data.current, "Standard");
    if (!current) return initialStore();
    const saved: Layout[] = [];
    for (const entry of Array.isArray(data.saved) ? data.saved : []) {
      const layout = repair(entry, null);
      if (!layout) continue;
      const name = validName(layout.name);
      if (!name || saved.some((l) => l.name === name)) continue;
      saved.push({ ...layout, name });
    }
    return { version: 1, current, saved };
  } catch {
    return initialStore();
  }
}

export function load(): LayoutStore {
  try {
    return parse(globalThis.localStorage?.getItem(LAYOUT_KEY) ?? null);
  } catch {
    return initialStore();
  }
}

export function save(store: LayoutStore): void {
  try {
    globalThis.localStorage?.setItem(LAYOUT_KEY, JSON.stringify(store));
  } catch {
    // Storage full or blocked: the layout just is not remembered.
  }
}

/* ── Fitting to the window ────────────────────────────────────────────── */

/** Rendered dock sizes for a window of `width`×`height` CSS px: 0 for a
 * collapsed or empty dock. Side docks give way so the preview keeps
 * minPreview.width: right shrinks to its minimum, then left, then right
 * goes, then left. Bottom shrinks no further than its own minimum. */
export function fit(
  layout: Layout,
  width: number,
  height: number,
): Record<DockId, number> {
  const want = (id: DockId) => {
    const state = layout.docks[id];
    if (state.collapsed || state.tabs.length === 0) return 0;
    return Number.isFinite(state.size)
      ? clampSize(id, state.size)
      : dockLimits[id].initial;
  };
  const room = (total: number, keep: number) =>
    Number.isFinite(total) ? Math.max(0, total - keep) : 0;

  const across = room(width, minPreview.width);
  let left = want("left");
  let right = want("right");
  if (left + right > across && right > 0)
    right = Math.max(dockLimits.right.min, Math.min(right, across - left));
  if (left + right > across && left > 0)
    left = Math.max(dockLimits.left.min, Math.min(left, across - right));
  if (left + right > across && right > 0 && left > 0) {
    right = 0;
    left = Math.min(want("left"), across);
  }
  if (left + right > across) {
    // Only one side remains and its minimum does not fit.
    left = left > 0 && left >= dockLimits.left.min && left <= across ? left : 0;
    right =
      right > 0 && right >= dockLimits.right.min && right <= across ? right : 0;
  }
  if (left > 0 && left < dockLimits.left.min) left = 0;
  if (right > 0 && right < dockLimits.right.min) right = 0;

  let bottom = want("bottom");
  if (bottom > 0)
    bottom = Math.max(
      dockLimits.bottom.min,
      Math.min(bottom, room(height, minPreview.height)),
    );

  return { left, right, bottom };
}
