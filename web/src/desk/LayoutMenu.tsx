// Top-bar menu that switches, saves, renames, deletes and resets workspace
// layouts. It only reads the store and dispatches actions; the reducer owns
// every rule about what a layout is.
import {
  useEffect,
  useId,
  useRef,
  useState,
  type KeyboardEvent as ReactKeyboardEvent,
} from "react";
import {
  Check,
  ChevronDown,
  Pencil,
  Plus,
  RotateCcw,
  Trash2,
} from "lucide-react";
import { presetNames, type LayoutMenuProps } from "./contracts";
import "./layout-menu.css";

/** Longest name a person can give a saved layout. */
export const maxLayoutName = 32;

type Editing = { kind: "save" } | { kind: "rename"; from: string } | null;
type FocusTarget = (menu: HTMLElement) => HTMLElement | null | undefined;

const itemSelector = '[role="menuitem"], [role="menuitemradio"]';
const items = (menu: HTMLElement) =>
  Array.from(menu.querySelectorAll<HTMLElement>(itemSelector));
const byData =
  (key: string): FocusTarget =>
  (menu) =>
    items(menu).find((el) => el.dataset.item === key);
const checkedOrFirst: FocusTarget = (menu) =>
  menu.querySelector<HTMLElement>(
    '[role="menuitemradio"][aria-checked="true"]',
  ) ?? items(menu)[0];

/** Why `raw` cannot name a saved layout, or null when it can. */
export function nameProblem(
  raw: string,
  saved: readonly string[],
  except?: string,
): string | null {
  const name = raw.trim();
  if (!name) return "Enter a name.";
  if (name.length > maxLayoutName)
    return "Use " + maxLayoutName + " characters or fewer.";
  const lower = name.toLowerCase();
  const preset = presetNames.find((p) => p.toLowerCase() === lower);
  if (preset)
    return "“" + preset + "” is a built-in layout. Choose another name.";
  // Saving over one of your own layouts replaces it, but a rename must not
  // swallow a different layout.
  if (except !== undefined) {
    const clash = saved.find((s) => s !== except && s.toLowerCase() === lower);
    if (clash) return "A layout named “" + clash + "” already exists.";
  }
  return null;
}

