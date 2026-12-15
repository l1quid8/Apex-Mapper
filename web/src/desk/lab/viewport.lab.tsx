// Bench for the timeline viewport: a 60-second ruler strip driven by
// useViewport, the ZoomBar, a playhead you can type and a Playing switch.
import { useRef, useState } from "react";
import { ticksToPx, TICKS } from "../contracts";
import { useViewport } from "../timeline/viewport";
import { ZoomBar } from "../timeline/ZoomBar";

const SECONDS = 60;
const END = SECONDS * TICKS;

export default function ViewportLab() {
  const ref = useRef<HTMLDivElement>(null);
  const [seconds, setSeconds] = useState(0);
  const [playing, setPlaying] = useState(false);
  const [left, setLeft] = useState(0);
  const playhead = Math.round(seconds * TICKS);
  const { scale, setScale, fit } = useViewport(ref, END, playhead, playing);

  return (
    <section style={{ padding: 16, display: "grid", gap: 12 }}>
      <div style={{ display: "flex", gap: 16, alignItems: "center" }}>
        <ZoomBar scale={scale} onScale={setScale} onFit={fit} />
        <label>
          Playhead seconds{" "}
          <input
            type="number"
            min={0}
            max={SECONDS}
            step={0.1}
            value={seconds}
            onChange={(e) => setSeconds(Number(e.target.value) || 0)}
          />
        </label>
        <label>
          <input
            type="checkbox"
            checked={playing}
            onChange={(e) => setPlaying(e.target.checked)}
          />{" "}
          Playing
        </label>
        <code>
          <span data-testid="pps">{scale.pxPerSecond}</span> px/s · scroll{" "}
          <span data-testid="scroll-left">{left}</span>
        </code>
      </div>
      <div
        ref={ref}
        data-testid="viewport-strip"
        tabIndex={0}
        aria-label="Timeline"
        onScroll={(e) => setLeft(Math.round(e.currentTarget.scrollLeft))}
        style={{
          width: 900,
          height: 96,
          overflowX: "auto",
          overflowY: "hidden",
          border: "1px solid var(--line)",
        }}
      >
        <div
          style={{
            position: "relative",
            height: "100%",
            width: ticksToPx(END, scale) + 240,
          }}
        >
          {Array.from({ length: SECONDS + 1 }, (_, s) => (
            <span
              key={s}
              data-second={s}
              style={{
                position: "absolute",
                left: ticksToPx(s * TICKS, scale),
                top: 0,
                width: 1,
                height: s % 5 ? 12 : 24,
                background: "var(--line)",
              }}
            >
              {s % 5 === 0 && (
                <code style={{ position: "absolute", left: 3, top: 2 }}>
                  {s}
                </code>
              )}
            </span>
          ))}
          <span
            data-testid="lab-playhead"
            style={{
              position: "absolute",
              left: ticksToPx(playhead, scale),
              top: 0,
              bottom: 0,
              width: 1,
              background: "var(--volt)",
            }}
          />
        </div>
      </div>
    </section>
  );
}
