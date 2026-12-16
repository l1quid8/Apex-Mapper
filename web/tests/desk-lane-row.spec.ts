import { expect, test, type Locator, type Page } from "@playwright/test";

// The lab lays out a 2-second clip at 240 px/s (480 px wide), with a hue lane
// of four keyframes: k1 (0, 0.2), k2 (0.25, 0.5), k3 (0.27, 1), k4 (1, 0.2).
const WIDTH = 480;
/** The plot's height; bend drags are measured against it. */
const PLOT = 104;
/** How far a bend of ±1 moves a segment's half-time value. */
const BEND_RANGE = 0.45;

// The same maths the row uses, so expected bends can be spelled out.
function shape(f: number, bend: number) {
  if (Math.abs(bend) < 1e-6) return f;
  const p = Math.log2(1 / (0.5 - BEND_RANGE * Math.abs(bend)));
  return bend > 0 ? 1 - (1 - f) ** p : f ** p;
}
const bendThrough = (a: number, b: number, mid: number) =>
  ((mid - a) / (b - a) - 0.5) / BEND_RANGE;

// Split mode cuts the 2-second clip at 0.4, so the left piece is 192px and the
// right one 288px; each keeps only its own side of the curve.
type Row = { id: string; time: number; value: number; bend?: number };
async function dump(page: Page): Promise<Row[]> {
  const text = (await page.getByTestId("lane-dump").textContent()) ?? "";
  return text
    .trim()
    .split("\n")
    .map((line) => {
      const [id, time, value, bend] = line.trim().split(/\s+/);
      const row: Row = { id, time: Number(time), value: Number(value) };
      if (bend) row.bend = Number(bend);
      return row;
    });
}
const key = async (page: Page, id: string) =>
  (await dump(page)).find((k) => k.id === id);

async function centre(handle: Locator) {
  const box = (await handle.boundingBox())!;
  return { x: box.x + box.width / 2, y: box.y + box.height / 2 };
}

/**
 * Splits the lab's clip in two and returns the two pieces on the expanded row.
 * Left holds l1…l4 and right r1…r3, each with a bend on every segment.
 */
async function splitPieces(page: Page) {
  await page.getByRole("button", { name: "Split", exact: true }).click();
  const expanded = page.getByRole("region", { name: "Expanded" });
  await expect(expanded.locator(".dkLaneClip")).toHaveCount(2);
  return expanded.locator(".dkLaneClip");
}

/** One piece's dump: `side` is "left" or "right" in the lab's split dump. */
async function side(page: Page, name: "left" | "right"): Promise<Row[]> {
  const text = (await page.getByTestId("split-dump").textContent()) ?? "";
  return text
    .trim()
    .split("\n")
    .filter((line) => line.startsWith(name + " "))
    .map((line) => {
      const [, id, time, value, bend] = line.trim().split(/\s+/);
      const row: Row = { id, time: Number(time), value: Number(value) };
      if (bend) row.bend = Number(bend);
      return row;
    });
}

/** Points of a piece's drawn curve, as numbers. */
async function points(piece: Locator) {
  const text = (await piece.locator("polyline").getAttribute("points"))!;
  return text
    .trim()
    .split(/\s+/)
    .map((pair) => pair.split(",").map(Number) as [number, number]);
}

const bendsOf = (rows: Row[]) => rows.map((r) => r.bend ?? 0);

test.beforeEach(async ({ page }) => {
  page.on("pageerror", (error) => {
    throw error;
  });
  await page.goto("/?desktop&lab=lane-row");
  await expect(page.getByTestId("lane-dump")).toBeVisible();
});

