// Pointer-based tab dragging between docks. A tab becomes draggable once the
// pointer travels 5px, so a plain click still activates it. Docks are found
// through the DOM contract in contracts.ts: [data-dock] roots holding
// [role="tab"][data-panel] buttons.
import {
  useCallback,
  useEffect,
  useRef,
  useState,
  type HTMLAttributes,
  type PointerEvent as ReactPointerEvent,
} from "react";
import {
  allowedDocks,
  dockIds,
  panelTitles,
  type DockId,
  type LayoutDispatch,
  type PanelId,
} from "./contracts";

// Loaded only in a browser so `dropTarget` stays importable by node unit tests.
if (typeof document !== "undefined") void import("./tab-drag.css");

export type DropDock = {
  dock: DockId;
  rect: DOMRect;
  tabs: { panel: PanelId; rect: DOMRect }[];
};
type Point = { x: number; y: number };

/** Movement in CSS px before a press on a tab turns into a drag. */
export const DRAG_THRESHOLD = 5;
/** Width of the window-edge drop zone for a dock with no rendered element. */
export const EDGE_BAND = 24;

const inside = (p: Point, r: DOMRect) =>
  p.x >= r.left && p.x <= r.right && p.y >= r.top && p.y <= r.bottom;

/** The dock under the point, whether or not the panel may go there. */
function dockAt(point: Point, docks: DropDock[]): DropDock | null {
  return docks.find((d) => inside(point, d.rect)) ?? null;
}

/** Tabs of a dock other than the one being dragged, in strip order. */
const otherTabs = (d: DropDock, panel: PanelId) =>
  d.tabs.filter((t) => t.panel !== panel);

/**
 * Where a dragged panel would land. `index` counts the dock's tabs without
 * the dragged one, so it matches a remove-then-insert `move`.
 */
export function dropTarget(
  point: Point,
  docks: DropDock[],
  panel: PanelId,
): { dock: DockId; index: number } | null {
  const hit = dockAt(point, docks);
  if (!hit || !allowedDocks[panel].includes(hit.dock)) return null;
  const tabs = otherTabs(hit, panel);
  let index = 0;
  while (
    index < tabs.length &&
    tabs[index].rect.left + tabs[index].rect.width / 2 < point.x
  )
    index++;
  return { dock: hit.dock, index };
}

/** The 24px band on a window edge that stands in for a dock with no element. */
export function edgeBand(dock: DockId, width: number, height: number): DOMRect {
  const r =
    dock === "left"
      ? { x: 0, y: 0, w: EDGE_BAND, h: height }
      : dock === "right"
        ? { x: width - EDGE_BAND, y: 0, w: EDGE_BAND, h: height }
        : { x: 0, y: height - EDGE_BAND, w: width, h: EDGE_BAND };
  return {
    x: r.x,
    y: r.y,
    width: r.w,
    height: r.h,
    left: r.x,
    top: r.y,
    right: r.x + r.w,
    bottom: r.y + r.h,
    toJSON() {
      return { x: r.x, y: r.y, width: r.w, height: r.h };
    },
  } as DOMRect;
}

const isDock = (v: string | null): v is DockId =>
  (dockIds as readonly string[]).includes(v ?? "");
const isPanel = (v: string | null): v is PanelId =>
  v !== null && v in panelTitles;

type Found = DropDock & { el: HTMLElement | null };

/** Reads the docks from the page; docks with no visible element become bands. */
function findDocks(): Found[] {
  const found: Found[] = [];
  for (const el of document.querySelectorAll<HTMLElement>(
    '[data-dock]:not([role="separator"])',
  )) {
    const dock = el.getAttribute("data-dock");
    if (!isDock(dock) || found.some((f) => f.dock === dock)) continue;
    const rect = el.getBoundingClientRect();
    if (rect.width === 0 && rect.height === 0) continue;
    const tabs: DropDock["tabs"] = [];
    for (const tab of el.querySelectorAll<HTMLElement>(
      '[role="tab"][data-panel]',
    )) {
      const panel = tab.getAttribute("data-panel");
      if (isPanel(panel))
        tabs.push({ panel, rect: tab.getBoundingClientRect() });
    }
    found.push({ dock, rect, tabs, el });
  }
  for (const dock of dockIds)
    if (!found.some((f) => f.dock === dock))
      found.push({
        dock,
        rect: edgeBand(dock, window.innerWidth, window.innerHeight),
        tabs: [],
        el: null,
      });
  return found;
}

type Drag = {
  panel: PanelId;
  pointerId: number;
  start: Point;
  active: boolean;
  root: HTMLElement;
  ghost: HTMLElement | null;
  marker: HTMLElement | null;
  zone: HTMLElement | null;
  marked: HTMLElement | null;
  cleanup: () => void;
};

function place(el: HTMLElement, x: number, y: number, w: number, h: number) {
  el.style.left = x + "px";
  el.style.top = y + "px";
  el.style.width = w + "px";
  el.style.height = h + "px";
}

/**
 * Drag tabs between docks. Spread `tabProps(panel)` onto each tab button;
 * `dragging` is the panel being dragged once the drag has started.
 */
