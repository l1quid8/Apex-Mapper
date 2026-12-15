import { expect, test, type Locator, type Page } from "@playwright/test";

// TDD spec for the single integrated, resizable desktop timeline.
// Agreed selectors: `.dtTimeline` (one container, present in every mode,
// including Show) and `.dtTimelineResize` (role=separator, horizontal,
// ArrowUp/ArrowDown adjustable, drag handle on the timeline's top edge).

test.beforeEach(async ({ page }) => {
  page.on("pageerror", (error) => {
    throw error;
  });
  await page.goto("/?desktop");
  await expect(page.locator("main.dtRoot")).toBeVisible();
});

const timeline = (page: Page) => page.locator(".dtTimeline");
const handle = (page: Page) => page.locator(".dtTimelineResize");
const canvas = (page: Page) => page.locator("canvas.dtStage");

async function box(loc: Locator) {
  const b = await loc.boundingBox();
  if (!b) throw new Error("element has no bounding box");
  return b;
}

async function showMode(page: Page) {
  await page.getByRole("tab", { name: "Show" }).click();
  await expect(page.locator("main.dtRoot")).toHaveAttribute(
    "data-mode",
    "show",
  );
}

async function height(page: Page) {
  return (await box(timeline(page))).height;
}

// Drag the handle vertically by dy (negative = up) using real mouse events.
async function drag(page: Page, dy: number) {
  const h = await box(handle(page));
  const x = h.x + h.width / 2;
  const y = h.y + h.height / 2;
  await page.mouse.move(x, y);
  await page.mouse.down();
  await page.mouse.move(x, y + dy / 2, { steps: 5 });
  await page.mouse.move(x, y + dy, { steps: 5 });
  await page.mouse.up();
}

function intersects(
  a: { x: number; y: number; width: number; height: number },
  b: { x: number; y: number; width: number; height: number },
) {
  return (
    a.x < b.x + b.width &&
    b.x < a.x + a.width &&
    a.y < b.y + b.height &&
    b.y < a.y + a.height
  );
}

test("Show mode has exactly one timeline and no overlay covering the canvas", async ({
  page,
}) => {
  await showMode(page);
  await expect(timeline(page)).toHaveCount(1);
  await expect(timeline(page)).toBeVisible();
  // The old floating "Edit sequence" editor must be gone.
  await expect(
    page.getByRole("button", { name: /edit sequence/i }),
  ).toHaveCount(0);
  const t = await box(timeline(page));
  const c = await box(canvas(page));
  expect(intersects(t, c)).toBe(false);
  // Timeline sits at the bottom, below the canvas.
  expect(t.y).toBeGreaterThanOrEqual(c.y + c.height - 1);
});

test("resize handle is an accessible horizontal separator on the timeline top edge", async ({
  page,
}) => {
  await showMode(page);
  const hd = handle(page);
  await expect(hd).toHaveCount(1);
  await expect(hd).toHaveAttribute("role", "separator");
  await expect(hd).toHaveAttribute("aria-orientation", "horizontal");
  const t = await box(timeline(page));
  const h = await box(hd);
  expect(Math.abs(h.y + h.height / 2 - t.y)).toBeLessThanOrEqual(h.height + 4);
});

test("dragging the handle up grows the timeline and shrinks the canvas; down shrinks it", async ({
  page,
}) => {
  await showMode(page);
  const h0 = await height(page);
  const workspace = page.locator(".dtMain");
  const available = (await box(workspace)).height;
  const c0 = (await box(canvas(page))).height;

  await drag(page, -200);
  const h1 = await height(page);
  expect(Math.abs(h1 - h0 - 200)).toBeLessThanOrEqual(4);
  // The workspace loses the whole drag distance. The aspect-fitted
  // preview can use up its letterboxing before its picture shrinks.
  expect(
    Math.abs(available - (await box(workspace)).height - 200),
  ).toBeLessThanOrEqual(4);
  await expect
    .poll(async () => (await box(canvas(page))).height)
    .toBeLessThan(c0);
  const c1 = (await box(canvas(page))).height;

  await drag(page, 100);
  const h2 = await height(page);
  expect(Math.abs(h1 - h2 - 100)).toBeLessThanOrEqual(4);
  await expect
    .poll(async () => (await box(canvas(page))).height)
    .toBeGreaterThan(c1);
});

test("height is clamped to a minimum of 92px with room left for the workspace", async ({
  page,
}) => {
  await showMode(page);
  const vh = page.viewportSize()!.height;

  await drag(page, 3000);
  const min = await height(page);
  expect(min).toBe(92);
  expect(min).toBeLessThan(200);

  await drag(page, -3000);
  const max = await height(page);
  expect(max).toBeLessThanOrEqual(vh * 0.7 + 2);
  expect(max).toBeGreaterThan(vh * 0.4);
  // Canvas must stay visible at max height.
  expect((await box(canvas(page))).height).toBeGreaterThan(50);
});

test("keyboard ArrowUp/ArrowDown on the focused handle change the height", async ({
  page,
}) => {
  await showMode(page);
  const h0 = await height(page);
  await handle(page).focus();
  await page.keyboard.press("ArrowUp");
  await page.keyboard.press("ArrowUp");
  await expect.poll(() => height(page)).toBeGreaterThan(h0);
  const h1 = await height(page);
  await page.keyboard.press("ArrowDown");
  await page.keyboard.press("ArrowDown");
  await page.keyboard.press("ArrowDown");
  await expect.poll(() => height(page)).toBeLessThan(h1);
});

test("timeline height persists across reload", async ({ page }) => {
  await showMode(page);
  await drag(page, -150);
  const before = await height(page);
  // Let any debounced persistence flush.
  await page.waitForTimeout(500);
  await page.reload();
  await expect(page.locator("main.dtRoot")).toBeVisible();
  await expect(timeline(page)).toHaveCount(1);
  if ((await page.locator("main.dtRoot").getAttribute("data-mode")) !== "show")
    await showMode(page);
  await expect
    .poll(async () => Math.abs((await height(page)) - before))
    .toBeLessThanOrEqual(4);
});

test("scene clips are fully inside the timeline's visible box at default height", async ({
  page,
}) => {
  await showMode(page);
  const tl = timeline(page);
  const add = tl.getByRole("button", { name: /Add Scene/ });
  await add.first().click();
  await add.first().click();
  const clips = tl.locator(".dtClip");
  await expect.poll(() => clips.count()).toBeGreaterThanOrEqual(2);
  const t = await box(tl);
  const n = await clips.count();
  for (let i = 0; i < n; i++) {
    const c = await box(clips.nth(i));
    expect(c.x, `clip ${i} left`).toBeGreaterThanOrEqual(t.x - 0.5);
    expect(c.y, `clip ${i} top`).toBeGreaterThanOrEqual(t.y - 0.5);
    expect(c.x + c.width, `clip ${i} right`).toBeLessThanOrEqual(
      t.x + t.width + 0.5,
    );
    expect(c.y + c.height, `clip ${i} bottom`).toBeLessThanOrEqual(
      t.y + t.height + 0.5,
    );
  }
});
