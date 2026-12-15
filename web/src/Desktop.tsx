import {
  useEffect,
  useLayoutEffect,
  useMemo,
  useReducer,
  useRef,
  useState,
  type CSSProperties,
  type PointerEvent,
} from "react";
import {
  BoxSelect,
  Check,
  ChevronDown,
  ChevronRight,
  Clapperboard,
  Copy,
  Crop as CropIcon,
  Download,
  Eye,
  EyeOff,
  Focus,
  Gauge,
  Grid2x2,
  Layers3,
  LayoutGrid,
  Maximize2,
  Minus,
  MonitorPlay,
  Pause,
  Play,
  Plus,
  Redo2,
  RotateCcw,
  Scissors,
  Search,
  SkipBack,
  SlidersHorizontal,
  Sparkles,
  Trash2,
  Undo2,
  Unplug,
  Upload,
  Video,
  Workflow,
  X,
  type LucideIcon,
} from "lucide-react";
import { library } from "./library";
import { groups } from "./catalog";
import {
  assigned,
  createSlot,
  presets,
  removeWarp,
  type Slot,
} from "./document";
import { clamp, fitted, warp } from "./geometry";
import { params, lanesOf, isFX, laneName, split, total } from "./timeline";
import type { Studio } from "./store";
import { Import, download, rename } from "./Settings";
import {
  FreeTierBench,
  Paywall,
  UnlockRows,
  noticeOverCap,
} from "./PaywallSheet";
import { formatBytes } from "./media";
import { Stage } from "./Stage";
import { Deck } from "./Deck";
import { Show } from "./Show";
import { Tune } from "./Tune";
import { Crop } from "./Crop";
import { Effects } from "./Effects";
import "./desktop.css";

type Icon = LucideIcon;
const noWheel = (e: { target: EventTarget | null; preventDefault(): void }) => {
  if (e.target instanceof Element && e.target.closest("input,textarea")) return;
  e.preventDefault();
};
const clock = (t: number) =>
  String(Math.floor(t / 36000)).padStart(2, "0") +
  ":" +
  String(Math.floor((t / 600) % 60)).padStart(2, "0") +
  "." +
  String(Math.floor((t % 600) / 6)).padStart(2, "0");
const demo = "apex-demo-pulse.mp4";
const categories = Object.keys(groups);
function Logo() {
  return (
    <svg
      width="24"
      height="22"
      viewBox="0 0 36 32"
      fill="none"
      strokeWidth="3"
      strokeLinejoin="round"
      aria-hidden="true"
    >
      <path d="M3 28L18 3L33 28H25L18 16L11 28Z" stroke="var(--volt)" />
      <path d="M13 29L18 21L23 29" stroke="var(--cyan)" />
    </svg>
  );
}

/* ── Project menu and history ─────────────────────────────────────────── */

function ProjectMenu({ app }: { app: Studio }) {
  const [open, setOpen] = useState(false);
  const box = useRef<HTMLDivElement>(null);
  useEffect(() => {
    if (!open) return;
    const close = (e: Event) => {
      if (!box.current?.contains(e.target as Node)) setOpen(false);
    };
    document.addEventListener("pointerdown", close);
    return () => document.removeEventListener("pointerdown", close);
  }, [open]);
  return (
    <div className="dtMenuWrap" ref={box}>
      <button
        className="dtProject"
        aria-expanded={open}
        aria-haspopup="menu"
        onClick={() => setOpen(!open)}
      >
        <Logo />
        <span>{app.doc.name}</span>
        <ChevronDown />
      </button>
      {open && (
        <div className="dtMenu" role="menu">
          <button
            role="menuitem"
            onClick={() => {
              setOpen(false);
              rename(app);
            }}
          >
            <Sparkles />
            Rename project
          </button>
          <Import app={app} />
          <button
            role="menuitem"
            onClick={() => {
              setOpen(false);
              download(app);
            }}
          >
            <Download />
            Export project JSON
          </button>
          <hr />
          {presets.map((name, i) => (
            <button
              role="menuitem"
              key={name}
              onClick={() => {
                setOpen(false);
                if (
                  confirm(
                    "Replace this project with " +
                      name +
                      "? You can undo this.",
                  )
                ) {
                  app.replace(app.starter(i), "Loaded " + name);
                  noticeOverCap(app);
                }
              }}
            >
              <LayoutGrid />
              Starter · {name}
            </button>
          ))}
        </div>
      )}
    </div>
  );
}

function History({ app }: { app: Studio }) {
  return (
    <div className="dtSeg">
      <button
        title="Undo"
        aria-label="Undo"
        disabled={!app.canUndo}
        onClick={app.undo}
      >
        <Undo2 />
      </button>
      <button
        title="Redo"
        aria-label="Redo"
        disabled={!app.canRedo}
        onClick={app.redo}
      >
        <Redo2 />
      </button>
    </div>
  );
}

const workspaces: [string, Icon][] = [
  ["Stage", Focus],
  ["Deck", Layers3],
  ["Show", Clapperboard],
];

function Workspaces({ app }: { app: Studio }) {
  return (
    <div className="dtSeg dtWorkspaces" role="tablist" aria-label="Workspace">
      {workspaces.map(([name, Icon]) => (
        <button
          key={name}
          role="tab"
          aria-selected={app.mode === name}
          className={app.mode === name ? "on" : ""}
          onClick={() => app.switchMode(name)}
        >
          <Icon />
          {name}
        </button>
      ))}
    </div>
  );
}

