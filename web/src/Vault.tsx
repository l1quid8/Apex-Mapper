import { useEffect, useRef, useState } from "react";
import { Search, X, Upload, Video, ChevronRight } from "lucide-react";
import { library } from "./library";
import { groups } from "./catalog";
import { createSlot, type Slot } from "./document";
import type { Props } from "./controls";
export function Vault({ app }: Props) {
  const [filter, choose] = useState("All"),
    [search, query] = useState(""),
    [color, change] = useState("#22d3ee");
  const press = useRef({ timer: 0, held: false, x: 0, y: 0 });
  const words = search.toLowerCase().trim().split(/\s+/);
  useEffect(
    () => () => {
      clearTimeout(press.current.timer);
      app.audition = null;
    },
    [],
  );
  // Read before any await: the vault can close while a large file is saving.
  const adding = () => app.panel === "Add slot";
  function make(name: string, input: Slot["input"], add = adding()) {
    const slot = add ? createSlot(name, input.name) : structuredClone(app.slot);
    slot.name = name;
    slot.input = { ...slot.input, ...input };
    if (!["video", "image"].includes(input.kind)) delete slot.input.ext;
    if (input.name.startsWith("solid:"))
      slot.apexAdjust.solidColorHex = input.name.slice(6);
    else delete slot.apexAdjust.solidColorHex;
    return slot;
  }
  function apply(slot: Slot, add = adding()) {
    app.edit((add ? "Add " : "Replace · ") + slot.name, () => {
      const play = app.doc.play;
      if (add) {
        play.slots.push(slot);
        play.activeSlotIndex = play.slots.length - 1;
      } else play.slots[play.activeSlotIndex] = slot;
    });
    app.missingTest = false;
    app.open("");
    app.toast(slot.name);
  }
  async function video(file: File) {
    const ext = file.name.match(/\.([^.]+)$/)?.[1];
    const image =
      file.type.startsWith("image/") ||
      (!file.type && /^(png|jpe?g|gif|webp|avif|heic|bmp)$/i.test(ext ?? ""));
    const add = adding();
    // Desktop keeps the file on disk first, so a reopened project still finds it.
    // It also owns decoding and error messages, so a failed save stops here
    // instead of quietly falling into the unmanaged browser path below.
    if (app.hasVault) {
      const kind = image ? "image" : "video";
      if (await app.remember(file.name, file, kind))
        apply(
          make(
            file.name,
            {
              kind,
              name: file.name,
              ext,
            },
            add,
          ),
          add,
        );
      return;
    }
    if (image) {
      const img = new Image(),
        url = URL.createObjectURL(file);
      img.onload = () => {
        const old = app.media.get(file.name);
        if (old instanceof HTMLVideoElement) old.pause();
        if (old) URL.revokeObjectURL(old.src);
        app.media.set(file.name, img);
        apply(
          make(file.name, {
            kind: "image",
            name: file.name,
            ext,
          }),
        );
      };
      img.onerror = () => {
        URL.revokeObjectURL(url);
        app.toast("Cannot decode this image");
      };
      img.src = url;
      return;
    }
    const v = document.createElement("video"),
      url = URL.createObjectURL(file);
    v.playsInline = true;
    v.loop = true;
    v.muted = app.preferences.muteImportedVideos;
    v.onloadeddata = () => {
      v.onloadeddata = null;
      const old = app.media.get(file.name);
      if (old) {
        if (old instanceof HTMLVideoElement) old.pause();
        URL.revokeObjectURL(old.src);
      }
      app.media.set(file.name, v);
      v.play().catch(() => {
        v.muted = true;
        v.play().catch(() => app.toast("Video playback blocked"));
      });
      apply(
        make(file.name, {
          kind: "video",
          name: file.name,
          ext,
        }),
      );
    };
    v.onerror = () => {
      URL.revokeObjectURL(url);
      app.toast("Video cannot be decoded by this browser");
    };
    v.src = url;
  }
  function release() {
    clearTimeout(press.current.timer);
    if (app.audition) {
      app.audition = null;
      app.refresh();
    }
  }
  // Desktop only: saved files first, then any file the project still wants but
  // cannot find, so a missing slot always has a Relink control in reach. The
  // browser build keeps its session-only list untouched.
  const wanted = app.hasVault
    ? app.doc.play.slots
        .filter((s) => ["video", "image"].includes(s.input.kind))
        .map((s) => s.input.name)
    : [];
  // Failed imports stay listed so their message has somewhere to appear.
  const names = [
    "apex-demo-pulse.mp4",
    ...new Set([
      ...app.media.keys(),
      ...app.mediaEntries.keys(),
      ...app.mediaErrors.keys(),
      ...wanted,
    ]),
  ];
  const kind = (name: string) =>
    app.media.get(name) instanceof HTMLImageElement ||
    app.mediaEntries.get(name)?.kind === "image" ||
    app.doc.play.slots.some(
      (s) => s.input.name === name && s.input.kind === "image",
    )
      ? "image"
      : "video";
  const media = () =>
    names
      .filter((name) =>
        words.every((w) =>
          (
            name +
            (name === "apex-demo-pulse.mp4"
              ? " demo video loop"
              : kind(name) === "image"
                ? " photo image"
                : " videos")
          )
            .toLowerCase()
            .includes(w),
        ),
      )
      .map((name) => {
        const element = app.media.get(name);
        // The browser build is session-only, so an unloaded file is expected
        // there and gets no warning; desktop promises it back after restart.
        const problem = app.hasVault
          ? (app.mediaErrors.get(name) ??
            (element || name === "apex-demo-pulse.mp4"
              ? undefined
              : app.mediaRestoring
                ? "Reading from disk…"
                : "File not on this device"))
          : undefined;
        return (
          <div
            key={name}
            className={problem ? "mediaTile missing" : "mediaTile"}
          >
            <button
              onClick={() =>
                apply(
                  make(name, {
                    kind: kind(name),
                    name,
                    ext: name.split(".").pop(),
                  }),
                )
              }
            >
              {element instanceof HTMLImageElement ? (
                <img width="48" height="36" alt="" src={element.src} />
              ) : (
                <Video />
              )}
              {name === "apex-demo-pulse.mp4" ? "Demo Video Loop" : name}
            </button>
            {problem && (
              <p role="status">
                {problem}
                <label className="file">
                  Relink
                  <input
                    type="file"
                    accept=".mp4,.mov,.m4v,video/*,image/*"
                    onChange={async (e) => {
                      const f = e.target.files?.[0];
                      e.target.value = "";
                      if (f) await app.relink(name, f);
                    }}
                  />
                </label>
              </p>
            )}
            {app.hasVault && app.mediaEntries.has(name) && (
              <button
                className="forget"
                onClick={() => void app.forget(name)}
                aria-label={"Remove " + name + " from this device"}
              >
                <X />
              </button>
            )}
          </div>
        );
      });
  const list = (category: string) => {
    const ids = groups[category] ?? groups.Shaders;
    return ids
      .filter((i) => {
        const s = library[i],
          keys = [
            s.title,
            s.name,
            s.terms,
            "shader",
            ...Object.keys(groups).filter((k) => groups[k].includes(i)),
          ]
            .join(" ")
            .toLowerCase();
        return words.every((w) => keys.includes(w));
      })
      .map((i) => {
        const s = library[i],
          pick = () => make(s.title, { name: s.name, kind: "shader" });
        return (
          <button
            className="visualTile"
            key={i}
            onContextMenu={(e) => e.preventDefault()}
            onPointerDown={(e) => {
              const state = press.current;
              state.held = false;
              state.x = e.clientX;
              state.y = e.clientY;
              e.currentTarget.setPointerCapture(e.pointerId);
              state.timer = window.setTimeout(() => {
                state.held = true;
                app.audition = pick();
                app.event = "Audition · " + s.title;
                app.refresh();
              }, 350);
            }}
            onPointerMove={(e) => {
              if (
                e.currentTarget.hasPointerCapture(e.pointerId) &&
                Math.hypot(
                  e.clientX - press.current.x,
                  e.clientY - press.current.y,
                ) > 12
              ) {
                press.current.held = true;
                release();
              }
            }}
            onPointerUp={release}
            onPointerCancel={release}
            onLostPointerCapture={release}
            onClick={(e) => {
              if (!e.detail || !press.current.held) apply(pick());
              press.current.held = false;
            }}
          >
            <canvas data-shader={i} />
            <span>{s.title}</span>
          </button>
        );
      });
  };
  const categories = Object.keys(groups),
    shelves = categories.filter((k) => k !== "Shaders");
  if (app.holiday) shelves.unshift(shelves.pop()!);
  const grid = filter !== "All" || search.trim();
  const results = grid
    ? [...list(filter), ...(["Videos", "All"].includes(filter) ? media() : [])]
    : [];
  return (
    <section className="vault" style={{ opacity: app.audition ? 0.15 : 1 }}>
      <header className="row">
        <h2>Visual vault</h2>
        <button onClick={() => app.open("")} aria-label="Close vault">
          <X />
        </button>
      </header>
      <label className="row search">
        <Search />
        <input
          placeholder="Search visuals"
          type="search"
          value={search}
          onChange={(e) => query(e.target.value)}
        />
      </label>
      <div className="row scroll">
        {["All", ...categories].map((k) => (
          <button
            key={k}
            className={k === filter ? "on" : ""}
            onClick={() => choose(k)}
          >
            {k}
          </button>
        ))}
      </div>
      <div className="row scroll">
        <label className="file">
          <Upload />
          Import video or photo
          <input
            type="file"
            accept=".mp4,.mov,.m4v,video/*,image/*"
            onChange={(e) => {
              const f = e.target.files?.[0];
              e.target.value = "";
              if (f) video(f);
            }}
          />
        </label>
        <input
          aria-label="Solid color"
          type="color"
          value={color}
          onChange={(e) => change(e.target.value)}
        />
        <button
          onClick={() =>
            apply(
              make("Solid " + color, {
                kind: "shader",
                name: "solid:" + color.toUpperCase(),
              }),
            )
          }
        >
          Use {color}
        </button>
      </div>
      <p>
        Hold to audition on both screens. Release to restore, tap to keep.
        {app.mediaBusy && <span role="status"> Saving to this device…</span>}
      </p>
      {grid ? (
        <div className="tileGrid">
          {results.length ? results : <p>No matches. Try a shorter search.</p>}
        </div>
      ) : (
        shelves.map((k) => (
          <section key={k}>
            <header className="row">
              <strong>{k}</strong>
              <button onClick={() => choose(k)}>
                See all <ChevronRight />
              </button>
            </header>
            <div className="row scroll">
              {k === "Videos" ? media() : list(k)}
            </div>
          </section>
        ))
      )}
    </section>
  );
}
