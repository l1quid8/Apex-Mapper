import { useEffect, useRef, useState } from "react";
import {
  ArrowLeft,
  ArrowRight,
  Scissors,
  Trash2,
  X,
  Plus,
  ArrowLeftRight,
  CircleHelp,
} from "lucide-react";
import { effects, spec, moveFX, dials, type Spec } from "./catalog";
import { AnimateButton } from "./AnimateButton";
import { animated, fromCurve, setAnimated } from "./desk/keys";
import type { Props } from "./controls";
import { SlidePad } from "./SlidePad";
export function Effects({
  app,
  animate = false,
  onClose,
}: Props & { animate?: boolean; onClose?: () => void }) {
  const s = app.slot,
    list = s.fxStack,
    gate = s.fxCropSplitIndex;
  const [index, focus] = useState(app.focus ? list.length - 1 : -1),
    [palette, pick] = useState(app.focus && !list.length ? "Post" : ""),
    [help, explain] = useState(false),
    [drag, setDrag] = useState(-1);
  const origin = useRef({ x: 0, y: 0, moved: false });
  useEffect(() => app.refresh(), [index, palette, help]);
  const item = list[index],
    def = item && spec(item);
  function add(e: Spec) {
    const pre = palette === "Pre",
      at = pre ? gate : list.length;
    app.edit("Add " + e.label, () => {
      const params: Record<string, number> = { intensity: e.intensity };
      if (e.key) params[e.key] = e.initial;
      list.splice(at, 0, { kind: e.kind, isEnabled: true, params });
      if (pre) s.fxCropSplitIndex++;
    });
    focus(at);
    pick("");
  }
  function remove(i: number) {
    app.edit("Remove FX", () => {
      list.splice(i, 1);
      if (i < gate) s.fxCropSplitIndex--;
    });
    focus(app.focus ? Math.min(i, list.length - 1) : -1);
    if (app.focus && !list.length) pick("Post");
  }
  function move(i: number, to: number, pre: boolean) {
    const change = Number(pre) - Number(i < gate);
    app.edit(
      change ? "Crop gate · " + gate + " → " + (gate + change) : "Reorder FX",
      () => moveFX(s, i, to, pre),
    );
    focus(to);
  }
  function node(i: number) {
    const fx = list[i];
    return (
      <button
        key={i}
        data-node={i}
        className={
          (index === i ? "on " : "") +
          (drag === i ? "held " : "") +
          (!fx.isEnabled ? "bypass" : "")
        }
        onPointerDown={(e) => {
          e.currentTarget.setPointerCapture(e.pointerId);
          origin.current = { x: e.clientX, y: e.clientY, moved: false };
          setDrag(i);
        }}
        onPointerMove={(e) => {
          if (!e.currentTarget.hasPointerCapture(e.pointerId)) return;
          const dx = e.clientX - origin.current.x,
            dy = e.clientY - origin.current.y;
          if (Math.hypot(dx, dy) > 7) {
            origin.current.moved = true;
            const rail = e.currentTarget.parentElement!,
              bounds = rail.getBoundingClientRect();
            if (e.clientX < bounds.left + 32) rail.scrollLeft -= 16;
            if (e.clientX > bounds.right - 32) rail.scrollLeft += 16;
            e.currentTarget.style.transform =
              "translate(" +
              dx +
              "px," +
              Math.max(-12, Math.min(12, dy)) +
              "px)";
            e.currentTarget.style.color = dy < -60 ? "var(--red)" : "";
          }
        }}
        onPointerCancel={(e) => {
          e.currentTarget.style.cssText = "";
          setDrag(-1);
        }}
        onPointerUp={(e) => {
          e.currentTarget.style.cssText = "";
          setDrag(-1);
          if (!origin.current.moved) return;
          if (e.clientY < origin.current.y - 60) return remove(i);
          const track = e.currentTarget.parentElement!,
            mid = (v: Element) => {
              const r = v.getBoundingClientRect();
              return r.left + r.width / 2;
            };
          const before = (node: Element) => {
            const r = node.getBoundingClientRect();
            if (animate && e.clientY < r.top) return true;
            if (animate && e.clientY > r.bottom) return false;
            return e.clientX < mid(node);
          };
          const pre = before(track.querySelector(".gate")!);
          const to = [...track.querySelectorAll("[data-node]")].filter(
            (v) => v !== e.currentTarget && !before(v),
          ).length;
          move(i, to, pre);
        }}
        onClick={(e) => {
          if (!e.detail || !origin.current.moved) {
            focus(i);
            pick("");
          }
        }}
      >
        {spec(fx)?.label ?? fx.kind}
      </button>
    );
  }
  function slider(key: string, min: number, max: number, initial: number) {
    const dial =
      animate && def ? dials(def).find((d) => d.key === key) : undefined;
    const target =
      dial && def
        ? ({ slotID: s.slotID, kind: "fx", effect: def.kind, key } as const)
        : undefined;
    // Desktop dials show the curve under the playhead when animated.
    const curve = target && animated(app, target);
    const val =
        curve && dial
          ? fromCurve(key, curve.value, dial)
          : (item.params[key] ?? initial),
      integer = ["slices", "tiles"].includes(key);
    const display = integer
      ? val
      : key === "zoom"
        ? val.toFixed(1) + "×"
        : Math.round(
            val *
              (key === "radius"
                ? 12.5
                : key === "speed" && def?.code === 3
                  ? 50
                  : 100),
          );
    const row = (
      <label key={key}>
        {dial?.label ?? (key === "intensity" ? "Amount" : key)}{" "}
        <code>{display}</code>
        <input
          type="range"
          min={min}
          max={max}
          step={integer ? 1 : 0.01}
          value={val}
          onPointerDown={app.begin}
          onChange={(e) =>
            target && dial && animated(app, target)
              ? setAnimated(
                  app,
                  s,
                  target,
                  (+e.target.value - dial.min) / (dial.max - dial.min),
                  "FX " + key,
                )
              : app.edit(
                  "FX " + key,
                  () => (item.params[key] = +e.target.value),
                )
          }
        />
      </label>
    );
    return dial && def && target ? (
      <div className="dtFxDial" key={key}>
        {row}
        <AnimateButton
          app={app}
          slot={s}
          target={target}
          label={def.label + " " + dial.label}
        />
      </div>
    ) : (
      row
    );
  }
  return (
    <section className="glass effects">
      <header className="row">
        <strong>{app.focus ? "Effects" : "Signal flow"}</strong>
        <button title="About FX and crop" onClick={() => explain(!help)}>
          <CircleHelp />
        </button>
        <button
          aria-label="Close effects"
          onClick={() => (onClose ? onClose() : app.open(""))}
        >
          <X />
        </button>
      </header>
      {help && (
        <>
          <div className="gateStudy">
            {["Pre", "Post"].map((where) => (
              <figure key={where}>
                <canvas data-example={where} />
                <figcaption>
                  {where === "Pre"
                    ? "Tile → Center crop"
                    : "Center crop → Tile"}
                </figcaption>
              </figure>
            ))}
          </div>
          <p>
            Pre-crop effects shape the full source. Post-crop effects repeat or
            distort the cropped region. Drag a node over the scissors to
            compare. Flick up to remove.
          </p>
        </>
      )}
      {palette ? (
        <div className="palette">
          {(!app.focus || list.length > 0 || palette === "Pre") && (
            <strong>{palette}-crop</strong>
          )}
          {effects.map((e) => (
            <button key={e.kind} onClick={() => add(e)}>
              {e.label}
            </button>
          ))}
        </div>
      ) : (
        item && (
          <div className="params">
            {def?.code === 11 && <SlidePad app={app} item={item} />}
            {def &&
              (animate ? (
                dials(def).map((d) =>
                  slider(
                    d.key,
                    d.min,
                    d.max,
                    d.key === "intensity"
                      ? def.intensity
                      : d.key === def.key
                        ? def.initial
                        : 0,
                  ),
                )
              ) : (
                <>
                  {![2, 7, 8, 9, 11].includes(def.code) &&
                    slider(def.key, def.min, def.max, def.initial)}
                  {[3, 7, 8, 9].includes(def.code) &&
                    slider("intensity", 0, 1, def.intensity)}
                </>
              ))}
            <div className="row scroll">
              <button
                onClick={() =>
                  app.edit(
                    "Bypass FX",
                    () => (item.isEnabled = !item.isEnabled),
                  )
                }
              >
                {item.isEnabled ? "Bypass" : "Enable"}
              </button>
              <button
                title="Earlier"
                disabled={index === 0 || index === gate}
                onClick={() => move(index, index - 1, index < gate)}
              >
                <ArrowLeft />
              </button>
              <button
                title="Later"
                disabled={index === gate - 1 || index === list.length - 1}
                onClick={() => move(index, index + 1, index < gate)}
              >
                <ArrowRight />
              </button>
              <button
                title="Cross crop gate"
                onClick={() =>
                  move(index, index < gate ? gate - 1 : gate, index >= gate)
                }
              >
                <ArrowLeftRight /> {index < gate ? "Post" : "Pre"}
              </button>
              <button
                title="Remove FX"
                className="danger"
                onClick={() => remove(index)}
              >
                <Trash2 />
              </button>
            </div>
          </div>
        )
      )}
      <div className="row scroll lens">
        {["Projector", "Raw", "Split"].map((v) => (
          <button
            key={v}
            aria-pressed={app.monitor === v}
            className={app.monitor === v ? "on" : ""}
            onClick={() => {
              app.monitor = v;
              app.refresh();
            }}
          >
            {v}
          </button>
        ))}
      </div>
      {app.focus && !list.length && !help ? (
        <button className="moreRouting" onClick={() => explain(true)}>
          Choose when to crop
        </button>
      ) : (
        <div className="row scroll signal">
          <small>Source</small>
          {list.slice(0, gate).map((_, i) => node(i))}
          <button title="Add pre-crop effect" onClick={() => pick("Pre")}>
            <Plus />
            Pre
          </button>
          <button className="gate" onClick={() => explain(!help)}>
            <Scissors /> Crop
          </button>
          <button title="Add post-crop effect" onClick={() => pick("Post")}>
            <Plus />
            Post
          </button>
          {list.slice(gate).map((_, i) => node(i + gate))}
          <small>Warp</small>
        </div>
      )}
    </section>
  );
}
