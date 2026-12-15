import { expect, test } from "@playwright/test";

import { effects, dials } from "../src/catalog";
test("each animatable FX dial gets an Animate button", async ({ page }) => {
  page.on("pageerror", (error) => {
    throw error;
  });
  await page.goto("/?desktop");
  const inspector = page.getByRole("complementary", { name: "Inspector" });
  await inspector.getByRole("tab", { name: "FX" }).click();
  for (const effect of effects) {
    await inspector.getByTitle("Add post-crop effect").click();
    await inspector
      .locator(".palette")
      .getByRole("button", { name: effect.label, exact: true })
      .click();
    const rows = inspector.locator(".params .dtFxDial");
    await expect(rows).toHaveCount(dials(effect).length);
    for (const dial of dials(effect))
      await expect(
        rows.getByRole("button", {
          name: "Animate " + effect.label + " " + dial.label,
          exact: true,
        }),
      ).toBeVisible();
  }
});