export function LayoutMenu({
  store,
  dispatch,
  modified = false,
}: LayoutMenuProps & { modified?: boolean }) {
  const [open, setOpen] = useState(false);
  const [editing, setEditing] = useState<Editing>(null);
  const [draft, setDraft] = useState("");
  const [error, setError] = useState<string | null>(null);
  const [focusNext, setFocusNext] = useState<{ at: FocusTarget } | null>(null);
  const box = useRef<HTMLDivElement>(null);
  const button = useRef<HTMLButtonElement>(null);
  const menu = useRef<HTMLDivElement>(null);
  const field = useRef<HTMLInputElement>(null);
  const ids = useId();
  const menuID = ids + "menu";
  const errorID = ids + "error";
  const current = store.current.name;
  const savedNames = store.saved.map((l) => l.name);

  const close = (refocus: boolean) => {
    setOpen(false);
    setEditing(null);
    setError(null);
    setFocusNext(null);
    if (refocus) button.current?.focus();
  };
  const show = (at: FocusTarget) => {
    setOpen(true);
    setEditing(null);
    setError(null);
    setFocusNext({ at });
  };

  // Move focus once the menu has rendered the element we want.
  useEffect(() => {
    if (!open || !focusNext || !menu.current) return;
    const target = focusNext.at(menu.current) ?? items(menu.current)[0];
    target?.focus();
    setFocusNext(null);
  }, [open, focusNext]);

  useEffect(() => {
    if (editing) field.current?.focus();
  }, [editing]);

  useEffect(() => {
    if (!open) return;
    const outside = (e: Event) => {
      if (box.current?.contains(e.target as Node)) return;
      const hadFocus = box.current?.contains(document.activeElement);
      close(!!hadFocus);
    };
    document.addEventListener("pointerdown", outside);
    return () => document.removeEventListener("pointerdown", outside);
  }, [open]);

  const choose = (name: string) => {
    dispatch({ type: "apply", name });
    close(true);
  };

  const startEdit = (next: NonNullable<Editing>) => {
    setEditing(next);
    setDraft(next.kind === "rename" ? next.from : "");
    setError(null);
  };
  const cancelEdit = () => {
    const back = editing?.kind === "rename" ? "rename:" + editing.from : "save";
    setEditing(null);
    setError(null);
    setFocusNext({ at: byData(back) });
  };
  const commitEdit = () => {
    if (!editing) return;
    const problem = nameProblem(
      draft,
      savedNames,
      editing.kind === "rename" ? editing.from : undefined,
    );
    if (problem) {
      setError(problem);
      field.current?.focus();
      return;
    }
    const name = draft.trim();
    if (editing.kind === "save") dispatch({ type: "save", name });
    else if (name !== editing.from)
      dispatch({ type: "rename", from: editing.from, to: name });
    close(true);
  };

  const onButtonKey = (e: ReactKeyboardEvent) => {
    if (e.key === "ArrowDown") {
      e.preventDefault();
      show(checkedOrFirst);
    } else if (e.key === "ArrowUp") {
      e.preventDefault();
      show((m) => items(m).at(-1));
    }
  };

  const onMenuKey = (e: ReactKeyboardEvent) => {
    if (e.key === "Escape") {
      e.preventDefault();
      if (editing) cancelEdit();
      else close(true);
      return;
    }
    if ((e.target as HTMLElement).tagName === "INPUT") {
      if (e.key === "Enter") {
        e.preventDefault();
        commitEdit();
      }
      return;
    }
    if (!menu.current) return;
    const list = items(menu.current);
    if (!list.length) return;
    const at = list.indexOf(document.activeElement as HTMLElement);
    let next = -1;
    if (e.key === "ArrowDown") next = (at + 1) % list.length;
    else if (e.key === "ArrowUp") next = at <= 0 ? list.length - 1 : at - 1;
    else if (e.key === "Home") next = 0;
    else if (e.key === "End") next = list.length - 1;
    else if (e.key === "Tab") {
      close(false);
      return;
    }
    if (next < 0) return;
    e.preventDefault();
    list[next].focus();
  };

  const editor = (label: string) => (
    <div className="dkLmEdit" role="none">
      <input
        ref={field}
        type="text"
        aria-label={label}
        aria-invalid={error ? true : undefined}
        aria-describedby={error ? errorID : undefined}
        maxLength={maxLayoutName}
        placeholder="Layout name"
        spellCheck={false}
        autoComplete="off"
        value={draft}
        onChange={(e) => {
          setDraft(e.target.value);
          setError(null);
        }}
      />
      {error && (
        <p className="dkLmError" id={errorID} role="alert">
          {error}
        </p>
      )}
    </div>
  );

  const radio = (name: string) => (
    <button
      type="button"
      role="menuitemradio"
      aria-checked={name === current}
      tabIndex={-1}
      data-item={"layout:" + name}
      className="dkLmRadio"
      onClick={() => choose(name)}
    >
      <Check className="dkLmCheck" aria-hidden="true" />
      <span>{name}</span>
    </button>
  );

  return (
    <div className="dkLayoutMenu" ref={box}>
      <button
        ref={button}
        type="button"
        className="dkLmButton"
        aria-label={"Layout: " + current + (modified ? ", modified" : "")}
        aria-haspopup="menu"
        aria-expanded={open}
        aria-controls={open ? menuID : undefined}
        onClick={() => (open ? close(true) : show(checkedOrFirst))}
        onKeyDown={onButtonKey}
      >
        <span className="dkLmName">Layout: {current}</span>
        {modified && (
          <span className="dkLmDot" aria-hidden="true">
            •
          </span>
        )}
        <ChevronDown aria-hidden="true" />
      </button>
      {open && (
        <div
          ref={menu}
          id={menuID}
          className="dkLmMenu"
          role="menu"
          aria-label="Layouts"
          tabIndex={-1}
          onKeyDown={onMenuKey}
          onBlur={(e) => {
            const to = e.relatedTarget as Node | null;
            if (to && !box.current?.contains(to)) close(false);
          }}
        >
          {presetNames.map((name) => (
            <div className="dkLmRow" role="none" key={name}>
              {radio(name)}
            </div>
          ))}
          {store.saved.map(({ name }) =>
            editing?.kind === "rename" && editing.from === name ? (
              <div className="dkLmRow" role="none" key={name}>
                {editor("New name for " + name)}
              </div>
            ) : (
              <div className="dkLmRow" role="none" key={name}>
                {radio(name)}
                <button
                  type="button"
                  role="menuitem"
                  tabIndex={-1}
                  className="dkLmIcon"
                  data-item={"rename:" + name}
                  aria-label={"Rename " + name}
                  title="Rename"
                  onClick={() => startEdit({ kind: "rename", from: name })}
                >
                  <Pencil aria-hidden="true" />
                </button>
                <button
                  type="button"
                  role="menuitem"
                  tabIndex={-1}
                  className="dkLmIcon dkLmDanger"
                  data-item={"delete:" + name}
                  aria-label={"Delete " + name}
                  title="Delete"
                  onClick={() => {
                    dispatch({ type: "delete", name });
                    setEditing(null);
                    setFocusNext({ at: checkedOrFirst });
                  }}
                >
                  <Trash2 aria-hidden="true" />
                </button>
              </div>
            ),
          )}
          <hr role="separator" />
          {editing?.kind === "save" ? (
            editor("Layout name")
          ) : (
            <button
              type="button"
              role="menuitem"
              tabIndex={-1}
              data-item="save"
              onClick={() => startEdit({ kind: "save" })}
            >
              <Plus aria-hidden="true" />
              Save layout as…
            </button>
          )}
          <button
            type="button"
            role="menuitem"
            tabIndex={-1}
            data-item="reset"
            onClick={() => {
              dispatch({ type: "reset" });
              close(true);
            }}
          >
            <RotateCcw aria-hidden="true" />
            Reset current layout
          </button>
        </div>
      )}
    </div>
  );
}
