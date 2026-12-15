// Ruler bench: the real show's length and playhead on a zoomable axis, with
// the Playhead line dropped across a stand-in track below.
import { useState } from "react";
import type { Studio } from "../../store";
import { total } from "../../timeline";
import { TICKS, metrics, zoomLimits, type TimeScale } from "../contracts";
import { Playhead, Ruler } from "../timeline/Ruler";

export default function RulerLab({ app }: { app: Studio }) {
  const [scale, setScale] = useState<TimeScale>({
    pxPerSecond: zoomLimits.initial,
  });
  // An empty show still gets a 20-second axis so the bench has room to scrub.
  const endTicks = total(app.doc.play.show.clips) || 20 * TICKS;
  const height = metrics.ruler + metrics.clip;
  return (
    <section style={{ padding: 16, display: "grid", gap: 12 }}>
      <label>
        Zoom{" "}
        <input
          type="range"
          aria-label="Lab zoom"
          min={zoomLimits.min}
          max={zoomLimits.max}
          value={scale.pxPerSecond}
          onChange={(e) => setScale({ pxPerSecond: +e.target.value })}
        />{" "}
        <output data-testid="lab-scale">{scale.pxPerSecond}</output> px/s · end{" "}
        <output data-testid="lab-end">{endTicks}</output> · playhead{" "}
        <output data-testid="lab-playhead">{app.playheadTicks}</output>
      </label>
      <div
        data-testid="lab-scroller"
        style={{ overflowX: "auto", border: "1px solid var(--line)" }}
      >
        <div style={{ position: "relative", width: "max-content" }}>
          <Ruler
            scale={scale}
            endTicks={endTicks}
            playheadTicks={app.playheadTicks}
            onSeek={(ticks) => {
              app.playheadTicks = ticks;
              app.refresh();
            }}
          />
          <div style={{ height: metrics.clip, background: "#0d131c" }} />
          <Playhead
            scale={scale}
            playheadTicks={app.playheadTicks}
            height={height}
          />
        </div>
      </div>
    </section>
  );
}
