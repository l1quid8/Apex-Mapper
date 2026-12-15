import { expect, test, type Locator, type Page } from "@playwright/test";

// The lab lays out a 2-second clip at 240 px/s (480 px wide), with a hue lane
// of four keyframes: k1 (0, 0.2), k2 (0.25, 0.5), k3 (0.27, 1), k4 (1, 0.2).
const WIDTH = 480;

type Row = { id: string; time: number; value: number };
async function dump(page: Page): Promise<Row[]> {
  const text = (await page.getByTestId("lane-dump").textContent()) ?? "";
  return text
    .trim()
    .split("\n")
    .map((line) => {
      const [id, time, value] = line.trim().split(/\s+/);
      return { id, time: Number(time), value: Number(value) };
    });
}
const key = async (page: Page, id: string) =>
  (await dump(page)).find((k) => k.id === id);

async function centre(handle: Locator) {
  const box = (await handle.boundingBox())!;
  return { x: box.x + box.width / 2, y: box.y + box.height / 2 };
}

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
  await expect(expanded.getByRole("slider")).toHaveCount(4);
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

  const first = await centre(expanded.getByRole("slider").first());
  const last = await centre(expanded.getByRole("slider").last());
  expect(Math.round(last.x - first.x)).toBe(WIDTH);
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
  await expect(expanded.getByRole("slider")).toHaveCount(6);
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
