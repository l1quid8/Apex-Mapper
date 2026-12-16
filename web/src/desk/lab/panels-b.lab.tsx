// Lab for the Scenes and Surfaces dock panels: /?desktop&lab=panels-b.
// Each panel sits in a region sized like a dock body; ?w= and ?h= set the
// size in CSS px (defaults match the left dock's initial width).
import type { Studio } from "../../store";
import { dockLimits } from "../contracts";
import { ScenesPanel } from "../panels/ScenesPanel";
import { SurfacesPanel } from "../panels/SurfacesPanel";

export default function PanelsB({ app }: { app: Studio }) {
  const q = new URLSearchParams(location.search),
    width = Number(q.get("w")) || dockLimits.left.initial,
    height = Number(q.get("h")) || 640;
  const frame = {
    width,
    height,
    flex: "none",
    overflow: "hidden",
    outline: "1px solid var(--line)",
    borderRadius: 10,
    boxSizing: "content-box",
  } as const;
  return (
    <div
      style={{
        display: "flex",
        flexWrap: "wrap",
        alignItems: "flex-start",
        gap: 16,
        padding: 16,
        overflow: "auto",
        flex: 1,
      }}
    >
      <section aria-label="Scenes" style={frame}>
        <ScenesPanel app={app} />
      </section>
      <section aria-label="Surfaces" style={frame}>
        <SurfacesPanel app={app} />
      </section>
    </div>
  );
}
