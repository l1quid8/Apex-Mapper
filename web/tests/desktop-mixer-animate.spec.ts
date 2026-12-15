import { expect, test } from "@playwright/test";

test.beforeEach(async ({ page }) => {
  page.on("pageerror", (error) => {
    throw error;
  });
  await page.goto("/?desktop");
  await expect(page.locator("main.dtRoot")).toBeVisible();
});

test("each mixer slot's opacity control has an animate button naming slot and param", async ({
  page,
}) => {
  const inspector = page.locator('[data-dock="right"]');
  await expect(inspector.getByRole("tab", { name: "Mixer" })).toHaveAttribute(
    "aria-selected",
    "true",
  );
  await inspector.getByRole("button", { name: "Slot", exact: true }).click();
  await expect(page.locator(".dtSlot")).toHaveCount(2);

  const names = await page.locator(".dtSlot strong").allTextContents();
  expect(names).toHaveLength(2);
  for (const [i, name] of names.entries()) {
    await page.locator(".dtSlot").nth(i).click();
    const row = inspector
      .locator(".dtMixerParam")
      .filter({ hasText: "Opacity" });
    await expect(row.locator("input[type=range]")).toBeVisible();
    const button = row.locator(".dtAnimate");
    await expect(button).toHaveCount(1);
    await expect(button).toHaveAttribute(
      "aria-label",
      "Animate " + name + " Opacity",
    );
  }
});
