import { useEffect, useRef } from "react";
import {
  ChevronRight,
  Crop as CropIcon,
  Grid2x2,
  Layers,
  Network,
  SlidersVertical,
  Workflow,
  X,
} from "lucide-react";
import type { Props } from "./controls";
import "./focus-more.css";

const tools = [
  {
    panel: "Tune",
    label: "Mixer",
    icon: SlidersVertical,
    note: "Adjust one value or apply a preset",
  },
  {
    panel: "Crop",
    label: "Crop",
    icon: CropIcon,
    note: "Frame the source visual",
  },
  {
    panel: "Patch",
    label: "Assign surfaces",
    icon: Network,
    note: "Choose where the visual appears",
  },
  {
    panel: "Slot",
    label: "Layers",
    icon: Layers,
    note: "Add, hide or reorder visuals",
  },
  {
    panel: "Vault",
    label: "Visuals",
    icon: Grid2x2,
    note: "Browse or import a replacement",
  },
  {
    panel: "FX",
    label: "Effects",
    icon: Workflow,
    note: "Add an effect or change its order",
  },
] as const;

export function FocusMore({ app }: Props) {
  const sheet = useRef<HTMLDivElement>(null);
  const back = useRef<HTMLElement | null>(null);

  useEffect(() => {
    back.current = document.activeElement as HTMLElement | null;
    const node = sheet.current;
    const items = () =>
      Array.from(
        node?.querySelectorAll<HTMLElement>(
          'button:not(:disabled), [href], input, select, textarea, [tabindex]:not([tabindex="-1"])',
        ) ?? [],
      );
    items()[0]?.focus();
    function key(e: KeyboardEvent) {
      if (e.key === "Escape") {
        e.preventDefault();
        e.stopPropagation();
        app.open("");
        return;
      }
      if (e.key !== "Tab") return;
      const list = items();
      if (!list.length) return;
      const first = list[0],
        last = list[list.length - 1];
      if (e.shiftKey && document.activeElement === first) {
        e.preventDefault();
        last.focus();
      } else if (!e.shiftKey && document.activeElement === last) {
        e.preventDefault();
        first.focus();
      }
    }
    document.addEventListener("keydown", key, true);
    return () => {
      document.removeEventListener("keydown", key, true);
      const prior = back.current;
      if (prior?.isConnected && prior !== document.body) prior.focus();
      else if (!app.panel)
        app.frame
          .querySelector<HTMLButtonElement>(".playingSource [aria-label=More]")
          ?.focus({ preventScroll: true });
    };
  }, [app]);

  return (
    <div
      className="focusMore"
      onClick={(e) => {
        if (e.target === e.currentTarget) app.open("");
      }}
    >
      <div
        className="focusMoreSheet"
        ref={sheet}
        role="dialog"
        aria-modal="true"
        aria-labelledby="focusMoreTitle"
        aria-describedby="focusMoreNote"
      >
        <header className="focusMoreHead">
          <div>
            <h2 id="focusMoreTitle">More tools</h2>
            <p id="focusMoreNote">{app.slot.name}</p>
          </div>
          <button
            className="focusMoreClose"
            aria-label="Close more tools"
            onClick={() => app.open("")}
          >
            <X />
          </button>
        </header>
        <div className="focusMoreList" role="list">
          {tools.map(({ panel, label, icon: Icon, note }) => (
            <div role="listitem" key={panel}>
              <button className="focusMoreRow" onClick={() => app.open(panel)}>
                <Icon aria-hidden="true" />
                <span className="focusMoreText">
                  <strong>{label}</strong>
                  <small>{note}</small>
                </span>
                <ChevronRight aria-hidden="true" className="focusMoreGo" />
              </button>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
}
