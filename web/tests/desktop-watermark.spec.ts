import { expect, test, type Page } from "@playwright/test";

test.beforeEach(async ({ page }) => {
  page.on("pageerror", (error) => {
    throw error;
  });
  await page.goto("/?desktop");
  await expect(page.locator("main.dtRoot")).toBeVisible();
});

// Push the project over the free cap so the watermark notice shows.
async function showNotice(page: Page) {
  await page.getByLabel("Pretend unlocked").check();
  const surfaces = page.getByRole("region", { name: "Surfaces" });
  const add = surfaces.getByRole("button", { name: "Add", exact: true });
  for (let i = 0; i < 3; i++) await add.click();
  await page.getByLabel("Pretend unlocked").uncheck();
  const notice = page.locator(".paywallBanner");
  await expect(notice).toBeVisible();
  return notice;
}

for (const width of [1024, 1440, 2560]) {
  test(`watermark notice never covers output controls at ${width}px`, async ({
    page,
  }) => {
    await page.setViewportSize({ width, height: 800 });
    const notice = await showNotice(page);
    await expect(notice).toContainText("Watermark on");
    const nb = (await notice.boundingBox())!;
    for (const name of ["Rotation", "Render size"]) {
      const select = page
        .getByRole("region", { name: "Projector output" })
        .locator("label.dtField", { hasText: name })
        .locator("select");
      await expect(select).toBeVisible();
      const sb = (await select.boundingBox())!;
      const overlap =
        nb.x < sb.x + sb.width &&
        sb.x < nb.x + nb.width &&
        nb.y < sb.y + sb.height &&
        sb.y < nb.y + nb.height;
      expect(
        overlap,
        `${name} overlaps notice ${JSON.stringify([nb, sb])}`,
      ).toBe(false);
      await select.click({ timeout: 3000 });
      await page.keyboard.press("Escape");
    }
  });
}
