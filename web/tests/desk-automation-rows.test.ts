import { test } from "node:test";
import assert from "node:assert/strict";
import type { Clip, Scene } from "../src/document";
import { split } from "../src/timeline";
import {
  automationRows,
  automationRowsFor,
  laneRowLabel,
  pieceAt,
  stepTarget,
  type AutomationEntry,
} from "../src/desk/timeline/automationRows";
import { starts } from "../src/desk/timeline/clipMath";

const lane = (id: string, param: string, slotID = "slot") => ({
  id,
  slotID,
  param,
  keyframes: [
    { id: id + "a", time: 0, value: 0 },
    { id: id + "b", time: 1, value: 1 },
  ],
});
const clip = (
  id: string,
  lanes: ReturnType<typeof lane>[],
  sceneID = "scene",
): Clip => ({
  id,
  sceneID,
  durationTicks: 600,
  sourceStartTicks: 0,
  apexParamLanes: lanes,
});
/** A scene with named slots; only the parts `laneRowLabel` reads are real. */
const scene = (id: string, ...slots: [slotID: string, name: string][]) =>
  ({
    id,
    name: id,
    color: "#000",
    activeSlotIndex: 0,
    slots: slots.map(([slotID, name]) => ({ slotID, name })),
  }) as unknown as Scene;
const label = (l: { param?: string; effect?: string }) => l.param ?? l.effect!;

/** Rows for `clips`, laid out from tick 0 the way the Timeline lays them out. */
const rowsFor = (clips: Clip[]) => automationRows(clips, starts(clips), label);

const entry = (clipID: string, laneID: string, startTicks: number) =>
  ({
    clip: clip(clipID, []),
    lane: lane(laneID, "hue"),
    startTicks,
  }) as AutomationEntry;

/* ── grouping ─────────────────────────────────────────────────────────── */

test("one row per animated target, holding every clip that animates it", () => {
  const rows = rowsFor([
    clip("a", [lane("l1", "hue")]),
    clip("b", [lane("l2", "hue")]),
  ]);
  assert.equal(rows.length, 1);
  assert.deepEqual(
    rows[0].entries.map((e) => [e.clip.id, e.lane.id, e.startTicks]),
    [
      ["a", "l1", 0],
      ["b", "l2", 600],
    ],
  );
  assert.equal(rows[0].label, "hue");
});

test("rows keep first-seen order across clips and targets", () => {
  const rows = rowsFor([
    clip("a", [lane("l1", "hue"), lane("l2", "glow")]),
    clip("b", [lane("l3", "glow")]),
  ]);
  assert.deepEqual(
    rows.map((r) => r.entries.map((e) => e.lane.id)),
    [["l1"], ["l2", "l3"]],
  );
});

test("a second lane for one target inside a clip gets its own numbered row", () => {
  const rows = rowsFor([
    clip("a", [lane("l1", "opacity", "s1"), lane("l2", "opacity", "s2")]),
    clip("b", [lane("l3", "opacity", "s1")]),
  ]);
  assert.deepEqual(
    rows.map((r) => [r.label, r.entries.map((e) => e.lane.id)]),
    [
      ["opacity", ["l1", "l3"]],
      ["opacity · 2", ["l2"]],
    ],
  );
});

test("clips pair by slot identity; a same-named slot in another scene stays apart", () => {
  // Clip a animates opacity on both Foreground and Backdrop of scene sa; clip
  // b animates Backdrop on the same scene, so it joins that row by slot id.
  // Clip c animates the slot called Backdrop in scene sb: a different slot, so
  // a row of its own, numbered because its name reads the same.
  const scenes = [
    scene("sa", ["a_fg", "Foreground"], ["a_bg", "Backdrop"]),
    scene("sb", ["b_fg", "Foreground"], ["b_bg", "Backdrop"]),
  ];
  const rows = automationRowsFor(
    [
      clip(
        "a",
        [lane("l1", "opacity", "a_fg"), lane("l2", "opacity", "a_bg")],
        "sa",
      ),
      clip("b", [lane("l3", "opacity", "a_bg")], "sa"),
      clip("c", [lane("l4", "opacity", "b_bg")], "sb"),
    ],
    scenes,
  );
  assert.deepEqual(
    rows.map((r) => [
      r.label,
      r.entries.map((e) => e.clip.id + "/" + e.lane.id),
    ]),
    [
      ["Foreground Opacity", ["a/l1"]],
      ["Backdrop Opacity", ["a/l2", "b/l3"]],
      ["Backdrop Opacity · 2", ["c/l4"]],
    ],
  );
});

