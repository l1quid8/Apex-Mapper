// Bench for LaneHeader: real lanes built from the active slot and the
// catalog, a local playhead (0…1 of the clip) and callbacks that edit local
// copies, so the header can be exercised without the timeline.
import { useState } from "react";
import { effects, dials } from "../../catalog";
import type { Studio } from "../../store";
import {
  evaluate,
  fxLaneFor,
  laneFor,
  uid,
  type AnyLane,
} from "../../timeline";
import { metrics } from "../contracts";
import { laneFormat, laneLabel } from "../laneFormat";
import { LaneHeader } from "../timeline/LaneHeader";

const near = (a: number, b: number) => Math.abs(a - b) < 0.004;

function seed(app: Studio): AnyLane[] {
  const s = app.slot,
    tile = effects.find((e) => e.kind === "fx_tile")!,
    ramp = (l: AnyLane) => {
      l.keyframes = [
        { id: uid(), time: 0, value: 0 },
        { id: uid(), time: 1, value: 1 },
      ];
      return l;
    };
  return [
    ramp(laneFor(s, "opacity")),
    ramp(laneFor(s, "hue")),
    ramp(laneFor(s, "speed")),
    ramp(fxLaneFor(s, tile, dials(tile)[1])),
  ];
}

export default function LaneHeaderLab({ app }: { app: Studio }) {
  const [lanes, setLanes] = useState(() => seed(app)),
    [time, setTime] = useState(0.5),
    [open, setOpen] = useState<string[]>([]),
    [selected, select] = useState<string | null>(null);
  const update = (id: string, f: (l: AnyLane) => AnyLane) =>
    setLanes((ls) => ls.map((l) => (l.id === id ? f(l) : l)));
  return (
    <section style={{ padding: 16, display: "grid", gap: 12 }}>
      <label>
        Playhead{" "}
        <input
          type="range"
          aria-label="Lab playhead"
          min={0}
          max={1}
          step={0.01}
          value={time}
          onChange={(e) => setTime(+e.target.value)}
        />{" "}
        <code>{time.toFixed(2)}</code>
      </label>
      <div style={{ display: "grid", gap: 0 }}>
        {lanes.map((lane) => {
          const label = laneLabel(lane),
            expanded = open.includes(lane.id),
            keys = lane.keyframes,
            key = keys.find((k) => near(k.time, time));
          return (
            <div key={lane.id} style={{ display: "flex" }}>
              <LaneHeader
                label={label}
                readout={laneFormat(lane)(evaluate(lane, time))}
                expanded={expanded}
                selected={selected === lane.id}
                keyed={!!key}
                onToggleExpand={() =>
                  setOpen((o) =>
                    expanded ? o.filter((x) => x !== lane.id) : [...o, lane.id],
                  )
                }
                onToggleKey={() =>
                  update(lane.id, (l) => ({
                    ...l,
                    keyframes: key
                      ? key.time > 0 && key.time < 1
                        ? keys.filter((k) => k !== key)
                        : keys
                      : [
                          ...keys,
                          { id: uid(), time, value: evaluate(l, time) },
                        ].sort((a, b) => a.time - b.time),
                  }))
                }
                onPrevKey={() => {
                  const k = [...keys]
                    .reverse()
                    .find((k) => k.time < time - 0.004);
                  if (k) setTime(k.time);
                }}
                onNextKey={() => {
                  const k = keys.find((k) => k.time > time + 0.004);
                  if (k) setTime(k.time);
                }}
                onRemove={() =>
                  setLanes((ls) => ls.filter((l) => l.id !== lane.id))
                }
                onSelect={() => select(lane.id)}
              />
              <div
                data-testid={"lab-row-" + label}
                style={{
                  flex: 1,
                  height: expanded ? metrics.curve : metrics.lane,
                  borderBottom: "1px solid var(--line)",
                  background: "#0d1118",
                }}
              />
            </div>
          );
        })}
      </div>
    </section>
  );
}
