// Desktop keyboard shortcuts: one binding table, a pure matcher, the typing
// guard, a hook that owns the single window keydown listener and the help
// table. The file stays `.ts` (the plan names it so), so the sheet is built
// with createElement rather than JSX.
import { createElement as h, useEffect, useLayoutEffect, useRef } from "react";

export type Command =
  | "playPause"
  | "split"
  | "delete"
  | "duplicate"
  | "undo"
  | "redo"
  | "prevFrame"
  | "nextFrame"
  | "prevSecond"
  | "nextSecond"
  | "home"
  | "end"
  | "zoomIn"
  | "zoomOut"
  | "zoomFit"
  | "toggleKey"
  | "prevKey"
  | "nextKey"
  | "toggleLeft"
  | "toggleRight"
  | "toggleBottom"
  | "openSettings"
  | "blackout"
  | "escape";

/** Display table, in the order the help sheet shows it. ⌘ reads Ctrl off Mac. */
export const bindings: { command: Command; keys: string; label: string }[] = [
  { command: "playPause", keys: "Space", label: "Play / pause" },
  { command: "split", keys: "S", label: "Split clip at playhead" },
  { command: "delete", keys: "Delete / Backspace", label: "Delete selection" },
  { command: "duplicate", keys: "⌘/Ctrl+D", label: "Duplicate selection" },
  { command: "undo", keys: "⌘/Ctrl+Z", label: "Undo" },
  { command: "redo", keys: "⇧⌘/Ctrl+Z", label: "Redo" },
  { command: "prevFrame", keys: "←", label: "Previous frame" },
  { command: "nextFrame", keys: "→", label: "Next frame" },
  { command: "prevSecond", keys: "⇧←", label: "Back one second" },
  { command: "nextSecond", keys: "⇧→", label: "Forward one second" },
  { command: "home", keys: "Home", label: "Go to start" },
  { command: "end", keys: "End", label: "Go to end" },
  { command: "zoomIn", keys: "=", label: "Zoom in" },
  { command: "zoomOut", keys: "-", label: "Zoom out" },
  { command: "zoomFit", keys: "⇧Z", label: "Zoom to fit" },
  { command: "toggleKey", keys: "K", label: "Add / remove keyframe" },
  { command: "prevKey", keys: "J", label: "Previous keyframe" },
  { command: "nextKey", keys: "L", label: "Next keyframe" },
  { command: "toggleLeft", keys: "⌘/Ctrl+1", label: "Show / hide left dock" },
  {
    command: "toggleBottom",
    keys: "⌘/Ctrl+2",
    label: "Show / hide bottom dock",
  },
  { command: "toggleRight", keys: "⌘/Ctrl+3", label: "Show / hide right dock" },
  { command: "openSettings", keys: "⌘/Ctrl+,", label: "Settings" },
  { command: "blackout", keys: "H", label: "Hide / show HUD" },
  { command: "escape", keys: "Escape", label: "Close / deselect" },
];

export type KeyLike = Pick<
  KeyboardEvent,
  "key" | "code" | "metaKey" | "ctrlKey" | "shiftKey" | "altKey"
>;

/** Commands that keep firing while a key is held. */
const repeating = new Set<Command>([
  "prevFrame",
  "nextFrame",
  "prevSecond",
  "nextSecond",
]);

// The typed letter decides (AZERTY Cmd+Z is undo though its code is KeyW);
// the physical key is the fallback for non-Latin layouts and Option glyphs.
function letter(e: KeyLike) {
  return /^[a-z]$/i.test(e.key)
    ? e.key.toLowerCase()
    : /^Key[A-Z]$/.test(e.code)
      ? e.code.slice(3).toLowerCase()
      : "";
}

export function match(e: KeyLike, mac: boolean): Command | null {
  if (e.altKey) return null;
  const mod = mac ? e.metaKey : e.ctrlKey,
    other = mac ? e.ctrlKey : e.metaKey;
  if (other) return null;
  const l = letter(e);
  if (mod) {
    if (l === "z") return e.shiftKey ? "redo" : "undo";
    if (e.shiftKey) return null;
    if (l === "y" && !mac) return "redo";
    if (l === "d") return "duplicate";
    if (e.key === "," || e.code === "Comma") return "openSettings";
    const digit = /^Digit[0-9]$/.test(e.code) ? e.code.slice(5) : e.key;
    if (digit === "1") return "toggleLeft";
    if (digit === "2") return "toggleBottom";
    if (digit === "3") return "toggleRight";
    return null;
  }
  // `+` needs Shift on most layouts, so Shift is allowed for zoom in.
  if (e.key === "=" || e.key === "+") return "zoomIn";
  if (e.key === "ArrowLeft") return e.shiftKey ? "prevSecond" : "prevFrame";
  if (e.key === "ArrowRight") return e.shiftKey ? "nextSecond" : "nextFrame";
  if (e.shiftKey) return l === "z" ? "zoomFit" : null;
  if (e.key === " " || e.code === "Space") return "playPause";
  if (e.key === "-") return "zoomOut";
  if (e.key === "Delete" || e.key === "Backspace") return "delete";
  if (e.key === "Home") return "home";
  if (e.key === "End") return "end";
  if (e.key === "Escape") return "escape";
  switch (l) {
    case "s":
      return "split";
    case "k":
      return "toggleKey";
    case "j":
      return "prevKey";
    case "l":
      return "nextKey";
    case "h":
      return "blackout";
  }
  return null;
}

