import { useEffect, useRef, useState, type PointerEvent } from "react";
import {
  Plus,
  Crop as CropIcon,
  SlidersHorizontal,
  Workflow,
  Grid2x2,
  Network,
  ChevronRight,
  ChevronLeft,
  EyeOff,
  X,
  Check,
  ArrowLeftRight,
} from "lucide-react";
import {
  center,
  pt,
  dist,
  project,
  outline,
  clamp,
  sub,
  type Point,
  type Warp,
} from "./geometry";
import { assigned, createSlot, type Slot } from "./document";
import { library } from "./library";
import { names } from "./catalog";
import { position, Pod, type Props } from "./controls";
import { Tune } from "./Tune";
import { Vault } from "./Vault";
import { Effects } from "./Effects";
import { Crop } from "./Crop";
import "./deck.css";
export function Deck({ app }: Props) {
  const mobile = app.portrait,
    p = app.doc.play,
    slots = p.slots,
    i = p.activeSlotIndex,
    s = app.slot,
    panel = app.panel,
    r = app.rect;
  const wipeRect = app.displayRect ?? r;
  const [stencil, mask] = useState(false),
    [context, inspect] = useState<Warp | null>(null),
    [over, hover] = useState<(Point & { slot: string }) | null>(null),
    [expanded, expand] = useState(true);
  const activeMask =
      panel === "Patch" && app.preferences.enableMaskMode && stencil,
    patch = panel === "Patch";
  const press = useRef({
      wasActive: false,
      origin: pt(0, 0),
      t: 0,
      timer: 0,
      moved: false,
      held: false,
    }),
    timeout = useRef(0);
  function wake() {
    if (mobile) return;
    expand(true);
    clearTimeout(timeout.current);
    timeout.current = window.setTimeout(() => expand(false), 5500);
  }
  useEffect(() => {
    wake();
    return () => {
      clearTimeout(timeout.current);
      clearTimeout(press.current.timer);
    };
  }, [panel, mobile]);
  useEffect(() => {
    const active = app.frame.querySelector<HTMLElement>(
      ".slotScroll .active, .slotFan .on",
    );
    active?.scrollIntoView({ block: "nearest", inline: "nearest" });
  }, [i, panel, expanded, app]);
  const select = (index: number) => {
    if (index !== i) app.edit("Select slot", () => (p.activeSlotIndex = index));
  };
  function change(step: number) {
    const item =
      library[
        (names.indexOf(s.input.name) + library.length + step) % library.length
      ];
    app.edit(item.title, () => {
      s.input = { ...s.input, kind: "shader", name: item.name };
      delete s.input.ext;
      s.name = item.title;
      delete s.apexAdjust.solidColorHex;
    });
  }
  function toggle(w: Warp, slot = s, action = "Toggle") {
    const ids = activeMask
      ? slot.maskWarpIDs
      : app.warps.filter((v) => assigned(slot, v)).map((v) => v.warpID);
    const has = ids.includes(w.warpID);
    const next =
      action === "Solo"
        ? [w.warpID]
        : action === "Hide" || (action === "Toggle" && has)
          ? ids.filter((id) => id !== w.warpID)
          : [...new Set([...ids, w.warpID])];
    app.edit(activeMask ? "Stencil" : "Patch " + slot.name, () => {
      if (activeMask) slot.maskWarpIDs = next;
      else {
        slot.selectedWarpIDs = next;
        slot.apexExplicitSelection = true;
      }
    });
    inspect(null);
  }
  const reorder = (index: number) =>
    app.edit("Move slot", () => {
      slots.splice(index, 0, slots.splice(i, 1)[0]);
      p.activeSlotIndex = index;
    });
  function end(e: PointerEvent<HTMLElement>, v: Slot, index: number) {
    clearTimeout(press.current.timer);
    hover(null);
    const a = press.current,
      b = position(e, app.frame),
      d = sub(b, a.origin);
    if (a.held) return;
    if (!a.moved) {
      if (a.wasActive) app.open("Slot");
      else select(index);
      return;
    }
    // Horizontal motion switches slots. Upward motion stays a patch,
    // even if the finger crosses another slot or the projected border.
    if (Math.abs(d.x) > 35 && Math.abs(d.y) < 30 && a.wasActive) {
      if (mobile) {
        if (slots.length > 1)
          select((index + (d.x < 0 ? 1 : -1) + slots.length) % slots.length);
        else app.toast("Use + to add another slot");
        return;
      }
      if (performance.now() - a.t < 350 && Math.abs(d.x) < 115) {
        change(d.x < 0 ? 1 : -1);
        return;
      }
    }
    if (mobile && d.y > -30) return;
    const w = app.hit(b.x, b.y);
    if (!mobile && Math.abs(d.x) < 28 && Math.abs(d.y) > 24) {
      select(clamp(index + Math.round(d.y / 60), 0, slots.length - 1));
      return;
    }
    if (w) {
      toggle(w, v);
      return;
    }
    if (
      b.x >= r.x - 24 &&
      b.x <= r.x + r.w + 24 &&
      b.y >= r.y - 24 &&
      b.y <= r.y + r.h + 24 &&
      Math.min(
        Math.abs(b.x - r.x),
        Math.abs(b.x - r.x - r.w),
        Math.abs(b.y - r.y),
        Math.abs(b.y - r.y - r.h),
      ) < 24
    ) {
      app.edit(
        "Background fill",
        () => (v.fillViewEnabled = !v.fillViewEnabled),
      );
      return;
    }
  }
  function slotButton(v: Slot, index: number) {
    return (
      <button
        className={index === i ? "slot active" : "slot"}
        key={v.slotID}
        title={v.name}
        aria-label={
          mobile
            ? "Slot " + (index + 1) + " of " + slots.length + ", " + v.name
            : v.name
        }
        onPointerDown={(e) => {
          if (!e.isPrimary) return;
          wake();
          app.begin();
          press.current.wasActive = i === index;
          e.currentTarget.setPointerCapture(e.pointerId);
          const a = press.current;
          a.origin = position(e, app.frame);
          a.t = performance.now();
          a.moved = false;
          a.held = false;
          a.timer = window.setTimeout(() => {
            a.held = true;
            select(index);
            app.open("Slot");
          }, 500);
        }}
        onPointerMove={(e) => {
          if (!e.currentTarget.hasPointerCapture(e.pointerId)) return;
          const q = position(e, app.frame);
          if (dist(q, press.current.origin) > 8) {
            press.current.moved = true;
            clearTimeout(press.current.timer);
            const delta = sub(q, press.current.origin);
            if (mobile && delta.y > -30) hover(null);
            else if (
              !mobile &&
              Math.abs(delta.x) < 28 &&
              Math.abs(delta.y) > 24
            ) {
              select(
                clamp(index + Math.round(delta.y / 60), 0, slots.length - 1),
              );
              hover(null);
            } else hover({ ...q, slot: v.slotID });
          }
        }}
        onPointerCancel={() => {
          clearTimeout(press.current.timer);
          hover(null);
        }}
        onPointerUp={(e) => {
          if (e.isPrimary) end(e, v, index);
        }}
        onClick={(e) => {
          if (!e.detail) i === index ? app.open("Slot") : select(index);
        }}
      >
        <canvas data-slot={v.slotID} />
        {!v.isVisible && <EyeOff />}
        {mobile ? (
          <span className="slotLabel">
            <small>
              <span className="prefix">Slot </span>
              {String(index + 1).padStart(2, "0")} /{" "}
              {String(slots.length).padStart(2, "0")}
            </small>
            <strong>{v.name}</strong>
          </span>
        ) : (
          <small>{String(index + 1).padStart(2, "0")}</small>
        )}
      </button>
    );
  }
  function reset() {
    const fresh = createSlot(s.name, s.input.name);
    app.edit("Reset visual", () =>
      Object.assign(s, {
        apexAdjust: fresh.apexAdjust,
        cropRect: fresh.cropRect,
        opacity: 1,
        fxStack: [],
        fxCropSplitIndex: 0,
        borderGlowEnabled: false,
      }),
    );
  }
  function replace() {
    app.open("Vault");
  }
  const routingSlot = over
    ? (slots.find((v) => v.slotID === over.slot) ?? s)
    : s;
  const isOn = (w: Warp) =>
    activeMask
      ? routingSlot.maskWarpIDs.includes(w.warpID)
      : assigned(routingSlot, w);
  return (
    <>
      {!app.focus && !panel && (
        <div className="glass deckTools">
          {(
            [
              ["Vault", Grid2x2],
              ["Tune", SlidersHorizontal],
              ["Crop", CropIcon],
              ["FX", Workflow],
            ] as const
          ).map(([name, Icon]) => (
            <button key={name} onClick={() => app.open(name)}>
              <Icon />
              {name}
              {name === "FX" && s.fxStack.length > 0 && <i />}
            </button>
          ))}
        </div>
      )}
      {((!panel && !app.focus) || patch) && (
        <div
          className={
            mobile
              ? "capsule glass" + (app.left ? " opposite" : "")
              : "slots " + (expanded || over || patch ? "expanded" : "")
          }
          onPointerEnter={wake}
          onPointerDown={wake}
        >
          <button
            className="glass"
            title="Add slot"
            onClick={() => app.open("Add slot")}
          >
            <Plus />
          </button>
          {mobile ? (
            slotButton(s, i)
          ) : (
            <div className="slotScroll">{slots.map(slotButton)}</div>
          )}
          <button
            className={"glass " + (patch ? "on" : "")}
            title="Patch"
            onClick={() => app.open(patch ? "" : "Patch")}
          >
            <Network />
          </button>
        </div>
      )}
      {(over || patch) && (
        <>
          <svg className="tethers">
            <rect
              x={r.x + 2}
              y={r.y + 2}
              width={r.w - 4}
              height={r.h - 4}
              stroke="var(--cyan)"
              strokeDasharray="6 6"
              fill="none"
            />
            {app.warps.map((w) => {
              const q = project(center(w), r),
                a =
                  over ??
                  (mobile
                    ? pt(
                        app.frame.clientWidth / 2 + (app.left ? 48 : -48),
                        app.frame.clientHeight - 65,
                      )
                    : pt(
                        app.frame.clientWidth - 40,
                        app.frame.clientHeight / 2,
                      ));
              return (
                <g key={w.warpID}>
                  <polygon
                    points={outline(w)
                      .map((p) => project(p, r))
                      .map((p) => p.x + "," + p.y)
                      .join(" ")}
                    fill={isOn(w) ? "#22d3ee22" : "#0005"}
                    stroke={isOn(w) ? "var(--cyan)" : "#fff9"}
                  />
                  {isOn(w) && (
                    <path
                      d={
                        mobile
                          ? `M${a.x},${a.y} C${a.x} ${a.y - 60} ${q.x} ${q.y + 60} ${q.x} ${q.y}`
                          : `M${a.x},${a.y} C${a.x - 80} ${a.y} ${q.x + 80} ${q.y} ${q.x} ${q.y}`
                      }
                      fill="none"
                      stroke="var(--cyan)"
                      strokeWidth="1.5"
                    />
                  )}
                </g>
              );
            })}
          </svg>
          {app.warps.map((w, k) => {
            const q = project(center(w), r);
            return (
              <button
                key={w.warpID}
                title={"Patch surface " + (k + 1)}
                style={{ left: q.x, top: q.y }}
                className={"badge glass " + (isOn(w) ? "on" : "")}
                onPointerDown={() => {
                  press.current.held = false;
                  press.current.timer = window.setTimeout(() => {
                    press.current.held = true;
                    inspect(w);
                  }, 450);
                }}
                onPointerUp={() => clearTimeout(press.current.timer)}
                onPointerCancel={() => clearTimeout(press.current.timer)}
                onContextMenu={(e) => {
                  e.preventDefault();
                  inspect(w);
                }}
                onClick={() => {
                  if (!press.current.held) toggle(w);
                }}
              >
                {isOn(w) ? <Check /> : <Plus />}
                {k + 1}
              </button>
            );
          })}
        </>
      )}
      {patch && (
        <div className="glass patch">
          <div className="row scroll">
            <button
              className={!activeMask ? "on" : ""}
              onClick={() => mask(false)}
            >
              Patch
            </button>
            {app.preferences.enableMaskMode &&
              ["Mask", "Cutout"].map((k, j) => (
                <button
                  key={k}
                  className={activeMask && s.maskInverse === !!j ? "on" : ""}
                  onClick={() => {
                    mask(true);
                    app.edit(k, () => (s.maskInverse = !!j));
                  }}
                >
                  {k}
                </button>
              ))}
            <button
              aria-label="Close patch"
              onClick={() => {
                inspect(null);
                app.open("");
              }}
            >
              <X />
            </button>
          </div>
          <div className="row scroll">
            {[true, false].map((all) => (
              <button
                key={String(all)}
                onClick={() =>
                  app.edit("Routing", () => {
                    if (activeMask)
                      s.maskWarpIDs = all ? app.warps.map((w) => w.warpID) : [];
                    else {
                      s.selectedWarpIDs = [];
                      s.apexExplicitSelection = !all;
                    }
                  })
                }
              >
                {all ? "All" : "Clear"}
              </button>
            ))}
            <button
              className={s.fillViewEnabled ? "on" : ""}
              onClick={() =>
                app.edit(
                  "Background fill",
                  () => (s.fillViewEnabled = !s.fillViewEnabled),
                )
              }
            >
              Background fill
            </button>
          </div>
          {context && (
            <div className="row">
              {["Solo", "Assign", "Hide"].map((k) => (
                <button key={k} onClick={() => toggle(context, s, k)}>
                  {k}
                </button>
              ))}
            </div>
          )}
        </div>
      )}
      {panel === "Slot" && (
        <>
          {(mobile || app.focus) && (
            <button
              className="closeFan"
              aria-label="Dismiss slots"
              onClick={() => app.open("")}
            />
          )}
          <Pod app={app} title={s.name} className="slotPanel">
            {(mobile || app.focus) && (
              <div className="slotFan">
                {app.focus && (
                  <button onClick={() => app.open("Add slot")}>
                    <Plus />
                    Add slot
                  </button>
                )}
                {slots.map((item, index) => (
                  <button
                    key={item.slotID}
                    className={i === index ? "on" : ""}
                    aria-pressed={i === index}
                    aria-label={`Select slot ${index + 1}, ${item.name}${item.isVisible ? "" : ", hidden"}`}
                    onClick={() => {
                      select(index);
                      app.open("");
                    }}
                  >
                    <canvas data-slot={item.slotID} />
                    {!item.isVisible && <EyeOff size={22} />}
                    <small>{String(index + 1).padStart(2, "0")}</small>
                  </button>
                ))}
              </div>
            )}
            <div className="row">
              <button title="Previous shader" onClick={() => change(-1)}>
                <ChevronLeft />
              </button>
              <button onClick={replace}>Replace visual</button>
              <button title="Next shader" onClick={() => change(1)}>
                <ChevronRight />
              </button>
            </div>
            <div className="slotOptions">
              <button
                onClick={() =>
                  app.edit("Duplicate slot", () => {
                    const copy = structuredClone(s);
                    copy.slotID = crypto.randomUUID();
                    slots.splice(i + 1, 0, copy);
                    p.activeSlotIndex++;
                  })
                }
              >
                Duplicate
              </button>
              <button
                onClick={() =>
                  app.edit("Visibility", () => (s.isVisible = !s.isVisible))
                }
              >
                {s.isVisible ? "Hide" : "Show"}
              </button>
              <button disabled={!i} onClick={() => reorder(i - 1)}>
                Backward
              </button>
              <button
                disabled={i === slots.length - 1}
                onClick={() => reorder(i + 1)}
              >
                Forward
              </button>
              <button onClick={reset}>Reset visual</button>
              <button
                className="danger"
                disabled={slots.length === 1}
                onClick={() =>
                  app.edit("Delete slot", () => {
                    slots.splice(i, 1);
                    p.activeSlotIndex = Math.min(i, slots.length - 1);
                    for (const c of p.show.clips)
                      if (c.sceneID === p.show.activeSceneID) {
                        c.apexParamLanes = c.apexParamLanes.filter(
                          (l) => l.slotID !== s.slotID,
                        );
                        c.apexFXLanes = c.apexFXLanes?.filter(
                          (l) => l.slotID !== s.slotID,
                        );
                      }
                    app.open("");
                  })
                }
              >
                Delete
              </button>
            </div>
          </Pod>
        </>
      )}
      {panel === "Tune" && <Tune app={app} />}
      {panel === "Crop" && <Crop app={app} />}
      {panel === "FX" && <Effects app={app} />}
      {(panel === "Vault" || panel === "Add slot") && <Vault app={app} />}
      {panel !== "Crop" && app.monitor === "Split" && (
        <button
          className="wipe"
          aria-label="Split wipe"
          style={{
            left: wipeRect.x + app.wipe * wipeRect.w,
            top: wipeRect.y,
            height: wipeRect.h,
          }}
          onPointerDown={(e) => e.currentTarget.setPointerCapture(e.pointerId)}
          onPointerMove={(e) => {
            if (e.currentTarget.hasPointerCapture(e.pointerId)) {
              app.wipe = clamp(
                (position(e, app.frame).x - wipeRect.x) / wipeRect.w,
              );
              app.refresh();
            }
          }}
        >
          <ArrowLeftRight />
        </button>
      )}
    </>
  );
}
