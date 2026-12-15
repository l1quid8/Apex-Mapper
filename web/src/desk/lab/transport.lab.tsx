// Bench for the transport and the duration field on a one-clip show.
import { useEffect } from "react";
import type { Studio } from "../../store";
import { uid } from "../../timeline";
import { Transport } from "../Transport";
import { DurationField } from "../timeline/DurationField";

export default function TransportLab({ app }: { app: Studio }) {
  const show = app.doc.play.show;
  useEffect(() => {
    if (show.clips.length) return;
    app.edit(
      "Add clip",
      () =>
        show.clips.push({
          id: uid(),
          sceneID: show.activeSceneID,
          sourceStartTicks: 0,
          durationTicks: 1800,
          apexParamLanes: [],
        }),
      true,
    );
  }, [app, show]);
  const clip = show.clips[0];
  return (
    <div
      style={{ display: "grid", gap: 16, padding: 24, justifyItems: "start" }}
    >
      <Transport app={app} />
      {clip && (
        <DurationField
          label="Clip duration"
          ticks={clip.durationTicks}
          onCommit={(ticks) =>
            app.edit("Clip duration", () => (clip.durationTicks = ticks), true)
          }
        />
      )}
    </div>
  );
}
