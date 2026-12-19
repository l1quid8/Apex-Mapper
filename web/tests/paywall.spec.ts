import { test, expect, type Page, type Locator } from "@playwright/test";
import type { Project } from "../src/document";
const doc = async (p: Page): Promise<Project> =>
  JSON.parse(await p.locator("textarea").inputValue());
const count = async (p: Page) => (await doc(p)).mapping.warpViews.length;
const button = (p: Page | Locator, name: string) =>
  p.getByRole("button", { name, exact: true });
const sheet = (p: Page) =>
  p.getByRole("dialog", { name: "Unlock Apex Mapper" });
const saved = (p: Page) =>
  p.evaluate(
    () =>
      JSON.parse(localStorage.getItem("apex.focus.mapping.v1") || "null")
        ?.mapping.warpViews.length,
  );
const watch = (p: Page) =>
  p.on("pageerror", (e) => {
    throw e;
  });
test.afterEach(async ({ page }) => {
  await expect(page.locator("pre[role=alert]")).toHaveCount(0);
});

test.describe("Aperture", () => {
  test.beforeEach(async ({ page: p }) => {
    watch(p);
    await p.goto("/?mockup");
    await p.getByTitle("Fluid").click();
    await p.getByTitle("Workbench", { exact: true }).click();
    await p.locator(".orb").click();
    await p.locator(".ringArcs").getByText("Stage", { exact: true }).click();
  });
  const add = async (p: Page, shape: string) => {
    await p.getByTitle("Shape Forge").click();
    await button(p.locator(".halo"), shape).click();
  };
  test("a free project stops at 4 surfaces and opens the sheet", async ({
    page: p,
  }) => {
    expect(await count(p)).toBe(3);
    await add(p, "Square");
    expect(await count(p)).toBe(4);
    await expect(sheet(p)).toHaveCount(0);
    await add(p, "Square");
    await expect(sheet(p)).toBeVisible();
    await expect(sheet(p)).toContainText(
      "Free projects hold up to 4 shapes. Unlock to add as many as your wall needs.",
    );
    await expect(sheet(p)).toContainText("Prototype · no payment");
    expect(await count(p)).toBe(4);
    await button(sheet(p), "Not Now").click();
    await expect(sheet(p)).toHaveCount(0);
    await p.keyboard.press("Escape");
    // Templates add several shapes at once and are gated as a whole.
    await add(p, "Cube");
    await expect(sheet(p)).toBeVisible();
    expect(await count(p)).toBe(4);
    await p.keyboard.press("Escape");
    await expect(sheet(p)).toHaveCount(0);
  });
  test("the sheet is modal for keyboard users", async ({ page: p }) => {
    await add(p, "Square");
    await p.getByTitle("Shape Forge").click();
    const square = button(p.locator(".halo"), "Square");
    await square.focus();
    await p.keyboard.press("Enter");
    await expect(sheet(p)).toBeVisible();
    await expect(button(sheet(p), "Unlock")).toBeFocused();
    const before = await doc(p);
    // Editor shortcuts don't run behind the sheet.
    for (const k of ["h", "Control+z", "Meta+z", "Control+Shift+z"])
      await p.keyboard.press(k);
    await expect(p.getByLabel("Restore HUD")).toHaveCount(0);
    expect(await doc(p)).toEqual(before);
    await expect(sheet(p)).toBeVisible();
    // Tab and Shift+Tab stay inside.
    for (let i = 0; i < 5; i++) {
      await p.keyboard.press("Tab");
      expect(
        await sheet(p).evaluate((el) => el.contains(document.activeElement)),
      ).toBe(true);
    }
    await button(sheet(p), "Unlock").focus();
    await p.keyboard.press("Shift+Tab");
    await expect(button(sheet(p), "Not Now")).toBeFocused();
    await p.keyboard.press("Escape");
    await expect(sheet(p)).toHaveCount(0);
    await expect(square).toBeFocused();
  });
  test("Pretend unlocked lifts the cap", async ({ page: p }) => {
    await add(p, "Square");
    await p.getByLabel("Pretend unlocked").check();
    await add(p, "Square");
    await expect(sheet(p)).toHaveCount(0);
    expect(await count(p)).toBe(5);
    await p.getByLabel("Pretend unlocked").uncheck();
  });
  test("applying an over-cap project explains the watermark once", async ({
    page: p,
  }) => {
    const d = await doc(p);
    for (let i = 0; i < 2; i++)
      d.mapping.warpViews.push({
        ...structuredClone(d.mapping.warpViews[0]),
        warpID: crypto.randomUUID(),
        isSelected: false,
      });
    await p.getByText("Document & history").click();
    await p.locator("textarea").fill(JSON.stringify(d));
    await button(p, "Apply JSON").click();
    await expect(sheet(p)).toContainText(
      "This project has 5 shapes. Free projects with more than 4 shapes show the Apex Mapper mark on the projector.",
    );
    expect(await count(p)).toBe(5);
    await button(sheet(p), "Not Now").click();
    await expect(p.locator(".paywallBanner")).toHaveText(
      "Watermark on: more than 4 shapes · Unlock",
    );
    // Undo while the notice is open closes it instead of showing a stale count.
    await p.locator(".paywallBanner").click();
    await expect(sheet(p)).toContainText("This project has 5 shapes.");
    await p.getByTitle("2-finger undo").click();
    await expect(sheet(p)).toHaveCount(0);
    expect(await count(p)).toBe(3);
  });
});

