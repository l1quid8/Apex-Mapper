// Output bar bench: the bar on top, the shared paywall (banner and sheet)
// as the desktop shell renders it, and an empty area for outside clicks.
import { useRef } from "react";
import type { Studio } from "../../store";
import { OutputBar } from "../OutputBar";
import { Paywall } from "../../PaywallSheet";

export default function OutputBarLab({ app }: { app: Studio }) {
  const screen = useRef<HTMLCanvasElement>(null);
  return (
    <>
      <OutputBar app={app} screen={screen} />
      <div
        data-testid="output-bar-outside"
        style={{ flex: 1, display: "grid", placeItems: "center" }}
      >
        <code>Preview area</code>
      </div>
      <Paywall app={app} />
      <footer className="dtStatus">
        <code id="dt-fps">60 FPS</code>
      </footer>
    </>
  );
}
