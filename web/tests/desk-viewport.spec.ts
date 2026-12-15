import { expect, test, type Page } from "@playwright/test";

const SCALE_KEY = "mapper.timeline.scale";

const pps = async (page: Page) =>
  Number(await page.getByTestId("pps").textContent());
const scrollLeft = async (page: Page) =>
  Number(await page.getByTestId("scroll-left").textContent());
const strip = (page: Page) => page.getByTestId("viewport-strip");
const marker = (page: Page, second: number) =>
  page.locator(`[data-second="${second}"]`);
const markerX = async (page: Page, second: number) =>
  (await marker(page, second).boundingBox())!.x;

async function open(page: Page, stored?: string) {
  page.on("pageerror", (error) => {
    throw error;
  });
  await page.goto("/?desktop&lab=viewport");
  await page.evaluate(
    ([key, value]) => {
      if (value == null) localStorage.removeItem(key);
      else localStorage.setItem(key, value);
    },
    [SCALE_KEY, stored ?? null] as const,
  );
  await page.reload();
  await expect(strip(page)).toBeVisible();
}

test("ctrl+wheel zooms around the cursor; plain wheel only scrolls", async ({
  page,
}) => {
  await open(page);
  expect(await pps(page)).toBe(72);
  await strip(page).evaluate((el) => (el.scrollLeft = 300));
  await expect(page.getByTestId("scroll-left")).toHaveText("300");

  const box = (await strip(page).boundingBox())!;
  const x = await markerX(page, 9);
  expect(x).toBeGreaterThan(box.x);
  expect(x).toBeLessThan(box.x + box.width);
  await page.mouse.move(x, box.y + box.height / 2);

  await page.keyboard.down("Control");
  await page.mouse.wheel(0, -100);
  await page.keyboard.up("Control");
  await expect.poll(() => pps(page)).toBeGreaterThan(72);
  const zoomedIn = await pps(page);
  await expect
    .poll(async () => Math.abs((await markerX(page, 9)) - x))
    .toBeLessThanOrEqual(2);
  await expect.poll(() => scrollLeft(page)).toBeGreaterThan(300);

  await page.keyboard.down("Meta");
  await page.mouse.wheel(0, 100);
  await page.mouse.wheel(0, 100);
  await page.keyboard.up("Meta");
  await expect.poll(() => pps(page)).toBeLessThan(zoomedIn);
  await expect
    .poll(async () => Math.abs((await markerX(page, 9)) - x))
    .toBeLessThanOrEqual(2);

  // A trackpad pinch arrives as a ctrl+wheel with small deltas.
  const before = await pps(page);
  await strip(page).dispatchEvent("wheel", {
    deltaY: -12,
    ctrlKey: true,
    clientX: x,
    clientY: box.y + box.height / 2,
  });
  await expect.poll(() => pps(page)).toBeGreaterThan(before);
  await expect
    .poll(async () => Math.abs((await markerX(page, 9)) - x))
    .toBeLessThanOrEqual(2);

  // Plain horizontal wheel scrolls natively and leaves the scale alone.
  const scale = await pps(page);
  const left = await scrollLeft(page);
  await page.mouse.wheel(240, 0);
  await expect.poll(() => scrollLeft(page)).toBeGreaterThan(left);
  expect(await pps(page)).toBe(scale);
});

test("Fit shows the whole show and the zoom bar is keyboard operable", async ({
  page,
}) => {
  await open(page);
  await strip(page).evaluate((el) => (el.scrollLeft = 900));
  await page.getByRole("button", { name: "Fit" }).click();
  const width = await strip(page).evaluate((el) => el.clientWidth);
  await expect.poll(() => pps(page)).toBeCloseTo((width - 48) / 60, 2);
  await expect(page.getByTestId("scroll-left")).toHaveText("0");
  const box = (await strip(page).boundingBox())!;
  const end = (await marker(page, 60).boundingBox())!;
  expect(end.x).toBeGreaterThanOrEqual(box.x);
  expect(end.x).toBeLessThanOrEqual(box.x + box.width);

  const slider = page.getByRole("slider", { name: "Timeline zoom" });
  const fitted = await pps(page);
  await slider.focus();
  await page.keyboard.press("ArrowRight");
  await page.keyboard.press("ArrowRight");
  await expect.poll(() => pps(page)).toBeGreaterThan(fitted);
  await expect(slider).toHaveAttribute("aria-valuetext", /px per second/);
  await page.keyboard.press("End");
  await expect.poll(() => pps(page)).toBe(480);
  await expect(page.getByRole("button", { name: "Zoom in" })).toBeDisabled();
  await page.keyboard.press("Home");
  await expect.poll(() => pps(page)).toBe(8);
  await expect(page.getByRole("button", { name: "Zoom out" })).toBeDisabled();

  await page.getByRole("button", { name: "Zoom in" }).focus();
  await page.keyboard.press("Enter");
  await expect.poll(() => pps(page)).toBeGreaterThan(8);
});

