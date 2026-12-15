import { expect, test } from "@playwright/test";

test("each animatable FX dial gets an Animate button", async ({ page }) => {
  page.on("pageerror", (error) => {
    throw error;
  });
  await page.goto("/?desktop");
  const inspector = page.getByRole("complementary", { name: "Inspector" });
  await inspector.getByRole("tab", { name: "FX" }).click();
  const add = async (name: string) => {
    await inspector.getByRole("button", { name: "Post", exact: true }).click();
    await inspector.getByRole("button", { name, exact: true }).click();
  };
  const buttons = inspector.locator(".params .dtAnimate");

  await add("Kaleidoscope");
  await expect(inspector.locator(".params .dtFxDial")).toHaveCount(1);
  await expect(buttons).toHaveAttribute(
    "aria-label",
    /Animate Kaleidoscope Slices/,
  );

  await add("Blur");
  await expect(buttons).toHaveCount(1);
  await expect(buttons).toHaveAttribute("aria-label", /Animate Blur Radius/);

  await add("Slide");
  await expect(inspector.locator(".params .dtFxDials")).toBeVisible();
  const labels = await buttons.evaluateAll((els) =>
    els.map((el) => el.getAttribute("aria-label")),
  );
  expect(labels).toEqual(
    expect.arrayContaining(["Animate Slide Speed X", "Animate Slide Speed Y"]),
  );
});