test("collapsed and expanded rows show every keyframe at the clip's scale", async ({
  page,
}) => {
  const collapsed = page.getByRole("region", { name: "Collapsed" });
  const expanded = page.getByRole("region", { name: "Expanded" });
  await expect(collapsed.getByRole("slider")).toHaveCount(4);
  await expect(expanded.getByRole("slider", { name: /^Keyframe/ })).toHaveCount(
    4,
  );
  await expect(
    expanded.getByRole("slider", { name: "Keyframe 2 of 4, 0.50 s, 180°" }),
  ).toBeVisible();

  const row = collapsed.getByRole("group", { name: "Hue keyframes" });
  expect((await row.boundingBox())!.height).toBe(26);
  const plot = expanded.locator(".dkLaneClip");
  const box = (await plot.boundingBox())!;
  expect(box.width).toBe(WIDTH);
  expect(box.height).toBe(120);
  const outer = (await expanded.locator(".dkLaneRow").boundingBox())!;
  expect(box.x - outer.x).toBe(120);

  // End dots are inset from the piece's edges so they never spill onto a
  // neighbour, while the drawn line still runs the piece's full width.
  const keyframes = expanded.getByRole("slider", { name: /^Keyframe/ });
  const inset = (cx: string | null) => Number(cx);
  const firstCx = inset(await keyframes.first().getAttribute("cx"));
  const lastCx = inset(await keyframes.last().getAttribute("cx"));
  expect(firstCx).toBeGreaterThanOrEqual(4);
  expect(lastCx).toBeLessThanOrEqual(WIDTH - 4);
  const line = (await expanded.locator("polyline").getAttribute("points"))!;
  expect(line.startsWith("0,")).toBe(true);
  expect(line.endsWith(WIDTH + ",") || line.includes(" " + WIDTH + ",")).toBe(
    true,
  );
  await expect(expanded.locator("polyline")).toHaveCount(1);
});

test("a drag starts from the handle's own position, not the cursor", async ({
  page,
}) => {
  const expanded = page.getByRole("region", { name: "Expanded" });
  const k3 = expanded.getByRole("slider", { name: /^Keyframe 3 of 4/ });
  const c = await centre(k3);
  // Grab 3px right and 4px below the centre, then move 96px right (0.2 of
  // the clip) and 26px down (0.25 of the 104px plot).
  await page.mouse.move(c.x + 3, c.y + 4);
  await page.mouse.down();
  await page.mouse.move(c.x + 3 + 48, c.y + 4 + 13, { steps: 3 });
  await expect(page.getByRole("tooltip")).toContainText("°");
  await page.mouse.move(c.x + 3 + 96, c.y + 4 + 26, { steps: 3 });
  await page.mouse.up();
  await expect(page.getByRole("tooltip")).toHaveCount(0);

  const moved = (await key(page, "k3"))!;
  expect(moved.time).toBeCloseTo(0.47, 2);
  expect(moved.value).toBeCloseTo(0.75, 2);
  expect(await key(page, "k2")).toEqual({ id: "k2", time: 0.25, value: 0.5 });
  await expect(page.getByTestId("lane-gestures")).toHaveText("begin 1 end 1");
});

test("grabbing picks the nearest keyframe in 2-D, not the nearest in time", async ({
  page,
}) => {
  const expanded = page.getByRole("region", { name: "Expanded" });
  const k2 = await centre(
    expanded.getByRole("slider", { name: /^Keyframe 2 of 4/ }),
  );
  // 8px right of k2 is only 1.6px left of k3 in time, but k3 is 52px higher.
  await page.mouse.move(k2.x + 8, k2.y);
  await page.mouse.down();
  await page.mouse.move(k2.x + 8, k2.y + 26, { steps: 4 });
  await page.mouse.up();
  const moved = (await key(page, "k2"))!;
  expect(moved.time).toBe(0.25);
  expect(moved.value).toBeCloseTo(0.25, 2);
  expect(await key(page, "k3")).toEqual({ id: "k3", time: 0.27, value: 1 });
});