type ElementLike = {
  tagName?: string;
  type?: string;
  isContentEditable?: boolean;
  closest?: (selector: string) => unknown;
  getAttribute?: (name: string) => string | null;
};
const asElement = (target: EventTarget | null) => {
  const el = target as ElementLike | null;
  return el && typeof el.closest === "function" ? el : null;
};
const inputType = (el: ElementLike) =>
  el.tagName === "INPUT" ? (el.type ?? "text").toLowerCase() : "";

const notTyping = new Set([
  "range",
  "checkbox",
  "radio",
  "button",
  "submit",
  "reset",
  "image",
  "color",
  "file",
]);

/** True when keys belong to the focused field, menu or dialog, not to us. */
export function isTyping(target: EventTarget | null): boolean {
  const el = asElement(target);
  if (!el) return false;
  if (el.isContentEditable) return true;
  if (el.tagName === "TEXTAREA" || el.tagName === "SELECT") return true;
  if (el.tagName === "INPUT" && !notTyping.has(inputType(el))) return true;
  return !!el.closest!(
    '[role="menu"],[role="dialog"],[role="alertdialog"],[role="textbox"],[role="combobox"],dialog,[contenteditable]:not([contenteditable="false"])',
  );
}

const pressable = new Set([
  "button",
  "checkbox",
  "switch",
  "radio",
  "tab",
  "menuitem",
  "option",
  "link",
]);
const stepping = new Set(["slider", "spinbutton", "radio", "tab", "tablist"]);

// Keys a focused control handles natively: Space presses a button-like
// control, arrows/Home/End move a slider, radio group or tab list.
function ownsKey(target: EventTarget | null, command: Command) {
  const el = asElement(target);
  if (!el) return false;
  const role = el.getAttribute?.("role") ?? "";
  const type = inputType(el);
  if (command === "playPause")
    return (
      el.tagName === "BUTTON" ||
      el.tagName === "SUMMARY" ||
      el.tagName === "A" ||
      (type !== "" && notTyping.has(type) && type !== "range") ||
      pressable.has(role)
    );
  if (
    command === "prevFrame" ||
    command === "nextFrame" ||
    command === "prevSecond" ||
    command === "nextSecond" ||
    command === "home" ||
    command === "end"
  )
    return type === "range" || type === "radio" || stepping.has(role);
  return false;
}

export type ShortcutEvent = KeyLike &
  Pick<
    KeyboardEvent,
    "target" | "repeat" | "defaultPrevented" | "isComposing" | "preventDefault"
  >;
export type Handlers = Partial<Record<Command, () => void>>;

/** Body of the window listener. Returns the command that ran, if any. */
export function handleKey<E extends ShortcutEvent>(
  e: E,
  handlers: Handlers,
  mac: boolean,
  skip?: (e: E) => boolean,
): Command | null {
  if (e.defaultPrevented || e.isComposing || skip?.(e) || isTyping(e.target))
    return null;
  const command = match(e, mac);
  if (!command) return null;
  if (e.repeat && !repeating.has(command)) return null;
  if (ownsKey(e.target, command)) return null;
  const run = handlers[command];
  if (!run) return null;
  e.preventDefault();
  run();
  return command;
}

function platform() {
  if (typeof navigator === "undefined") return "";
  const nav = navigator as Navigator & { userAgentData?: { platform: string } };
  return nav.userAgentData?.platform || nav.platform || nav.userAgent;
}

export function isMac() {
  return /mac|iphone|ipad|ipod/i.test(platform());
}

export function isWindows() {
  return /^win/i.test(platform());
}

/**
 * One window keydown listener for the desktop workspace. `skip` lets an
 * earlier owner of a key (the Stage arrow nudge) keep it.
 */
export function useShortcuts(
  handlers: Handlers,
  enabled = true,
  skip?: (e: KeyboardEvent) => boolean,
) {
  const latest = useRef({ handlers, skip });
  useLayoutEffect(() => {
    latest.current = { handlers, skip };
  });
  useEffect(() => {
    if (!enabled) return;
    const mac = isMac();
    const key = (e: KeyboardEvent) =>
      handleKey(e, latest.current.handlers, mac, latest.current.skip);
    window.addEventListener("keydown", key);
    return () => window.removeEventListener("keydown", key);
  }, [enabled]);
}

/** Help popover body: every binding, keys then what they do. */
export function ShortcutSheet() {
  return h(
    "table",
    { className: "dkShortcutSheet", "aria-label": "Keyboard shortcuts" },
    h(
      "thead",
      null,
      h(
        "tr",
        null,
        h("th", { scope: "col" }, "Keys"),
        h("th", { scope: "col" }, "Action"),
      ),
    ),
    h(
      "tbody",
      null,
      bindings.map((b) =>
        h(
          "tr",
          { key: b.command },
          h("td", null, h("kbd", null, b.keys)),
          h("td", null, b.label),
        ),
      ),
    ),
  );
}
