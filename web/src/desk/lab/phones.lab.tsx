// Lab for the Phones dock panel: /?desktop&lab=phones. The panel sits in a
// region sized like a dock body; ?w= and ?h= set the size in CSS px. The test
// installs a fake window.mapperRemote before load, so this bench only needs to
// frame the panel.
import { dockLimits } from "../contracts";
import { PhonesPanel } from "../panels/PhonesPanel";

export default function PhonesLab() {
  const q = new URLSearchParams(location.search),
    width = Number(q.get("w")) || dockLimits.left.initial,
    height = Number(q.get("h")) || 640;
  return (
    <div
      style={{
        display: "flex",
        alignItems: "flex-start",
        gap: 16,
        padding: 16,
        overflow: "auto",
        flex: 1,
      }}
    >
      <section
        aria-label="Phones frame"
        style={{
          width,
          height,
          flex: "none",
          overflow: "hidden",
          outline: "1px solid var(--line)",
          borderRadius: 10,
          boxSizing: "content-box",
        }}
      >
        <PhonesPanel />
      </section>
    </div>
  );
}
