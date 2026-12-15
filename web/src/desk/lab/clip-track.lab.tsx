// Bench for the clip track: three clips of three different scenes on a
// 100 px/s axis, the playhead parked inside the second clip, and readouts the
// browser tests assert on.
import { useState } from "react";
import type { Scene } from "../../document";
import type { Studio } from "../../store";
import { uid } from "../../timeline";
import { ClipTrack } from "../timeline/ClipTrack";
import type { TimeScale } from "../contracts";

const prepared = new WeakSet<Studio>();
function prepare(app: Studio) {
  if (prepared.has(app)) return;
  prepared.add(app);
  // Start from a clean starter even if a recovered document was loaded, and
  // keep the store from re-rendering the bench while it is still rendering.
  app.doc = app.starter();
  const show = app.doc.play.show,
    refresh = app.refresh;
  app.refresh = () => {};
  app.edit(
    "Lab clips",
    () => {
      const first = show.scenes[0];
      const extra = (name: string, color: string): Scene => ({
        ...structuredClone(first),
        id: uid(),
        name,
        color,
      });
      show.scenes.push(
        extra("Scene 2", "#34D399"),
        extra("Scene 3", "#38BDF8"),
      );
      show.clips = show.scenes.map((s, i) => ({
        id: uid(),
        sceneID: s.id,
        durationTicks: [1800, 1200, 2400][i],
        sourceStartTicks: 0,
        apexParamLanes: [],
      }));
      show.activeSceneID = show.scenes[1].id;
    },
    true,
  );
  app.refresh = refresh;
  app.playheadTicks = 2100;
  app.undoStack = [];
  app.redoStack = [];
}

export default function ClipTrackLab({ app }: { app: Studio }) {
  prepare(app);
  const [scale] = useState<TimeScale>({ pxPerSecond: 100 });
  const [selectedID, setSelectedID] = useState<string | null>(null);
  const [menu, setMenu] = useState("none");
  const show = app.doc.play.show;
  const name = (id: string | null) => {
    const c = show.clips.find((c) => c.id === id);
    return c
      ? (show.scenes.find((s) => s.id === c.sceneID)?.name ?? "?") +
          " #" +
          (show.clips.indexOf(c) + 1)
      : "none";
  };
  return (
    <div style={{ padding: 16, display: "grid", gap: 12 }}>
      <p style={{ display: "flex", gap: 16, margin: 0 }}>
        <span>
          Playhead{" "}
          <output aria-label="Playhead ticks">{app.playheadTicks}</output>
        </span>
        <span>
          Selected{" "}
          <output aria-label="Selected clip">{name(selectedID)}</output>
        </span>
        <span>
          Menu <output aria-label="Last menu">{menu}</output>
        </span>
        <span>
          Undo steps{" "}
          <output aria-label="Undo steps">{app.undoStack.length}</output>
        </span>
      </p>
      <output aria-label="Clip order">
        {show.clips
          .map(
            (c) =>
              (show.scenes.find((s) => s.id === c.sceneID)?.name ?? "?") +
              ":" +
              c.durationTicks +
              ":" +
              c.sourceStartTicks,
          )
          .join(" | ")}
      </output>
      <div
        data-testid="lab-scroll"
        style={{ overflowX: "auto", position: "relative", width: 1200 }}
      >
        <ClipTrack
          app={app}
          scale={scale}
          selectedID={selectedID}
          onSelect={setSelectedID}
          onMenu={(id, x, y) =>
            setMenu(name(id) + " at " + Math.round(x) + "," + Math.round(y))
          }
        />
      </div>
    </div>
  );
}
