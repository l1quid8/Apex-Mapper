import { expect, test } from "@playwright/test";

test("each animatable FX dial gets an Animate button", async ({ page }) => {
  page.on("pageerror", (error) => {
    throw error;
  });
  await page.goto("/?desktop");
  const inspector = page.getByRole("complementary", { name: "Inspector" });
  await inspector.getByRole("tab", { name: "FX" }).click();
  await inspector.getByRole("button", { name: "Post", exact: true }).click();
  await inspector
    .getByRole("button", { name: "Kaleidoscope", exact: true })
    .click();
  const dials = inspector.locator(".params .dtFxDial");
  await expect(dials).toHaveCount(1);
  await expect(dials.locator(".dtAnimate")).toHaveAttribute(
    "aria-label",
    /Animate Kaleidoscope Slices/,
  );
});