test("shift locks the drag to one axis and neighbours keep their order", async ({
  page,
}) => {
  const expanded = page.getByRole("region", { name: "Expanded" });
  const k3 = await centre(
    expanded.getByRole("slider", { name: /^Keyframe 3 of 4/ }),
  );
  await page.keyboard.down("Shift");
  await page.mouse.move(k3.x, k3.y);
  await page.mouse.down();
  await page.mouse.move(k3.x + 48, k3.y + 10, { steps: 4 });
  await page.mouse.up();
  await page.keyboard.up("Shift");
  let moved = (await key(page, "k3"))!;
  expect(moved.time).toBeCloseTo(0.37, 2);
  expect(moved.value).toBe(1);

  // Dragging k3 far to the left stops short of k2; the end keys stay put.
  const again = await centre(
    expanded.getByRole("slider", { name: /^Keyframe 3 of 4/ }),
  );
  await page.mouse.move(again.x, again.y);
  await page.mouse.down();
  await page.mouse.move(again.x - 400, again.y, { steps: 5 });
  await page.mouse.up();
  const keys = await dump(page);
  expect(keys.map((k) => k.id)).toEqual(["k1", "k2", "k3", "k4"]);
  expect(keys[0].time).toBe(0);
  expect(keys[3].time).toBe(1);
  expect(keys[2].time).toBeGreaterThan(keys[1].time);
  moved = keys[2];
  expect(moved.time).toBeCloseTo(0.251, 3);
});

test("collapsed diamonds drag in time only", async ({ page }) => {
  const collapsed = page.getByRole("region", { name: "Collapsed" });
  const k3 = await centre(
    collapsed.getByRole("slider", { name: /^Keyframe 3 of 4/ }),
  );
  await page.mouse.move(k3.x + 2, k3.y + 3);
  await page.mouse.down();
  await page.mouse.move(k3.x + 2 + 96, k3.y + 3 - 40, { steps: 4 });
  await page.mouse.up();
  const moved = (await key(page, "k3"))!;
  expect(moved.time).toBeCloseTo(0.47, 2);
  expect(moved.value).toBe(1);
});

test("double-click adds a keyframe on the curve or on the row", async ({
  page,
}) => {
  const expanded = page.getByRole("region", { name: "Expanded" });
  const plot = (await expanded.locator(".dkLaneClip").boundingBox())!;
  // 0.6 of the clip, value 0.25 (8px pad + 0.75 × 104px).
  await page.mouse.dblclick(plot.x + 0.6 * WIDTH, plot.y + 8 + 78);
  let keys = await dump(page);
  expect(keys).toHaveLength(5);
  const added = keys.find((k) => Math.abs(k.time - 0.6) < 0.005)!;
  expect(added.value).toBeCloseTo(0.25, 2);

  // On the collapsed row the new key takes the curve's current value.
  const collapsed = page.getByRole("region", { name: "Collapsed" });
  const row = (await collapsed.locator(".dkLaneClip").boundingBox())!;
  await page.mouse.dblclick(row.x + 0.8 * WIDTH, row.y + 13);
  keys = await dump(page);
  expect(keys).toHaveLength(6);
  const onRow = keys.find((k) => Math.abs(k.time - 0.8) < 0.005)!;
  // Between (0.6, 0.25) and (1, 0.2): halfway.
  expect(onRow.value).toBeCloseTo(0.225, 2);
  await expect(expanded.getByRole("slider", { name: /^Keyframe/ })).toHaveCount(
    6,
  );
});

