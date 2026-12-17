import type { Studio } from "./store";
import { library } from "./library";
import { effects, spec } from "./catalog";
import { defaultFX, resolve, setValue, total } from "./timeline";
import { pt, snap, transform, valid } from "./geometry";

export type RemoteStatus = {
  enabled: boolean;
  name: string;
  address: string;
  fingerprint: string;
  pairing?: { qr: string; code: string; expiresAt: number };
  pending?: { id: string; name: string };
  devices: {
    id: string;
    name: string;
    online: boolean;
    controlling: boolean;
    ping?: number;
  }[];
  error?: string;
};
export type RemoteCommand = Record<string, unknown>;
function isContinuous(c: RemoteCommand) {
  return (
    ["move", "xy", "opacity", "intensity"].includes(String(c.type)) ||
    (c.type === "seek" && c.gesture !== undefined)
  );
}
export interface MapperRemote {
  status(): Promise<RemoteStatus>;
  manage(
    action:
      | "enable"
      | "disable"
      | "pair"
      | "cancel"
      | "approve"
      | "deny"
      | "transfer"
      | "revoke",
    id?: string,
  ): Promise<RemoteStatus>;
  onStatus(callback: (status: RemoteStatus) => void): () => void;
  publish(snapshot: object): void;
  onCommand(
    callback: (event: { id: string; command: RemoteCommand }) => void,
  ): () => void;
  ack(id: string, ok: boolean, error?: string): void;
}
declare global {
  interface Window {
    mapperRemote?: MapperRemote;
  }
}

function check(
  condition: unknown,
  message = "Invalid remote control",
): asserts condition {
  if (!condition) throw new Error(message);
}
function number(value: unknown, min = 0, max = 1) {
  check(
    typeof value === "number" &&
      Number.isFinite(value) &&
      value >= min &&
      value <= max,
  );
  return value;
}
const visuals = library.map(({ name, title }) => ({
  name,
  title,
  kind: "shader",
}));
const fx = effects.map(({ kind, label }) => ({ kind, label }));
const axes = [
  ["hue", "saturation"],
  ["speed", "density"],
  ["brightness", "glow"],
] as const;

function sources(app: Studio) {
  return visuals.concat(
    Array.from(app.media, ([name, element]) => ({
      name,
      title: name,
      kind: element.tagName === "IMG" ? "image" : "video",
    })),
  );
}

