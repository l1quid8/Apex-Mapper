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
    label: "Tune",
    icon: SlidersVertical,
    note: "Precision mixer, XY pads and presets for the active slot.",
  },
  {
    panel: "Crop",
    label: "Crop",
    icon: CropIcon,
    note: "Frame the source full bleed and set how it fits the surface.",
  },
  {
    panel: "Patch",
    label: "Patch",
    icon: Network,
    note: "Route this slot onto surfaces, or switch to stencil masks.",
  },
  {
    panel: "Slot",
    label: "Slot",
    icon: Layers,
    note: "Slot actions: replace the visual, duplicate, reorder, delete.",
  },
  {
    panel: "Vault",
    label: "Vault",
    icon: Grid2x2,
    note: "Browse the 49 visuals, colours, video and photo imports.",
  },
  {
    panel: "FX",
    label: "FX",
    icon: Workflow,
    note: "Signal chain of effects either side of the crop gate.",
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
      if (prior && prior.isConnected) prior.focus();
    };
  }, [app]);

  return (
    <div
      className="focusMore"
      onPointerDown={(e) => {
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
            <p id="focusMoreNote">Advanced controls for the active slot.</p>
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
