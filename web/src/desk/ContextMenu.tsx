// A small right-click menu. It opens at (x, y) in client coordinates, stays
// inside the viewport, and behaves like a native menu from the keyboard.
import {
  useEffect,
  useLayoutEffect,
  useRef,
  useState,
  type KeyboardEvent,
} from "react";
import { createPortal } from "react-dom";
import type { ContextMenuProps, MenuItem } from "./contracts";
import "./context-menu.css";

type Action = Exclude<MenuItem, { separator: true }>;
const isAction = (item: MenuItem): item is Action => !("separator" in item);
/** Gap kept between the menu and the viewport edge, in CSS px. */
const EDGE = 4;

export function ContextMenu({ items, x, y, label, onClose }: ContextMenuProps) {
  const root = useRef<HTMLDivElement>(null);
  const buttons = useRef(new Map<string, HTMLButtonElement>());
  const [previous] = useState(() =>
    typeof document === "undefined"
      ? null
      : (document.activeElement as HTMLElement | null),
  );
  const [place, setPlace] = useState({ left: x, top: y });
  const closed = useRef(false);
  const close = useRef(onClose);
  close.current = onClose;
  const enabled = items.filter(isAction).filter((i) => !i.disabled);

  const dismiss = () => {
    if (closed.current) return;
    closed.current = true;
    close.current();
  };

  // Fit inside the viewport before the first paint, then focus the first item.
  useLayoutEffect(() => {
    const el = root.current;
    if (!el) return;
    const { width, height } = el.getBoundingClientRect();
    const fit = (at: number, size: number, room: number) =>
      Math.max(EDGE, Math.min(at, room - size - EDGE));
    setPlace({
      left: fit(x, width, innerWidth),
      top: fit(y, height, innerHeight),
    });
  }, [x, y, items.length]);

  useEffect(() => {
    const first = enabled[0];
    if (first) buttons.current.get(first.id)?.focus({ preventScroll: true });
    else root.current?.focus({ preventScroll: true });
  }, []);

  // Outside press, scroll anywhere and leaving the window all close the menu.
  useEffect(() => {
    const outside = (e: Event) => {
      if (!root.current?.contains(e.target as Node)) dismiss();
    };
    const onBlur = () => dismiss();
    document.addEventListener("pointerdown", outside, true);
    document.addEventListener("scroll", dismiss, true);
    window.addEventListener("blur", onBlur);
    window.addEventListener("resize", onBlur);
    return () => {
      document.removeEventListener("pointerdown", outside, true);
      document.removeEventListener("scroll", dismiss, true);
      window.removeEventListener("blur", onBlur);
      window.removeEventListener("resize", onBlur);
    };
  }, []);

  // Give focus back on close unless an action already moved it elsewhere.
  useEffect(
    () => () => {
      const now = document.activeElement;
      const lost =
        !now || now === document.body || !!root.current?.contains(now);
      if (lost && previous?.isConnected) previous.focus();
    },
    [previous],
  );

  const focused = () =>
    enabled.findIndex(
      (i) => buttons.current.get(i.id) === document.activeElement,
    );
  const focusAt = (index: number) => {
    const n = enabled.length;
    if (!n) return;
    buttons.current.get(enabled[((index % n) + n) % n].id)?.focus();
  };
  const run = (item: Action) => {
    if (item.disabled) return;
    item.run();
    dismiss();
  };

  const onKeyDown = (e: KeyboardEvent<HTMLDivElement>) => {
    const at = focused();
    const key = e.key;
    if (key === "ArrowDown") focusAt(at + 1);
    else if (key === "ArrowUp") focusAt(at < 0 ? -1 : at - 1);
    else if (key === "Home") focusAt(0);
    else if (key === "End") focusAt(-1);
    else if (key === "Escape" || key === "Tab") dismiss();
    else if (key === "Enter" || key === " ") {
      if (at >= 0) run(enabled[at]);
    } else if (key.length === 1 && /\S/.test(key) && !e.metaKey && !e.ctrlKey) {
      const letter = key.toLowerCase();
      const n = enabled.length;
      for (let step = 1; step <= n; step++) {
        const i = (at + step + n) % n;
        if (enabled[i].label.toLowerCase().startsWith(letter)) {
          focusAt(i);
          break;
        }
      }
    } else return;
    e.preventDefault();
    e.stopPropagation();
  };

  return createPortal(
    <div
      ref={root}
      className="dkMenu"
      role="menu"
      aria-label={label}
      aria-orientation="vertical"
      tabIndex={-1}
      style={{ left: place.left, top: place.top }}
      onKeyDown={onKeyDown}
      onContextMenu={(e) => e.preventDefault()}
    >
      {items.map((item) =>
        isAction(item) ? (
          <button
            key={item.id}
            ref={(el) => {
              if (el) buttons.current.set(item.id, el);
              else buttons.current.delete(item.id);
            }}
            type="button"
            role="menuitem"
            className={item.danger ? "dkMenuItem dkMenuDanger" : "dkMenuItem"}
            tabIndex={-1}
            disabled={item.disabled}
            aria-disabled={item.disabled ? true : undefined}
            aria-keyshortcuts={keyshortcuts(item.shortcut)}
            onClick={() => run(item)}
            onPointerMove={(e) => {
              if (!item.disabled) e.currentTarget.focus();
            }}
          >
            <span className="dkMenuLabel">{item.label}</span>
            {item.shortcut && (
              <kbd className="dkMenuKey" aria-hidden="true">
                {item.shortcut}
              </kbd>
            )}
          </button>
        ) : (
          <div key={item.id} role="separator" className="dkMenuSeparator" />
        ),
      )}
    </div>,
    document.body,
  );
}

/** Maps the glyphs shown in the menu to aria-keyshortcuts names. */
function keyshortcuts(shortcut?: string) {
  if (!shortcut) return undefined;
  return shortcut
    .replace("⌘", "Meta+")
    .replace("⇧", "Shift+")
    .replace("⌥", "Alt+")
    .replace("⌫", "Backspace");
}
