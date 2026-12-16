// Bench for LaneRow: a hue lane held in React state, shown collapsed and
// expanded on the same 240 px/s axis, with a plain-text dump for tests (a
// fourth column is the bend of the segment leaving that key, when it has one).
import { useState } from "react";
import type { Clip, Lane } from "../../document";
import type { Studio } from "../../store";
import { TICKS, type TimeScale } from "../contracts";
import { LaneRow } from "../timeline/LaneRow";

type Key = Lane["keyframes"][number];
const GAP = 0.001;
const clamp = (v: number, lo = 0, hi = 1) => Math.min(hi, Math.max(lo, v));
const scale: TimeScale = { pxPerSecond: 240 };
const format = (v: number) => Math.round(v * 360) + "°";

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

export default function LaneRowLab({ app }: { app: Studio }) {
  const [keys, setKeys] = useState<Key[]>([
    { id: "k1", time: 0, value: 0.2 },
    { id: "k2", time: 0.25, value: 0.5 },
    { id: "k3", time: 0.27, value: 1 },
    { id: "k4", time: 1, value: 0.2 },
  ]);
  const [gestures, setGestures] = useState({ begin: 0, end: 0 });
  const [selected, setSelected] = useState<string | null>(null);
  const lane: Lane = {
    id: "lane-hue",
    slotID: "slot",
    param: "hue",
    keyframes: keys,
  };
  const clip: Clip = {
    id: "clip",
    sceneID: "scene",
    durationTicks: 2 * TICKS,
    sourceStartTicks: 0,
    apexParamLanes: [lane],
  };
  const row = (name: string, expanded: boolean) => (
    <section aria-label={name} style={{ margin: "16px 0" }}>
      <h2 style={{ fontSize: 12, margin: "0 0 4px" }}>{name}</h2>
      <LaneRow
        clip={clip}
        lane={lane}
        clipStartPx={120}
        scale={scale}
        expanded={expanded}
        selected={selected === name}
        format={format}
        onAddKey={(t, v) => setKeys((ks) => addKey(ks, t, v))}
        onMoveKey={(id, t, v) => setKeys((ks) => moveKey(ks, id, t, v))}
        onDeleteKey={(id) => setKeys((ks) => deleteKey(ks, id))}
        onBendKey={(id, b) => setKeys((ks) => bendKey(ks, id, b))}
        onGesture={(phase) =>
          setGestures((g) => ({ ...g, [phase]: g[phase] + 1 }))
        }
        onSelect={() => setSelected(name)}
      />
    </section>
  );
  return (
    <div style={{ padding: 24, overflow: "auto" }}>
      <p>Lane row · {app.doc.name}</p>
      {row("Collapsed", false)}
      {row("Expanded", true)}
      <output data-testid="lane-gestures">
        begin {gestures.begin} end {gestures.end}
      </output>
      <pre data-testid="lane-dump">
        {keys
          .map(
            (k) =>
              `${k.id} ${k.time.toFixed(3)} ${k.value.toFixed(3)}` +
              (k.bend ? ` ${k.bend.toFixed(3)}` : ""),
          )
          .join("\n")}
      </pre>
    </div>
  );
}
