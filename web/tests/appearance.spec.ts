import { test, expect, type Page } from "@playwright/test";

const button = (p: Page, name: string) =>
  p.getByRole("button", { name, exact: true });
const prefs = async (p: Page) => {
  await button(p, "Project vault").click();
  await button(p, "Preferences").click();
};
const theme = (p: Page) =>
  p.locator("html").evaluate((el) => el.getAttribute("data-theme"));
const bg = (p: Page) =>
  p.locator("html").evaluate((el) => getComputedStyle(el).backgroundColor);

async function open(p: Page) {
  await p.goto("/?mockup");
  await p.getByTitle("Fluid").click();
  await p.getByTitle("Workbench", { exact: true }).click();
  await expect(p.locator(".slot")).toBeVisible();
}

test("appearance switches the interface, follows system, persists and defaults to dark", async ({
  page: p,
}) => {
  await open(p);
  // Dark is the default, so nobody's app changes until they choose.
  expect(await theme(p)).toBe("dark");
  expect(await bg(p)).toBe("rgb(8, 10, 14)");

  await prefs(p);
  const group = p.getByRole("radiogroup", { name: "Appearance" });
  await expect(group.getByRole("radio")).toHaveText([
    "Light",
    "Dark",
    "System",
  ]);
  await expect(group.getByRole("radio", { name: "Dark" })).toHaveAttribute(
    "aria-checked",
    "true",
  );

  const lightBtn = group.getByRole("radio", { name: "Light" });
  await lightBtn.click();
  expect(await theme(p)).toBe("light");
  expect(await bg(p)).toBe("rgb(242, 243, 245)");

  // Hovering the active pill preserves its accent fill and ink.
  await lightBtn.hover();
  await expect(lightBtn).toHaveCSS("background-color", "rgb(216, 255, 62)");
  await expect(lightBtn).toHaveCSS("color", "rgb(17, 22, 9)");

  // The setting survives a reload.
  await open(p);
  expect(await theme(p)).toBe("light");
  expect(await bg(p)).toBe("rgb(242, 243, 245)");

  // The stage and the projector canvas stay dark in light mode.
  expect(
    await p
      .locator(".frame")
      .evaluate((el) => getComputedStyle(el).backgroundColor),
  ).toBe("rgb(0, 0, 0)");

  await prefs(p);
  await p
    .getByRole("radiogroup", { name: "Appearance" })
    .getByRole("radio", { name: "System" })
    .click();
  expect(await theme(p)).toBeNull();

  await p.emulateMedia({ colorScheme: "light" });
  expect(await bg(p)).toBe("rgb(242, 243, 245)");
  await p.emulateMedia({ colorScheme: "dark" });
  expect(await bg(p)).toBe("rgb(8, 10, 14)");

  await p
    .getByRole("radiogroup", { name: "Appearance" })
    .getByRole("radio", { name: "Dark" })
    .click();
  expect(await theme(p)).toBe("dark");
  expect(await bg(p)).toBe("rgb(8, 10, 14)");
});

test("a light accent still reads as accent text on a light panel", async ({
  page: p,
}) => {
  await open(p);
  await prefs(p);
  await p
    .getByRole("radiogroup", { name: "Appearance" })
    .getByRole("radio", { name: "Light" })
    .click();
  await p.getByRole("radio", { name: "Accent #D8FF3E", exact: true }).click();
  const dark = await p
    .locator(".frame")
    .evaluate((el) => getComputedStyle(el).backgroundColor);
  expect(dark).toBe("rgb(0, 0, 0)");
  // The darkened accent is used for text, so it is not the raw Laser Volt.
  const text = await p
    .locator(".orbAnchor small")
    .first()
    .evaluate((el) => getComputedStyle(el).color);
  expect(text).not.toBe("rgb(216, 255, 62)");
  expect(text).toBe("rgb(91, 107, 26)");
});

test("desktop Project panel places Appearance directly above Accent color", async ({
  page: p,
}) => {
  await p.goto("/?desktop");
  await p.getByRole("tab", { name: "Project" }).click();
  const fields = p.locator(".dtField.wide > span");
  const labels = await fields.allTextContents();
  const appIdx = labels.indexOf("Appearance");
  const accIdx = labels.indexOf("Accent color");
  expect(appIdx).toBeGreaterThanOrEqual(0);
  expect(accIdx).toBe(appIdx + 1);

  await p
    .getByRole("radiogroup", { name: "Appearance" })
    .getByRole("radio", { name: "Light" })
    .click();
  expect(await theme(p)).toBe("light");
  expect(await bg(p)).toBe("rgb(242, 243, 245)");
});
