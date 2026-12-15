import { expect, test, type Locator } from "@playwright/test";

const params = [
  "opacity",
  "speed",
  "density",
  "glow",
  "hue",
  "saturation",
  "brightness",
];
const title = (k: string) => k[0].toUpperCase() + k.slice(1);

test.beforeEach(async ({ page }) => {
  page.on("pageerror", (error) => {
    throw error;
  });
  await page.goto("/?desktop");
  await expect(page.locator("main.dtRoot")).toBeVisible();
  await page
    .getByRole("complementary", { name: "Inspector" })
    .getByRole("tab", { name: "Tune" })
    .click();
  await expect(page.locator(".tuner")).toBeVisible();
});

// The animate button must be a sibling of its control, and be labelled.
async function expectAnimate(control: Locator, param: string) {
  const sibling = control.locator(
    "xpath=following-sibling::*[contains(@class,'dtAnimate')]",
  );
  await expect(sibling).toHaveCount(1);
  await expect(sibling).toHaveAccessibleName("Animate " + title(param));
}

test("mixer sliders each have an animate button", async ({ page }) => {
  await page.locator(".tuner").getByTitle("Precision mixer").click();
  for (const k of params)
    await expectAnimate(
      page.locator(".tuner .mixer").getByLabel(k, { exact: true }),
      k,
    );
});

test("pad parameter buttons each have an animate button", async ({ page }) => {
  const seen = new Set<string>();
  for (const axis of ["Hue / Sat", "Spd / Dns", "Bri / Glow"]) {
    await page.locator(".tuner").getByRole("button", { name: axis }).click();
    const buttons = page.locator(".tuner button.param");
    await expect(buttons).toHaveCount(3);
    for (let i = 0; i < 3; i++) {
      const b = buttons.nth(i);
      const k = (await b.evaluate((n) => n.firstChild!.textContent))!;
      seen.add(k);
      await expectAnimate(b, k);
    }
  }
  expect([...seen].sort()).toEqual([...params].sort());
});

test("the detail slider has an animate button", async ({ page }) => {
  await page.locator(".tuner button.param").first().click();
  await expectAnimate(page.locator(".tuner").getByRole("slider"), "hue");
});

test("the phone Tune panel has no animate buttons", async ({ page }) => {
  await page.goto("/?mockup");
  await expect(page.locator(".frame")).toBeVisible();
  await expect(page.locator(".dtAnimate")).toHaveCount(0);
});
