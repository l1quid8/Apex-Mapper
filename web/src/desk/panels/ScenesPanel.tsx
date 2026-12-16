// Scenes dock panel: the scene cue list that used to be the phone "Scene cues"
// popup in Show.tsx, laid out for a dock (200–560px wide, 92–720px tall).
import { useEffect, useRef, useState } from "react";
import {
  Check,
  ChevronDown,
  ChevronRight,
  Copy,
  Info,
  ListPlus,
  Pencil,
  Play,
  Plus,
  Trash2,
} from "lucide-react";
import type { Scene } from "../../document";
import type { Studio } from "../../store";
import { fork, total, uid } from "../../timeline";
import "./panels-b.css";

/** Same palette and order as the phone cue list in Show.tsx. */
export const sceneColors = [
  ["Violet", "#8B5CF6"],
  ["Green", "#34D399"],
  ["Sky", "#38BDF8"],
  ["Amber", "#F59E0B"],
  ["Rose", "#F43F5E"],
  ["Lavender", "#A78BFA"],
  ["Teal", "#2DD4BF"],
  ["Pink", "#FB7185"],
] as const;

const plural = (n: number, one: string, many: string) =>
  n + " " + (n === 1 ? one : many);

/** Why a scene cannot be deleted, or null when it can. */
export function deleteBlock(
  scene: Scene,
  scenes: Scene[],
  clipCount: number,
): string | null {
  if (scenes.length === 1)
    return (
      "“" + scene.name + "” is the only scene. A project keeps at least one."
    );
  if (clipCount)
    return (
      "“" +
      scene.name +
      "” is used by " +
      plural(clipCount, "clip", "clips") +
      " on the timeline. Remove " +
      (clipCount === 1 ? "it" : "them") +
      " from the timeline to delete the scene."
    );
  return null;
}

