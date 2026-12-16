import { Projector } from "lucide-react";
import type { Props } from "./controls";
import "./focus-header.css";
export function FocusHeader({ app }: Props) {
  return (
    <div className="modeChoice">
      <button
        type="button"
        aria-label="Project vault"
        onClick={() => app.open("Project")}
      >
        <svg viewBox="0 0 32 30" fill="none" aria-hidden="true">
          <path
            d="M2 26 16 3l14 23h-7L16 14 9 26Z"
            stroke="var(--volt-surface)"
            strokeWidth="2.5"
            strokeLinejoin="round"
          />
          <path d="m12 27 4-7 4 7" stroke="var(--cyan-surface)" strokeWidth="2.5" />
        </svg>
      </button>
      <div role="group" aria-label="Workspace">
        {(["Stage", "Deck", "Show"] as const).map((mode, index) => (
          <button
            key={mode}
            aria-pressed={mode === app.mode}
            onClick={() => {
              if (app.mode !== mode) app.switchMode(mode);
            }}
          >
            {["Map", "Play", "Show"][index]}
          </button>
        ))}
      </div>
      <button
        title={
          app.connected
            ? "Simulated output connected"
            : "Simulated output offline"
        }
        aria-label="Projector output"
        onClick={() => app.open("Rig")}
      >
        <Projector />
        <i className={app.connected ? "connected" : ""} />
      </button>
    </div>
  );
}