test("two slots sharing a name get separate, numbered rows", () => {
  // Two slots both called "Layer" in one scene, one per clip. Slot identity —
  // not the name — keeps the rows apart, and the number distinguishes them.
  const scenes = [scene("s", ["s1", "Layer"], ["s2", "Layer"])];
  const first = clip("c1", [lane("l1", "opacity", "s1")], "s");
  const second = clip("c2", [lane("l2", "opacity", "s2")], "s");
  const rows = automationRowsFor([first, second], scenes);
  assert.deepEqual(
    rows.map((r) => [
      r.label,
      r.entries.map((e) => e.clip.id + "/" + e.lane.id),
    ]),
    [
      ["Layer Opacity", ["c1/l1"]],
      ["Layer Opacity · 2", ["c2/l2"]],
    ],
  );
  // The row holding the selected curve acts on that curve wherever the
  // playhead sits; it never reaches across to the other slot's lane.
  const selected = rows[0],
    shown = pieceAt(selected.entries, 700, 1200, "l1");
  assert.equal(shown.clip.id, "c1");
  assert.equal(shown.lane.id, "l1");
});

test("different slots never share a row, so Remove names the lane it edits", () => {
  // Clip 1 animates Foreground opacity only, clip 2 Backdrop opacity only.
  // Grouping them on one row (as occurrence counting did) labelled the row
  // Foreground while the header acted on clip 2's Backdrop curve.
  const scenes = [
    scene("sa", ["fgA", "Foreground"], ["bgA", "Backdrop"]),
    scene("sb", ["fgB", "Foreground"], ["bgB", "Backdrop"]),
  ];
  const first = clip("c1", [lane("l1", "opacity", "fgA")], "sa");
  const second = clip("c2", [lane("l2", "opacity", "bgB")], "sb");
  const rows = automationRowsFor([first, second], scenes);
  assert.deepEqual(
    rows.map((r) => [r.label, r.entries.map((e) => e.lane.id)]),
    [
      ["Foreground Opacity", ["l1"]],
      ["Backdrop Opacity", ["l2"]],
    ],
  );
  // Over clip 2 the Backdrop row acts on Backdrop's lane, and says so.
  const backdrop = rows.find((r) => r.label === "Backdrop Opacity")!;
  const shown = pieceAt(backdrop.entries, 700, 1200, null);
  assert.equal(shown.lane.id, "l2");
  assert.equal(shown.clip.id, "c2");
});

test("laneRowLabel names the slot only when the scene has more than one", () => {
  const two = scene("two", ["fg", "Foreground"], ["bg", "Backdrop"]);
  const one = scene("one", ["only", "Layer 1"]);
  const fg = lane("f", "opacity", "fg"),
    bg = lane("b", "opacity", "bg"),
    solo = lane("s", "opacity", "only");
  assert.equal(
    laneRowLabel(fg, clip("a", [fg], "two"), [two, one]),
    "Foreground Opacity",
  );
  assert.equal(
    laneRowLabel(bg, clip("a", [bg], "two"), [two, one]),
    "Backdrop Opacity",
  );
  assert.equal(
    laneRowLabel(solo, clip("c", [solo], "one"), [two, one]),
    "Opacity",
  );
});

test("the two halves of a split keep their slot and share one row", () => {
  const scenes = [scene("s", ["fg", "Foreground"], ["bg", "Backdrop"])];
  const a = clip("a", [lane("hue", "hue", "bg")], "s");
  const right = split(a, 300)!;
  const rows = automationRowsFor([a, right], scenes);
  assert.equal(rows.length, 1);
  assert.equal(rows[0].label, "Backdrop Hue");
  assert.deepEqual(
    rows[0].entries.map((e) => e.clip.id),
    ["a", right.id],
  );
});

