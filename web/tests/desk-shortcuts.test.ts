import test from "node:test";
import assert from "node:assert/strict";
import { createElement } from "react";
import { renderToStaticMarkup } from "react-dom/server";
import {
  bindings,
  handleKey,
  isTyping,
  match,
  ShortcutSheet,
  type Command,
} from "../src/desk/shortcuts";

type Mods = Partial<{
  metaKey: boolean;
  ctrlKey: boolean;
  shiftKey: boolean;
  altKey: boolean;
}>;
const codeOf = (key: string) =>
  key === " "
    ? "Space"
    : /^[a-z]$/i.test(key)
      ? "Key" + key.toUpperCase()
      : /^[0-9]$/.test(key)
        ? "Digit" + key
        : key;
const ev = (key: string, mods: Mods = {}, code = codeOf(key)) => ({
  key,
  code,
  metaKey: false,
  ctrlKey: false,
  shiftKey: false,
  altKey: false,
  ...mods,
});

// Fake DOM element: enough of Element for isTyping (tag, type, ancestors).
type Fake = {
  tagName: string;
  type?: string;
  role?: string;
  editable?: boolean;
  parent?: Fake;
};
function el(f: Fake): EventTarget {
  const matches = (n: Fake, sel: string) =>
    sel
      .split(",")
      .map((s) => s.trim())
      .some((s) =>
        s === "dialog"
          ? n.tagName === "DIALOG"
          : s.startsWith("[role=")
            ? s === '[role="' + n.role + '"]'
            : s.startsWith("[contenteditable")
              ? !!n.editable
              : false,
      );
  return {
    tagName: f.tagName,
    type: f.type,
    isContentEditable: !!f.editable || !!f.parent?.editable,
    getAttribute: (name: string) => (name === "role" ? (f.role ?? null) : null),
    closest(sel: string) {
      for (let n: Fake | undefined = f; n; n = n.parent)
        if (matches(n, sel)) return n;
      return null;
    },
  } as unknown as EventTarget;
}

test("every binding in the plan resolves to its command on Mac and elsewhere", () => {
  const cases: [Command, string, Mods, boolean?][] = [
    ["playPause", " ", {}],
    ["split", "s", {}],
    ["delete", "Delete", {}],
    ["delete", "Backspace", {}],
    ["prevFrame", "ArrowLeft", {}],
    ["nextFrame", "ArrowRight", {}],
    ["prevSecond", "ArrowLeft", { shiftKey: true }],
    ["nextSecond", "ArrowRight", { shiftKey: true }],
    ["home", "Home", {}],
    ["end", "End", {}],
    ["zoomIn", "=", {}],
    ["zoomIn", "+", { shiftKey: true }],
    ["zoomOut", "-", {}],
    ["zoomFit", "Z", { shiftKey: true }],
    ["toggleKey", "k", {}],
    ["prevKey", "j", {}],
    ["nextKey", "l", {}],
    ["blackout", "h", {}],
    ["escape", "Escape", {}],
  ];
  for (const mac of [true, false])
    for (const [command, key, mods] of cases)
      assert.equal(match(ev(key, mods), mac), command, key + " mac=" + mac);
});

test("the platform modifier is Meta on Mac and Ctrl elsewhere", () => {
  const mod = (mac: boolean, extra: Mods = {}): Mods => ({
    ...(mac ? { metaKey: true } : { ctrlKey: true }),
    ...extra,
  });
  for (const mac of [true, false]) {
    assert.equal(match(ev("d", mod(mac)), mac), "duplicate");
    assert.equal(match(ev("z", mod(mac)), mac), "undo");
    assert.equal(match(ev("Z", mod(mac, { shiftKey: true })), mac), "redo");
    assert.equal(match(ev("1", mod(mac)), mac), "toggleLeft");
    assert.equal(match(ev("2", mod(mac)), mac), "toggleBottom");
    assert.equal(match(ev("3", mod(mac)), mac), "toggleRight");
    assert.equal(match(ev(",", mod(mac), "Comma"), mac), "openSettings");
  }
  assert.equal(match(ev("y", { ctrlKey: true }), false), "redo");
  assert.equal(match(ev("y", { metaKey: true }), true), null);
  // The other platform's modifier is not the command modifier.
  assert.equal(match(ev("z", { ctrlKey: true }), true), null);
  assert.equal(match(ev("z", { metaKey: true }), false), null);
  assert.equal(match(ev("d", { ctrlKey: true }), true), null);
});