// Only send control data. No local file paths, raw projects, media or pixels.
export class RemoteEditor {
  private revision = 1;
  private writing = false;
  private drag?: { id: string; target: string; seq: number; last: number };
  constructor(private app: Studio) {
    app.beforeLocalEdit = () => {
      if (this.writing) return;
      this.finish();
      this.revision++;
    };
  }
  snapshot() {
    const a = this.app,
      p = a.doc.play,
      show = p.show;
    const cue = resolve(show.clips, a.playheadTicks);
    return {
      revision: this.revision,
      project: a.doc.name,
      output: a.output,
      surface: a.selected?.warpID,
      corner: a.precision,
      undo: a.canUndo,
      redo: a.canRedo,
      surfaces: a.warps.map((w, i) => ({
        id: w.warpID,
        name: w.apexFaceName || "Surface " + (i + 1),
        points: w.points,
      })),
      layer: a.slot?.slotID,
      layers: p.slots.map((s) => ({
        id: s.slotID,
        name: s.name,
        visible: s.isVisible,
      })),
      opacity: a.slot?.opacity,
      params: a.slot?.apexAdjust,
      masks: a.slot?.maskWarpIDs,
      inverse: a.slot?.maskInverse,
      sources: sources(a),
      effects: fx.map((e) => {
        const item = a.slot?.fxStack.find((x) => spec(x)?.kind === e.kind);
        return {
          ...e,
          enabled: !!item?.isEnabled,
          amount: item?.params.intensity ?? item?.params.amount ?? 1,
        };
      }),
      active: show.activeSceneID,
      scenes: show.scenes.map(({ id, name }) => ({ id, name })),
      clips: show.clips.map(({ id, sceneID, durationTicks }) => ({
        id,
        sceneID,
        durationTicks,
      })),
      clip: cue?.clip.id,
      ticks: a.playheadTicks,
      duration: total(show.clips),
      playing: a.isPlaying,
      loop: a.isLooping,
      audio: show.apexAudioTrack?.displayName,
    };
  }
  private finish() {
    if (!this.drag) return;
    this.app.end();
    this.drag = undefined;
    this.revision++;
  }
  expire(now = performance.now()) {
    if (this.drag && (!this.app.grouping || now - this.drag.last > 1500))
      this.finish();
  }
  apply(c: RemoteCommand) {
    if (c.type === "cancel") {
      this.finish();
      this.revision++;
      return;
    }
    this.expire();
    check(c.revision === this.revision, "Desktop changed. Try again.");
    const a = this.app;
    check(!a.grouping || this.drag, "Desktop gesture in progress");
    const continuous = isContinuous(c);
    const target = JSON.stringify([
      c.type,
      c.surface,
      c.corner,
      c.layer,
      c.pair,
      c.effect,
      c.whole,
    ]);
    this.writing = true;
    try {
      if (continuous) {
        check(
          typeof c.gesture === "string" &&
            c.gesture.length > 0 &&
            c.gesture.length <= 64,
        );
        const seq = number(c.seq, 0, Number.MAX_SAFE_INTEGER);
        check(Number.isInteger(seq));
        if (!this.drag) {
          check(seq === 0, "Gesture expired");
          a.begin();
          this.drag = { id: c.gesture, target, seq: -1, last: 0 };
        }
        check(
          this.drag.id === c.gesture &&
            target === this.drag.target &&
            seq > this.drag.seq,
          "Stale gesture",
        );
        this.drag.seq = seq;
        this.drag.last = performance.now();
      } else check(!this.drag, "Finish the active gesture first");
      try {
        this.execute(c);
      } finally {
        if (continuous && c.final === true) this.finish();
      }
    } finally {
      this.writing = false;
    }
  }
  private execute(c: RemoteCommand) {
    const a = this.app,
      p = a.doc.play,
      show = p.show,
      w = a.selected,
      s = a.slot;
    const layer = () =>
      check(
        s && c.layer === s.slotID && c.scene === show.activeSceneID,
        "Layer changed",
      );
    const requireSurface = () =>
      check(w && c.surface === w.warpID, "Surface changed");
    const playEdit = (name: string, change: () => void) => {
      layer();
      if (a.mode === "Stage") a.switchMode("Deck");
      a.edit(name, change);
    };
    switch (c.type) {
      case "surface": {
        const selected = a.warps.find((x) => x.warpID === c.surface);
        check(selected);
        a.warps.forEach((x) => (x.isSelected = x === selected));
        a.precision = 0;
        a.refresh();
        break;
      }
      case "corner":
      case "move":
      case "nudge": {
        requireSurface();
        const i = number(c.corner, 0, 3);
        check(Number.isInteger(i));
        if (c.type === "corner") {
          a.precision = i;
          a.refresh();
          break;
        }
        const old = w.points[i],
          nudge = c.type === "nudge";
        const x = number(c.x, nudge ? -1 : -1.5, nudge ? 1 : 2.5),
          y = number(c.y, nudge ? -1 : -1.5, nudge ? 1 : 2.5);
        if (nudge)
          check(
            Number.isInteger(x) &&
              Number.isInteger(y) &&
              Math.abs(x) + Math.abs(y) === 1,
          );
        let point = nudge
          ? pt(old.x + x / a.output.x, old.y + y / a.output.y)
          : pt(x, y);
        if (!nudge && c.snap === true)
          point = snap(
            point,
            a.warps.filter((v) => v !== w),
            1,
          ).p;
        const next =
          c.whole === true
            ? transform(w, a.aspect, 0, 1, pt(point.x - old.x, point.y - old.y))
            : structuredClone(w);
        next.points[i] = point;
        check(valid(next), "Invalid surface geometry");
        a.precision = i;
        a.edit("Remote mapping", () => Object.assign(w, next));
        break;
      }
      case "mask":
        requireSurface();
        playEdit("Mask", () => {
          s.maskWarpIDs = s.maskWarpIDs.includes(w.warpID)
            ? s.maskWarpIDs.filter((id) => id !== w.warpID)
            : [...s.maskWarpIDs, w.warpID];
        });
        break;
      case "inverse":
        playEdit("Invert mask", () => (s.maskInverse = !s.maskInverse));
        break;
      case "layer": {
        const index = p.slots.findIndex((item) => item.slotID === c.layer);
        check(index >= 0 && c.scene === show.activeSceneID);
        a.edit("Select layer", () => (p.activeSlotIndex = index));
        break;
      }
      case "visibility":
        playEdit("Layer visibility", () => (s.isVisible = !s.isVisible));
        break;
      case "source": {
        const source = sources(a).find(
          (item) => item.name === c.name && item.kind === c.kind,
        );
        check(source, "Source unavailable");
        playEdit("Replace visual", () => {
          s.name = source.title;
          s.input = { kind: source.kind, name: source.name };
          if (source.kind !== "shader")
            s.input.ext = source.name.split(".").pop();
          delete s.apexAdjust.solidColorHex;
        });
        break;
      }
      case "xy": {
        const index = number(c.pair, 0, 2),
          x = number(c.x),
          y = number(c.y);
        check(Number.isInteger(index));
        const [horizontal, vertical] = axes[index];
        playEdit("XY pad", () => {
          setValue(s, horizontal, x);
          setValue(s, vertical, y);
        });
        break;
      }
      case "opacity": {
        const amount = number(c.amount);
        playEdit("Opacity", () => (s.opacity = amount));
        break;
      }
      case "fx":
      case "intensity": {
        const e = effects.find((x) => x.kind === c.effect);
        check(e);
        const item = s?.fxStack.find((x) => spec(x)?.kind === e.kind);
        const amount = c.type === "intensity" ? number(c.amount) : undefined;
        check(item || amount === undefined);
        playEdit(e.label, () => {
          if (!item) s.fxStack.push(defaultFX(e));
          else if (amount !== undefined) item.params.intensity = amount;
          else item.isEnabled = !item.isEnabled;
        });
        break;
      }
      case "undo":
        check(a.canUndo);
        a.undo();
        this.revision++;
        break;
      case "redo":
        check(a.canRedo);
        a.redo();
        this.revision++;
        break;
      case "seek":
      case "playing": {
        check(show.clips.length, "Add a clip first");
        const ticks =
          c.type === "seek" ? number(c.ticks, 0, total(show.clips)) : 0;
        if (c.type === "playing") check(typeof c.on === "boolean");
        if (a.mode === "Stage") a.switchMode("Show");
        if (c.type === "seek") a.seek(ticks);
        else if (c.on !== a.isPlaying) a.togglePlay();
        break;
      }
      case "loop":
        check(typeof c.on === "boolean");
        a.isLooping = c.on;
        a.refresh();
        break;
      case "append":
      case "recall": {
        const scene = show.scenes.find((x) => x.id === c.id);
        check(scene);
        if (c.type === "append") {
          a.edit(
            "Add clip",
            () =>
              show.clips.push({
                id: crypto.randomUUID(),
                sceneID: scene.id,
                durationTicks: 1800,
                sourceStartTicks: 0,
                apexParamLanes: [],
              }),
            true,
          );
          break;
        }
        check(["Cut", "Fade", "Dissolve"].includes(String(c.transition)));
        if (a.mode === "Stage") a.switchMode("Deck");
        a.startTransition(String(c.transition));
        a.edit(
          "Recall " + scene.name,
          () => {
            a.isPlaying = false;
            a.isTimelinePreviewActive = false;
            a.editingReturnTicks = null;
            p.slots = structuredClone(scene.slots);
            p.activeSlotIndex = scene.activeSlotIndex;
            show.activeSceneID = scene.id;
          },
          true,
        );
        break;
      }
      case "clip": {
        const clip = show.clips.find((x) => x.id === c.id);
        check(clip && show.scenes.some((x) => x.id === c.sceneID));
        const ticks = Math.round(number(c.ticks, 60, 600 * 3600));
        a.edit(
          "Edit clip",
          () => {
            clip.durationTicks = ticks;
            clip.sceneID = String(c.sceneID);
            a.playheadTicks = Math.min(a.playheadTicks, total(show.clips));
            a.follow();
          },
          true,
        );
        break;
      }
      default:
        throw new Error("Unsupported remote control");
    }
  }
}