test("a param and an effect with the same key stay apart", () => {
  const fx = {
    id: "f1",
    slotID: "slot",
    effect: "tile",
    key: "tiles",
    keyframes: lane("f1", "x").keyframes,
  };
  const rows = rowsFor([
    { ...clip("a", [lane("l1", "tile")]), apexFXLanes: [fx] },
  ]);
  assert.equal(rows.length, 2);
  // Same label text, different targets: two rows, not one, and numbered so the
  // header cannot show the same name for both.
  assert.deepEqual(
    rows.map((r) => r.label),
    ["tile", "tile · 2"],
  );
  assert.deepEqual(
    rows.map((r) => r.key),
    ["param:tile@slot#0", "fx:tile:tiles@slot#0"],
  );
});

test("clips without animations add no rows", () => {
  assert.deepEqual(rowsFor([clip("a", [])]), []);
});

test("a clip with no start entry is placed at tick 0 rather than dropped", () => {
  const rows = automationRows([clip("a", [lane("l1", "hue")])], [], label);
  assert.deepEqual(
    rows[0].entries.map((e) => e.startTicks),
    [0],
  );
});

/* ── a real split ─────────────────────────────────────────────────────── */

test("splitting a clip keeps one row per target with both halves on it", () => {
  const a = clip("a", [lane("hue", "hue"), lane("op", "opacity")]);
  const before = rowsFor([a]);
  assert.deepEqual(
    before.map((r) => r.key),
    ["param:hue@slot#0", "param:opacity@slot#0"],
  );

  const right = split(a, 300)!;
  assert.ok(right, "split at the middle is allowed");
  const after = rowsFor([a, right]);

  // Same two rows, in the same order, with the same keys: an expanded row stays
  // expanded because the Timeline keys expansion by row.key, not by lane id.
  assert.deepEqual(
    after.map((r) => r.key),
    before.map((r) => r.key),
  );
  for (const row of after) {
    assert.equal(row.entries.length, 2);
    assert.deepEqual(
      row.entries.map((e) => e.clip.id),
      ["a", right.id],
    );
    assert.deepEqual(
      row.entries.map((e) => e.startTicks),
      [0, 300],
    );
    // Fresh lane ids per half, and both halves still carry their own keys.
    assert.notEqual(row.entries[0].lane.id, row.entries[1].lane.id);
    assert.equal(row.entries[0].lane.keyframes.at(-1)!.time, 1);
    assert.equal(row.entries[1].lane.keyframes[0].time, 0);
  }
});

test("splitting leaves no duplicate rows and no third piece", () => {
  const a = clip("a", [lane("hue", "hue")]);
  const right = split(a, 200)!;
  const rows = rowsFor([a, right]);
  assert.equal(rows.length, 1);
  assert.equal(rows[0].entries.length, 2);
  assert.deepEqual(
    rows[0].entries.map((e) => e.clip.durationTicks),
    [200, 400],
  );
});

/* ── pieceAt at the cut ───────────────────────────────────────────────── */

// Pieces laid out on a 600 + 600 show: a 0…600, b 600…1200.
const pieces = () => [entry("a", "la", 0), entry("b", "lb", 600)];
const END = 1200;

test("the cut belongs to the right-hand piece, matching resolve", () => {
  const entries = pieces();
  assert.equal(pieceAt(entries, 599, END, null).lane.id, "la");
  assert.equal(pieceAt(entries, 600, END, null).lane.id, "lb");
});

test("the end of the show belongs to the last piece", () => {
  const entries = pieces();
  assert.equal(pieceAt(entries, END, END, null).lane.id, "lb");
  assert.equal(pieceAt(entries, END + 50, END, null).lane.id, "lb");
  // Even with an earlier piece selected, the show's end stays on the last piece.
  assert.equal(pieceAt(entries, END, END, "la").lane.id, "lb");
  assert.equal(pieceAt(entries, END + 50, END, "la").lane.id, "lb");
});

test("a playhead before the first piece still picks the first piece", () => {
  const entries = [entry("b", "lb", 600), entry("c", "lc", 1000)];
  assert.equal(pieceAt(entries, 0, 1600, null).lane.id, "lb");
});

test("a piece picked by hand wins while the playhead sits inside it", () => {
  const entries = pieces();
  // A lane picked while the playhead sits inside it keeps the header on it.
  assert.equal(pieceAt(entries, 300, END, "la").lane.id, "la");
  assert.equal(pieceAt(entries, 700, END, "lb").lane.id, "lb");
  // The very end of the picked piece still counts as inside it.
  assert.equal(pieceAt(entries, 600, END, "lb").lane.id, "lb");
  // Once the playhead leaves the picked piece, the playhead's piece wins.
  assert.equal(pieceAt(entries, 700, END, "la").lane.id, "lb");
  assert.equal(pieceAt(entries, 100, END, "nope").lane.id, "la");
});