function Transport({ app }: { app: Studio }) {
  const show = app.doc.play.show,
    end = total(show.clips),
    playing = app.isPlaying && !!end;
  return (
    <div className="dtSeg dtTransport" role="group" aria-label="Playback">
      <button
        title="Restart show"
        aria-label="Restart show"
        disabled={!end}
        onClick={() => {
          app.isTimelinePreviewActive = true;
          app.playheadTicks = 0;
          app.refresh();
        }}
      >
        <SkipBack />
      </button>
      <button
        title={playing ? "Pause" : "Play show"}
        aria-label={playing ? "Pause" : "Play show"}
        disabled={!end}
        onClick={() => {
          app.isTimelinePreviewActive = true;
          app.isPlaying = !playing;
          app.refresh();
        }}
      >
        {playing ? <Pause /> : <Play />}
      </button>
      <button
        title="Loop the show"
        aria-label="Loop the show"
        aria-pressed={app.isLooping}
        className={app.isLooping ? "on" : ""}
        onClick={() => {
          app.isLooping = !app.isLooping;
          app.refresh();
        }}
      >
        <RotateCcw />
      </button>
    </div>
  );
}

/* ── Projector output toolbar ─────────────────────────────────────────── */

function Output({ app }: { app: Studio }) {
  const [step, setStep] = useState(1),
    [cleared, setCleared] = useState(false),
    [open, setOpen] = useState(false),
    [fps, setFps] = useState("–");
  useEffect(() => {
    const timer = window.setInterval(() => {
      const text = document.getElementById("dt-fps")?.textContent ?? "";
      setFps(text.replace(/\s*FPS$/, "") || "–");
    }, 500);
    return () => clearInterval(timer);
  }, []);
  const [w, h] = app.resolution,
    portrait = app.preferences.projectorOrientation.startsWith("Vertical");
  return (
    <section className="dtOut" aria-label="Projector output">
      <div className="dtOutBar">
        <button
          className="dtOutToggle"
          aria-expanded={open}
          onClick={() => setOpen(!open)}
        >
          <ChevronRight />
          Projector output
        </button>
        <span className={"dtChip " + (app.connected ? "live" : "")}>
          <i />
          {app.connected ? "Connected" : "Offline"}
        </span>
        <div className="dtOutControls">
          <label className="dtField">
            Canvas
            <select
              value={app.doc.mapping.projection.aspect}
              onChange={(e) =>
                app.edit(
                  "Canvas aspect",
                  () => (app.doc.mapping.projection.aspect = e.target.value),
                )
              }
            >
              {["16:9", "4:3", "1:1", "display"].map((k) => (
                <option key={k}>{k}</option>
              ))}
            </select>
          </label>
          <label className="dtField">
            Rotation
            <select
              value={app.preferences.projectorOrientation}
              onChange={(e) => {
                app.preferences.projectorOrientation = e.target.value;
                app.savePrefs();
              }}
            >
              {[
                "Default",
                "Vertical Left",
                "Vertical Right",
                "Upside Down",
              ].map((k) => (
                <option key={k}>{k}</option>
              ))}
            </select>
          </label>
          <label className="dtField">
            Render size
            <select
              value={app.preferences.outputResolution}
              onChange={(e) => {
                app.preferences.outputResolution = e.target.value;
                app.savePrefs();
              }}
            >
              {["720p", "1080p", "4K"].map((k) => (
                <option key={k}>{k}</option>
              ))}
            </select>
          </label>
          <button
            className={app.grid ? "on" : ""}
            aria-pressed={app.grid}
            onClick={() => {
              app.grid = !app.grid;
              app.refresh();
            }}
          >
            <Grid2x2 />
            Grid
          </button>
          <button
            className={app.fullPixels ? "on" : ""}
            aria-pressed={app.fullPixels}
            title="Render the clean output canvas at full resolution"
            onClick={() => {
              app.fullPixels = !app.fullPixels;
              app.refresh();
            }}
          >
            <Maximize2 />
            Full-res buffer
          </button>
          <button
            className={app.connected ? "on" : ""}
            aria-pressed={app.connected}
            onClick={() => {
              app.connected = !app.connected;
              app.layout();
              app.refresh();
            }}
          >
            {app.connected ? <Unplug /> : <MonitorPlay />}
            {app.connected ? "Disconnect" : "Connect"}
          </button>
        </div>
        {/* Mount point for desktop-host projector controls. */}
        <div id="desktop-output" className="dtOutputMount" />
        <span className="dtOutMeta">
          <code>{portrait ? h + "×" + w : w + "×" + h}</code>
          <code>{fps} fps</code>
        </span>
      </div>
      {/* The render loop paints the clean projector frame into the hidden
          screen canvas mounted by the desktop shell. */}
      {open && (
        <div className="dtOutScreen">
          <div
            className="dtOutFrame"
            style={{ aspectRatio: String(app.aspect) } as CSSProperties}
          >
            <span className="dtOutPlaceholder">
              Clean projector output — the desktop host renders this display.
            </span>
          </div>
        </div>
      )}
      <div className="dtOutFoot">
        <div className="dtSeg" role="group" aria-label="Nudge step">
          {[1, 5, 20].map((k) => (
            <button
              key={k}
              className={k === step ? "on" : ""}
              aria-pressed={k === step}
              onClick={() => {
                setStep(k);
                app.step = k;
                app.refresh();
              }}
            >
              {k} px
            </button>
          ))}
        </div>
        <button
          className="dtDanger"
          onClick={() => {
            app.clear();
            setCleared(true);
          }}
        >
          <Trash2 />
          Forget recovery
        </button>
        {cleared && (
          <span role="status">Recovery cleared for this browser.</span>
        )}
      </div>
    </section>
  );
}

/* ── Media library ────────────────────────────────────────────────────── */