test("handles are keyboard operable", async ({ page }) => {
  const expanded = page.getByRole("region", { name: "Expanded" });
  const k2 = expanded.getByRole("slider", {
    name: "Keyframe 2 of 4, 0.50 s, 180°",
  });
  await k2.focus();
  await page.keyboard.press("ArrowRight");
  expect((await key(page, "k2"))!.time).toBeCloseTo(0.26, 3);
  await expect(
    expanded.getByRole("slider", { name: "Keyframe 2 of 4, 0.52 s, 180°" }),
  ).toBeFocused();
  await page.keyboard.press("Shift+ArrowUp");
  expect((await key(page, "k2"))!.value).toBeCloseTo(0.6, 3);
  await page.keyboard.press("ArrowDown");
  expect((await key(page, "k2"))!.value).toBeCloseTo(0.59, 3);
  await page.keyboard.press("Delete");
  expect((await dump(page)).map((k) => k.id)).toEqual(["k1", "k3", "k4"]);

  // The first keyframe cannot be deleted or moved off 0 by the lab's rules.
  const first = expanded.getByRole("slider", { name: /^Keyframe 1 of 3/ });
  await first.focus();
  await page.keyboard.press("Backspace");
  await page.keyboard.press("ArrowRight");
  expect((await dump(page)).map((k) => k.id)).toEqual(["k1", "k3", "k4"]);
  expect((await key(page, "k1"))!.time).toBe(0);
});

test("clicking a row selects it", async ({ page }) => {
  const collapsed = page.getByRole("region", { name: "Collapsed" });
  const row = collapsed.getByRole("group", { name: "Hue keyframes" });
  await expect(row).toHaveAttribute("data-selected", "false");
  const box = (await collapsed.locator(".dkLaneClip").boundingBox())!;
  await page.mouse.click(box.x + 0.5 * WIDTH, box.y + 13);
  await expect(row).toHaveAttribute("data-selected", "true");
  await expect(
    page.getByRole("region", { name: "Expanded" }).locator(".dkLaneRow"),
  ).toHaveAttribute("data-selected", "false");
});

// Bend handles. Segment 1 (k1→k2) rises 0.2→0.5, segment 2 (k2→k3) rises
// 0.5→1 and segment 3 (k3→k4) falls 1→0.2. The plot is 104px tall.
const bendOf = async (page: Page, id: string) =>
  (await key(page, id))?.bend ?? 0;

test("every non-flat segment gets a bend handle on the expanded row only", async ({
  page,
}) => {
  const collapsed = page.getByRole("region", { name: "Collapsed" });
  const expanded = page.getByRole("region", { name: "Expanded" });
  await expect(collapsed.locator(".dkLaneBend")).toHaveCount(0);
  const bends = expanded.getByRole("slider", { name: /^Bend/ });
  await expect(bends).toHaveCount(3);
  const third = expanded.getByRole("slider", { name: "Bend, segment 3 of 3" });
  await expect(third).toHaveAttribute("data-bend", "k3");
  await expect(third).toHaveAttribute("aria-valuetext", "Straight");
  await expect(third).toHaveAttribute("aria-valuenow", "0");
  await expect(third).toHaveAttribute("aria-valuemin", "-1");
  await expect(third).toHaveAttribute("aria-valuemax", "1");
  // Mid-time of k3 (0.27) and k4 (1), halfway between their values.
  const c = await centre(third);
  const plot = (await expanded.locator(".dkLaneSvg").boundingBox())!;
  expect(c.x - plot.x).toBeCloseTo(0.635 * WIDTH, 0);
  expect(c.y - plot.y).toBeCloseTo(8 + 0.4 * 104, 0);

  // Flattening segment 3 (k4 up to 1) removes its handle.
  const k4 = expanded.getByRole("slider", { name: /^Keyframe 4 of 4/ });
  await k4.focus();
  for (let i = 0; i < 8; i++) await page.keyboard.press("Shift+ArrowUp");
  expect((await key(page, "k4"))!.value).toBeCloseTo(1, 3);
  await expect(bends).toHaveCount(2);
});

