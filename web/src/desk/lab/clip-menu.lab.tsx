// Bench for the clip context menu: three clips over two scenes, each opening
// the real clip actions on right-click, Shift+F10 or the menu key.
import { useState, type KeyboardEvent } from "react";
import type { Studio } from "../../store";
import { fork, laneFor } from "../../timeline";
import { ContextMenu } from "../ContextMenu";
import { clipActions } from "../timeline/clipActions";

function seed(app: Studio) {
  const show = app.doc.play.show;
  if (show.clips.some((c) => c.id === "A")) return;
  const one = show.scenes[0];
  const two = fork(one);
  two.name = "Scene 2";
  show.scenes = [one, two];
  show.clips = [
    ["A", one.id, 1800],
    ["B", two.id, 1200],
    ["C", one.id, 600],
  ].map(([id, sceneID, durationTicks]) => ({
    id: id as string,
    sceneID: sceneID as string,
    durationTicks: durationTicks as number,
    sourceStartTicks: 0,
    apexParamLanes: [],
  }));
  show.clips[0].apexParamLanes.push(laneFor(one.slots[0], "opacity"));
  app.playheadTicks = 0;
  app.undoStack = [];
  app.redoStack = [];
}

type Open = { clipID: string; x: number; y: number };

export default function ClipMenuLab({ app }: { app: Studio }) {
  useState(() => seed(app));
  const [menu, setMenu] = useState<Open | null>(null);
  const clips = app.doc.play.show.clips;
  const onKey = (clipID: string) => (e: KeyboardEvent<HTMLButtonElement>) => {
    if (e.key === "ContextMenu" || (e.key === "F10" && e.shiftKey)) {
      e.preventDefault();
      const r = e.currentTarget.getBoundingClientRect();
      setMenu({ clipID, x: r.left, y: r.bottom });
    }
  };
  return (
    <section style={{ padding: 16, display: "grid", gap: 12 }}>
      <p>
        Playhead <span data-testid="playhead">{app.playheadTicks}</span> · Mode{" "}
        {app.mode} · Undo{" "}
        <span data-testid="undo-count">{app.undoStack.length}</span>
      </p>
      <div style={{ display: "flex", gap: 8 }}>
        <button
          onClick={() => {
            app.playheadTicks = 900;
            app.refresh();
          }}
        >
          Playhead to 1.5s
        </button>
        <button onClick={app.undo}>Undo</button>
      </div>
      <p>
        Order{" "}
        <span data-testid="clip-order">{clips.map((c) => c.id).join(" ")}</span>{" "}
        · Clips <span data-testid="clip-count">{clips.length}</span>
      </p>
      <div
        data-testid="scroller"
        style={{
          height: 80,
          overflow: "auto",
          border: "1px solid var(--line)",
        }}
      >
        <div style={{ display: "flex", gap: 8, padding: 8, height: 200 }}>
          {clips.map((c) => (
            <button
              key={c.id}
              aria-label={"Clip " + c.id}
              style={{ height: 40 }}
              onContextMenu={(e) => {
                e.preventDefault();
                setMenu({ clipID: c.id, x: e.clientX, y: e.clientY });
              }}
              onKeyDown={onKey(c.id)}
            >
              {c.id} · {c.durationTicks / 600}s
            </button>
          ))}
        </div>
      </div>
      <div
        data-testid="corner"
        style={{
          position: "fixed",
          right: 0,
          bottom: 0,
          width: 24,
          height: 24,
          background: "var(--line)",
        }}
        onContextMenu={(e) => {
          e.preventDefault();
          if (clips[0])
            setMenu({ clipID: clips[0].id, x: e.clientX, y: e.clientY });
        }}
      />
      {menu && (
        <ContextMenu
          key={menu.clipID + menu.x + "," + menu.y}
          items={clipActions(app, menu.clipID)}
          x={menu.x}
          y={menu.y}
          label="Clip actions"
          onClose={() => setMenu(null)}
        />
      )}
    </section>
  );
}