function Media({ app }: { app: Studio }) {
  const [search, setSearch] = useState(""),
    [filter, setFilter] = useState("All"),
    [color, setColor] = useState("#22d3ee"),
    [held, setHeld] = useState("");
  const timer = useRef(0);
  useEffect(() => () => clearTimeout(timer.current), []);
  const words = search.toLowerCase().trim().split(/\s+/).filter(Boolean);
  function apply(slot: Slot) {
    const p = app.doc.play;
    app.edit("Replace · " + slot.name, () => {
      p.slots[p.activeSlotIndex] = slot;
    });
    app.missingTest = false;
    app.toast(slot.name);
  }
  function pick(name: string, kind: string, ext?: string) {
    const slot = structuredClone(app.slot);
    slot.name = name;
    slot.input = { kind, name, ext };
    if (!["video", "image"].includes(kind)) delete slot.input.ext;
    if (name.startsWith("solid:"))
      slot.apexAdjust.solidColorHex = name.slice(6);
    else delete slot.apexAdjust.solidColorHex;
    apply(slot);
  }
  function visual(index: number) {
    const slot = structuredClone(app.slot);
    slot.name = library[index].title;
    slot.input = { kind: "shader", name: library[index].name };
    delete slot.apexAdjust.solidColorHex;
    return slot;
  }
  async function file(f: File) {
    const ext = f.name.match(/\.([^.]+)$/)?.[1];
    const image =
      f.type.startsWith("image/") ||
      (!f.type && /^(png|jpe?g|gif|webp|avif|heic|bmp)$/i.test(ext ?? ""));
    // The desktop shell keeps imported files on disk, so a reopened project
    // still finds them. The store decodes, reports and saves them for us.
    if (app.hasVault) {
      const kind = image ? "image" : "video";
      if (await app.remember(f.name, f, kind)) pick(f.name, kind, ext);
      app.refresh();
      return;
    }
    const url = URL.createObjectURL(f);
    if (image) {
      const img = new Image();
      img.onload = () => {
        const old = app.media.get(f.name);
        if (old instanceof HTMLVideoElement) old.pause();
        if (old) URL.revokeObjectURL(old.src);
        app.media.set(f.name, img);
        pick(f.name, "image", ext);
        app.refresh();
      };
      img.onerror = () => {
        URL.revokeObjectURL(url);
        app.toast("Cannot decode this image");
      };
      img.src = url;
      return;
    }
    const v = document.createElement("video");
    v.playsInline = true;
    v.loop = true;
    v.muted = app.preferences.muteImportedVideos;
    v.onloadeddata = () => {
      v.onloadeddata = null;
      const old = app.media.get(f.name);
      if (old) {
        if (old instanceof HTMLVideoElement) old.pause();
        URL.revokeObjectURL(old.src);
      }
      app.media.set(f.name, v);
      v.play().catch(() => {
        v.muted = true;
        v.play().catch(() => app.toast("Video playback blocked"));
      });
      pick(f.name, "video", ext);
      app.refresh();
    };
    v.onerror = () => {
      URL.revokeObjectURL(url);
      app.toast("Video cannot be decoded by this browser");
    };
    v.src = url;
  }
  function release() {
    clearTimeout(timer.current);
    if (app.audition) {
      app.audition = null;
      app.refresh();
    }
    setHeld("");
  }
  const audition = (slot: Slot) => {
    app.audition = slot;
    app.refresh();
  };
  const known = [
    ...app.media.keys(),
    ...app.mediaEntries.keys(),
    ...app.mediaErrors.keys(),
    // A slot whose file is gone stays listed so it can be relinked.
    ...(app.hasVault
      ? app.doc.play.slots
          .filter((s) => ["video", "image"].includes(s.input.kind))
          .map((s) => s.input.name)
      : []),
  ];
  const mediaNames = [demo, ...new Set(known)].filter((name) => {
    const kind =
      app.media.get(name) instanceof HTMLImageElement ||
      app.mediaEntries.get(name)?.kind === "image"
        ? "image photo"
        : "video movie";
    const text = (
      name +
      " " +
      kind +
      (name === demo ? " demo loop" : "")
    ).toLowerCase();
    return words.every((w) => text.includes(w));
  });
  const tiles = (filter === "All" || filter === "Videos" ? mediaNames : []).map(
    (name) => {
      const source = app.media.get(name),
        image = source instanceof HTMLImageElement,
        slot = () => {
          const s = structuredClone(app.slot);
          s.name = name;
          s.input = {
            kind: image ? "image" : "video",
            name,
            ext: name.split(".").pop(),
          };
          delete s.apexAdjust.solidColorHex;
          return s;
        };
      // Desktop promises a file back after a restart, so a slot whose file is
      // gone says so and offers a Relink picker instead of rendering black.
      const problem = !app.hasVault
        ? undefined
        : (app.mediaErrors.get(name) ??
          (source || name === demo
            ? undefined
            : app.mediaRestoring
              ? "Reading from disk…"
              : "File not on this device"));
      return (
        <div
          key={name}
          className={problem ? "dtTileWrap missing" : "dtTileWrap"}
        >
          <button
            className="dtTile"
            onClick={() => apply(slot())}
            onPointerDown={() => {
              setHeld(name);
              timer.current = window.setTimeout(() => audition(slot()), 350);
            }}
            onPointerUp={release}
            onPointerCancel={release}
            onPointerLeave={release}
            onContextMenu={(e) => e.preventDefault()}
          >
            <span className="dtTileArt">
              {image ? <img src={source!.src} alt="" /> : <Video />}
            </span>
            <span className="dtTileName">
              {name === demo ? "Demo video loop" : name}
            </span>
          </button>
          {problem && (
            <p className="dtTileProblem" role="status">
              {problem}
              <label className="dtFile">
                Relink
                <input
                  type="file"
                  accept=".mp4,.mov,.m4v,video/*,image/*"
                  onChange={async (e) => {
                    const f = e.target.files?.[0];
                    e.target.value = "";
                    if (f) {
                      await app.relink(name, f);
                      app.refresh();
                    }
                  }}
                />
              </label>
            </p>
          )}
          {app.hasVault && app.mediaEntries.has(name) && (
            <button
              className="dtTileForget"
              aria-label={"Remove " + name + " from this device"}
              onClick={async () => {
                await app.forget(name);
                app.refresh();
              }}
            >
              <X />
            </button>
          )}
        </div>
      );
    },
  );
  const indexes =
    filter === "Videos"
      ? []
      : filter === "All"
        ? groups.Shaders
        : (groups[filter] ?? groups.Shaders).filter((i) => {
            const s = library[i];
            const text = [
              s.title,
              s.name,
              s.terms,
              "shader",
              ...categories.filter((k) => groups[k].includes(i)),
            ]
              .join(" ")
              .toLowerCase();
            return words.every((w) => text.includes(w));
          });
  const shaders = indexes.map((i) => (
    <button
      key={i}
      className="dtTile"
      onClick={() => apply(visual(i))}
      onPointerDown={() => {
        setHeld(library[i].title);
        timer.current = window.setTimeout(() => audition(visual(i)), 350);
      }}
      onPointerUp={release}
      onPointerCancel={release}
      onPointerLeave={release}
      onContextMenu={(e) => e.preventDefault()}
    >
      <span className="dtTileArt">
        <canvas data-shader={i} />
      </span>
      <span className="dtTileName">{library[i].title}</span>
    </button>
  ));
  const results = [...shaders, ...tiles];
  return (
    <section
      className="dtPanel"
      aria-label="Media library"
      style={{ opacity: app.audition ? 0.4 : 1 }}
    >
      <header className="dtPanelHead">
        <h2>Media</h2>
        <span className="dtCount">{app.doc.play.slots.length} slots</span>
      </header>
      <label className="dtSearch">
        <Search />
        <input
          type="search"
          placeholder="Search visuals and media"
          value={search}
          onChange={(e) => setSearch(e.target.value)}
        />
      </label>
      <div className="dtChips" onWheel={noWheel}>
        {["All", ...categories].map((k) => (
          <button
            key={k}
            className={k === filter ? "on" : ""}
            aria-pressed={k === filter}
            onClick={() => setFilter(k)}
          >
            {k}
          </button>
        ))}
      </div>
      {app.mediaBusy && (
        <p className="dtHint" role="status">
          Saving to this device…
        </p>
      )}
      <div className="dtImport">
        <label className="dtFile">
          <Upload />
          Import media
          <input
            type="file"
            accept=".mp4,.mov,.m4v,video/*,image/*"
            onChange={(e) => {
              const f = e.target.files?.[0];
              e.target.value = "";
              if (f) file(f);
            }}
          />
        </label>
        <input
          type="color"
          aria-label="Solid colour"
          value={color}
          onChange={(e) => setColor(e.target.value)}
        />
        <button
          onClick={() => pick("Solid " + color, "shader", undefined)}
          title="Replace the current slot with this solid colour"
        >
          <Check />
          Apply
        </button>
      </div>
      <div className="dtTileGrid" onWheel={noWheel}>
        {results.length ? (
          results
        ) : (
          <p className="dtEmpty">No matches. Try a shorter search.</p>
        )}
      </div>
      <p className="dtHint">
        Hold a tile to audition on both screens. Release to restore, click to
        keep.
      </p>
      {held && (
        <span className="srOnly" role="status">
          Audition {held}
        </span>
      )}
    </section>
  );
}