// Commands go directly to the editor. Publish at a bounded rate only while a
// phone is online, independent of the projector render loop.
export function connectRemote(app: Studio, api?: MapperRemote) {
  if (!api) return;
  const bridge = api;
  const editor = new RemoteEditor(app);
  let timer = 0,
    closed = false,
    last = "",
    observed = false;
  const publish = (force = false) => {
    editor.expire();
    const state = editor.snapshot(),
      json = JSON.stringify(state);
    if (force || last !== json) {
      bridge.publish(state);
      last = json;
    }
  };
  function update(status: RemoteStatus) {
    if (closed) return;
    if (status.enabled && status.devices.some((d) => d.online)) {
      if (!timer) timer = window.setInterval(publish, 50);
      publish(true);
    } else {
      clearInterval(timer);
      timer = 0;
      last = "";
      editor.apply({ type: "cancel" });
    }
  }
  const unsubscribe = bridge.onStatus((s) => {
    observed = true;
    update(s);
  });
  void bridge.status().then((s) => {
    if (!observed) update(s);
  });
  let pending: { id: string; command: RemoteCommand } | undefined,
    frame = 0;
  function dispatch({ id, command }: { id: string; command: RemoteCommand }) {
    try {
      editor.apply(command);
      bridge.ack(id, true);
    } catch (e) {
      bridge.ack(id, false, e instanceof Error ? e.message : "Invalid command");
    }
    if (command.final === true || !command.gesture) publish(true);
  }
  const stop = bridge.onCommand((event) => {
    const c = event.command;
    if (
      isContinuous(c) &&
      typeof c.gesture === "string" &&
      typeof c.seq === "number" &&
      c.seq > 0 &&
      c.final === false
    ) {
      if (pending) {
        if (
          pending.command.gesture === c.gesture &&
          Number(pending.command.seq) >= c.seq
        ) {
          bridge.ack(event.id, false, "Stale gesture");
          return;
        }
        bridge.ack(pending.id, true);
      }
      pending = event;
      if (!frame)
        frame = requestAnimationFrame(() => {
          frame = 0;
          if (pending) dispatch(pending);
          pending = undefined;
        });
      return;
    }
    if (
      pending &&
      (c?.type === "cancel" || c?.gesture === pending.command.gesture)
    ) {
      bridge.ack(pending.id, true);
      pending = undefined;
    }
    dispatch(event);
  });
  return () => {
    closed = true;
    stop();
    unsubscribe();
    cancelAnimationFrame(frame);
    clearInterval(timer);
    editor.apply({ type: "cancel" });
    app.beforeLocalEdit = undefined;
  };
}
