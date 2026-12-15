// A clip-duration text field. Shows seconds to two decimals; accepts any
// syntax parseDuration reads (`3`, `3.5s`, `1:02.5`, `90f`).
import { useState, type KeyboardEvent } from "react";
import { TICKS } from "../contracts";
import { FRAME, parseDuration } from "../timecode";
import "../transport.css";

export type DurationFieldProps = {
  ticks: number;
  /** Shortest duration in ticks; shorter entries clamp up to it. */
  min?: number;
  onCommit: (ticks: number) => void;
  /** Accessible name. */
  label?: string;
};

export function DurationField({
  ticks,
  min = 60,
  onCommit,
  label = "Duration",
}: DurationFieldProps) {
  // null while not editing: the field mirrors `ticks`, so undo shows through.
  const [draft, setDraft] = useState<string | null>(null);
  const shown = (ticks / TICKS).toFixed(2);
  const invalid = draft !== null && parseDuration(draft) === null;

  function commit(next: number | null) {
    setDraft(null);
    if (next === null) return;
    const clamped = Math.max(min, Math.round(next));
    if (clamped !== ticks) onCommit(clamped);
  }

  function onKeyDown(e: KeyboardEvent<HTMLInputElement>) {
    if (e.key === "Enter") {
      e.preventDefault();
      commit(draft === null ? null : parseDuration(draft));
    } else if (e.key === "Escape") {
      e.preventDefault();
      e.stopPropagation();
      setDraft(null);
    } else if (e.key === "ArrowUp" || e.key === "ArrowDown") {
      e.preventDefault();
      const base = (draft !== null && parseDuration(draft)) || ticks;
      const step =
        (e.shiftKey ? TICKS : FRAME) * (e.key === "ArrowUp" ? 1 : -1);
      commit(base + step);
    }
  }

  return (
    <label className="dkDuration">
      <input
        type="text"
        inputMode="decimal"
        spellCheck={false}
        autoComplete="off"
        aria-label={label}
        aria-invalid={invalid}
        value={draft ?? shown}
        onChange={(e) => setDraft(e.target.value)}
        onFocus={(e) => e.target.select()}
        onBlur={() => commit(draft === null ? null : parseDuration(draft))}
        onKeyDown={onKeyDown}
      />
      <span aria-hidden>s</span>
    </label>
  );
}