/* ── Scenes ───────────────────────────────────────────────────────────── */

function Scenes({ app }: { app: Studio }) {
  const p = app.doc.play,
    show = p.show,
    scenes = show.scenes;
  function recall(id: string) {
    const scene = scenes.find((s) => s.id === id);
    if (!scene) return;
    app.edit("Recall " + scene.name, () => {
      p.slots = structuredClone(scene.slots);
      p.activeSlotIndex = scene.activeSlotIndex;
      show.activeSceneID = scene.id;
    });
  }
  return (
    <section className="dtPanel" aria-label="Scenes">
      <header className="dtPanelHead">
        <h2>Scenes</h2>
        <span className="dtCount">{scenes.length}</span>
      </header>
      <div className="dtList" onWheel={noWheel}>
        {scenes.map((s) => (
          <button
            key={s.id}
            className={"dtScene" + (s.id === show.activeSceneID ? " on" : "")}
            aria-pressed={s.id === show.activeSceneID}
            onClick={() => recall(s.id)}
          >
            <i style={{ background: s.color }} />
            <span>
              <strong>{s.name}</strong>
              <small>{s.slots.length} slots</small>
            </span>
            {s.id === show.activeSceneID && <Check />}
          </button>
        ))}
      </div>
      <p className="dtHint">
        Scenes live on the timeline. Recall one here to edit its slots.
      </p>
    </section>
  );
}

/* ── Project settings ─────────────────────────────────────────────────── */

const bools = [
  ["showBorder", "Outer border"],
  ["miniMapThumbnails", "Mini map thumbnails"],
  ["showProjectNameInTopBar", "Project name in HUD"],
  ["showShapeOutlineInCrop", "Crop outline"],
  ["muteImportedVideos", "Mute imported videos"],
  ["invertedLayerOrder", "Invert layer order"],
  ["disableAppAnimations", "Disable animations"],
] as const;

function Project({ app }: { app: Studio }) {
  const p = app.preferences;
  return (
    <section className="dtPanel" aria-label="Project settings">
      <header className="dtPanelHead">
        <h2>Project</h2>
        <span className="dtCount">v1</span>
      </header>
      <label className="dtField wide">
        Name
        <input
          value={app.doc.name}
          onChange={(e) => {
            const name = e.target.value;
            app.edit(
              "Rename project",
              () => (app.doc.name = name || "Untitled"),
            );
          }}
        />
      </label>
      <div className="dtField wide">
        <span>Target frame rate</span>
        <div className="dtSeg">
          {[30, 60].map((k) => (
            <button
              key={k}
              className={p.targetFPS === k ? "on" : ""}
              aria-pressed={p.targetFPS === k}
              onClick={() => {
                p.targetFPS = k;
                app.savePrefs();
              }}
            >
              {k} fps
            </button>
          ))}
        </div>
      </div>
      <div className="dtChecks">
        {bools.map(([key, label]) => (
          <label key={key}>
            <input
              type="checkbox"
              checked={p[key]}
              onChange={() => {
                p[key] = !p[key];
                app.savePrefs();
              }}
            />
            {label}
          </label>
        ))}
      </div>
      <div className="dtImport">
        <Import app={app} />
        <button onClick={() => download(app)}>
          <Download />
          Export
        </button>
      </div>
      {app.hasVault && <SavedMedia app={app} />}
      <div className="dtFreeTier">
        <UnlockRows app={app} />
        <FreeTierBench app={app} />
      </div>
    </section>
  );
}

