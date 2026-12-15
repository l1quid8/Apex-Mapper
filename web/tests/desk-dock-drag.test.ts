import { test } from "node:test";
import assert from "node:assert/strict";
import { dropTarget, edgeBand } from "../src/desk/tabDrag";
import type { DockId, PanelId } from "../src/desk/contracts";

const rect = (x: number, y: number, width: number, height: number) =>
  ({
    x,
    y,
    width,
    height,
    left: x,
    top: y,
    right: x + width,
    bottom: y + height,
    toJSON() {
      return this;
    },
  }) as DOMRect;

const strip = (dock: DockId, x: number, y: number, panels: PanelId[]) =>
  panels.map((panel, i) => ({ panel, rect: rect(x + i * 80, y, 72, 28) }));

// Left 0–300, right 1060–1360, bottom 0–1360 × 700–960.
const docks = [
  {
    dock: "left" as const,
    rect: rect(0, 40, 300, 660),
    tabs: strip("left", 8, 44, ["media", "surfaces", "scenes", "project"]),
  },
  {
    dock: "right" as const,
    rect: rect(1060, 40, 300, 660),
    tabs: strip("right", 1068, 44, ["mixer", "tune", "crop", "fx"]),
  },
  {
    dock: "bottom" as const,
    rect: rect(0, 700, 1360, 260),
    tabs: strip("bottom", 8, 704, ["timeline"]),
  },
];

test("a point outside every dock has no drop target", () => {
  assert.equal(dropTarget({ x: 600, y: 300 }, docks, "media"), null);
});

test("a dock the panel may not live in is refused", () => {
  assert.equal(dropTarget({ x: 100, y: 300 }, docks, "timeline"), null);
  assert.equal(dropTarget({ x: 1200, y: 300 }, docks, "timeline"), null);
  assert.deepEqual(dropTarget({ x: 600, y: 800 }, docks, "timeline"), {
    dock: "bottom",
    index: 0,
  });
});

test("the index is the insertion point by pointer x among the dock's tabs", () => {
  // Right tabs start at 1068, 1148, 1228, 1308 (72px wide, centres +36).
  const at = (x: number) => dropTarget({ x, y: 300 }, docks, "media");
  assert.deepEqual(at(1061), { dock: "right", index: 0 });
  assert.deepEqual(at(1100), { dock: "right", index: 0 });
  assert.deepEqual(at(1110), { dock: "right", index: 1 });
  assert.deepEqual(at(1200), { dock: "right", index: 2 });
  assert.deepEqual(at(1290), { dock: "right", index: 3 });
  assert.deepEqual(at(1355), { dock: "right", index: 4 });
});

test("the index ignores the dragged tab, matching a remove-then-insert move", () => {
  // media sits at index 0 of the left dock; dropping just after surfaces
  // means index 1 once media is removed.
  assert.deepEqual(dropTarget({ x: 160, y: 300 }, docks, "media"), {
    dock: "left",
    index: 1,
  });
  // Dropping on its own place keeps index 0.
  assert.deepEqual(dropTarget({ x: 20, y: 300 }, docks, "media"), {
    dock: "left",
    index: 0,
  });
  // project at the end, dragged to the far left of its own strip.
  assert.deepEqual(dropTarget({ x: 2, y: 300 }, docks, "project"), {
    dock: "left",
    index: 0,
  });
});

test("an empty dock takes the drop at index 0", () => {
  const empty = [
    { dock: "right" as const, rect: rect(1336, 0, 24, 960), tabs: [] },
  ];
  assert.deepEqual(dropTarget({ x: 1350, y: 10 }, empty, "fx"), {
    dock: "right",
    index: 0,
  });
});

test("edge bands are 24px on the matching window edge", () => {
  const l = edgeBand("left", 1360, 960);
  assert.deepEqual([l.left, l.top, l.width, l.height], [0, 0, 24, 960]);
  const r = edgeBand("right", 1360, 960);
  assert.deepEqual([r.left, r.top, r.width, r.height], [1336, 0, 24, 960]);
  const b = edgeBand("bottom", 1360, 960);
  assert.deepEqual([b.left, b.top, b.width, b.height], [0, 936, 1360, 24]);
  assert.equal(b.right, 1360);
  assert.equal(b.bottom, 960);
});