export function useTabDrag(dispatch: LayoutDispatch): {
  tabProps: (panel: PanelId) => HTMLAttributes<HTMLElement>;
  dragging: PanelId | null;
} {
  const [dragging, setDragging] = useState<PanelId | null>(null);
  const drag = useRef<Drag | null>(null);
  const dispatchRef = useRef(dispatch);
  dispatchRef.current = dispatch;

  /** Clears the target dock's marks, leaving the ghost alone. */
  const unmark = (d: Drag) => {
    d.marked?.removeAttribute("data-drop");
    d.marked = null;
    if (d.marker) d.marker.hidden = true;
    if (d.zone) d.zone.hidden = true;
  };

  const finish = useCallback((d: Drag) => {
    if (drag.current !== d) return;
    drag.current = null;
    d.cleanup();
    unmark(d);
    d.ghost?.remove();
    d.marker?.remove();
    d.zone?.remove();
    if (d.active) {
      document.body.classList.remove("dkTabDragging");
      // The click that follows a drag must not activate the pressed tab.
      const swallow = (e: MouseEvent) => {
        e.stopPropagation();
        e.preventDefault();
      };
      window.addEventListener("click", swallow, true);
      setTimeout(() => window.removeEventListener("click", swallow, true), 0);
      setDragging(null);
    }
  }, []);

  const show = (d: Drag, point: Point) => {
    if (d.ghost) {
      d.ghost.style.left = point.x + 12 + "px";
      d.ghost.style.top = point.y + 12 + "px";
    }
    unmark(d);
    const docks = findDocks();
    const hit = dockAt(point, docks) as Found | null;
    if (!hit) return;
    const target = dropTarget(point, docks, d.panel);
    const verdict = target ? "ok" : "no";
    if (hit.el) {
      hit.el.setAttribute("data-drop", verdict);
      d.marked = hit.el;
    } else if (d.zone) {
      d.zone.hidden = false;
      d.zone.setAttribute("data-drop", verdict);
      d.zone.setAttribute("data-zone", hit.dock);
      place(
        d.zone,
        hit.rect.left,
        hit.rect.top,
        hit.rect.width,
        hit.rect.height,
      );
    }
    if (!target || !d.marker) return;
    const tabs = otherTabs(hit, d.panel);
    const r = hit.rect;
    let x: number, y: number, h: number;
    if (tabs.length === 0) {
      x = r.left + 4;
      y = r.top + 2;
      h = Math.min(28, r.height - 4);
    } else {
      const ref = tabs[Math.min(target.index, tabs.length - 1)].rect;
      x = target.index < tabs.length ? ref.left - 2 : ref.right + 1;
      y = ref.top;
      h = ref.height;
    }
    d.marker.hidden = false;
    place(d.marker, x, y, 2, h);
  };

  const start = useCallback(
    (panel: PanelId, e: ReactPointerEvent<HTMLElement>) => {
      if (e.button !== 0 || !e.isPrimary || drag.current) return;
      const root =
        (e.currentTarget.closest(".dtRoot") as HTMLElement | null) ??
        document.body;
      const onMove = (ev: PointerEvent) => {
        const d = drag.current;
        if (!d || ev.pointerId !== d.pointerId) return;
        const point = { x: ev.clientX, y: ev.clientY };
        if (!d.active) {
          if (
            Math.hypot(point.x - d.start.x, point.y - d.start.y) <
            DRAG_THRESHOLD
          )
            return;
          d.active = true;
          document.body.classList.add("dkTabDragging");
          const ghost = document.createElement("div");
          ghost.className = "dkTabGhost";
          ghost.setAttribute("aria-hidden", "true");
          ghost.setAttribute("data-tab-ghost", d.panel);
          ghost.textContent = panelTitles[d.panel];
          const marker = document.createElement("div");
          marker.className = "dkDropMarker";
          marker.setAttribute("aria-hidden", "true");
          marker.hidden = true;
          const zone = document.createElement("div");
          zone.className = "dkDropZone";
          zone.setAttribute("aria-hidden", "true");
          zone.hidden = true;
          d.root.append(zone, marker, ghost);
          Object.assign(d, { ghost, marker, zone });
          setDragging(d.panel);
        }
        ev.preventDefault();
        show(d, point);
      };
      const onUp = (ev: PointerEvent) => {
        const d = drag.current;
        if (!d || ev.pointerId !== d.pointerId) return;
        const target = d.active
          ? dropTarget({ x: ev.clientX, y: ev.clientY }, findDocks(), d.panel)
          : null;
        finish(d);
        if (target)
          dispatchRef.current({
            type: "move",
            panel: d.panel,
            to: target.dock,
            index: target.index,
          });
      };
      const onCancel = (ev: PointerEvent) => {
        const d = drag.current;
        if (d && ev.pointerId === d.pointerId) finish(d);
      };
      const onKey = (ev: KeyboardEvent) => {
        const d = drag.current;
        if (!d || ev.key !== "Escape") return;
        if (d.active) {
          ev.preventDefault();
          ev.stopPropagation();
        }
        finish(d);
      };
      const onBlur = () => drag.current && finish(drag.current);
      window.addEventListener("pointermove", onMove);
      window.addEventListener("pointerup", onUp);
      window.addEventListener("pointercancel", onCancel);
      window.addEventListener("keydown", onKey, true);
      window.addEventListener("blur", onBlur);
      drag.current = {
        panel,
        pointerId: e.pointerId,
        start: { x: e.clientX, y: e.clientY },
        active: false,
        root,
        ghost: null,
        marker: null,
        zone: null,
        marked: null,
        cleanup: () => {
          window.removeEventListener("pointermove", onMove);
          window.removeEventListener("pointerup", onUp);
          window.removeEventListener("pointercancel", onCancel);
          window.removeEventListener("keydown", onKey, true);
          window.removeEventListener("blur", onBlur);
        },
      };
    },
    [finish],
  );

  useEffect(
    () => () => {
      if (drag.current) finish(drag.current);
    },
    [finish],
  );

  const tabProps = useCallback(
    (panel: PanelId): HTMLAttributes<HTMLElement> => ({
      onPointerDown: (e) => start(panel, e),
    }),
    [start],
  );

  return { tabProps, dragging };
}