/* ── Saved media ──────────────────────────────────────────────────────── */

function SavedMedia({ app }: { app: Studio }) {
  const rows = [...app.mediaEntries.values()].sort(
    (a, b) =>
      b.savedAt.localeCompare(a.savedAt) || a.name.localeCompare(b.name),
  );
  const total = rows.reduce((sum, r) => sum + r.size, 0);
  return (
    <div className="dtSaved">
      <header className="dtPanelHead">
        <h3>
          Saved media · {rows.length} {rows.length === 1 ? "file" : "files"}
        </h3>
        <code>{formatBytes(total)}</code>
      </header>
      <p className="dtHint">
        Imported files are kept on this device so a reopened project still
        plays. Clearing removes them from disk; projects keep the file names.
      </p>
      {app.mediaRestoring && <p role="status">Reading saved media…</p>}
      {!rows.length && !app.mediaRestoring && <p>Nothing saved yet.</p>}
      {rows.map((row) => {
        const problem = app.mediaErrors.get(row.name);
        return (
          <div className="dtSavedRow" key={row.name}>
            <span>{row.name}</span>
            <code>{formatBytes(row.size)}</code>
            {problem ? (
              <span className="problem" role="status">
                {problem}
              </span>
            ) : (
              <span>{app.media.has(row.name) ? "Ready" : "Not loaded"}</span>
            )}
            <button
              aria-label={"Remove " + row.name + " from this device"}
              onClick={async () => {
                await app.forget(row.name);
                app.refresh();
              }}
            >
              <Trash2 />
            </button>
          </div>
        );
      })}
      {!!rows.length && (
        <button
          onClick={async () => {
            if (
              confirm(
                "Delete " +
                  rows.length +
                  " saved file(s) from this device? Projects keep their file names and will show as missing.",
              )
            ) {
              await app.forgetAll();
              app.refresh();
            }
          }}
        >
          <Trash2 />
          Clear saved media
        </button>
      )}
    </div>
  );
}

/* ── Surfaces ─────────────────────────────────────────────────────────── */

function Surfaces({ app }: { app: Studio }) {
  const warps = app.warps,
    slot = app.slot;
  function add() {
    if (!app.requestShapeCapacity(1)) return;
    const w = warp([
      { x: 0.32, y: 0.32 },
      { x: 0.68, y: 0.32 },
      { x: 0.68, y: 0.68 },
      { x: 0.32, y: 0.68 },
    ]);
    app.edit("Added surface", () => {
      warps.push(w);
      warps.forEach((v) => (v.isSelected = v === w));
      slot.selectedWarpIDs = [w.warpID];
      slot.apexExplicitSelection = true;
    });
  }
  function duplicate() {
    if (!app.requestShapeCapacity(1)) return;
    const source = app.selected,
      copy = structuredClone(source);
    copy.warpID = crypto.randomUUID();
    copy.apexFaceName = source.apexFaceName
      ? source.apexFaceName + " copy"
      : undefined;
    copy.points = copy.points.map((q) => ({
      x: clamp(q.x + 0.04),
      y: clamp(q.y + 0.04),
    }));
    copy.apexShapeGeometry.edgePoints.forEach(
      (e) => (e.id = crypto.randomUUID()),
    );
    app.edit("Duplicated " + copy.kind, () => {
      warps.push(copy);
      warps.forEach((v) => (v.isSelected = v === copy));
    });
  }
  return (
    <section className="dtPanel" aria-label="Surfaces">
      <header className="dtPanelHead">
        <h2>Surfaces</h2>
        <span className="dtCount">{warps.length}</span>
      </header>
      <div className="dtList" onWheel={noWheel}>
        {warps.map((w) => (
          <div
            key={w.warpID}
            className={"dtSurface" + (w.isSelected ? " on" : "")}
          >
            <button
              className="dtSurfaceMain"
              aria-pressed={w.isSelected}
              onClick={() => {
                warps.forEach((v) => (v.isSelected = v === w));
                app.refresh();
              }}
            >
              <BoxSelect />
              <span>
                <strong>{w.apexFaceName ?? w.kind}</strong>
                <small>
                  {assigned(slot, w) ? "Mapped to this slot" : "Unassigned"}
                </small>
              </span>
            </button>
            <button
              className="dtIcon"
              aria-label={(w.isVisible ? "Hide " : "Show ") + w.kind}
              onClick={() =>
                app.edit((w.isVisible ? "Hide " : "Show ") + w.kind, () => {
                  w.isVisible = !w.isVisible;
                })
              }
            >
              {w.isVisible ? <Eye /> : <EyeOff />}
            </button>
          </div>
        ))}
      </div>
      <div className="dtActions">
        <button onClick={add}>
          <Plus />
          Add
        </button>
        <button onClick={duplicate}>
          <Copy />
          Duplicate
        </button>
        <button
          className="dtDanger"
          disabled={warps.length < 2}
          onClick={() =>
            app.edit("Removed surface", () => removeWarp(app.doc, app.selected))
          }
        >
          <Trash2 />
          Delete
        </button>
      </div>
    </section>
  );
}

/* ── Inspector ────────────────────────────────────────────────────────── */