test("dragging a bend handle bends the segment from where it was grabbed", async ({
  page,
}) => {
  const expanded = page.getByRole("region", { name: "Expanded" });
  const handle = expanded.getByRole("slider", { name: "Bend, segment 3 of 3" });
  const c = await centre(handle);
  const points = async () =>
    ((await expanded.locator("polyline").getAttribute("points")) ?? "")
      .trim()
      .split(/\s+/).length;
  const straight = await points();

  // Grab 3px off centre, then move 20.8px down (0.2 of the plot): the handle
  // goes from 0.6 to 0.4, i.e. 0.75 of the way from 1 to 0.2.
  await page.mouse.move(c.x + 3, c.y - 2);
  await page.mouse.down();
  await page.mouse.move(c.x + 3, c.y - 2 + 10, { steps: 2 });
  await expect(page.getByRole("tooltip")).toContainText("Bend +");
  await page.mouse.move(c.x + 3, c.y - 2 + 20.8, { steps: 2 });
  await page.mouse.up();
  await expect(page.getByRole("tooltip")).toHaveCount(0);

  expect(await bendOf(page, "k3")).toBeCloseTo(0.25 / 0.45, 2);
  await expect(handle).toHaveAttribute("aria-valuetext", "+56%");
  await expect(handle).toBeFocused();
  const after = await centre(handle);
  expect(after.x).toBeCloseTo(c.x, 0);
  expect(after.y).toBeCloseTo(c.y + 20.8, 0);
  // Keyframes are untouched and the drag was one gesture.
  expect(await key(page, "k3")).toMatchObject({ time: 0.27, value: 1 });
  expect(await key(page, "k4")).toMatchObject({ time: 1, value: 0.2 });
  await expect(page.getByTestId("lane-gestures")).toHaveText("begin 1 end 1");
  // The bent segment is drawn from samples.
  expect((await points()) - straight).toBeGreaterThanOrEqual(20);
});

test("a keyframe wins over a bend handle under the same pointer", async ({
  page,
}) => {
  const expanded = page.getByRole("region", { name: "Expanded" });
  // Bring k3 down to 0.6 so segment 2's handle sits ~7px from k2.
  await expanded.getByRole("slider", { name: /^Keyframe 3 of 4/ }).focus();
  for (let i = 0; i < 4; i++) await page.keyboard.press("Shift+ArrowDown");
  const k2 = await centre(
    expanded.getByRole("slider", { name: /^Keyframe 2 of 4/ }),
  );
  await page.mouse.move(k2.x + 2, k2.y - 1);
  await page.mouse.down();
  await page.mouse.move(k2.x + 2, k2.y - 1 + 26, { steps: 3 });
  await page.mouse.up();
  expect((await key(page, "k2"))!.value).toBeCloseTo(0.25, 2);
  expect(await bendOf(page, "k2")).toBe(0);
});

test("double-click straightens a bend without adding a keyframe", async ({
  page,
}) => {
  const expanded = page.getByRole("region", { name: "Expanded" });
  const handle = expanded.getByRole("slider", { name: "Bend, segment 1 of 3" });
  await handle.focus();
  await page.keyboard.press("Shift+ArrowUp");
  expect(await bendOf(page, "k1")).toBeCloseTo(0.25, 3);
  const c = await centre(handle);
  await page.mouse.dblclick(c.x, c.y);
  expect(await bendOf(page, "k1")).toBe(0);
  expect(await dump(page)).toHaveLength(4);
  await expect(handle).toHaveAttribute("aria-valuetext", "Straight");
});

