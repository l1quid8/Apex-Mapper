// Human names and slider-matching readouts for timeline lanes. Curve values
// are normalized 0…1; each formatter maps them back to the numbers and units
// the Tune, Mixer and FX sliders display, so a lane and its slider agree.
import { effects, spec, type Dial, type Spec } from "../catalog";
import { dialOf, isFX, type AnyLane } from "../timeline";

const unit = (v: number) =>
  Number.isFinite(v) ? Math.min(1, Math.max(0, v)) : 0;
/** Rounds and drops the sign of a negative zero. */
const whole = (v: number) => Math.round(v) || 0;
const percent = (v: number) => whole(v * 100) + "%";
const signed = (v: number) => {
  const n = whole(v);
  return n > 0 ? "+" + n : String(n);
};

/** "warp_amount" or "spinRate" → "Warp Amount" / "Spin Rate". */
function words(key: string) {
  return key
    .replace(/^fx[_-]?/i, "")
    .replace(/([a-z0-9])([A-Z])/g, "$1 $2")
    .split(/[_\-\s]+/)
    .filter(Boolean)
    .map((w) => w[0].toUpperCase() + w.slice(1))
    .join(" ");
}

/** The catalog effect for a lane, accepting the same kind aliases the renderer does. */
function effectOf(kind: string): Spec | undefined {
  return (
    effects.find((e) => e.kind === kind) ??
    spec({ kind, isEnabled: true, params: {} })
  );
}

function fxParts(effect: string, key: string): [Spec?, Dial?] {
  const pair = dialOf({ id: "", slotID: "", effect, key, keyframes: [] });
  if (pair) return pair;
  const e = effectOf(effect);
  if (!e) return [];
  return (
    dialOf({ id: "", slotID: "", effect: e.kind, key, keyframes: [] }) ?? [e]
  );
}

export function laneLabel(lane: AnyLane): string {
  if (!isFX(lane)) return words(lane.param) || "Parameter";
  const [e, d] = fxParts(lane.effect, lane.key);
  return (
    (e?.label ?? (words(lane.effect) || "Effect")) +
    " " +
    (d?.label ?? (words(lane.key) || "Amount"))
  );
}

export function laneFormat(lane: AnyLane): (value: number) => string {
  if (!isFX(lane)) {
    const p = lane.param;
    if (p === "hue") return (v) => whole(unit(v) * 360) + "°";
    // Tune shows the raw −1…1 speed ×100; the curve stores it as 0…1.
    if (p === "speed") return (v) => signed((unit(v) * 2 - 1) * 100);
    return (v) => percent(unit(v));
  }
  const [e, d] = fxParts(lane.effect, lane.key);
  if (!e || !d || d.key === "intensity") return (v) => percent(unit(v));
  const raw = (v: number) => d.min + unit(v) * (d.max - d.min);
  // Mirrors the display rules of the FX slider in Effects.tsx.
  if (d.key === "tiles" || d.key === "slices")
    return (v) => String(whole(raw(v)));
  if (d.key === "zoom") return (v) => raw(v).toFixed(1) + "×";
  const factor =
    d.key === "radius" ? 12.5 : d.key === "speed" && e.code === 3 ? 50 : 100;
  return d.min < 0
    ? (v) => signed(raw(v) * factor)
    : (v) => String(whole(raw(v) * factor));
}
