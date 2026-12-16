// Bench for LaneRow: one hue lane on a 2-second clip, then the same clip split
// in half so both pieces share the row, shown collapsed and expanded on the
// same 240 px/s axis. A plain-text dump for tests follows each mode (a fourth
// column is the bend of the segment leaving that key, when it has one).
import { useState } from "react";
import type { Clip, Lane } from "../../document";
import type { Studio } from "../../store";
import { TICKS, type TimeScale } from "../contracts";
import { LaneRow } from "../timeline/LaneRow";

type Key = Lane["keyframes"][number];
type LaneDef = Omit<Lane, "keyframes">;
type Sets = Record<string, Key[]>;
const GAP = 0.001;
const clamp = (v: number, lo = 0, hi = 1) => Math.min(hi, Math.max(lo, v));
const scale: TimeScale = { pxPerSecond: 240 };
const format = (v: number) => Math.round(v * 360) + "°";
const whole = 2 * TICKS;
// A half-second lead-in so the row starts away from the page edge (120 px).
const LEAD = TICKS / 2;

// The lane's rules, as the keyframe engine will enforce them: times sorted,
// first at 0, last at 1, interior keys strictly between their neighbours.
function moveKey(keys: Key[], id: string, time: number, value: number) {
  const i = keys.findIndex((k) => k.id === id);
  if (i < 0) return keys;
  const last = keys.length - 1;
  const t =
    i === 0
      ? 0
      : i === last
        ? 1
        : clamp(time, keys[i - 1].time + GAP, keys[i + 1].time - GAP);
  return keys.map((k, j) =>
    j === i
      ? { ...k, time: Math.round(t * 1e6) / 1e6, value: clamp(value) }
      : k,
  );
}
function addKey(keys: Key[], time: number, value: number) {
  const near = keys.find((k) => Math.abs(k.time - time) < GAP);
  if (near) return moveKey(keys, near.id, near.time, value);
  if (time <= 0 || time >= 1) return keys;
  const id = "k" + (Math.max(...keys.map((k) => Number(k.id.slice(1)))) + 1);
  return [...keys, { id, time, value: clamp(value) }].sort(
    (a, b) => a.time - b.time,
  );
}
// Bends belong to the segment leaving a key; the last key has none.
function bendKey(keys: Key[], id: string, bend: number) {
  const i = keys.findIndex((k) => k.id === id);
  if (i < 0 || i === keys.length - 1) return keys;
  return keys.map((k, j) => {
    if (j !== i) return k;
    const { bend: _old, ...rest } = k;
    const b = clamp(bend, -1, 1);
    return Math.abs(b) < 1e-6 ? rest : { ...rest, bend: b };
  });
}
function deleteKey(keys: Key[], id: string) {
  const i = keys.findIndex((k) => k.id === id);
  return i > 0 && i < keys.length - 1 ? keys.filter((k) => k.id !== id) : keys;
}

const SEED: Key[] = [
  { id: "k1", time: 0, value: 0.2 },
  { id: "k2", time: 0.25, value: 0.5 },
  { id: "k3", time: 0.27, value: 1 },
  { id: "k4", time: 1, value: 0.2 },
];
// The clip cut in two at 0.4 of its length. Each piece keeps only the keys on
// its own side of the cut, with the value at the cut pinned to each end, and
// a bend on every segment so both halves draw handles across the seam.
const CUT = 0.4;
const LEFT: Key[] = [
  { id: "l1", time: 0, value: 0.2, bend: 0.3 },
  { id: "l2", time: 0.625, value: 0.5, bend: -0.25 },
  { id: "l3", time: 0.675, value: 1 },
  { id: "l4", time: 1, value: 0.38 },
];
const RIGHT: Key[] = [
  { id: "r1", time: 0, value: 0.38, bend: 0.2 },
  { id: "r2", time: 0.55, value: 0.2, bend: -0.35 },
  { id: "r3", time: 1, value: 0.6 },
];
const INITIAL: Sets = {
  "lane-hue": SEED,
  "lane-left": LEFT,
  "lane-right": RIGHT,
};

const def = (id: string): LaneDef => ({ id, slotID: "slot", param: "hue" });
const clipOf = (id: string, ticks: number, keys: Key[]): Clip => ({
  id: "clip-" + id,
  sceneID: "scene",
  durationTicks: ticks,
  sourceStartTicks: 0,
  apexParamLanes: [{ ...def(id), keyframes: keys }],
});

export default function LaneRowLab({ app }: { app: Studio }) {
  const [sets, setSets] = useState<Sets>(INITIAL);
  const [split, setSplit] = useState(false);
  const [gestures, setGestures] = useState({ begin: 0, end: 0 });
  const [selected, setSelected] = useState<string | null>(null);
  const edit = (id: string, fn: (ks: Key[]) => Key[]) =>
    setSets((s) => (s[id] ? { ...s, [id]: fn(s[id]) } : s));

  const left = clipOf("lane-left", whole * CUT, sets["lane-left"]);
  const right = clipOf("lane-right", whole * (1 - CUT), sets["lane-right"]);
  const single = clipOf("lane-hue", whole, sets["lane-hue"]);
  const entries = (split ? [left, right] : [single]).map((clip, i) => ({
    clip,
    lane: clip.apexParamLanes[0],
    startTicks: LEAD + (i === 0 ? 0 : left.durationTicks),
  }));
  const row = (name: string, expanded: boolean) => (
    <section aria-label={name} style={{ margin: "16px 0" }}>
      <h2 style={{ fontSize: 12, margin: "0 0 4px" }}>{name}</h2>
      <LaneRow
        entries={entries}
        label="Hue"
        scale={scale}
        expanded={expanded}
        selected={selected === name}
        format={format}
        onAddKey={(l, t, v) => edit(l.id, (ks) => addKey(ks, t, v))}
        onMoveKey={(l, id, t, v) => edit(l.id, (ks) => moveKey(ks, id, t, v))}
        onDeleteKey={(l, id) => edit(l.id, (ks) => deleteKey(ks, id))}
        onBendKey={(l, id, b) => edit(l.id, (ks) => bendKey(ks, id, b))}
        onGesture={(phase) =>
          setGestures((g) => ({ ...g, [phase]: g[phase] + 1 }))
        }
        onSelect={() => setSelected(name)}
      />
    </section>
  );
  const dump = (keys: Key[]) =>
    keys
      .map(
        (k) =>
          `${k.id} ${k.time.toFixed(3)} ${k.value.toFixed(3)}` +
          (k.bend ? ` ${k.bend.toFixed(3)}` : ""),
      )
      .join("\n");
  return (
    <div style={{ padding: 24, overflow: "auto" }}>
      <p>Lane row · {app.doc.name}</p>
      <button type="button" onClick={() => setSplit((s) => !s)}>
        {split ? "Join" : "Split"}
      </button>
      {row("Collapsed", false)}
      {row("Expanded", true)}
      <output data-testid="lane-gestures">
        begin {gestures.begin} end {gestures.end}
      </output>
      <pre data-testid="lane-dump">{dump(sets["lane-hue"])}</pre>
      {/* One line per piece, prefixed with the lane it belongs to. */}
      <pre data-testid="split-dump">
        {[
          ...sets["lane-left"].map((k) => `left ${dump([k])}`),
          ...sets["lane-right"].map((k) => `right ${dump([k])}`),
        ].join("\n")}
      </pre>
    </div>
  );
}