test.describe("phone studies", () => {
  test.use({
    viewport: { width: 393, height: 852 },
    hasTouch: true,
    isMobile: true,
  });
  test("Focus Map Add is gated", async ({ page: p }) => {
    watch(p);
    await p.goto("/?focus");
    await p.locator(".focusNav").getByText("Map", { exact: true }).tap();
    await p.getByTitle("Shape Forge").tap();
    await p.locator(".halo").getByText("Circle").tap();
    await expect(sheet(p)).toHaveCount(0);
    await expect.poll(() => saved(p)).toBe(4);
    await p.getByTitle("Shape Forge").tap();
    await p.locator(".halo").getByText("Circle").tap();
    await expect(sheet(p)).toBeVisible();
    await button(sheet(p), "Not Now").tap();
    await expect(sheet(p)).toHaveCount(0);
    await expect.poll(() => saved(p)).toBe(4);
  });
  test("Map Pad duplicate and Add surface are gated", async ({ page: p }) => {
    watch(p);
    await p.goto("/?map-pad");
    await button(p, "Map").tap();
    await button(p, "More surface tools").tap();
    await button(p, "Duplicate").tap();
    await expect(p.locator(".mapFaces button")).toHaveCount(4);
    await button(p, "More surface tools").tap();
    await button(p, "Duplicate").tap();
    await expect(sheet(p)).toBeVisible();
    await button(sheet(p), "Not Now").tap();
    await button(p, "Close tools").tap();
    await button(p, "Add surface").tap();
    await button(p, "Circle").tap();
    await expect(sheet(p)).toBeVisible();
    await button(sheet(p), "Not Now").tap();
    await expect(p.locator(".mapFaces button")).toHaveCount(4);
  });
});

test.describe("desktop", () => {
  test("Surfaces Add and Duplicate stop at the cap and the sheet shows", async ({
    page: p,
  }) => {
    watch(p);
    await p.goto("/?desktop");
    await p.getByRole("button", { name: "Apex Mapper menu" }).click();
    await p.getByRole("menuitem", { name: /Free tier/ }).click();
    await expect(p.locator(".dtFreeTier")).toContainText(
      "Free projection left",
    );
    await p.getByRole("button", { name: "Close settings" }).click();
    await p.getByRole("tab", { name: "Surfaces", exact: true }).click();
    const surfaces = p.getByRole("region", { name: "Surfaces" });
    const rows = surfaces.locator(".dtSurface");
    while ((await rows.count()) < 4) {
      await button(surfaces, "Add").click();
      await expect(sheet(p)).toHaveCount(0);
    }
    await button(surfaces, "Add").click();
    await expect(sheet(p)).toBeVisible();
    await p.keyboard.press("h");
    await expect(p.getByText("Hide HUD", { exact: true })).toBeVisible();
    await p.keyboard.press("Escape");
    await expect(sheet(p)).toHaveCount(0);
    await button(surfaces, "Duplicate").click();
    await expect(sheet(p)).toBeVisible();
    await button(sheet(p), "Not Now").click();
    await expect(rows).toHaveCount(4);
    // Pretend unlock from Settings -> License & About lifts the cap without
    // displacing the active Surfaces tab in the left dock.
    await p.getByRole("button", { name: "Apex Mapper menu" }).click();
    await p.getByRole("menuitem", { name: /Free tier/ }).click();
    await p.getByLabel("Pretend unlocked").check();
    await p.getByRole("button", { name: "Close settings" }).click();
    await button(surfaces, "Add").click();
    await expect(sheet(p)).toHaveCount(0);
    await expect(rows).toHaveCount(5);
  });
});