function Mixer({ app }: { app: Studio }) {
  const slot = app.slot,
    p = app.doc.play;
  return (
    <div className="dtMixer">
      <label className="dtField wide">
        Slot name
        <input
          value={slot.name}
          onChange={(e) => {
            const name = e.target.value;
            app.edit("Rename slot", () => (slot.name = name || "Slot"));
          }}
        />
      </label>
      <label className="dtField wide">
        <span>
          Opacity <code>{Math.round(slot.opacity * 100)}%</code>
        </span>
        <input
          type="range"
          min="0"
          max="1"
          step="0.01"
          value={slot.opacity}
          onChange={(e) =>
            app.edit(
              "Opacity",
              () => (slot.opacity = clamp(e.target.valueAsNumber)),
            )
          }
        />
      </label>
      <div className="dtRow">
        <button
          className={slot.isVisible ? "on" : ""}
          aria-pressed={slot.isVisible}
          onClick={() =>
            app.edit(
              "Slot visibility",
              () => (slot.isVisible = !slot.isVisible),
            )
          }
        >
          {slot.isVisible ? <Eye /> : <EyeOff />}
          {slot.isVisible ? "Visible" : "Hidden"}
        </button>
        <button
          onClick={() => {
            const s = createSlot(
              "Slot " + (p.slots.length + 1),
              slot.input.name,
            );
            app.edit("Add slot", () => {
              p.slots.push(s);
              p.activeSlotIndex = p.slots.length - 1;
            });
          }}
        >
          <Plus />
          Slot
        </button>
        <button
          className="dtDanger"
          aria-label="Remove slot"
          disabled={p.slots.length < 2}
          onClick={() =>
            app.edit("Remove slot", () => {
              p.slots.splice(p.activeSlotIndex, 1);
              p.activeSlotIndex = Math.max(
                0,
                Math.min(p.activeSlotIndex, p.slots.length - 1),
              );
            })
          }
        >
          <Trash2 />
        </button>
      </div>
      <div className="dtList">
        {p.slots.map((s, i) => (
          <button
            key={s.slotID}
            className={"dtSlot" + (i === p.activeSlotIndex ? " on" : "")}
            aria-pressed={i === p.activeSlotIndex}
            onClick={() => {
              p.activeSlotIndex = i;
              app.refresh();
            }}
          >
            <canvas data-slot={s.slotID} />
            <span>
              <strong>{s.name}</strong>
              <small>
                {s.input.kind} · {s.fxStack.length} FX
              </small>
            </span>
          </button>
        ))}
      </div>
    </div>
  );
}

type Tab = "Mixer" | "Tune" | "Crop" | "FX";
function Inspector({ app }: { app: Studio }) {
  const [tab, setTab] = useState<Tab>("Mixer");
  // The inspector hosts Tune, Crop and FX itself, so keep the shared panel
  // state clear and let the frame render its normal Stage, Deck or Show UI.
  useEffect(() => {
    if (app.panel) app.open("");
  }, [tab]);
  const tools: [Tab, Icon][] = [
    ["Mixer", SlidersHorizontal],
    ["Tune", Gauge],
    ["Crop", CropIcon],
    ["FX", Workflow],
  ];
  return (
    <aside className="dtInspector" aria-label="Inspector">
      <header className="dtPanelHead">
        <h2>Inspector</h2>
        <button
          className="dtIcon"
          aria-label="Close inspector"
          onClick={() => app.open("")}
        >
          <X />
        </button>
      </header>
      <div className="dtTabs" role="tablist" aria-label="Inspector tools">
        {tools.map(([name, Icon]) => (
          <button
            key={name}
            role="tab"
            aria-selected={tab === name}
            className={tab === name ? "on" : ""}
            onClick={() => setTab(name)}
          >
            <Icon />
            {name}
          </button>
        ))}
      </div>
      <div className="dtInspectorBody" onWheel={noWheel}>
        {tab === "Mixer" && <Mixer app={app} />}
        {tab === "Tune" && <Tune app={app} />}
        {tab === "Crop" && <Crop app={app} />}
        {tab === "FX" && <Effects app={app} />}
      </div>
    </aside>
  );
}

/* ── Timeline ─────────────────────────────────────────────────────────── */

