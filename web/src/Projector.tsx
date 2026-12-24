import { useEffect, useRef, useState } from "react";
import type { Studio } from "./store";
import type { SaveResult } from "./exportDoc";
import { setOutputWindow } from "./frames";

type Display = { name: string; label: string; width: number; height: number };
declare global {
  interface Window {
    mapperDisplays?: {
      list(): Promise<Display[]>;
      onClosed(fn: () => void): () => void;
      subscribe(fn: () => void): () => void;
      save?(name: string, text: string): Promise<SaveResult>;
    };
  }
}
const preview = {
  name: "mapper-preview",
  label: "Window preview",
  width: 1920,
  height: 1080,
};

export function Projector({
  app,
  screen,
}: {
  app: Studio;
  screen: { current: HTMLCanvasElement | null };
}) {
  const [targets, setTargets] = useState([preview]);
  const [name, select] = useState(preview.name);
  const child = useRef<Window | null>(null);
  const [live, setLive] = useState(false);

  function stop() {
    screen.current = null;
    child.current?.close();
  }

  // Keep Start disabled until the host has released the window.
  function closed() {
    child.current = null;
    setOutputWindow(null);
    screen.current = null;
    app.connected = false;
    app.fullPixels = false;
    app.layout();
    app.refresh();
    setLive(false);
  }

  useEffect(() => {
    const bridge = window.mapperDisplays;
    if (!bridge) return;
    app.connected = false;
    app.refresh();
    async function update() {
      const displays = await bridge!.list();
      setTargets([preview, ...displays]);
      select((value) =>
        displays.some((d) => d.name === value) ? value : preview.name,
      );
    }
    void update();
    const unsubscribe = bridge.subscribe(update);
    const unsubscribeClose = bridge.onClosed(closed);
    window.addEventListener("beforeunload", stop);
    return () => {
      unsubscribe();
      unsubscribeClose();
      window.removeEventListener("beforeunload", stop);
      stop();
    };
  }, []);

  function start() {
    const display = targets.find((d) => d.name === name);
    if (!display) return;
    const win = window.open("about:blank", name);
    if (!win || win.closed)
      return app.toast("Output unavailable. Check your display.");
    child.current = win;
    win.addEventListener(
      "pagehide",
      () => {
        if (child.current !== win) return;
        screen.current = null;
        setOutputWindow(null);
      },
      { once: true },
    );
    const doc = win.document;
    doc.title = "Apex Mapper Output";
    doc.body.style.cssText =
      "margin:0;background:black;overflow:hidden;cursor:none";
    const canvas = doc.createElement("canvas");
    canvas.style.cssText =
      "display:block;width:100vw;height:100vh;object-fit:contain";
    doc.body.append(canvas);
    screen.current = canvas;
    setOutputWindow(win);
    app.resolution = [display.width, display.height];
    app.fullPixels = true;
    app.connected = true;
    app.layout();
    app.refresh();
    setLive(true);
  }
  if (!window.mapperDisplays) return null;
  return (
    <>
      <select
        aria-label="Output display"
        disabled={live}
        value={name}
        onChange={(e) => select(e.target.value)}
        style={{ maxWidth: "16em" }}
      >
        {targets.map((d) => (
          <option key={d.name} value={d.name}>
            {d.label} · {d.width}×{d.height}
          </option>
        ))}
      </select>
      <button className={live ? "live" : ""} onClick={live ? stop : start}>
        {live ? "Stop output" : "Start output"}
      </button>
    </>
  );
}