test("bend handles are keyboard operable in the direction they move", async ({
  page,
}) => {
  const expanded = page.getByRole("region", { name: "Expanded" });
  const rising = expanded.getByRole("slider", { name: "Bend, segment 1 of 3" });
  await rising.focus();
  const y0 = (await centre(rising)).y;
  await page.keyboard.press("ArrowUp");
  expect(await bendOf(page, "k1")).toBeCloseTo(0.05, 3);
  await page.keyboard.press("Shift+ArrowUp");
  expect(await bendOf(page, "k1")).toBeCloseTo(0.3, 3);
  await expect(rising).toHaveAttribute("aria-valuetext", "+30%");
  await expect(rising).toBeFocused();
  expect((await centre(rising)).y).toBeLessThan(y0);
  await page.keyboard.press("Delete");
  expect(await bendOf(page, "k1")).toBe(0);

  // On the falling segment ArrowUp still moves the handle up: bend goes down.
  const falling = expanded.getByRole("slider", {
    name: "Bend, segment 3 of 3",
  });
  await falling.focus();
  const y1 = (await centre(falling)).y;
  await page.keyboard.press("ArrowUp");
  expect(await bendOf(page, "k3")).toBeCloseTo(-0.05, 3);
  expect((await centre(falling)).y).toBeLessThan(y1);
  await page.keyboard.press("Backspace");
  expect(await bendOf(page, "k3")).toBe(0);
  // Keyframes were not touched.
  expect((await dump(page)).map((k) => k.id)).toEqual(["k1", "k2", "k3", "k4"]);
});

test("alt-dragging a segment's curve bends it", async ({ page }) => {
  const expanded = page.getByRole("region", { name: "Expanded" });
  const plot = (await expanded.locator(".dkLaneClip").boundingBox())!;
  // Segment 3 at t = 0.5 is 0.252 below the top: (1 - 0.8 × 0.23/0.73).
  const x = plot.x + 0.5 * WIDTH;
  const y = plot.y + 8 + 104 * ((0.8 * 0.23) / 0.73) + 3;

  // Without Alt the curve line is not a handle.
  await page.mouse.move(x, y);
  await page.mouse.down();
  await page.mouse.move(x, y + 20.8, { steps: 2 });
  await page.mouse.up();
  expect(await bendOf(page, "k3")).toBe(0);
  await expect(page.getByTestId("lane-gestures")).toHaveText("begin 0 end 0");

  await page.keyboard.down("Alt");
  await page.mouse.move(x, y);
  await page.mouse.down();
  await page.mouse.move(x, y + 20.8, { steps: 3 });
  await page.mouse.up();
  await page.keyboard.up("Alt");
  expect(await bendOf(page, "k3")).toBeCloseTo(0.25 / 0.45, 2);
  await expect(page.getByTestId("lane-gestures")).toHaveText("begin 1 end 1");
  expect(await dump(page)).toHaveLength(4);
});

// ── Split pieces ───────────────────────────────────────────────────────────
// After a split the row holds two pieces side by side. The left one is 192px
// (0.4 of the clip) and the right one 288px; both carry bends, so handles sit
// on either side of the cut.

/** The bend a `dy` px downward drag would leave, clamped like the row does. */
const bendAfter = (from: number, to: number, bend: number, dy: number) =>
  Math.min(
    1,
    Math.max(
      -1,
      bendThrough(from, to, from + (to - from) * shape(0.5, bend) - dy / PLOT),
    ),
  );

