import {
  applyAccent,
  applyAppearance,
  normalizeAppearance,
  normalizeHex,
} from "./accent";
import {
  syncBank,
  parse,
  preset,
  preferences,
  type Project,
  type Slot,
} from "./document";
import {
  clamp,
  fitted,
  inside,
  local,
  outline,
  pt,
  type Rect,
  type Point,
} from "./geometry";
import { focusView } from "./focusView";
import { presentation, resolve, total, tracks } from "./timeline";
import {
  allowsAdding,
  isOverCap,
  Paywall,
  type PaywallReason,
} from "./paywall";
import {
  MAX_FILE_BYTES,
  createMediaStore,
  describeError,
  desktopRequested,
  formatBytes,
  indexedDbBackend,
  kindOf,
  type MediaEntry,
  type MediaKind,
  type MediaRecord,
} from "./media";
/** Stored rows are keyed by their trimmed name everywhere. */
const key = (name: string) => name.trim() || name;
/** Metadata only, so a saved 2 GB video is not also pinned in memory. */
const record = (entry: MediaEntry): MediaRecord => ({
  name: entry.name,
  kind: entry.kind,
  type: entry.type,
  size: entry.size,
  savedAt: entry.savedAt,
});
type Snapshot = { doc: Project; label: string; isTimelineEdit: boolean };
const mapPad =
  typeof location !== "undefined" &&
  (new URLSearchParams(location.search).has("map-pad") ||
    /\/map-pad\/(?:index\.html)?$/.test(location.pathname));
const focus =
  mapPad ||
  (typeof location !== "undefined" &&
    (new URLSearchParams(location.search).has("focus") ||
      /\/focus\/(?:index\.html)?$/.test(location.pathname)));
const namespace = mapPad ? "apex.map-pad" : focus ? "apex.focus" : "aperture";
const recovery = namespace + ".mapping.v1",
  settings = namespace + ".preferences.v1";
