// Clip actions for the desktop timeline's right-click menu and shortcut layer.
// Each one is a single timeline undo step and matches the selected-clip
// buttons of the phone timeline in Show.tsx.
import type { Clip } from "../../document";
import type { Studio } from "../../store";
import { fork, lanesOf, split, total, uid } from "../../timeline";
import type { MenuItem } from "../contracts";

/** Shortest piece a split may leave on either side, in ticks. */
const MIN_PIECE = 60;

function find(app: Studio, clipID: string) {
  const show = app.doc.play.show,
    index = show.clips.findIndex((c) => c.id === clipID);
  if (index < 0) return null;
  const clip = show.clips[index];
  return {
    show,
    clip,
    index,
    start: total(show.clips.slice(0, index)),
    scene: show.scenes.find((s) => s.id === clip.sceneID),
  };
}

/** Same wrapper as Show.tsx: stop playback and keep the playhead inside the show. */
function edit(app: Studio, label: string, fn: () => void) {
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
}

/** Offset of the playhead into the clip when a split there is allowed. */
function splitPoint(app: Studio, clip: Clip, start: number) {
  const at = app.playheadTicks - start;
  return at >= MIN_PIECE && clip.durationTicks - at >= MIN_PIECE ? at : null;
}

/** Splits the clip at the playhead. Returns the new right-hand clip's id. */
export function splitAtPlayhead(app: Studio, clipID: string): string | null {
  const hit = find(app, clipID);
  const at = hit && splitPoint(app, hit.clip, hit.start);
  if (!hit || at === null) return null;
  let right: Clip | undefined;
  edit(app, "Split", () => {
    right = split(hit.clip, at);
    if (right) hit.show.clips.splice(hit.index + 1, 0, right);
  });
  return right?.id ?? null;
}

/** Inserts a copy right after the clip, with fresh clip, curve and key ids. */
export function duplicateClip(app: Studio, clipID: string): string | null {
  const hit = find(app, clipID);
  if (!hit) return null;
  const copy = structuredClone(hit.clip);
  copy.id = uid();
  for (const l of lanesOf(copy)) {
    l.id = uid();
    l.keyframes.forEach((k) => (k.id = uid()));
  }
  edit(app, "Duplicate clip", () =>
    hit.show.clips.splice(hit.index + 1, 0, copy),
  );
  return copy.id;
}

/** Removes the clip; its scene stays. The last clip may be deleted too. */
export function deleteClip(app: Studio, clipID: string): boolean {
  const hit = find(app, clipID);
  if (!hit) return false;
  edit(app, "Delete clip", () => hit.show.clips.splice(hit.index, 1));
  return true;
}

const shared = (app: Studio, clip: Clip) =>
  app.doc.play.show.clips.some((c) => c !== clip && c.sceneID === clip.sceneID);

/** Gives the clip its own copy of a scene other clips also use. Returns the new scene id. */
export function makeUnique(app: Studio, clipID: string): string | null {
  const hit = find(app, clipID);
  if (!hit?.scene || !shared(app, hit.clip)) return null;
  const scene = hit.scene;
  let id: string | null = null;
  edit(app, "Make unique", () => {
    const copy = fork(scene, hit.clip);
    hit.show.scenes.push(copy);
    id = copy.id;
  });
  return id;
}

/** Moves the clip one place left (-1) or right (1). */
export function moveClip(app: Studio, clipID: string, dir: -1 | 1): boolean {
  const hit = find(app, clipID);
  const to = hit ? hit.index + dir : -1;
  if (!hit || to < 0 || to >= hit.show.clips.length) return false;
  edit(app, "Reorder", () =>
    hit.show.clips.splice(to, 0, hit.show.clips.splice(hit.index, 1)[0]),
  );
  return true;
}

/** Recalls the clip's scene into the Deck and remembers the playhead so
 * "Return to timeline" can come back to it. The playhead itself stays. */
export function openScene(app: Studio, clipID: string): boolean {
  const hit = find(app, clipID);
  if (!hit?.scene) return false;
  const scene = hit.scene,
    back = app.playheadTicks;
  edit(app, "Recall " + scene.name, () => {
    const p = app.doc.play;
    p.slots = structuredClone(scene.slots);
    p.activeSlotIndex = scene.activeSlotIndex;
    p.show.activeSceneID = scene.id;
  });
  app.editingReturnTicks = back;
  app.switchMode("Deck");
  return true;
}

/** The right-click menu for one clip. Empty when the clip does not exist. */
export function clipActions(app: Studio, clipID: string): MenuItem[] {
  const hit = find(app, clipID);
  if (!hit) return [];
  const last = hit.show.clips.length - 1;
  return [
    {
      id: "split",
      label: "Split at playhead",
      shortcut: "S",
      disabled: splitPoint(app, hit.clip, hit.start) === null,
      run: () => void splitAtPlayhead(app, clipID),
    },
    {
      id: "duplicate",
      label: "Duplicate",
      shortcut: "⌘D",
      run: () => void duplicateClip(app, clipID),
    },
    {
      id: "delete",
      label: "Delete",
      shortcut: "⌫",
      danger: true,
      run: () => void deleteClip(app, clipID),
    },
    { id: "separator-scene", separator: true },
    {
      id: "open",
      label: "Open scene",
      disabled: hit.scene ? undefined : true,
      run: () => void openScene(app, clipID),
    },
    {
      id: "unique",
      label: "Make unique",
      disabled: !hit.scene || !shared(app, hit.clip),
      run: () => void makeUnique(app, clipID),
    },
    { id: "separator-move", separator: true },
    {
      id: "left",
      label: "Move left",
      disabled: hit.index === 0,
      run: () => void moveClip(app, clipID, -1),
    },
    {
      id: "right",
      label: "Move right",
      disabled: hit.index === last,
      run: () => void moveClip(app, clipID, 1),
    },
  ];
}
