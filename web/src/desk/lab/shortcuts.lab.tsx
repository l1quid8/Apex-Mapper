// Shortcuts bench: every command logs what fired, beside the fields and
// controls that must keep their own keys (text, select, rename, menu, button,
// slider) and a stand-in for the Stage arrow nudge that claims arrows by skip.
import { useEffect, useState } from "react";
import type { Studio } from "../../store";
import {
  bindings,
  ShortcutSheet,
  useShortcuts,
  type Command,
} from "../shortcuts";

export default function ShortcutsLab({ app }: { app: Studio }) {
  const [fired, setFired] = useState<string[]>([]);
  const [enabled, setEnabled] = useState(true);
  const [nudging, setNudging] = useState(false);
  const [opacity, setOpacity] = useState(50);
  const log = (entry: string) => setFired((list) => [...list, entry]);

  const handlers: Partial<Record<Command, () => void>> = {};
  for (const b of bindings) handlers[b.command] = () => log(b.command);
  const arrow = (e: KeyboardEvent) => /^Arrow(Left|Right|Up|Down)$/.test(e.key);
  useShortcuts(handlers, enabled, (e) => nudging && arrow(e));

  // Like main.tsx with a surface selected on the Stage: arrows nudge it.
  // It deliberately does not preventDefault, so only `skip` keeps the
  // shortcut layer off the arrows.
  useEffect(() => {
    if (!nudging) return;
    const key = (e: KeyboardEvent) => {
      if (arrow(e)) log("nudge");
    };
    window.addEventListener("keydown", key);
    return () => window.removeEventListener("keydown", key);
  }, [nudging]);

  return (
    <section aria-labelledby="shortcuts-lab-title" style={{ padding: 16 }}>
      <h1 id="shortcuts-lab-title">Shortcuts</h1>
      <p>Project: {app.doc.name}</p>
      <p>
        <button aria-pressed={enabled} onClick={() => setEnabled((v) => !v)}>
          Shortcuts enabled
        </button>{" "}
        <button aria-pressed={nudging} onClick={() => setNudging((v) => !v)}>
          Stage nudge
        </button>{" "}
        <button onClick={() => log("clicked")}>Press me</button>
      </p>
      <p>
        <label>
          Clip name <input type="text" defaultValue="" />
        </label>{" "}
        <label>
          Blend{" "}
          <select defaultValue="normal">
            <option value="normal">Normal</option>
            <option value="add">Add</option>
            <option value="screen">Screen</option>
          </select>
        </label>{" "}
        <label>
          Opacity{" "}
          <input
            type="range"
            min={0}
            max={100}
            step={1}
            value={opacity}
            onChange={(e) => setOpacity(Number(e.currentTarget.value))}
          />
        </label>
      </p>
      <div role="menu" aria-label="Scene">
        <button role="menuitem">Rename</button>
        <input type="text" aria-label="Rename scene" defaultValue="" />
      </div>
      <h2>Fired</h2>
      <ol aria-label="Fired commands">
        {fired.map((entry, i) => (
          <li key={i}>{entry}</li>
        ))}
      </ol>
      <ShortcutSheet />
    </section>
  );
}