test("split pieces share one row and meet exactly at the cut", async ({
  page,
}) => {
  const pieces = await splitPieces(page);
  const left = pieces.nth(0),
    right = pieces.nth(1);
  const lb = (await left.boundingBox())!,
    rb = (await right.boundingBox())!;
  // Side by side, no gap and no overlap: the left piece's right edge is the
  // right piece's left edge.
  expect(lb.width).toBe(192);
  expect(rb.width).toBe(288);
  expect(lb.x + lb.width).toBeCloseTo(rb.x, 1);
  expect(lb.y).toBeCloseTo(rb.y, 0);
  await expect(pieces).toHaveCount(2);
  await expect(
    page.getByRole("region", { name: "Expanded" }).locator(".dkLaneRow"),
  ).toHaveCount(1);

  // The drawn lines run edge to edge and meet: the left line ends at its own
  // width, the right line starts at 0, and both seam points sit at the same
  // height, so no gap and no step shows at the cut. Neither line ever runs
  // backwards.
  const l = await points(left),
    r = await points(right);
  expect(l[l.length - 1][0]).toBeCloseTo(192, 1);
  expect(r[0][0]).toBeCloseTo(0, 1);
  expect(l[l.length - 1][1]).toBeCloseTo(r[0][1], 1);
  expect(l[0][0]).toBeCloseTo(0, 1);
  expect(r[r.length - 1][0]).toBeCloseTo(288, 1);
  for (const line of [l, r]) {
    line.forEach(
      ([x], i) => i && expect(x).toBeGreaterThanOrEqual(line[i - 1][0]),
    );
  }
  // Each piece is drawn on its own, so neither curve covers the other.
  await expect(left.locator("polyline")).toHaveCount(1);
  await expect(right.locator("polyline")).toHaveCount(1);

  // End dots are inset from their own piece's edges, so the cut is reachable on
  // both sides without a neighbour's dot taking the touch.
  for (const [piece, width] of [
    [left, lb.width],
    [right, rb.width],
  ] as const) {
    const dots = piece.getByRole("slider", { name: /^Keyframe/ });
    const n = await dots.count();
    const firstCx = Number(await dots.first().getAttribute("cx"));
    const lastCx = Number(await dots.nth(n - 1).getAttribute("cx"));
    expect(firstCx).toBeGreaterThanOrEqual(4);
    expect(lastCx).toBeLessThanOrEqual(width - 4);
  }

  // Collapsed pieces line up with the expanded ones.
  const collapsed = page.getByRole("region", { name: "Collapsed" });
  const boxes = await collapsed
    .locator(".dkLaneClip")
    .evaluateAll((els) => els.map((el) => el.getBoundingClientRect().x));
  expect(boxes[0]).toBeCloseTo(lb.x, 1);
  expect(boxes[1]).toBeCloseTo(rb.x, 1);
});

test("each piece's end keyframe drags on its own side of the cut", async ({
  page,
}) => {
  const pieces = await splitPieces(page);
  const left = pieces.nth(0),
    right = pieces.nth(1);
  const before = {
    left: await side(page, "left"),
    right: await side(page, "right"),
  };

  // The left piece's last keyframe sits 4px inside the cut. Dragging it must
  // move only the left piece, never the right one's first keyframe.
  const l4 = await centre(
    left.getByRole("slider", { name: /^Keyframe 4 of 4/ }),
  );
  await page.mouse.move(l4.x, l4.y);
  await page.mouse.down();
  await page.mouse.move(l4.x, l4.y - 26, { steps: 3 });
  await page.mouse.up();
  const afterLeft = await side(page, "left");
  expect(afterLeft[3].value).toBeCloseTo(before.left[3].value + 0.25, 2);
  expect(afterLeft[3].time).toBe(1);
  expect(await side(page, "right")).toEqual(before.right);
  await expect(left.locator(".dkLaneTip")).toHaveCount(0);

  // And the right piece's first keyframe moves only the right piece.
  const r1 = await centre(
    right.getByRole("slider", { name: /^Keyframe 1 of 3/ }),
  );
  await page.mouse.move(r1.x, r1.y);
  await page.mouse.down();
  await page.mouse.move(r1.x, r1.y + 26, { steps: 3 });
  await page.mouse.up();
  const afterRight = await side(page, "right");
  expect(afterRight[0].value).toBeCloseTo(before.right[0].value - 0.25, 2);
  expect(afterRight[0].time).toBe(0);
  expect(await side(page, "left")).toEqual(afterLeft);
  await expect(page.getByTestId("lane-gestures")).toHaveText("begin 2 end 2");
});

