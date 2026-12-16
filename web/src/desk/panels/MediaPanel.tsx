// Media dock panel: shader visuals, imported files, solid colour, relinking of
// missing files and the on-device library. The dock tab is its heading.
import { useEffect, useRef, useState } from "react";
import { Check, Search, Upload, Video } from "lucide-react";
import { library } from "../../library";
import { groups } from "../../catalog";
import type { Slot } from "../../document";
import type { Studio } from "../../store";
import { kindOf } from "../../media";
import { MediaLibrary } from "../../Settings";
import "../panels-a.css";

const demo = "apex-demo-pulse.mp4";
const categories = Object.keys(groups);

export function MediaPanel({ app }: { app: Studio }) {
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
    const name = f.name.trim(),
      kind = kindOf(f, name),
      target = app.slot;
    if (!(await app.remember(name, f, kind))) return;
    if (app.slot === target) pick(name, kind, name.match(/\.([^.]+)$/)?.[1]);
    else app.toast("Saved " + name + " to the library");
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
  const hold = (title: string, slot: () => Slot) => ({
    onPointerDown: () => {
      setHeld(title);
      timer.current = window.setTimeout(() => audition(slot()), 350);
    },
    onPointerUp: release,
    onPointerCancel: release,
    onPointerLeave: release,
    onContextMenu: (e: React.MouseEvent) => e.preventDefault(),
  });
  const mediaNames = [demo, ...app.media.keys()].filter((name) => {
    const kind =
      app.media.get(name) instanceof HTMLImageElement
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
      return (
        <button
          key={name}
          className="dtTile"
          onClick={() => apply(slot())}
          {...hold(name, slot)}
        >
          <span className="dtTileArt">
            {image ? <img src={source!.src} alt="" /> : <Video />}
          </span>
          <span className="dtTileName">
            {name === demo ? "Demo video loop" : name}
          </span>
        </button>
      );
    },
  );
  const indexes =
    filter === "Videos"
      ? []
      : (filter === "All"
          ? groups.Shaders
          : (groups[filter] ?? groups.Shaders)
        ).filter((i) => {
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
      {...hold(library[i].title, () => visual(i))}
    >
      <span className="dtTileArt">
        <canvas data-shader={i} />
      </span>
      <span className="dtTileName">{library[i].title}</span>
    </button>
  ));
  const results = [...shaders, ...tiles];
  const missing = [...new Set(app.missing.map((slot) => slot.input.name))];
  return (
    <section
      className="dkPanel dkMedia"
      aria-label="Media library"
      style={{ opacity: app.audition ? 0.4 : 1 }}
    >
      <div className="dkMediaBody">
        <div className="dkMediaBar">
          <label className="dtSearch">
            <Search />
            <input
              type="search"
              placeholder="Search visuals and media"
              value={search}
              onChange={(e) => setSearch(e.target.value)}
            />
          </label>
          <span className="dtCount">
            {app.mediaRestoring
              ? "Restoring…"
              : app.mediaBusy
                ? "Saving…"
                : app.media.size + " imported"}
          </span>
          <div className="dtChips">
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
              onClick={() => pick("solid:" + color, "shader", undefined)}
              title="Replace the current slot with this solid colour"
            >
              <Check />
              Apply
            </button>
          </div>
        </div>
        <div className="dtTileGrid dkTileGrid">
          {results.length ? (
            results
          ) : (
            <p className="dtEmpty">No matches. Try a shorter search.</p>
          )}
        </div>
        <div className="dkMediaMore">
          {missing.map((name) => (
            <label className="dkRelink" key={name}>
              <span>Missing · {name}</span>
              <span className="dtFile">
                Relink
                <input
                  type="file"
                  accept="image/*,video/*"
                  onChange={(e) => {
                    const file = e.target.files?.[0];
                    if (file) void app.relink(name, file);
                    e.target.value = "";
                  }}
                />
              </span>
            </label>
          ))}
          <p className="dtHint">
            Hold a tile to audition on both screens. Release to restore, click
            to keep.
          </p>
          {held && (
            <span className="srOnly" role="status">
              Audition {held}
            </span>
          )}
          {app.hasVault && <MediaLibrary app={app} />}
        </div>
      </div>
    </section>
  );
}