export function ScenesPanel({ app }: { app: Studio }) {
  const p = app.doc.play,
    show = p.show,
    { scenes, clips } = show;
  const [help, setHelp] = useState(false),
    [renaming, setRenaming] = useState(""),
    [reason, setReason] = useState(""),
    root = useRef<HTMLDivElement>(null),
    focusNext = useRef(""),
    // The scene whose rename is still open; blur after Enter/Escape is ignored.
    renameOpen = useRef("");

  // After rename or delete, put focus back on a control that still exists.
  useEffect(() => {
    const target = focusNext.current;
    if (!target) return;
    focusNext.current = "";
    root.current?.querySelector<HTMLElement>(target)?.focus();
  });

  // Scene list edits are timeline edits, exactly like the phone cue list.
  const edit = (label: string, fn: () => void) =>
    app.edit(
      label,
      () => {
        app.isPlaying = false;
        fn();
        app.playheadTicks = Math.min(
          app.playheadTicks,
          total(app.doc.play.show.clips),
        );
      },
      true,
    );
  function cue(s: Scene) {
    p.slots = structuredClone(s.slots);
    p.activeSlotIndex = s.activeSlotIndex;
    show.activeSceneID = s.id;
  }
  function recall(s: Scene) {
    edit("Recall " + s.name, () => cue(s));
    // Show the recalled bank, not the clip under the playhead.
    app.editingReturnTicks = null;
    app.isTimelinePreviewActive = false;
    app.refresh();
  }
  function append(s: Scene) {
    const start = total(clips);
    edit("Add clip", () =>
      clips.push({
        id: uid(),
        sceneID: s.id,
        sourceStartTicks: 0,
        durationTicks: 1800,
        apexParamLanes: [],
      }),
    );
    app.switchMode("Show");
    // seek recalls the scene under the new clip in the same step.
    app.seek(start);
  }
  function capture() {
    const current = app.current().play;
    const s: Scene = {
      id: uid(),
      name: "Scene " + (scenes.length + 1),
      color: sceneColors[scenes.length % 8][1],
      slots: current.slots.map((v) => ({
        ...structuredClone(v),
        slotID: uid(),
      })),
      activeSlotIndex: current.activeSlotIndex,
    };
    edit("Capture scene", () => scenes.push(s));
    app.toast("Captured " + s.name);
  }
  function startRename(s: Scene) {
    renameOpen.current = s.id;
    setRenaming(s.id);
  }
  function commitRename(s: Scene, value: string | null) {
    if (renameOpen.current !== s.id) return;
    renameOpen.current = "";
    const name = value?.trim();
    setRenaming("");
    focusNext.current = `[data-scene-id="${s.id}"] .dkScenesRename`;
    if (name && name !== s.name) edit("Rename scene", () => (s.name = name));
    else app.refresh();
  }
  function remove(s: Scene, i: number) {
    const block = deleteBlock(
      s,
      scenes,
      clips.filter((c) => c.sceneID === s.id).length,
    );
    if (block) {
      setReason(reason === s.id ? "" : s.id);
      return;
    }
    const next = scenes[i + 1] ?? scenes[i - 1];
    focusNext.current = `[data-scene-id="${next.id}"] .dkScenesRecall`;
    setReason("");
    edit("Delete scene", () => {
      scenes.splice(i, 1);
      if (show.activeSceneID === s.id) cue(scenes[0]);
    });
  }

  return (
    <div className="dkScenes" ref={root}>
      <div className="dkScenesBar">
        <button className="dkScenesCapture" onClick={capture}>
          <Plus />
          Capture scene
        </button>
        <button
          className="dkScenesAbout"
          aria-expanded={help}
          aria-controls="dk-scenes-help"
          onClick={() => setHelp(!help)}
        >
          <Info />
          About scenes
          {help ? <ChevronDown /> : <ChevronRight />}
        </button>
      </div>
      {help && (
        <p className="dkScenesHelp" id="dk-scenes-help">
          Scenes remember visual slots. Surfaces are shared across all scenes.
          Repeated clips reference the same scene until you make one unique.
        </p>
      )}
      <ul className="dkScenesList" aria-label="Scene cues">
        {scenes.map((s, i) => {
          const count = clips.filter((c) => c.sceneID === s.id).length,
            active = s.id === show.activeSceneID,
            block = deleteBlock(s, scenes, count),
            reasonID = "dk-scene-reason-" + s.id;
          return (
            <li
              key={s.id}
              className={"dkScenesItem" + (active ? " on" : "")}
              data-scene-id={s.id}
              style={{ borderLeftColor: s.color }}
            >
              <div className="dkScenesHead">
                <canvas
                  className="dkScenesThumb"
                  data-scene={s.id}
                  aria-hidden="true"
                />
                <div className="dkScenesName">
                  {renaming === s.id ? (
                    <input
                      aria-label="Scene name"
                      defaultValue={s.name}
                      autoFocus
                      onFocus={(e) => e.currentTarget.select()}
                      onKeyDown={(e) => {
                        // preventDefault: focus moves to the Rename button
                        // during keydown, which must not then activate it.
                        if (e.key === "Enter") {
                          e.preventDefault();
                          commitRename(s, e.currentTarget.value);
                        } else if (e.key === "Escape") {
                          e.preventDefault();
                          e.stopPropagation();
                          commitRename(s, null);
                        }
                      }}
                      onBlur={(e) => commitRename(s, e.currentTarget.value)}
                    />
                  ) : (
                    <strong title={s.name}>{s.name}</strong>
                  )}
                  <small>
                    {plural(s.slots.length, "visual", "visuals")} ·{" "}
                    {count ? "×" + count : "not on timeline"}
                  </small>
                </div>
                <button
                  className="dkScenesRecall"
                  aria-label={"Recall " + s.name}
                  aria-pressed={active}
                  title="Recall"
                  onClick={() => recall(s)}
                >
                  {active ? <Check /> : <Play />}
                  <span>Recall</span>
                </button>
              </div>
              <div className="dkScenesTools">
                <button
                  className="dkScenesAdd"
                  aria-label={"Add " + s.name + " to timeline"}
                  title="Add to timeline"
                  onClick={() => append(s)}
                >
                  <ListPlus />
                  <span>Add to timeline</span>
                </button>
                <button
                  className="dkScenesRename"
                  aria-label={"Rename " + s.name}
                  title="Rename"
                  onClick={() => startRename(s)}
                >
                  <Pencil />
                </button>
                <button
                  aria-label={"Duplicate " + s.name}
                  title="Duplicate"
                  onClick={() =>
                    edit("Duplicate scene", () =>
                      scenes.splice(i + 1, 0, fork(s)),
                    )
                  }
                >
                  <Copy />
                </button>
                <button
                  className="dkScenesDelete"
                  aria-label={"Delete " + s.name}
                  title={block ?? "Delete"}
                  aria-disabled={block ? true : undefined}
                  aria-describedby={reason === s.id ? reasonID : undefined}
                  onClick={() => remove(s, i)}
                >
                  <Trash2 />
                </button>
              </div>
              <div
                className="dkScenesSwatches"
                role="group"
                aria-label={"Colour of " + s.name}
              >
                {sceneColors.map(([label, c]) => (
                  <button
                    key={c}
                    aria-label={label}
                    title={label}
                    aria-pressed={s.color === c}
                    onClick={() => edit("Scene color", () => (s.color = c))}
                  >
                    <i style={{ background: c }} />
                  </button>
                ))}
              </div>
              {reason === s.id && block && (
                <p className="dkScenesReason" id={reasonID} role="status">
                  {block}
                </p>
              )}
            </li>
          );
        })}
      </ul>
    </div>
  );
}