test("letters match whatever the case or layout reports", () => {
  // Caps Lock gives an upper-case key without Shift.
  assert.equal(match(ev("S", {}, "KeyS"), true), "split");
  assert.equal(match(ev("Z", { metaKey: true }, "KeyZ"), true), "undo");
  // AZERTY: the Z key sits where QWERTY has W; the letter wins.
  assert.equal(match(ev("z", { metaKey: true }, "KeyW"), true), "undo");
  assert.equal(match(ev("a", {}, "KeyQ"), true), null);
  // A non-Latin layout falls back to the physical key.
  assert.equal(match(ev("ы", {}, "KeyS"), true), "split");
  // Digits under Cmd on a layout that shifts them still read by code.
  assert.equal(match(ev("&", { metaKey: true }, "Digit1"), true), "toggleLeft");
  assert.equal(match(ev("+", {}, "NumpadAdd"), true), "zoomIn");
  assert.equal(match(ev("-", {}, "NumpadSubtract"), true), "zoomOut");
});

test("stray modifiers and unbound keys match nothing", () => {
  for (const mac of [true, false]) {
    const mod = mac ? { metaKey: true } : { ctrlKey: true };
    assert.equal(match(ev("s", mod), mac), null, "save is not split");
    assert.equal(match(ev(" ", mod), mac), null);
    assert.equal(match(ev("ArrowLeft", mod), mac), null);
    assert.equal(match(ev("h", mod), mac), null, "Cmd+H hides the app");
    assert.equal(match(ev("s", { altKey: true }), mac), null);
    assert.equal(match(ev("z", {}), mac), null);
    assert.equal(match(ev("S", { shiftKey: true }), mac), null);
    assert.equal(match(ev("Delete", { shiftKey: true }), mac), null);
    assert.equal(match(ev("x", {}), mac), null);
    assert.equal(match(ev("4", mod), mac), null);
    assert.equal(match(ev("Shift", { shiftKey: true }), mac), null);
  }
});

test("the binding list covers every command once and in the plan's order", () => {
  assert.deepEqual(
    bindings.map((b) => b.command),
    [
      "playPause",
      "split",
      "delete",
      "duplicate",
      "undo",
      "redo",
      "prevFrame",
      "nextFrame",
      "prevSecond",
      "nextSecond",
      "home",
      "end",
      "zoomIn",
      "zoomOut",
      "zoomFit",
      "toggleKey",
      "prevKey",
      "nextKey",
      "toggleLeft",
      "toggleBottom",
      "toggleRight",
      "openSettings",
      "blackout",
      "escape",
    ],
  );
  for (const b of bindings) {
    assert.ok(b.keys.length > 0, b.command);
    assert.ok(b.label.length > 0, b.command);
  }
});

test("isTyping is true for text entry, menus and dialogs only", () => {
  assert.equal(isTyping(null), false);
  assert.equal(isTyping({} as EventTarget), false, "window-like targets");
  assert.equal(isTyping(el({ tagName: "INPUT", type: "text" })), true);
  assert.equal(isTyping(el({ tagName: "INPUT", type: "number" })), true);
  assert.equal(isTyping(el({ tagName: "INPUT", type: "search" })), true);
  assert.equal(isTyping(el({ tagName: "TEXTAREA" })), true);
  assert.equal(isTyping(el({ tagName: "SELECT" })), true);
  assert.equal(isTyping(el({ tagName: "DIV", editable: true })), true);
  for (const type of ["range", "checkbox", "radio", "button"])
    assert.equal(isTyping(el({ tagName: "INPUT", type })), false, type);
  assert.equal(isTyping(el({ tagName: "BUTTON" })), false);
  assert.equal(isTyping(el({ tagName: "DIV" })), false);
  const menu: Fake = { tagName: "DIV", role: "menu" };
  assert.equal(isTyping(el({ tagName: "BUTTON", parent: menu })), true);
  const dialog: Fake = { tagName: "DIALOG" };
  assert.equal(isTyping(el({ tagName: "BUTTON", parent: dialog })), true);
  const roleDialog: Fake = { tagName: "DIV", role: "dialog" };
  assert.equal(isTyping(el({ tagName: "SPAN", parent: roleDialog })), true);
});