test("the zoom buttons keep the playhead where it is", async ({ page }) => {
  await open(page);
  await page.getByLabel("Playhead seconds").fill("6");
  const head = page.getByTestId("lab-playhead");
  const x = (await head.boundingBox())!.x;
  await page.getByRole("button", { name: "Zoom in" }).click();
  await expect.poll(() => pps(page)).toBeGreaterThan(72);
  await expect
    .poll(async () => Math.abs((await head.boundingBox())!.x - x))
    .toBeLessThanOrEqual(2);
  await page.getByRole("button", { name: "Zoom out" }).click();
  await expect.poll(() => pps(page)).toBeCloseTo(72, 6);
  await expect
    .poll(async () => Math.abs((await head.boundingBox())!.x - x))
    .toBeLessThanOrEqual(2);
  // Zooming out further would need a negative scroll to hold the playhead,
  // so the view pins to the start of the show instead.
  await page.getByRole("button", { name: "Zoom out" }).click();
  await expect.poll(() => pps(page)).toBeLessThan(72);
  await expect(page.getByTestId("scroll-left")).toHaveText("0");
  const box = (await strip(page).boundingBox())!;
  const scale = await pps(page);
  await expect
    .poll(async () =>
      Math.abs((await head.boundingBox())!.x - (box.x + 1 + 6 * scale)),
    )
    .toBeLessThanOrEqual(2);
});

test("the scale persists across a reload and junk is repaired", async ({
  page,
}) => {
  await open(page);
  await page.getByRole("button", { name: "Zoom in" }).click();
  await page.getByRole("button", { name: "Zoom in" }).click();
  const zoomed = await pps(page);
  expect(zoomed).toBeGreaterThan(72);
  await expect
    .poll(() => page.evaluate((k) => localStorage.getItem(k), SCALE_KEY))
    .toBe(String(zoomed));
  await page.reload();
  await expect.poll(() => pps(page)).toBe(zoomed);

  for (const [stored, expected] of [
    ["garbage", 72],
    ["", 72],
    ["NaN", 72],
    ["Infinity", 72],
    ["1e9", 480],
    ["-4", 8],
    ["150", 150],
  ] as const) {
    await page.evaluate(([k, v]) => localStorage.setItem(k, v), [
      SCALE_KEY,
      stored,
    ] as const);
    await page.reload();
    await expect.poll(() => pps(page), stored).toBe(expected);
  }
});

test("a storage that throws does not break the timeline", async ({ page }) => {
  await page.addInitScript(() => {
    Storage.prototype.getItem = () => {
      throw new Error("denied");
    };
    Storage.prototype.setItem = () => {
      throw new Error("quota");
    };
  });
  page.on("pageerror", (error) => {
    throw error;
  });
  await page.goto("/?desktop&lab=viewport");
  await expect(strip(page)).toBeVisible();
  expect(await pps(page)).toBe(72);
  await page.getByRole("button", { name: "Zoom in" }).click();
  await expect.poll(() => pps(page)).toBeGreaterThan(72);
});

test("the view follows the playhead only while playing", async ({ page }) => {
  await open(page);
  const seconds = page.getByLabel("Playhead seconds");
  const head = page.getByTestId("lab-playhead");
  const box = (await strip(page).boundingBox())!;

  // Paused: moving the playhead off screen does not scroll.
  await seconds.fill("40");
  await page.waitForTimeout(100);
  expect(await scrollLeft(page)).toBe(0);

  await page.getByLabel("Playing").check();
  await expect.poll(() => scrollLeft(page)).toBeGreaterThan(0);
  const h = (await head.boundingBox())!;
  expect(h.x).toBeGreaterThanOrEqual(box.x);
  expect(h.x).toBeLessThanOrEqual(box.x + box.width);

  // Within the view nothing moves; past the right margin it pages forward.
  const paged = await scrollLeft(page);
  await seconds.fill("41");
  await page.waitForTimeout(100);
  expect(await scrollLeft(page)).toBe(paged);
  await seconds.fill("55");
  await expect.poll(() => scrollLeft(page)).toBeGreaterThan(paged);

  // A loop back to the start scrolls back.
  await seconds.fill("0");
  await expect(page.getByTestId("scroll-left")).toHaveText("0");
});