export class Studio {
  readonly focus = focus;
  readonly mapPad = mapPad;
  // The desktop shell opens the same build with ?desktop; only then do imported
  // files get written to disk. A plain browser stays session-only.
  readonly desktop =
    typeof location !== "undefined" && desktopRequested(location.search);
  readonly vault = this.desktop ? createMediaStore(indexedDbBackend()) : null;
  /** Persisted library rows by file name; empty in the browser build. */
  mediaEntries = new Map<string, MediaRecord>();
  /** Last storage failure per file name, shown beside the tile. */
  mediaErrors = new Map<string, string>();
  mediaRestoring = false;
  /** Counts overlapping saves so one finishing early cannot hide the rest. */
  mediaBusyCount = 0;
  get mediaBusy() {
    return this.mediaBusyCount > 0;
  }
  mapBox: Rect | null = null;
  mapClose = true;
  get showsMapPad() {
    return (
      this.mapPad &&
      this.mode === "Stage" &&
      ["", "Surface", "Forge", "Bend", "Round", "UV", "Add point"].includes(
        this.panel,
      )
    );
  }
  get padHistory() {
    return this.showsMapPad && this.historyNotice && this.status;
  }
  private historyNotice = false;
  mapAspect = 0;
  fitPad(close = true) {
    this.mapClose = close;
    const box = this.mapBox;
    if (!box) return;
    this.mapAspect = this.aspect;
    const full = fitted(box.w, box.h, this.aspect);
    // Leave space for a full pin, including on compact phones.
    const pad = Math.min(24, box.h / 5, box.w / 5);
    const inner = {
      x: box.x + pad,
      y: box.y + pad,
      w: box.w - 2 * pad,
      h: box.h - 2 * pad,
    };
    const view = focusView(
      close ? inner : box,
      this.aspect,
      this.warps,
      close,
      1,
      "pins",
    );
    this.zoom = view.w / full.w;
    this.offset = pt(
      view.x + (view.w - box.w) / 2 - box.x,
      view.y + (view.h - box.h) / 2 - box.y,
    );
    this.layout();
    this.refresh();
  }
  closeUp = true;
  focusPair = 0;
  previewClip: Rect | null = null;
  starter(index = 0) {
    const doc = preset(index);
    if (this.mapPad && index !== 2) {
      doc.lastMode = "play";
      const labels = index === 0 ? ["Top", "Left", "Right"] : ["Left", "Right"];
      doc.mapping.warpViews.forEach((w, i) => (w.apexFaceName = labels[i]));
    }
    return doc;
  }
  doc = this.starter();
  preferences = { ...preferences(), enableMaskMode: mapPad };
  mode = "Deck";
  panel = "";
  black = false;
  left = false;
  connected = true;
  grid = false;
  fullPixels = false;
  displayRect: Rect | null = null;
  resolution = [1920, 1080];
  holiday = (() => {
    const d = new Date(),
      n = 100 * (d.getMonth() + 1) + d.getDate();
    return n >= 1115 || n <= 106;
  })();
  monitor = "Projector";
  wipe = 0.5;
  audition: Slot | null = null;
  media = new Map<string, HTMLVideoElement | HTMLImageElement>();
  playheadTicks = 0;
  interrupted = false;
  isPlaying = false;
  isLooping = false;
  isTimelinePreviewActive = false;
  targetLane = "";
  editingReturnTicks: number | null = null;
  undoStack: Snapshot[] = [];
  redoStack: Snapshot[] = [];
  grouping = false;
  grouped = false;
  private gesture: {
    undoStack: Snapshot[];
    redoStack: Snapshot[];
    event: string;
  } | null = null;
  frame!: HTMLDivElement;
  rect: Rect = { x: 0, y: 0, w: 1, h: 1 };
  background: HTMLImageElement | null = null;
  // A fitted Map offset is measured in frame pixels and cannot be reused
  // after rotation or after another workspace clears the offset.
  fittedMapSize: Point | null = null;
  zoom = 1;
  offset = pt(0, 0);
  snapping = true;
  pinned = false;
  precision = 0;
  step = 1;
  event = "Ready";
  status = "";
  missingTest = false;
  dismissed = "";
  /** Bumped by every change the remote has to acknowledge. */
  rev = 0;
  // The shell owns what a repaint means; hooks let the remote follow every one.
  private notify: () => void = () => {};
  private hooks = new Set<() => void>();
  get refresh() {
    return this.dispatch;
  }
  set refresh(fn: () => void) {
    this.notify = fn;
  }
  private dispatch = () => {
    this.notify();
    for (const hook of this.hooks) hook();
  };
  subscribe = (hook: () => void) => {
    this.hooks.add(hook);
    return () => {
      this.hooks.delete(hook);
    };
  };
  recoveryCleared = false;
  timer = 0;
  toastTimer = 0;
  // Free tier (docs/paywall.md). One meter per browser, shared by every study variant.
  paywall = new Paywall(
    typeof localStorage === "undefined" ? null : localStorage,
  );
  /** Non-null while the paywall sheet should show. */
  paywallReason: PaywallReason | null = null;
  /** Every path that adds shapes calls this first with the number it is about to add. */
  requestShapeCapacity = (count: number) => {
    if (allowsAdding(count, this.warps.length, this.paywall.entitlement))
      return true;
    this.paywallReason = "shapeCap";
    this.refresh();
    return false;
  };
  get isProjectOverCap() {
    return isOverCap(this.warps.length, this.paywall.entitlement);
  }
  /** Free, and either the allowance is used up or the project is over the cap. Projector output only. */
  get watermarkActive() {
    return (
      this.paywall.entitlement === "free" &&
      (this.paywall.status.kind === "locked" || this.isProjectOverCap)
    );
  }
  constructor() {
    if (typeof window === "undefined") return;
    try {
      Object.assign(
        this.preferences,
        JSON.parse(localStorage.getItem(settings) || "{}"),
      );
    } catch {
      this.status = "Preferences reset";
    }
    this.preferences.accentHex = normalizeHex(this.preferences.accentHex);
    this.preferences.appearance = normalizeAppearance(
      this.preferences.appearance,
    );
    applyAccent(this.preferences.accentHex);
    applyAppearance(this.preferences.appearance);
    try {
      const saved = localStorage.getItem(recovery);
      if (saved) {
        this.doc = parse(saved);
        this.mode = this.doc.lastMode === "mapping" ? "Stage" : "Deck";
        if (
          this.mapPad &&
          this.mode === "Deck" &&
          localStorage.getItem(namespace + ".workspace") === "Show"
        ) {
          this.mode = "Show";
          this.isTimelinePreviewActive = true;
        }
      }
    } catch {
      this.status = "Recovery failed · Starter Cube restored";
      this.mode = "Stage";
    }
    this.doc.lastMode = this.mode === "Stage" ? "mapping" : "play";
    // Desktop picks up its library in the background; the browser build has none.
    if (this.vault) void this.restoreMedia();
  }
  get portrait() {
    return (
      this.frame &&
      this.frame.clientWidth < 650 &&
      this.frame.clientHeight > this.frame.clientWidth
    );
  }
  get aspect() {
    const a = this.doc.mapping.projection.aspect;
    return a === "1:1"
      ? 1
      : a === "4:3"
        ? 4 / 3
        : a === "display"
          ? this.preferences.projectorOrientation.startsWith("Vertical")
            ? this.resolution[1] / this.resolution[0]
            : this.resolution[0] / this.resolution[1]
          : 16 / 9;
  }
  get output() {
    const [w, h] = this.connected
      ? this.resolution
      : [1080 * this.aspect, 1080];
    const r =
      this.connected &&
      this.preferences.projectorOrientation.startsWith("Vertical")
        ? fitted(h, w, this.aspect)
        : fitted(w, h, this.aspect);
    return pt(Math.round(r.w), Math.round(r.h));
  }
  layout() {
    if (!this.frame) return;
    if (this.mapPad && this.mode === "Stage" && this.black) {
      this.rect = fitted(
        this.frame.clientWidth,
        this.frame.clientHeight,
        this.aspect,
      );
      return;
    }
    if (this.mapPad && this.mode === "Stage" && this.mapBox) {
      const box = this.mapBox;
      const full = fitted(box.w, box.h, this.aspect);
      const w = full.w * this.zoom,
        h = full.h * this.zoom;

      this.rect = {
        w,
        h,
        x: box.x + (box.w - w) / 2 + this.offset.x,
        y: box.y + (box.h - h) / 2 + this.offset.y,
      };
      return;
    }
    const w = this.frame.clientWidth,
      h = this.frame.clientHeight;
    if (
      this.fittedMapSize &&
      (this.mode !== "Stage" ||
        this.fittedMapSize.x !== w ||
        this.fittedMapSize.y !== h ||
        this.zoom === 1)
    ) {
      this.zoom = 1;
      this.fittedMapSize = null;
    }
    const k = this.mode === "Stage" ? this.zoom : 1;
    const r = fitted(w, h, this.aspect);
    r.w *= k;
    r.h *= k;
    this.offset =
      k > 1
        ? pt(
            clamp(this.offset.x, -r.w / 2, r.w / 2),
            clamp(this.offset.y, -r.h / 2, r.h / 2),
          )
        : pt(0, 0);
    r.x = (w - r.w) / 2 + this.offset.x;
    r.y = (h - r.h) / 2 + this.offset.y;
    this.rect = r;
  }
  get warps() {
    return this.doc.mapping.warpViews;
  }
  get selected() {
    return this.warps.find((w) => w.isSelected) ?? this.warps[0];
  }
  get slot() {
    return this.doc.play.slots[this.doc.play.activeSlotIndex];
  }
  get missing() {
    // Nothing is reported missing while the library is still being read back.
    if (this.mediaRestoring) return [];
    return this.doc.play.slots.filter(
      (s) =>
        ["video", "image"].includes(s.input.kind) &&
        !s.input.name.includes("apex-demo-pulse") &&
        !this.media.has(s.input.name) &&
        // A row that is still decoding is not missing yet.
        !(
          this.mediaEntries.has(s.input.name) &&
          !this.mediaErrors.has(s.input.name)
        ),
    );
  }
  hit = (x: number, y: number) =>
    [...this.warps]
      .reverse()
      .find(
        (w) => w.isVisible && inside(local(pt(x, y), this.rect), outline(w)),
      );
  toast = (message: string, history = false) => {
    this.historyNotice = history;
    this.status = this.event = message;
    clearTimeout(this.toastTimer);
    this.toastTimer = window.setTimeout(() => {
      this.status = "";
      this.refresh();
    }, 2400);
    this.refresh();
  };
  open = (panel: string) => {
    this.follow();
    this.audition = null;
    this.panel = panel;
    this.black = false;
    this.event = panel || "Stage clear";
    this.refresh();
  };
  switchMode = (mode: string) => {
    this.beforeLocalEdit?.();
    this.isPlaying = false;
    this.interrupted = false;
    this.isTimelinePreviewActive = mode === "Show";
    if (mode !== "Deck") this.editingReturnTicks = null;
    if (this.mapPad) {
      this.mapBox = null;
      this.mapClose = true;
      this.zoom = 1;
    }
    this.mode = mode;
    this.follow();
    this.monitor = "Projector";
    this.doc.lastMode = mode === "Stage" ? "mapping" : "play";
    this.layout();
    this.open("");
    this.event = mode;
    this.schedule();
  };
  savePrefs = () => {
    applyAccent(this.preferences.accentHex);
    applyAppearance(this.preferences.appearance);
    try {
      localStorage.setItem(settings, JSON.stringify(this.preferences));
    } catch {
      this.toast("Cannot save preferences");
    }
    this.layout();
    this.refresh();
  };
  flush = () => {
    clearTimeout(this.timer);
    try {
      localStorage.setItem(recovery, JSON.stringify(this.doc));
      if (this.mapPad)
        localStorage.setItem(namespace + ".workspace", this.mode);
      this.recoveryCleared = false;
    } catch {
      this.toast("Recovery storage unavailable · Export a copy");
    }
  };
  clear = () => {
    clearTimeout(this.timer);
    try {
      localStorage.removeItem(recovery);
      if (this.mapPad) localStorage.removeItem(namespace + ".workspace");
      this.recoveryCleared = true;
      this.toast("Recovery cleared");
    } catch {
      this.toast("Recovery storage unavailable");
    }
  };
  schedule = () => {
    this.recoveryCleared = false;
    clearTimeout(this.timer);
    this.timer = window.setTimeout(this.flush, 250);
  };
  private urls = new Map<string, string>();
  /** Decodes a stored blob into the element the renderer draws. */
  private async elementFor(blob: Blob, kind: MediaKind) {
    const url = URL.createObjectURL(blob);
    if (kind === "image") {
      const img = new Image(),
        loaded = await new Promise<boolean>((resolve) => {
          img.onload = () => {
            img.onload = null;
            img.onerror = null;
            resolve(true);
          };
          img.onerror = () => {
            img.onload = null;
            img.onerror = null;
            resolve(false);
          };
          img.src = url;
        });
      if (!loaded) {
        URL.revokeObjectURL(url);
        throw new Error("Cannot decode this image");
      }
      return img;
    }
    const v = document.createElement("video"),
      ready = await new Promise<boolean>((resolve) => {
        v.playsInline = true;
        v.loop = true;
        v.muted = this.preferences.muteImportedVideos;
        v.onloadeddata = () => {
          v.onloadeddata = null;
          v.onerror = null;
          resolve(true);
        };
        v.onerror = () => {
          v.onloadeddata = null;
          v.onerror = null;
          resolve(false);
        };
        v.src = url;
      });
    if (!ready) {
      URL.revokeObjectURL(url);
      throw new Error("Video cannot be decoded by this player");
    }
    return v;
  }
  // Commit only after storage succeeds. A failed replacement leaves the
  // previous source playing. The shared studio loop starts active videos.
  private install(name: string, element: HTMLImageElement | HTMLVideoElement) {
    const old = this.media.get(name),
      url = this.urls.get(name);
    if (old instanceof HTMLVideoElement) old.pause();
    if (url) URL.revokeObjectURL(url);
    this.urls.set(name, element.src);
    this.media.set(name, element);
    this.mediaErrors.delete(name);
  }
  /** Keeps an imported file on disk so a reopened project still finds it. */
  remember = async (name: string, blob: Blob, kind: MediaKind) => {
    if (!this.vault) return true;
    const file = key(name);
    if (blob.size > MAX_FILE_BYTES) {
      this.mediaErrors.set(
        file,
        "Too large to keep (" + formatBytes(MAX_FILE_BYTES) + " limit)",
      );
      this.toast("Not saved · " + this.mediaErrors.get(file));
      return false;
    }
    this.mediaBusyCount++;
    this.refresh();
    try {
      // Decode first: a file this player cannot read must never reach disk,
      // or it would fail again on every restart.
      let decoded;
      try {
        decoded = await this.elementFor(blob, kind);
      } catch (error) {
        this.mediaErrors.set(file, describeError(error));
        this.toast("Not saved · " + describeError(error));
        return false;
      }
      try {
        const entry = await this.vault.save(file, blob, kind);
        this.install(entry.name, decoded);
        this.mediaEntries.set(entry.name, record(entry));
        this.mediaErrors.delete(entry.name);
        this.toast("Saved · " + entry.name);
        return true;
      } catch (error) {
        URL.revokeObjectURL(decoded.src);
        this.mediaErrors.set(file, describeError(error));
        this.toast("Not saved · " + describeError(error));
        return false;
      }
    } finally {
      this.mediaBusyCount = Math.max(0, this.mediaBusyCount - 1);
      this.refresh();
    }
  };
  /** Re-reads the library after a restart and rebuilds every playable element. */
  restoreMedia = async () => {
    if (!this.vault || this.mediaRestoring) return;
    this.mediaRestoring = true;
    this.refresh();
    let rows: MediaEntry[] = [];
    try {
      rows = await this.vault.list();
    } catch (error) {
      this.toast("Media library unavailable · " + describeError(error));
    }
    // Every row is known before the first decode, so a slot is never briefly
    // reported missing just because its turn has not come yet.
    for (const row of rows)
      if (!this.mediaEntries.has(row.name))
        this.mediaEntries.set(row.name, record(row));
    this.refresh();
    for (const row of rows) {
      if (this.media.has(row.name)) continue;
      try {
        const element = await this.elementFor(row.blob, row.kind);
        if (this.media.has(row.name) || !this.mediaEntries.has(row.name))
          URL.revokeObjectURL(element.src);
        else this.install(row.name, element);
      } catch (error) {
        this.mediaErrors.set(row.name, describeError(error));
      }
    }
    this.mediaRestoring = false;
    this.refresh();
  };
  /** Points a missing slot at a file the person picked. */
  relink = async (name: string, file: File) => {
    const file_ = key(name),
      kind = kindOf(file, file.name || file_);
    const saved = await this.remember(file_, file, kind);
    if (!saved) return false;
    // A relinked file may be the other kind, so slots naming it follow along.
    this.edit("Relink " + file_, () => {
      for (const s of this.doc.play.slots)
        if (s.input.name === file_) s.input.kind = kind;
    });
    this.toast("Relinked · " + file_);
    return true;
  };
  /** Drops one file from disk and from this session. */
  forget = async (name: string) => {
    const file = key(name),
      element = this.media.get(file),
      url = this.urls.get(file);
    if (element instanceof HTMLVideoElement) element.pause();
    if (url) URL.revokeObjectURL(url);
    this.urls.delete(file);
    this.media.delete(file);
    this.mediaEntries.delete(file);
    this.mediaErrors.delete(file);
    if (this.vault)
      try {
        await this.vault.remove(file);
      } catch (error) {
        this.toast("Could not delete · " + describeError(error));
      }
    this.refresh();
  };
  /** Empties the desktop library; imported files on disk go away. */
  forgetAll = async () => {
    for (const name of [
      ...new Set([...this.media.keys(), ...this.mediaEntries.keys()]),
    ])
      await this.forget(name);
    this.mediaEntries.clear();
    // The engine clears every row, including ones this session never loaded.
    if (this.vault)
      try {
        await this.vault.clear();
      } catch (error) {
        this.toast("Could not delete · " + describeError(error));
      }
    this.refresh();
  };
  /** IndexedDB is only reachable from a real window; tests get the browser path. */
  get hasVault() {
    return !!this.vault;
  }
  // A local edit always closes any remote undo group before taking a snapshot.
  beforeLocalEdit?: () => void;
  begin = () => {
    this.beforeLocalEdit?.();
    if (!this.grouping) {
      this.grouping = true;
      this.grouped = false;
      this.gesture = null;
    }
  };
  end = () => {
    this.grouping = false;
    this.grouped = false;
    this.gesture = null;
  };
  /** Abandons the gesture opened by `begin`: puts the document and undo/redo
   * history back as they were before the gesture made any edit. */
  abandon = () => {
    const saved = this.grouping && this.grouped ? this.gesture : null;
    const snap = saved ? this.undoStack.pop() : undefined;
    this.end();
    if (!saved || !snap) return;
    this.doc = snap.doc;
    this.undoStack = saved.undoStack;
    this.redoStack = saved.redoStack;
    this.event = saved.event;
    this.playheadTicks = Math.min(
      this.playheadTicks,
      this.doc.play.show.clips.reduce((s, c) => s + c.durationTicks, 0),
    );
    this.layout();
    this.schedule();
    this.refresh();
  };
  edit = (label: string, mutate: () => void, timeline = false) => {
    this.beforeLocalEdit?.();
    const snapshot =
      !this.grouping || !this.grouped ? structuredClone(this.doc) : null;
    const live = !timeline && this.editsShow,
      recalled = this.doc.play.show.activeSceneID;
    if (!timeline && !live) {
      this.isPlaying = false;
      this.isTimelinePreviewActive = false;
    }
    mutate();
    if (!timeline) syncBank(this.doc);
    // Recalling a scene other than the one under the playhead leaves the
    // preview. An edit to a bank the playhead has just moved past still lands
    // in that scene and the show keeps running; the next tick follows.
    if (
      live &&
      this.doc.play.show.activeSceneID !== recalled &&
      !this.followsPlayhead
    ) {
      this.isPlaying = false;
      this.isTimelinePreviewActive = false;
    }
    if (snapshot) {
      if (JSON.stringify(snapshot) === JSON.stringify(this.doc)) {
        this.refresh();
        return;
      }
      if (this.grouping)
        this.gesture = {
          undoStack: [...this.undoStack],
          redoStack: [...this.redoStack],
          event: this.event,
        };
      this.undoStack.push({ doc: snapshot, label, isTimelineEdit: timeline });
      if (this.undoStack.length > 30) this.undoStack.shift();
      this.grouped = this.grouping;
      this.redoStack = [];
    }
    this.event = label;
    this.rev++;
    this.doc.updatedAt = new Date().toISOString();
    this.layout();
    this.schedule();
    this.refresh();
  };
  get canUndo() {
    return (
      !!this.undoStack.length &&
      (this.desktop ||
        this.mode !== "Show" ||
        this.undoStack.at(-1)!.isTimelineEdit)
    );
  }
  get canRedo() {
    return (
      !!this.redoStack.length &&
      (this.desktop ||
        this.mode !== "Show" ||
        this.redoStack.at(-1)!.isTimelineEdit)
    );
  }
  private restore(back: boolean) {
    this.beforeLocalEdit?.();
    if (!(back ? this.canUndo : this.canRedo)) {
      this.toast("No " + (back ? "undo" : "redo") + " available");
      return;
    }
    const snap = (back ? this.undoStack : this.redoStack).pop()!;
    (back ? this.redoStack : this.undoStack).push({ ...snap, doc: this.doc });
    this.end();
    if (!this.desktop) this.panel = "";
    this.doc = snap.doc;
    this.rev++;
    this.doc.lastMode = this.mode === "Stage" ? "mapping" : "play";
    this.isPlaying = false;
    this.audition = null;
    this.playheadTicks = Math.min(
      this.playheadTicks,
      this.doc.play.show.clips.reduce((s, c) => s + c.durationTicks, 0),
    );
    this.layout();
    this.schedule();
    this.toast((back ? "Undo · " : "Redo · ") + snap.label, true);
  }
  undo = () => this.restore(true);
  redo = () => this.restore(false);
  replace = (doc: Project, label: string) => {
    this.edit(label, () => {
      this.doc = doc;
    });
    this.editingReturnTicks = null;
    this.playheadTicks = 0;
    this.zoom = 1;
    this.background = null;
    this.missingTest = false;
    this.switchMode(doc.lastMode === "mapping" ? "Stage" : "Deck");
    this.toast(label);
  };
  corrupt = () => {
    try {
      parse("{broken");
    } catch {
      this.replace(this.starter(), "Recovery failed · Starter Cube restored");
    }
  };
  animate = (param: string) => {
    const slot = this.slot,
      show = this.doc.play.show;
    let clip = show.clips.find((c) => c.sceneID === show.activeSceneID);
    this.edit(
      "Animate " + param,
      () => {
        if (!clip) {
          clip = {
            id: crypto.randomUUID(),
            sceneID: show.activeSceneID,
            durationTicks: 1800,
            sourceStartTicks: 0,
            apexParamLanes: [],
          };
          show.clips.push(clip);
        }
        clip.apexParamLanes ??= [];
        const value =
          param === "opacity"
            ? slot.opacity
            : param === "speed"
              ? (slot.apexAdjust.speed + 1) / 2
              : Number(slot.apexAdjust[param as keyof typeof slot.apexAdjust]);
        if (
          !clip.apexParamLanes.some(
            (l) => l.slotID === slot.slotID && l.param === param,
          )
        )
          clip.apexParamLanes.push({
            id: crypto.randomUUID(),
            slotID: slot.slotID,
            param,
            keyframes: [0, 1].map((time) => ({
              id: crypto.randomUUID(),
              time,
              value,
            })),
          });
      },
      true,
    );
    this.playheadTicks = show.clips
      .slice(0, show.clips.indexOf(clip!))
      .reduce((s, c) => s + c.durationTicks, 0);
    this.switchMode("Show");
    this.targetLane = clip!.apexParamLanes.find(
      (l) => l.slotID === slot.slotID && l.param === param,
    )!.id;
    this.open("Curves");
  };
  /* ── Desktop: edit while the show previews ──────────────────────────────
   * On desktop the Inspector never leaves Show. While the timeline preview is
   * live, the active scene (and so the `doc.play.slots` mirror every slider
   * edits through `app.slot`) follows the clip under the playhead, so an
   * ordinary `edit` lands in that scene via `syncBank` and `presentation`
   * shows it with curves applied. The phone keeps today's behaviour. */
  /** Desktop with the timeline preview live. Stage is left out: there the
   * preview hides the mapping handles and a mapping edit must leave it. */
  get editsShow() {
    return (
      this.desktop && this.mode !== "Stage" && this.isTimelinePreviewActive
    );
  }
  /** The active scene is the one under the playhead, or there is no clip. */
  get followsPlayhead() {
    const show = this.doc.play.show,
      hit = resolve(show.clips, this.playheadTicks);
    return !hit || hit.clip.sceneID === show.activeSceneID;
  }
  /** Recalls the scene under the playhead into the live bank. Outside undo:
   * the bank only mirrors a scene, and every edit already synced it back.
   * Called wherever the playhead or the preview changes (seek, play, mode,
   * panel) and once a frame by `tick`; never from a getter or from `edit`.
   * Returns whether the bank changed. */
  follow() {
    if (!this.editsShow || this.followsPlayhead) return false;
    const p = this.doc.play,
      id = resolve(p.show.clips, this.playheadTicks)!.clip.sceneID,
      scene = p.show.scenes.find((s) => s.id === id);
    if (!scene) return false;
    p.slots = structuredClone(scene.slots);
    p.activeSlotIndex = scene.activeSlotIndex;
    p.show.activeSceneID = scene.id;
    return true;
  }
  togglePlay = () => {
    const end = total(this.doc.play.show.clips);
    if (!end) return;
    if (this.isPlaying) this.isPlaying = false;
    else {
      if (this.playheadTicks >= end) this.playheadTicks = 0;
      this.isTimelinePreviewActive = true;
      this.isPlaying = true;
      this.follow();
    }
    this.refresh();
  };
  seek = (ticks: number) => {
    this.isTimelinePreviewActive = true;
    this.playheadTicks = clamp(
      Math.round(ticks),
      0,
      total(this.doc.play.show.clips),
    );
    this.follow();
    this.refresh();
  };
  private transition?: { slots: Slot[]; started: number; fade: boolean };
  startTransition(kind: string) {
    this.transition =
      kind === "Cut"
        ? undefined
        : {
            slots: structuredClone(presentation(this).play.slots),
            started: performance.now(),
            fade: kind === "Fade",
          };
  }
  current() {
    const doc = presentation(this) as Project;
    if (this.transition) {
      const { slots, started, fade } = this.transition;
      const t = (performance.now() - started) / 600;
      if (t >= 1) this.transition = undefined;
      else {
        // Interpolate only the render copy. The show bank stays at its final values.
        const outgoing = fade ? Math.max(0, 1 - 2 * t) : 1 - t;
        const incoming = fade ? Math.max(0, 2 * t - 1) : t;
        const layers = doc.play.slots.map((s) => ({
          ...s,
          opacity: s.opacity * incoming,
        }));
        layers.push(
          ...slots.map((s) => ({ ...s, opacity: s.opacity * outgoing })),
        );
        return { ...doc, play: { ...doc.play, slots: layers } };
      }
    }
    if (!this.audition) return doc;
    const slots = doc.play.slots.slice();
    slots[doc.play.activeSlotIndex] = this.audition;
    return { ...doc, play: { ...doc.play, slots } };
  }
  interrupt = () => {
    this.interrupted = true;
    for (const a of tracks.values()) a.pause();
    for (const v of this.media.values())
      if (v instanceof HTMLVideoElement) v.pause();
    this.isPlaying = false;
    this.audition = null;
    this.end();
    if (!this.recoveryCleared) this.flush();
    this.toast("Paused · Recovery saved");
  };
}
