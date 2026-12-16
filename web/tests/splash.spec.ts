import { expect, test, type Page } from "@playwright/test";

// Automated browsers skip the splash unless ?splash asks for it (see wantsSplash).
const splash = (page: Page) => page.locator(".launchSplash");

/** How many of the splash canvas's pixels are visibly lit. */
const lit = (page: Page) =>
  page.evaluate(() => {
    const canvas = document.querySelector<HTMLCanvasElement>(
      ".launchSplash canvas",
    );
    if (!canvas) return -1;
    const data = canvas
      .getContext("2d")!
      .getImageData(0, 0, canvas.width, canvas.height).data;
    let count = 0;
    for (let i = 3; i < data.length; i += 4) if (data[i] > 24) count++;
    return count;
  });

test.beforeEach(({ page }) => {
  page.on("pageerror", (error) => {
    throw error;
  });
});

test("desktop opens with the logo building, then hands over to the editor", async ({
  page,
}) => {
  const opened = Date.now();
  await page.goto("/?desktop&splash");
  await expect(splash(page)).toBeVisible();
  await expect(splash(page)).toHaveAttribute("aria-label", "Apex Mapper");
  // Partway through the build only part of the logo is drawn.
  await page.waitForTimeout(450);
  const partial = await lit(page);
  await page.waitForTimeout(1100);
  const finished = await lit(page);
  expect(partial).toBeGreaterThan(0);
  expect(finished).toBeGreaterThan(partial * 1.2);
  // The fade lasts 0.4s, shorter than expect's later poll gaps, so watch every frame.
  await page.waitForFunction(
    () => document.querySelector(".launchSplash")?.classList.contains("fading"),
    null,
    { polling: "raf", timeout: 2500 },
  );
  await expect(splash(page)).toHaveCount(0, { timeout: 2000 });
  expect(Date.now() - opened).toBeGreaterThanOrEqual(2000);
  // Nothing is left blocking the editor.
  await page.getByRole("tab", { name: "Stage", exact: true }).click();
});

test("the Aperture web app opens with the splash too", async ({ page }) => {
  await page.goto("/?splash");
  await expect(splash(page)).toBeVisible();
  await expect(splash(page)).toHaveCount(0, { timeout: 4000 });
});

test("disabled animations show the finished logo and skip the fade", async ({
  page,
}) => {
  await page.addInitScript(() =>
    localStorage.setItem(
      "aperture.preferences.v1",
      JSON.stringify({ disableAppAnimations: true }),
    ),
  );
  await page.goto("/?desktop&splash");
  await expect(splash(page)).toBeVisible();
  await page.waitForTimeout(300);
  const early = await lit(page);
  await page.waitForTimeout(1300);
  expect(early).toBeGreaterThan(0);
  expect(await lit(page)).toBe(early);
  await expect(splash(page)).toHaveCount(0, { timeout: 1500 });
  await expect(page.locator(".launchSplash.fading")).toHaveCount(0);
});

test("reduce motion shows the finished logo at once", async ({ browser }) => {
  const context = await browser.newContext({ reducedMotion: "reduce" });
  const page = await context.newPage();
  await page.goto("/?desktop&splash");
  await expect(splash(page)).toBeVisible();
  await page.waitForTimeout(300);
  const early = await lit(page);
  await page.waitForTimeout(1300);
  expect(early).toBeGreaterThan(0);
  expect(await lit(page)).toBe(early);
  await expect(splash(page)).toHaveCount(0, { timeout: 1500 });
  await context.close();
});

for (const address of ["/?map-pad&splash", "/map-pad/?splash", "/map-pad/index.html?splash"]) {
  test(`the Map Pad remote never shows the splash (${address})`, async ({ page }) => {
    await page.goto(address);
    // It really is the Map Pad, not the editor with the splash merely missing.
    await expect(page).toHaveTitle(/Map Pad/);
    await page.waitForTimeout(200);
    await expect(splash(page)).toHaveCount(0);
  });
}
