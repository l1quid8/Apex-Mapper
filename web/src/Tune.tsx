import { useEffect, useRef, useState, type PointerEvent } from "react";
import {
  Grip,
  SlidersVertical,
  Crosshair,
  X,
  Plus,
  Shuffle,
} from "lucide-react";
import { params, value, setValue, type Param } from "./timeline";
import { position, type Props } from "./controls";
import { clamp, pt, sub, type Point } from "./geometry";
import { AnimateButton } from "./AnimateButton";
import { animated, setAnimated } from "./desk/keys";
import "./desktop-tune-animate.css";
const presets = [
  [1, 0.35, 0.45, 0.15, 0, 0.9, 0.9],
  [1, 0.72, 0.72, 0.65, 0.38, 1, 1],
  [0.92, -0.45, 0.28, 0.45, 0.74, 0.78, 0.82],
];
const custom: number[][] = [];
const axes: Param[][] = [
  ["hue", "saturation"],
  ["speed", "density"],
  ["brightness", "glow"],
];
const title = (k: Param) => k[0].toUpperCase() + k.slice(1);
export function Tune({
  app,
  animate = false,
  onClose,
}: Props & { animate?: boolean; onClose?: () => void }) {
  const [axis, choose] = useState(0),
    [mixer, toggle] = useState(app.focus),
    [detail, inspect] = useState<Param | null>(null),
    [pos, place] = useState<Point | null>(null);
  const drag = useRef(pt(0, 0)),
    opacity = useRef(false),
    angle = useRef(0),
    s = app.slot,
    [x, y] = axes[axis];
  useEffect(() => app.refresh(), [pos, mixer, detail]);
  useEffect(() => {
    if (!pos) return;
    const ro = new ResizeObserver(() => {
      const node = app.frame.querySelector<HTMLElement>(".tuner");
      if (!node) return;
      const x = clamp(pos.x, 0, app.frame.clientWidth - node.offsetWidth);
      const y = clamp(pos.y, 0, app.frame.clientHeight - node.offsetHeight);
      if (x !== pos.x || y !== pos.y) place(pt(x, y));
    });
    ro.observe(app.frame);
    return () => ro.disconnect();
  }, [pos, app]);
  function read(k: Param) {
    return k === "opacity" ? s.opacity : s.apexAdjust[k];
  }
  const target = (k: Param) =>
    ({ slotID: s.slotID, kind: "param", param: k }) as const;
  // Desktop sliders show the curve under the playhead when the value is animated.
  function norm(k: Param) {
    return (
      (animate ? animated(app, target(k))?.value : undefined) ?? value(s, k)
    );
  }
  function shown(k: Param) {
    const a = animate ? animated(app, target(k)) : undefined;
    return a ? (k === "speed" ? a.value * 2 - 1 : a.value) : read(k);
  }
  function display(k: Param) {
    return (
      Math.round(shown(k) * (k === "hue" ? 360 : 100)) +
      (k === "hue" ? "°" : "")
    );
  }
  function apply(values: number[]) {
    app.edit("Adjust preset", () =>
      params.forEach((k, i) =>
        setValue(s, k, k === "speed" ? (values[i] + 1) / 2 : values[i]),
      ),
    );
  }
  function xy(e: PointerEvent<HTMLDivElement>, start = false) {
    if (!start && !e.currentTarget.hasPointerCapture(e.pointerId)) return;
    const r = e.currentTarget.getBoundingClientRect(),
      dx = (e.clientX - r.left) / r.width - 0.5,
      dy = (e.clientY - r.top) / r.height - 0.5;
    if (start) {
      app.begin();
      e.currentTarget.setPointerCapture(e.pointerId);
      opacity.current = Math.hypot(dx, dy) > 0.415;
      angle.current = Math.atan2(dx, -dy);
    }
    if (opacity.current) {
      if (start || Math.hypot(dx, dy) < 0.15) return;
      const next = Math.atan2(dx, -dy),
        delta = next - angle.current;
      angle.current = next;
      const turns =
        Math.atan2(Math.sin(delta), Math.cos(delta)) / (2 * Math.PI);
      if (animate)
        setAnimated(
          app,
          s,
          target("opacity"),
          clamp(norm("opacity") + turns),
          "Opacity",
        );
      else app.edit("Opacity", () => (s.opacity = clamp(s.opacity + turns)));
    } else if (animate) {
      setAnimated(app, s, target(x), clamp(0.5 + dx / 0.58), x + " × " + y);
      setAnimated(app, s, target(y), clamp(0.5 - dy / 0.58), x + " × " + y);
    } else
      app.edit(x + " × " + y, () => {
        setValue(s, x, 0.5 + dx / 0.58);
        setValue(s, y, 0.5 - dy / 0.58);
      });
  }
  function slider(k: Param) {
    return (
      <input
        type="range"
        min={0}
        max={1}
        step={0.001}
        value={norm(k)}
        aria-label={k}
        onPointerDown={app.begin}
        onChange={(e) =>
          animate
            ? setAnimated(app, s, target(k), +e.target.value, k)
            : app.edit(k, () => setValue(s, k, +e.target.value))
        }
      />
    );
  }
  function animateBtn(k: Param) {
    return animate ? (
      <AnimateButton app={app} slot={s} target={target(k)} label={title(k)} />
    ) : null;
  }
  return (
    <section
      className="glass tuner"
      style={
        pos
          ? { left: pos.x, top: pos.y, bottom: "auto", transform: "none" }
          : undefined
      }
    >
      <header className="row">
        <button
          title="Move tuner"
          onPointerDown={(e) => {
            e.currentTarget.setPointerCapture(e.pointerId);
            const el = e.currentTarget.parentElement!.parentElement!,
              r = el.getBoundingClientRect();
            drag.current = sub(
              position(e, app.frame),
              position({ clientX: r.left, clientY: r.top }, app.frame),
            );
          }}
          onPointerMove={(e) => {
            if (e.currentTarget.hasPointerCapture(e.pointerId)) {
              const el = e.currentTarget.parentElement!.parentElement!,
                p = sub(position(e, app.frame), drag.current);
              place(
                pt(
                  clamp(p.x, 0, app.frame.clientWidth - el.offsetWidth),
                  clamp(p.y, 0, app.frame.clientHeight - el.offsetHeight),
                ),
              );
            }
          }}
        >
          <Grip />
        </button>
        <strong>{detail ?? "Tune"}</strong>
        <button
          title={mixer ? "XY pad" : "Precision mixer"}
          onClick={() => {
            inspect(null);
            toggle(!mixer);
          }}
        >
          {mixer ? <Crosshair /> : <SlidersVertical />}
        </button>
        <button
          aria-label="Close tuner"
          onClick={() =>
            detail ? inspect(null) : onClose ? onClose() : app.open("")
          }
        >
          <X />
        </button>
      </header>
      {detail ? (
        <>
          <canvas data-raw="true" />
          <code>
            {detail} {display(detail)}
          </code>
          {animate ? (
            <div className="dtTuneDetail">
              {slider(detail)}
              {animateBtn(detail)}
            </div>
          ) : (
            slider(detail)
          )}
          {!animate && (
            <button onClick={() => app.animate(detail)}>
              Animate in timeline
            </button>
          )}
        </>
      ) : mixer ? (
        <div className="mixer">
          {params.map((k) => (
            <div key={k}>
              <code>{display(k)}</code>
              {slider(k)}
              <button title={k} onClick={() => inspect(k)}>
                {k.slice(0, 3)}
              </button>
              {animateBtn(k)}
            </div>
          ))}
        </div>
      ) : (
        <>
          <div className="row">
            {["Hue / Sat", "Spd / Dns", "Bri / Glow"].map((label, i) => (
              <button
                key={i}
                className={axis === i ? "on" : ""}
                onClick={() => choose(i)}
              >
                {label}
              </button>
            ))}
          </div>
          <div
            className="pad"
            style={{
              background:
                "conic-gradient(var(--volt) " +
                norm("opacity") * 360 +
                "deg,#ffffff18 0)",
            }}
            onPointerDown={(e) => xy(e, true)}
            onPointerMove={(e) => xy(e)}
          >
            <div>
              <i
                style={{
                  left: norm(x) * 100 + "%",
                  top: (1 - norm(y)) * 100 + "%",
                }}
              />
            </div>
          </div>
          <div className="row">
            {[x, y, "opacity" as Param].map((k) => {
              const b = (
                <button className="param" key={k} onClick={() => inspect(k)}>
                  {k}
                  <code>{display(k)}</code>
                </button>
              );
              return animate ? (
                <span className="dtTuneParam" key={k}>
                  {b}
                  {animateBtn(k)}
                </span>
              ) : (
                b
              );
            })}
          </div>
        </>
      )}
      <div className="row scroll presets">
        {[...presets, ...custom].map((v, i) => (
          <button key={i} onClick={() => apply(v)}>
            {i < 3 ? "ABC"[i] : "Custom " + (i - 2)}
          </button>
        ))}
        <button
          title="Save custom"
          onClick={() => {
            custom.push(params.map(read));
            app.toast("Saved Custom " + custom.length);
          }}
        >
          <Plus />
        </button>
        <button
          title="Random"
          onClick={() =>
            apply([
              s.opacity,
              ...[
                [-0.75, 0.95],
                [0.15, 0.9],
                [0, 0.85],
                [0, 1],
                [0.35, 1],
                [0.45, 0.85],
              ].map(([a, b]) => a + Math.random() * (b - a)),
            ])
          }
        >
          <Shuffle />
        </button>
      </div>
      <div className="row">
        {["Projector", "Raw", "Split"].map((v) => (
          <button
            className={app.monitor === v ? "on" : ""}
            key={v}
            onClick={() => {
              app.monitor = v;
              app.refresh();
            }}
          >
            {v}
          </button>
        ))}
      </div>
    </section>
  );
}
