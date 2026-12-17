// One dock of the desktop workspace: a strip of panel tabs, a collapse
// toggle, a "Move" menu per tab, and the active panel's body. Layout state
// lives with the caller; every change goes out through `dispatch`.
import {
  useEffect,
  useId,
  useLayoutEffect,
  useRef,
  useState,
  type CSSProperties,
  type KeyboardEvent,
  type MouseEvent,
} from "react";
import {
  ChartGantt,
  Clapperboard,
  Crop,
  EllipsisVertical,
  FolderOpen,
  Gauge,
  Grid2x2,
  Image,
  PanelBottomClose,
  PanelBottomOpen,
  PanelLeftClose,
  PanelLeftOpen,
  PanelRightClose,
  PanelRightOpen,
  SlidersHorizontal,
  Smartphone,
  Workflow,
  type LucideIcon,
} from "lucide-react";
import {
  allowedDocks,
  panelTitles,
  type DockId,
  type DockProps,
  type PanelId,
} from "./contracts";
import "./dock.css";

const dockTitles: Record<DockId, string> = {
  left: "Left",
  right: "Right",
  bottom: "Bottom",
};

const panelIcons: Record<PanelId, LucideIcon> = {
  media: Image,
  surfaces: Grid2x2,
  scenes: Clapperboard,
  project: FolderOpen,
  phones: Smartphone,
  mixer: SlidersHorizontal,
  tune: Gauge,
  crop: Crop,
  fx: Workflow,
  timeline: ChartGantt,
};

const toggleIcons: Record<DockId, [close: LucideIcon, open: LucideIcon]> = {
  left: [PanelLeftClose, PanelLeftOpen],
  right: [PanelRightClose, PanelRightOpen],
  bottom: [PanelBottomClose, PanelBottomOpen],
};

/** Docks a panel can move to from `from`, in dock order. */
export const moveTargets = (panel: PanelId, from: DockId) =>
  allowedDocks[panel].filter((d) => d !== from);

type MenuState = {
  panel: PanelId;
  x: number;
  y: number;
  /** Element that gets focus back when the menu closes without moving. */
  returnTo: HTMLElement | null;
};

export function Dock({ dock, state, dispatch, render, tabProps }: DockProps) {
  const uid = useId();
  const tabsRef = useRef<HTMLDivElement>(null);
  const [focused, setFocused] = useState<PanelId | null>(null);
  const [menu, setMenu] = useState<MenuState | null>(null);
  const { tabs, active, collapsed, size } = state;
  if (menu && !tabs.includes(menu.panel)) setMenu(null);

  if (tabs.length === 0) return null;

  const title = dockTitles[dock];
  const strip = collapsed && dock !== "bottom";
  const shownActive = active && tabs.includes(active) ? active : null;
  const roving =
    focused && tabs.includes(focused) ? focused : (shownActive ?? tabs[0]);
  const tabId = (panel: PanelId) => `${uid}-tab-${panel}`;
  const bodyId = `${uid}-body`;
  const [CloseIcon, OpenIcon] = toggleIcons[dock];
  const ToggleIcon = collapsed ? OpenIcon : CloseIcon;

  const focusTab = (panel: PanelId) => {
    setFocused(panel);
    tabsRef.current
      ?.querySelector<HTMLElement>(`[role="tab"][data-panel="${panel}"]`)
      ?.focus();
  };

  const openMenu = (
    panel: PanelId,
    anchor: HTMLElement,
    x?: number,
    y?: number,
  ) => {
    if (moveTargets(panel, dock).length === 0) return;
    const rect = anchor.getBoundingClientRect();
    setMenu({
      panel,
      x: x ?? rect.left,
      y: y ?? rect.bottom + 4,
      returnTo: anchor,
    });
  };

  const onTabKey = (event: KeyboardEvent<HTMLElement>, panel: PanelId) => {
    const index = tabs.indexOf(panel);
    const step = (delta: number) =>
      tabs[(index + delta + tabs.length) % tabs.length];
    let next: PanelId | null = null;
    switch (event.key) {
      case "ArrowRight":
        next = step(1);
        break;
      case "ArrowLeft":
        next = step(-1);
        break;
      case "ArrowDown":
        if (strip) next = step(1);
        break;
      case "ArrowUp":
        if (strip) next = step(-1);
        break;
      case "Home":
        next = tabs[0];
        break;
      case "End":
        next = tabs[tabs.length - 1];
        break;
      case "F10":
        if (event.shiftKey) {
          event.preventDefault();
          openMenu(panel, event.currentTarget);
        }
        return;
      case "ContextMenu":
        event.preventDefault();
        openMenu(panel, event.currentTarget);
        return;
    }
    if (next) {
      event.preventDefault();
      focusTab(next);
    }
  };

  return (
    <section
      className="dkDock"
      data-dock={dock}
      data-collapsed={String(collapsed)}
      aria-label={`${title} dock`}
      style={{ "--dkSize": `${size}px` } as CSSProperties}
    >
      <header className="dkHead">
        <div
          ref={tabsRef}
          className="dkTabs"
          role="tablist"
          aria-label={`${title} dock panels`}
          aria-orientation={strip ? "vertical" : "horizontal"}
          onBlur={(event) => {
            if (!event.currentTarget.contains(event.relatedTarget as Node))
              setFocused(null);
          }}
        >
          {tabs.map((panel) => {
            const Icon = panelIcons[panel];
            const name = panelTitles[panel];
            const extra = tabProps?.(panel) ?? {};
            const selected = panel === shownActive;
            const movable = moveTargets(panel, dock).length > 0;
            const menuOpen = menu?.panel === panel;
            return (
              <div className="dkTabWrap" key={panel} data-on={selected}>
                <button
                  {...extra}
                  type="button"
                  role="tab"
                  id={tabId(panel)}
                  data-panel={panel}
                  aria-selected={selected}
                  aria-controls={selected && !collapsed ? bodyId : undefined}
                  title={strip ? name : extra.title}
                  tabIndex={panel === roving ? 0 : -1}
                  className={["dkTab", extra.className]
                    .filter(Boolean)
                    .join(" ")}
                  onFocus={(event) => {
                    extra.onFocus?.(event);
                    setFocused(panel);
                  }}
                  onClick={(event) => {
                    extra.onClick?.(event);
                    if (event.defaultPrevented) return;
                    dispatch({ type: "activate", dock, panel });
                  }}
                  onKeyDown={(event) => {
                    extra.onKeyDown?.(event);
                    if (!event.defaultPrevented) onTabKey(event, panel);
                  }}
                  onContextMenu={(event: MouseEvent<HTMLElement>) => {
                    extra.onContextMenu?.(event);
                    if (event.defaultPrevented) return;
                    event.preventDefault();
                    if (movable)
                      openMenu(
                        panel,
                        event.currentTarget,
                        event.clientX,
                        event.clientY,
                      );
                  }}
                >
                  <Icon aria-hidden="true" />
                  <span className={strip ? "dkSr" : "dkTabLabel"}>{name}</span>
                </button>
                {movable && !strip && (
                  <button
                    type="button"
                    className="dkMoveButton"
                    aria-label={`Move ${name}`}
                    aria-haspopup="menu"
                    aria-expanded={menuOpen}
                    tabIndex={panel === roving ? 0 : -1}
                    onClick={(event) => {
                      if (menuOpen) setMenu(null);
                      else openMenu(panel, event.currentTarget);
                    }}
                  >
                    <EllipsisVertical aria-hidden="true" />
                  </button>
                )}
              </div>
            );
          })}
        </div>
        <button
          type="button"
          className="dkCollapse"
          aria-label={`${collapsed ? "Expand" : "Collapse"} ${dock} dock`}
          aria-expanded={!collapsed}
          title={`${collapsed ? "Expand" : "Collapse"} ${dock} dock`}
          onClick={() =>
            dispatch({ type: "collapse", dock, collapsed: !collapsed })
          }
        >
          <ToggleIcon aria-hidden="true" />
        </button>
      </header>
      {!collapsed && shownActive && (
        <div
          className="dkBody"
          role="tabpanel"
          id={bodyId}
          aria-labelledby={tabId(shownActive)}
        >
          {render(shownActive)}
        </div>
      )}
      {menu && (
        <MoveMenu
          menu={menu}
          from={dock}
          onClose={(restore) => {
            setMenu(null);
            if (restore) menu.returnTo?.focus();
          }}
          onMove={(to) => {
            setMenu(null);
            dispatch({ type: "move", panel: menu.panel, to });
            // Keep keyboard focus on the panel in its new dock.
            requestAnimationFrame(() =>
              document
                .querySelector<HTMLElement>(
                  `[data-dock="${to}"] [role="tab"][data-panel="${menu.panel}"]`,
                )
                ?.focus(),
            );
          }}
        />
      )}
    </section>
  );
}