function Timeline({ app }: { app: Studio }) {
  const show = app.doc.play.show,
    clips = show.clips,
    scenes = show.scenes,
    end = total(clips),
    t = app.playheadTicks,
    [height, setHeight] = useState(200);
  const scene = (id: string) => scenes.find((s) => s.id === id);
  function seek(ticks: number) {
    app.isTimelinePreviewActive = true;
    app.playheadTicks = clamp(Math.round(ticks), 0, end);
    app.refresh();
  }
  const scrubbing = useRef(false);
  const scrub = (e: PointerEvent<HTMLDivElement>) => {
    if (!scrubbing.current || !end) return;
    const r = e.currentTarget.getBoundingClientRect();
    seek(((e.clientX - r.left) / Math.max(1, r.width)) * end);
  };
  const ticks = useMemo(() => {
    const list: number[] = [];
    for (let i = 0; i <= 8; i++) list.push(Math.round((end * i) / 8));
    return list;
  }, [end]);
  const startOf = (id: string) =>
    total(
      clips.slice(
        0,
        clips.findIndex((c) => c.id === id),
      ),
    );
  return (
    <section className="dtTimeline" aria-label="Timeline" style={{ height }}>
      <header className="dtTimelineHead">
        <strong>Timeline</strong>
        <code>{clock(t)}</code>
        <div className="dtRow">
          <button
            className={app.isPlaying ? "on" : ""}
            disabled={!end}
            aria-pressed={app.isPlaying}
            onClick={() => {
              app.isTimelinePreviewActive = true;
              app.isPlaying = !app.isPlaying;
              app.refresh();
            }}
          >
            {app.isPlaying ? <Pause /> : <Play />}
            {app.isPlaying ? "Pause" : "Play"}
          </button>
          <button
            disabled={!clips.length}
            onClick={() => {
              let start = 0;
              const clip = clips.find((c) => {
                const inside = t > start && t < start + c.durationTicks;
                start += c.durationTicks;
                return inside;
              });
              if (!clip) return;
              const at = t - startOf(clip.id);
              app.edit(
                "Split clip",
                () => {
                  const right = split(clip, at);
                  if (right) clips.splice(clips.indexOf(clip) + 1, 0, right);
                },
                true,
              );
            }}
          >
            <Scissors />
            Split
          </button>
          <button
            className="dtDanger"
            disabled={!clips.length}
            onClick={() => {
              let start = 0;
              const index = clips.findIndex((c) => {
                const inside = t >= start && t <= start + c.durationTicks;
                start += c.durationTicks;
                return inside;
              });
              if (index < 0) return;
              app.edit("Delete clip", () => clips.splice(index, 1), true);
              app.playheadTicks = Math.min(t, total(clips));
            }}
          >
            <Trash2 />
            Delete
          </button>
          <button
            onClick={() => {
              const active = scene(show.activeSceneID) ?? scenes[0];
              if (!active) return;
              app.edit(
                "Append " + active.name,
                () => {
                  clips.push({
                    id: crypto.randomUUID(),
                    sceneID: active.id,
                    durationTicks: 1800,
                    sourceStartTicks: 0,
                    apexParamLanes: [],
                  });
                },
                true,
              );
            }}
          >
            <Plus />
            Add {scene(show.activeSceneID)?.name ?? "scene"}
          </button>
          <button
            className="dtIcon"
            aria-label={height > 80 ? "Collapse timeline" : "Expand timeline"}
            onClick={() => setHeight(height > 80 ? 56 : 240)}
          >
            <ChevronDown />
          </button>
        </div>
      </header>
      {height > 80 && (
        <>
          <div
            className="dtRuler"
            onPointerDown={(e) => {
              scrubbing.current = true;
              e.currentTarget.setPointerCapture(e.pointerId);
              scrub(e);
            }}
            onPointerMove={scrub}
            onPointerUp={() => (scrubbing.current = false)}
            onPointerCancel={() => (scrubbing.current = false)}
          >
            {end > 0 &&
              ticks.map((k, i) => (
                <span key={i} style={{ left: (k / end) * 100 + "%" }}>
                  {clock(k)}
                </span>
              ))}
            {!!end && (
              <i
                className="dtPlayhead"
                style={{ left: (t / end) * 100 + "%" }}
              />
            )}
          </div>
          <div className="dtTracks" onWheel={noWheel}>
            <div className="dtLane">
              <span className="dtLaneLabel">Scenes</span>
              <div className="dtLaneBody">
                {clips.map((c) => {
                  const s = scene(c.sceneID);
                  return (
                    <button
                      key={c.id}
                      className="dtClip"
                      style={{
                        left: (startOf(c.id) / Math.max(1, end)) * 100 + "%",
                        width:
                          Math.max(
                            2,
                            (c.durationTicks / Math.max(1, end)) * 100,
                          ) + "%",
                        borderColor: s?.color ?? "#64748b",
                        background: (s?.color ?? "#64748b") + "2e",
                      }}
                      onClick={() => seek(startOf(c.id) + c.durationTicks / 2)}
                    >
                      {s?.name ?? "Scene"}
                    </button>
                  );
                })}
                {!clips.length && (
                  <p className="dtEmpty">
                    No clips yet. Add a scene to start the show.
                  </p>
                )}
              </div>
            </div>
            {params.map((param) => {
              const lane = clips
                .flatMap((c) => lanesOf(c).map((l) => ({ l, c })))
                .filter((x) => !isFX(x.l) && x.l.param === param);
              return (
                <div className="dtLane" key={param}>
                  <span className="dtLaneLabel">{param}</span>
                  <div className="dtLaneBody">
                    {lane.map(({ l, c }) => {
                      const left = (startOf(c.id) / Math.max(1, end)) * 100,
                        width = (c.durationTicks / Math.max(1, end)) * 100;
                      return l.keyframes.map((k) => (
                        <i
                          key={k.id}
                          className="dtKey"
                          style={{ left: left + k.time * width + "%" }}
                          title={param + " " + k.value.toFixed(2)}
                        />
                      ));
                    })}
                    {!lane.length && <span className="dtEmpty">No curve</span>}
                  </div>
                </div>
              );
            })}
            <div className="dtLane">
              <span className="dtLaneLabel">Effects</span>
              <div className="dtLaneBody">
                {clips.flatMap((c) => {
                  const left = (startOf(c.id) / Math.max(1, end)) * 100,
                    width = (c.durationTicks / Math.max(1, end)) * 100;
                  return lanesOf(c)
                    .filter(isFX)
                    .flatMap((l) =>
                      l.keyframes.map((k) => (
                        <i
                          key={k.id}
                          className="dtKey fx"
                          style={{ left: left + k.time * width + "%" }}
                          title={laneName(l)}
                        />
                      )),
                    );
                })}
                {!clips.some((c) => lanesOf(c).some(isFX)) && (
                  <span className="dtEmpty">No effect curves</span>
                )}
              </div>
            </div>
          </div>
        </>
      )}
    </section>
  );
}

/* ── Canvas ───────────────────────────────────────────────────────────── */

