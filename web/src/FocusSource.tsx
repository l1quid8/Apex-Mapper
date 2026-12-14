import { useRef } from "react";
import {
  ChevronDown,
  Ellipsis,
  Layers,
  EyeOff,
  AudioWaveform,
} from "lucide-react";
import type { Props } from "./controls";
import { position } from "./controls";
import { library } from "./library";
import "./focus-source.css";
export function FocusSource({ app }: Props) {
  const p = app.doc.play,
    slot = app.slot,
    index = p.activeSlotIndex;
  const start = useRef({ x: 0, y: 0 }),
    skip = useRef(false);
  const name =
    library.find((v) => v.name === slot.input.name)?.title ?? slot.name;
  return (
    <div className="playingSource">
      <button
        className="pickVisual"
        title="Replace visual"
        aria-label={"Replace visual, " + name}
        onPointerDown={(e) => {
          if (!e.isPrimary) return;
          skip.current = false;
          start.current = position(e, app.frame);
          e.currentTarget.setPointerCapture(e.pointerId);
        }}
        onPointerUp={(e) => {
          if (!e.isPrimary || !e.currentTarget.hasPointerCapture(e.pointerId))
            return;
          const pt = position(e, app.frame),
            dx = pt.x - start.current.x;
          if (Math.abs(dx) > 25 && Math.abs(pt.y - start.current.y) < 30) {
            skip.current = true;
            if (p.slots.length === 1) app.toast("Tap Layers to add a visual");
            else
              app.edit(
                "Select slot",
                () =>
                  (p.activeSlotIndex =
                    (index + (dx < 0 ? 1 : -1) + p.slots.length) %
                    p.slots.length),
              );
          }
        }}
        onClick={(e) => {
          if (!e.detail || !skip.current) app.open("Vault");
        }}
      >
        <canvas data-slot={slot.slotID} />
        {!slot.isVisible && <EyeOff />}
        <span>{name}</span>
        <ChevronDown />
      </button>
      <button
        aria-label="Layers"
        title="Visual slots"
        onClick={() => app.open("Slot")}
      >
        <Layers />
        {index + 1}/{p.slots.length}
      </button>
      <button aria-label="FX" title="Effects" onClick={() => app.open("FX")}>
        <AudioWaveform />
        FX{slot.fxStack.length > 0 && <i>{slot.fxStack.length}</i>}
      </button>
      <button aria-label="More" onClick={() => app.open("FocusMore")}>
        <Ellipsis />
      </button>
    </div>
  );
}