test("the cut itself beats a hand-picked left piece, matching resolve", () => {
  // Half-open: the piece on the right owns the cut, so the header and the
  // Inspector slider agree on which half a key or a value edit lands on.
  const entries = pieces();
  assert.equal(pieceAt(entries, 600, END, "la").lane.id, "lb");
  // One tick earlier the left piece is still the playhead's piece.
  assert.equal(pieceAt(entries, 599, END, "la").lane.id, "la");
});

test("a selected lane on another row falls back to the playhead's piece", () => {
  const entries = pieces();
  assert.equal(pieceAt(entries, 100, END, "other").lane.id, "la");
  assert.equal(pieceAt(entries, 700, END, "other").lane.id, "lb");
});

test("a single piece is always the one chosen", () => {
  const one = [entry("a", "la", 0)];
  assert.equal(pieceAt(one, 0, 600, null).lane.id, "la");
  assert.equal(pieceAt(one, 600, 600, null).lane.id, "la");
});

/* ── keyframe stepping on a shared row ────────────────────────────────── */

/** A piece whose keys sit at the given 0…1 times. */
const keyed = (
  clipID: string,
  laneID: string,
  startTicks: number,
  times: number[],
) =>
  ({
    clip: { ...clip(clipID, []), durationTicks: 600 } as Clip,
    lane: {
      ...lane(laneID, "hue"),
      keyframes: times.map((time, i) => ({ id: laneID + i, time, value: 0 })),
    },
    startTicks,
  }) as AutomationEntry;

// a 0…600 with a middle key, b 600…1200 with a middle key.
const row = () => [
  keyed("a", "la", 0, [0, 0.5, 1]),
  keyed("b", "lb", 600, [0, 0.5, 1]),
];

test("stepping stays inside the shown piece and skips the key under the playhead", () => {
  const entries = row();
  assert.equal(stepTarget(entries, 0, 0, 1), 300);
  assert.equal(stepTarget(entries, 0, 0.5, 1), 600);
  assert.equal(stepTarget(entries, 0, 1, -1), 300);
  assert.equal(stepTarget(entries, 0, 0, -1), undefined);
});

test("stepping past the shown piece's end carries into the next piece", () => {
  // The playhead sits on the cut: the left half's last key is behind it, so
  // the step moves on to the right half's middle key instead of dead-ending.
  const entries = row();
  assert.equal(stepTarget(entries, 0, 1, 1), 900);
  // The right half's first key is on the cut the playhead already stands on.
  assert.equal(stepTarget(entries, 1, 0, -1), 300);
});

test("stepping past a piece's edge skips the keys standing on the boundary", () => {
  // Both pieces only have their two end keys. Forward from the left half's
  // end skips the right half's first key (on the cut) and takes its last one.
  const entries = [keyed("a", "la", 0, [0, 1]), keyed("b", "lb", 600, [0, 1])];
  assert.equal(stepTarget(entries, 0, 1, 1), 1200);
  assert.equal(stepTarget(entries, 1, 0, -1), 0);
  // At the very ends there is nowhere further to go.
  assert.equal(stepTarget(entries, 1, 1, 1), undefined);
  assert.equal(stepTarget(entries, 0, 0, -1), undefined);
});

test("right after a real split the header acts on the right half", () => {
  // A split leaves the playhead on the cut and the left lane still selected.
  // The header must follow the playhead (and `resolve`), not the stale pick.
  const a = clip("a", [lane("hue", "hue")]);
  const right = split(a, 300)!;
  const rowNow = rowsFor([a, right])[0];
  const leftLane = rowNow.entries[0].lane.id;
  const shown = pieceAt(rowNow.entries, 300, 600, leftLane);
  assert.equal(rowNow.entries.indexOf(shown), 1);
  assert.equal(shown.clip.id, right.id);
  // Stepping and keying therefore land on the right half, never the left.
  assert.equal(stepTarget(rowNow.entries, 1, 0, 1), 600);
});