function MoveMenu({
  menu,
  from,
  onClose,
  onMove,
}: {
  menu: MenuState;
  from: DockId;
  onClose: (restoreFocus: boolean) => void;
  onMove: (to: DockId) => void;
}) {
  const ref = useRef<HTMLDivElement>(null);
  const [pos, setPos] = useState({ left: menu.x, top: menu.y });
  const targets = moveTargets(menu.panel, from);
  const name = panelTitles[menu.panel];

  // Keep the menu inside the window and focus its first item.
  useLayoutEffect(() => {
    const el = ref.current;
    if (!el) return;
    const r = el.getBoundingClientRect();
    setPos({
      left: Math.max(4, Math.min(menu.x, innerWidth - r.width - 4)),
      top: Math.max(4, Math.min(menu.y, innerHeight - r.height - 4)),
    });
    el.querySelector<HTMLElement>('[role="menuitem"]')?.focus();
  }, [menu.x, menu.y]);

  useEffect(() => {
    const down = (event: PointerEvent) => {
      const target = event.target as Node;
      if (ref.current?.contains(target) || menu.returnTo?.contains(target))
        return;
      onClose(false);
    };
    document.addEventListener("pointerdown", down, true);
    return () => document.removeEventListener("pointerdown", down, true);
  }, [menu.returnTo, onClose]);

  const onKey = (event: KeyboardEvent<HTMLDivElement>) => {
    const items = Array.from(
      ref.current?.querySelectorAll<HTMLElement>('[role="menuitem"]') ?? [],
    );
    const index = items.indexOf(document.activeElement as HTMLElement);
    const go = (i: number) => items[(i + items.length) % items.length]?.focus();
    switch (event.key) {
      case "ArrowDown":
        go(index + 1);
        break;
      case "ArrowUp":
        go(index - 1);
        break;
      case "Home":
        go(0);
        break;
      case "End":
        go(items.length - 1);
        break;
      case "Escape":
        onClose(true);
        break;
      case "Tab":
        onClose(true);
        break;
      default:
        return;
    }
    event.preventDefault();
    event.stopPropagation();
  };

  return (
    <div
      ref={ref}
      className="dkMoveMenu"
      role="menu"
      aria-label={`Move ${name}`}
      style={pos}
      onKeyDown={onKey}
    >
      {targets.map((to) => (
        <button
          key={to}
          type="button"
          role="menuitem"
          tabIndex={-1}
          onClick={() => onMove(to)}
        >
          Move to {to}
        </button>
      ))}
    </div>
  );
}