function Canvas({
  app,
  frame,
  stage,
}: {
  app: Studio;
  frame: React.RefObject<HTMLDivElement | null>;
  stage: React.RefObject<HTMLCanvasElement | null>;
}) {
  // frame and stage are owned by Desktop so one render loop paints both.
  const wrap = useRef<HTMLDivElement>(null),
    [box, setBox] = useState({ w: 0, h: 0 }),
    [zoom, setZoom] = useState(app.zoom);
  useLayoutEffect(() => {
    const node = wrap.current;
    if (!node) return;
    const fit = () => {
      const r = fitted(
        node.clientWidth - 24,
        node.clientHeight - 24,
        app.aspect,
      );
      setBox({
        w: Math.max(1, Math.round(r.w)),
        h: Math.max(1, Math.round(r.h)),
      });
    };
    const ro = new ResizeObserver(fit);
    ro.observe(node);
    fit();
    return () => ro.disconnect();
  }, [app.aspect]);
  const setView = (z: number) => {
    app.zoom = clamp(z, 1, 5);
    app.layout();
    app.refresh();
    setZoom(app.zoom);
  };
  return (
    <div className="dtCenter">
      <div className="dtCanvasBar">
        <span className="dtChip">
          <i className={app.mode === "Stage" ? "" : "live"} />
          {app.mode === "Stage"
            ? "Mapping canvas"
            : app.mode === "Show"
              ? "Show preview"
              : "Play preview"}
        </span>
        <code>
          {box.w} × {box.h}
        </code>
        {app.mode === "Stage" && (
          <div className="dtSeg" role="group" aria-label="Canvas zoom">
            <button
              aria-label="Zoom out"
              onClick={() => setView(app.zoom / 1.2)}
            >
              <Minus />
            </button>
            <button
              aria-label="Reset zoom"
              onClick={() => {
                app.zoom = 1;
                app.offset = { x: 0, y: 0 };
                app.layout();
                app.refresh();
                setZoom(1);
              }}
            >
              <Maximize2 />
            </button>
            <button
              aria-label="Zoom in"
              onClick={() => setView(app.zoom * 1.2)}
            >
              <Plus />
            </button>
          </div>
        )}
        <code>{zoom.toFixed(2)}×</code>
        <button
          className="dtChipButton"
          onClick={() => {
            app.black = !app.black;
            app.refresh();
          }}
        >
          {app.black ? <EyeOff /> : <Eye />}
          {app.black ? "HUD hidden" : "Hide HUD"}
        </button>
      </div>
      <div
        className="dtStageWrap"
        ref={wrap}
        onWheel={(e) => {
          if (app.mode !== "Stage") return;
          e.preventDefault();
          setView(app.zoom * Math.exp(-e.deltaY * 0.002));
        }}
      >
        <div
          ref={frame}
          className="dtFrame"
          style={
            box.w ? { width: box.w, height: box.h } : { visibility: "hidden" }
          }
          onPointerDownCapture={() => {
            app.interrupted = false;
            for (const v of app.media.values())
              if (v.dataset.blocked) delete v.dataset.blocked;
          }}
          onContextMenu={(e) => e.preventDefault()}
        >
          <canvas
            className="dtStage"
            ref={stage}
            aria-label="Projection preview"
          />
          {!app.black && app.mode === "Stage" && <Stage app={app} />}
          {!app.black && app.mode === "Deck" && <Deck app={app} />}
          {!app.black &&
            (app.mode === "Show" || app.editingReturnTicks !== null) && (
              <Show app={app} />
            )}
          {app.black && (
            <button
              className="dtRestore"
              aria-label="Restore HUD"
              onClick={() => {
                app.black = false;
                app.refresh();
              }}
            />
          )}
        </div>
      </div>
    </div>
  );
}

/* ── Desktop workspace ────────────────────────────────────────────────── */

export function Desktop({
  app,
  stage,
  screen,
  onTiles,
}: {
  app: Studio;
  stage: React.RefObject<HTMLCanvasElement | null>;
  screen: React.RefObject<HTMLCanvasElement | null>;
  onTiles: () => void;
}) {
  const frame = useRef<HTMLDivElement>(null),
    [, bump] = useReducer((n: number) => n + 1, 0),
    [left, setLeft] = useState(true),
    [right, setRight] = useState(true);
  // The store talks back through app.refresh; in the desktop shell that is a
  // re-render of this component, exactly like the phone shell does it.
  app.refresh = bump;
  useLayoutEffect(() => {
    app.frame = frame.current!;
    const ro = new ResizeObserver(() => {
      app.layout();
      bump();
    });
    ro.observe(frame.current!);
    app.layout();
    return () => {
      ro.disconnect();
      app.layout();
    };
  }, []);
  useLayoutEffect(() => {
    onTiles();
  });
  useEffect(() => {
    // The paywall sheet is modal: Escape closes it and nothing else reacts.
    function key(e: KeyboardEvent) {
      if (!app.paywallReason || e.key !== "Escape") return;
      e.stopPropagation();
      app.paywallReason = null;
      app.refresh();
    }
    window.addEventListener("keydown", key, true);
    return () => window.removeEventListener("keydown", key, true);
  }, []);
  useEffect(() => {
    if (innerWidth < 1180) {
      setLeft(false);
      setRight(false);
    }
  }, []);
  const missing = app.missingTest
    ? "tour-loop.mov"
    : app.missing.map((s) => s.input.name).join(", ");
  return (
    <main
      className="dtRoot"
      data-mode={app.mode.toLowerCase()}
      data-left={left ? "on" : "off"}
      data-right={right ? "on" : "off"}
    >
      <header className="dtTop">
        <ProjectMenu app={app} />
        <History app={app} />
        <Workspaces app={app} />
        <span className="dtGrow" />
        <Transport app={app} />
        <span className="dtGrow" />
        <button
          className="dtIcon"
          aria-label="Toggle media library"
          aria-pressed={left}
          onClick={() => setLeft(!left)}
        >
          <LayoutGrid />
        </button>
        <button
          className="dtIcon"
          aria-label="Toggle inspector"
          aria-pressed={right}
          onClick={() => setRight(!right)}
        >
          <SlidersHorizontal />
        </button>
      </header>
      <Output app={app} />
      <div className="dtBody">
        <aside className="dtLeft" aria-label="Library">
          <Media app={app} />
          <Surfaces app={app} />
          <Scenes app={app} />
          <Project app={app} />
        </aside>
        <div className="dtMain">
          <Canvas app={app} frame={frame} stage={stage} />
          <Timeline app={app} />
        </div>
        <Inspector app={app} />
      </div>
      {/* Clean projector output target for the desktop host. */}
      <canvas ref={screen} className="dtClean" aria-hidden="true" />
      <Paywall app={app} />
      <footer className="dtStatus" role="status">
        <span>{app.event}</span>
        {!!app.status && app.status !== app.event && <span>{app.status}</span>}
        {!!missing && missing !== app.dismissed && (
          <>
            <span className="dtMissing">Missing media · {missing}</span>
            <button
              onClick={() => {
                app.dismissed = missing;
                bump();
              }}
            >
              Dismiss
            </button>
          </>
        )}
        <code id="dt-fps">– FPS</code>
      </footer>
    </main>
  );
}