// handleKey is the body of the window listener, testable without a DOM.
function key(
  k: string,
  mods: Mods & {
    target?: EventTarget | null;
    repeat?: boolean;
    defaultPrevented?: boolean;
  } = {},
) {
  const e = {
    ...ev(k, mods),
    target: mods.target ?? null,
    repeat: !!mods.repeat,
    defaultPrevented: !!mods.defaultPrevented,
    isComposing: false,
    prevented: 0,
    preventDefault() {
      this.prevented++;
    },
  };
  return e;
}
function spy() {
  const ran: Command[] = [];
  const handlers: Partial<Record<Command, () => void>> = {};
  for (const b of bindings) handlers[b.command] = () => ran.push(b.command);
  return { ran, handlers };
}

test("a matched handler runs and prevents the default", () => {
  const { ran, handlers } = spy();
  const e = key("s");
  assert.equal(handleKey(e, handlers, true), "split");
  assert.deepEqual(ran, ["split"]);
  assert.equal(e.prevented, 1);
});

test("a command without a handler leaves the key alone", () => {
  const e = key(" ");
  assert.equal(handleKey(e, {}, true), null);
  assert.equal(e.prevented, 0);
});

test("typing targets, handled events and skip win over shortcuts", () => {
  const { ran, handlers } = spy();
  const input = el({ tagName: "INPUT", type: "text" });
  for (const k of [" ", "Delete", "Backspace", "s", "h"]) {
    const e = key(k, { target: input });
    assert.equal(handleKey(e, handlers, true), null, k);
    assert.equal(e.prevented, 0);
  }
  assert.equal(
    handleKey(key("s", { defaultPrevented: true }), handlers, true),
    null,
  );
  const skip = (e: { key: string }) => e.key.startsWith("Arrow");
  assert.equal(handleKey(key("ArrowLeft"), handlers, true, skip), null);
  assert.equal(handleKey(key("s"), handlers, true, skip), "split");
  assert.deepEqual(ran, ["split"]);
});

test("auto-repeat only steps frames and seconds", () => {
  const { ran, handlers } = spy();
  for (const k of ["ArrowLeft", "ArrowRight"]) {
    handleKey(key(k, { repeat: true }), handlers, true);
    handleKey(key(k, { repeat: true, shiftKey: true }), handlers, true);
  }
  for (const k of [" ", "s", "Delete", "h", "k", "=", "Home"])
    handleKey(key(k, { repeat: true }), handlers, true);
  handleKey(key("z", { repeat: true, metaKey: true }), handlers, true);
  assert.deepEqual(ran, ["prevFrame", "prevSecond", "nextFrame", "nextSecond"]);
});

test("controls keep the keys they own", () => {
  const { ran, handlers } = spy();
  const button = el({ tagName: "BUTTON" });
  const box = el({ tagName: "INPUT", type: "checkbox" });
  const range = el({ tagName: "INPUT", type: "range" });
  const tab = el({ tagName: "BUTTON", role: "tab" });
  const e = key(" ", { target: button });
  assert.equal(handleKey(e, handlers, true), null);
  assert.equal(e.prevented, 0, "the button still gets its click");
  assert.equal(handleKey(key(" ", { target: box }), handlers, true), null);
  for (const k of ["ArrowLeft", "ArrowRight", "Home", "End"]) {
    assert.equal(handleKey(key(k, { target: range }), handlers, true), null, k);
    assert.equal(handleKey(key(k, { target: tab }), handlers, true), null, k);
  }
  // Outside what the control owns, the shortcuts still fire.
  assert.equal(
    handleKey(key(" ", { target: range }), handlers, true),
    "playPause",
  );
  assert.equal(
    handleKey(key("s", { target: button }), handlers, true),
    "split",
  );
  assert.equal(
    handleKey(key("Delete", { target: range }), handlers, true),
    "delete",
  );
  assert.deepEqual(ran, ["playPause", "split", "delete"]);
});

test("the shortcut sheet is a labelled table with one row per binding", () => {
  const html = renderToStaticMarkup(createElement(ShortcutSheet));
  assert.match(html, /^<table[^>]*aria-label="Keyboard shortcuts"/);
  assert.equal(
    html.match(/<tr/g)?.length,
    bindings.length + 1,
    "header + rows",
  );
  assert.equal(html.match(/<th scope="col"/g)?.length, 2);
  for (const b of bindings) {
    assert.ok(html.includes("<kbd>" + b.keys + "</kbd>"), b.command);
    assert.ok(html.includes(b.label), b.command);
  }
});