test("stepping works across a real split at the cut", () => {
  // Cut at 240 of 600: the left half keeps the key at 0 and ends at the cut,
  // the right half carries the key that was at 0.5 on as its own.
  const a = clip("a", [
    {
      ...lane("hue", "hue"),
      keyframes: [
        { id: "k0", time: 0, value: 0 },
        { id: "k1", time: 0.5, value: 1 },
        { id: "k2", time: 1, value: 0 },
      ],
    },
  ]);
  const right = split(a, 240)!;
  const rowNow = rowsFor([a, right])[0];
  const shown = pieceAt(rowNow.entries, 240, 840, null);
  assert.equal(
    rowNow.entries.indexOf(shown),
    1,
    "the cut belongs to the right half",
  );
  // Forward from the cut reaches the right half's own next key (tick 300).
  assert.equal(stepTarget(rowNow.entries, 1, 0, 1), 300);
  // Back from the cut skips the key standing on the cut and reaches the left
  // half's previous key.
  assert.equal(stepTarget(rowNow.entries, 1, 0, -1), 0);
  // One more step back from there is the start of the show.
  assert.equal(stepTarget(rowNow.entries, 0, 0, -1), undefined);
});

test("stepping across a gap lands on the next piece's first keyframe", () => {
  // Clip a is 0…600, clip c is 1200…1800 (an un-animated clip sits between them).
  const entries = [keyed("a", "la", 0, [0, 1]), keyed("c", "lc", 1200, [0, 1])];
  assert.equal(stepTarget(entries, 0, 1, 1), 1200);
  assert.equal(stepTarget(entries, 1, 0, -1), 600);
});

test("stepping back over an unanimated clip keeps walking through the gap", () => {
  // Clip a is 0…600, clip c is 1200…1800, and the playhead sits in the
  // unanimated clip between them. pieceAt picks c with a negative local time;
  // a step back lands on a's end key and the next one must leave it for a's
  // start rather than bouncing on the same tick.
  const entries = [keyed("a", "la", 0, [0, 1]), keyed("c", "lc", 1200, [0, 1])];
  const at = (ticks: number) => (ticks - 1200) / 600;
  assert.equal(stepTarget(entries, 1, at(900), -1), 600);
  assert.equal(stepTarget(entries, 1, at(600), -1), 0);
  assert.equal(stepTarget(entries, 1, at(900), 1), 1200);
  // From a's end key, the next step forward crosses the whole gap.
  assert.equal(stepTarget(entries, 0, 1, 1), 1200);
});

test("stepping from before the first piece or past the last reaches its outer key", () => {
  const entries = [keyed("b", "lb", 600, [0, 1])];
  assert.equal(stepTarget(entries, 0, -1, 1), 600);
  assert.equal(stepTarget(entries, 0, -1, -1), undefined);
  assert.equal(stepTarget(entries, 0, 1.5, -1), 1200);
  assert.equal(stepTarget(entries, 0, 1.5, 1), undefined);
});

test("a short gap after a long clip still stops on that clip's end key", () => {
  // A 30-second clip (18,000 ticks at 600 per second) keyed at 0, 15 s and
  // 30 s, followed by a 0.1-second unanimated clip (60 ticks). Stepping back
  // from 30.1 s must land on 30 s: a tolerance scaled to the clip's length
  // (72 ticks here) swallows the 60-tick gap and skips back to 15 s instead.
  const long = (id: string, startTicks: number) =>
    ({
      clip: { ...clip(id, []), durationTicks: 18000 } as Clip,
      lane: {
        ...lane("l" + id, "hue"),
        keyframes: [
          { id: "k0", time: 0, value: 0 },
          { id: "k1", time: 0.5, value: 1 },
          { id: "k2", time: 1, value: 0 },
        ],
      },
      startTicks,
    }) as AutomationEntry;
  const a = long("a", 0);
  // After the show's last animated clip, at 30.1 s.
  assert.equal(stepTarget([a], 0, 18060 / 18000, -1), 18000);
  assert.equal(stepTarget([a], 0, 18060 / 18000, 1), undefined);
  // Between two animated clips, standing in the 60-tick gap: back lands on
  // the earlier clip's end key, forward on the later clip's first key.
  const c = long("c", 18060);
  const inGap = (18030 - 18060) / 18000;
  assert.equal(stepTarget([a, c], 1, inGap, -1), 18000);
  assert.equal(stepTarget([a, c], 1, inGap, 1), 18060);
});
