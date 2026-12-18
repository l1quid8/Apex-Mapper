// Bench for the timeline audio row: header beside a one-second show at the
// initial zoom, so an imported file longer than that shows its overrun.
import { useState } from "react";
import type { Studio } from "../../store";
import { metrics, zoomLimits } from "../contracts";
import { AudioHeader, AudioRow } from "../timeline/AudioRow";
import { uid } from "../../timeline";

export default function AudioRowLab({ app }: { app: Studio }) {
  const [height, setHeight] = useState<number>(metrics.audio);
  useState(() => {
    const show = app.doc.play.show;
    show.clips = [
      {
        id: uid(),
        sceneID: show.activeSceneID,
        durationTicks: 600,
        sourceStartTicks: 0,
        apexParamLanes: [],
      },
    ];
    delete show.apexAudioTrack;
  });
  const scale = { pxPerSecond: zoomLimits.initial };
  return (
    <div style={{ padding: 16 }}>
      <div style={{ display: "flex", alignItems: "stretch" }}>
        <AudioHeader app={app} height={height} />
        <div style={{ overflowX: "auto", flex: 1 }}>
          <AudioRow
            app={app}
            scale={scale}
            height={height}
            onResize={setHeight}
          />
        </div>
      </div>
      <p role="status">{app.status}</p>
    </div>
  );
}
