import { expect, test, type Page } from "@playwright/test";

test.beforeEach(async ({ page }) => {
  page.on("pageerror", (error) => {
    throw error;
  });
  await page.goto("/?desktop");
  await expect(page.locator("main.dtRoot")).toBeVisible();
});

// Push the project over the free cap so the watermark notice shows. The
// notice lives in the output bar: a short chip there and the full line inside
// the Output settings popover.
async function showNotice(page: Page) {
  // The debug unlock is in Settings -> License & About, the surface list in Surfaces.
  await page.getByRole("button", { name: "Apex Mapper menu" }).click();
  await page.getByRole("menuitem", { name: /Free tier/ }).click();
  await page.getByLabel("Pretend unlocked").check();
  await page.getByRole("button", { name: "Close settings" }).click();
  await page.getByRole("tab", { name: "Surfaces", exact: true }).click();
  const surfaces = page.getByRole("region", { name: "Surfaces" });
  const add = surfaces.getByRole("button", { name: "Add", exact: true });
  for (let i = 0; i < 3; i++) await add.click();
  await page.getByRole("button", { name: "Apex Mapper menu" }).click();
  await page.getByRole("menuitem", { name: /Unlocked/ }).click();
  await page.getByLabel("Pretend unlocked").uncheck();
  await page.getByRole("button", { name: "Close settings" }).click();
  const output = page.getByRole("region", { name: "Projector output" });
  const chip = output.getByRole("button", { name: /^Watermark on/ });
  await expect(chip).toBeVisible();
  // The shared floating banner gives way to the chip.
  await expect(page.locator(".paywallBanner")).toBeHidden();
  await output.getByRole("button", { name: "Output settings" }).click();
  const dialog = page.getByRole("dialog", { name: "Output settings" });
  const notice = dialog.getByRole("note");
  await expect(notice).toBeVisible();
  return { output, dialog, chip, notice };
}

for (const width of [1024, 1180, 1440, 2560]) {
  test(`watermark notice never covers output controls at ${width}px`, async ({
    page,
  }) => {
    await page.setViewportSize({ width, height: 800 });
    const { output, dialog, chip, notice } = await showNotice(page);
    await expect(chip).toContainText("Watermark on");
    await expect(notice).toContainText("Watermark on");
    const controls = output.locator("button, select, input");
    const count = await controls.count();
    for (const n of [chip, notice]) {
      const nb = (await n.boundingBox())!;
      for (let i = 0; i < count; i++) {
        const control = controls.nth(i);
        if (!(await control.isVisible())) continue;
        const inside = await n.evaluate(
          (el, c) => el.contains(c),
          await control.elementHandle(),
        );
        if (inside) continue;
        const sb = (await control.boundingBox())!;
        const overlap =
          nb.x < sb.x + sb.width &&
          sb.x < nb.x + nb.width &&
          nb.y < sb.y + sb.height &&
          sb.y < nb.y + nb.height;
        expect(
          overlap,
          `control ${i} overlaps notice ${JSON.stringify([nb, sb])}`,
        ).toBe(false);
      }
    }
    for (const name of ["Rotation", "Render size"]) {
      const select = dialog
        .locator("label.dtField", { hasText: name })
        .locator("select");
      await expect(select).toBeVisible();
      await select.click({ trial: true, timeout: 3000 });
    }
  });
}