test("bend handles on either side of the cut bend only their own piece", async ({
  page,
}) => {
  const pieces = await splitPieces(page);
  const left = pieces.nth(0),
    right = pieces.nth(1);
  const before = {
    left: await side(page, "left"),
    right: await side(page, "right"),
  };
  expect(bendsOf(before.left)).toEqual([0.3, -0.25, 0, 0]);
  expect(bendsOf(before.right)).toEqual([0.2, -0.35, 0]);

  // Left segment 1 (l1→l2, 0.2→0.5, bend 0.3). Grab 3px off centre and 2px
  // above: the curve must not jump, and the handle follows only the finger.
  const h = left.getByRole("slider", { name: "Bend, segment 1 of 3" });
  const c = await centre(h);
  await page.mouse.move(c.x + 3, c.y - 2);
  await page.mouse.down();
  expect((await side(page, "left"))[0].bend).toBeCloseTo(0.3, 6);
  expect((await centre(h)).y).toBeCloseTo(c.y, 0);
  await page.mouse.move(c.x + 3, c.y - 2 + 10.4, { steps: 2 });
  await page.mouse.up();
  expect((await side(page, "left"))[0].bend).toBeCloseTo(
    bendAfter(0.2, 0.5, 0.3, 10.4),
    3,
  );
  expect((await centre(h)).y).toBeCloseTo(c.y + 10.4, 0);
  expect(await side(page, "right")).toEqual(before.right);

  // Right segment 2 (r2→r3, 0.2→0.6, bend -0.35) drags back the other way and
  // leaves the left piece alone.
  const settled = await side(page, "left");
  const g = right.getByRole("slider", { name: "Bend, segment 2 of 2" });
  const gc = await centre(g);
  await page.mouse.move(gc.x - 2, gc.y + 3);
  await page.mouse.down();
  expect((await side(page, "right"))[1].bend).toBeCloseTo(-0.35, 6);
  await page.mouse.move(gc.x - 2, gc.y + 3 + 10.4, { steps: 2 });
  await page.mouse.up();
  expect((await side(page, "right"))[1].bend).toBeCloseTo(
    bendAfter(0.2, 0.6, -0.35, 10.4),
    3,
  );
  expect(await side(page, "left")).toEqual(settled);
  await expect(page.getByTestId("lane-gestures")).toHaveText("begin 2 end 2");

  // Neither drag added a keyframe.
  expect(await side(page, "left")).toHaveLength(4);
  expect(await side(page, "right")).toHaveLength(3);
});

test("double-clicking a bend at the cut straightens only that segment", async ({
  page,
}) => {
  const pieces = await splitPieces(page);
  const left = pieces.nth(0),
    right = pieces.nth(1);
  const before = await side(page, "right");

  // The bend that touches the cut from the left (l3→l4) straightens on its own.
  const cut = await centre(
    left.getByRole("slider", { name: "Bend, segment 3 of 3" }),
  );
  await page.mouse.dblclick(cut.x, cut.y);
  const leftRows = await side(page, "left");
  expect(bendsOf(leftRows)).toEqual([0.3, -0.25, 0, 0]);
  expect(leftRows).toHaveLength(4);
  expect(await side(page, "right")).toEqual(before);

  // The right piece's first bend straightens too, without touching the left.
  const r1 = await centre(
    right.getByRole("slider", { name: "Bend, segment 1 of 2" }),
  );
  await page.mouse.dblclick(r1.x, r1.y);
  expect(bendsOf(await side(page, "right"))).toEqual([0, -0.35, 0]);
  expect(await side(page, "left")).toEqual(leftRows);
  await expect(
    right.getByRole("slider", { name: "Bend, segment 1 of 2" }),
  ).toHaveAttribute("aria-valuetext", "Straight");
});

test("joining the pieces again restores the single clip's curve", async ({
  page,
}) => {
  await splitPieces(page);
  await page.getByRole("button", { name: "Join", exact: true }).click();
  const expanded = page.getByRole("region", { name: "Expanded" });
  await expect(expanded.locator(".dkLaneClip")).toHaveCount(1);
  expect((await dump(page)).map((k) => k.id)).toEqual(["k1", "k2", "k3", "k4"]);
  expect(bendsOf(await dump(page))).toEqual([0, 0, 0, 0]);
});
