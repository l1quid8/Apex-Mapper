import { expect, test, type Page } from "@playwright/test";

const dock = (page: Page, name: "Left" | "Right" | "Bottom") =>
  page.getByRole("region", { name: name + " dock" });

test.beforeEach(async ({ page }) => {
  page.on("pageerror", (error) => {
    throw error;
  });
  await page.goto("/?desktop&lab=dock");
  await expect(dock(page, "Left")).toBeVisible();
});

test("each dock shows its tabs and mounts only the active panel", async ({
  page,
}) => {
  const left = dock(page, "Left");
  await expect(left).toHaveAttribute("data-dock", "left");
  const tabs = left.getByRole("tab");
  await expect(tabs).toHaveText(["Media", "Surfaces", "Scenes", "Project"]);
  await expect(left.getByRole("tab", { name: "Media" })).toHaveAttribute(
    "aria-selected",
    "true",
  );
  await expect(left.getByRole("tab", { name: "Media" })).toHaveAttribute(
    "data-panel",
    "media",
  );
  await expect(left.getByRole("tabpanel")).toContainText("Media panel");
  await expect(page.getByText("Surfaces panel")).toHaveCount(0);
  await expect(
    dock(page, "Bottom").getByRole("tab", { name: "Timeline" }),
  ).toBeVisible();
  // tabProps are spread onto every tab button.
  await expect(left.getByRole("tab", { name: "Scenes" })).toHaveAttribute(
    "data-lab-tab",
    "scenes",
  );
});

test("clicking a tab activates it; clicking the active tab collapses", async ({
  page,
}) => {
  const right = dock(page, "Right");
  await right.getByRole("tab", { name: "Tune" }).click();
  await expect(right.getByRole("tab", { name: "Tune" })).toHaveAttribute(
    "aria-selected",
    "true",
  );
  await expect(right.getByRole("tabpanel")).toContainText("Tune panel");
  await expect(page.getByText("Mixer panel")).toHaveCount(0);

  await right.getByRole("tab", { name: "Tune" }).click();
  await expect(right).toHaveAttribute("data-collapsed", "true");
  await expect(right.getByRole("tabpanel")).toHaveCount(0);
  const box = await right.boundingBox();
  expect(box!.width).toBe(36);
  // Collapsed strip still shows every tab; clicking one expands.
  await expect(right.getByRole("tab")).toHaveCount(4);
  await right.getByRole("tab", { name: "Crop" }).click();
  await expect(right).toHaveAttribute("data-collapsed", "false");
  await expect(right.getByRole("tabpanel")).toContainText("Crop panel");
});

test("the collapse button collapses and expands; bottom collapses to a bar", async ({
  page,
}) => {
  const bottom = dock(page, "Bottom");
  await bottom.getByRole("button", { name: "Collapse bottom dock" }).click();
  await expect(bottom).toHaveAttribute("data-collapsed", "true");
  expect((await bottom.boundingBox())!.height).toBe(28);
  await expect(bottom.getByRole("tab", { name: "Timeline" })).toBeVisible();
  await bottom.getByRole("button", { name: "Expand bottom dock" }).click();
  await expect(bottom).toHaveAttribute("data-collapsed", "false");
  await expect(bottom.getByRole("tabpanel")).toContainText("Timeline panel");

  const left = dock(page, "Left");
  await left.getByRole("button", { name: "Collapse left dock" }).click();
  expect((await left.boundingBox())!.width).toBe(36);
  await left.getByRole("tab", { name: "Scenes" }).click();
  await expect(left.getByRole("tabpanel")).toContainText("Scenes panel");
  expect((await left.boundingBox())!.width).toBe(200);
});

test("tabs use a roving tabindex with arrow keys, Home and End", async ({
  page,
}) => {
  const left = dock(page, "Left");
  const media = left.getByRole("tab", { name: "Media" });
  await expect(media).toHaveAttribute("tabindex", "0");
  await expect(left.getByRole("tab", { name: "Surfaces" })).toHaveAttribute(
    "tabindex",
    "-1",
  );
  await media.focus();
  await page.keyboard.press("ArrowRight");
  await expect(left.getByRole("tab", { name: "Surfaces" })).toBeFocused();
  await expect(left.getByRole("tab", { name: "Surfaces" })).toHaveAttribute(
    "tabindex",
    "0",
  );
  await expect(media).toHaveAttribute("tabindex", "-1");
  await page.keyboard.press("End");
  await expect(left.getByRole("tab", { name: "Project" })).toBeFocused();
  await page.keyboard.press("ArrowRight");
  await expect(media).toBeFocused();
  await page.keyboard.press("ArrowLeft");
  await expect(left.getByRole("tab", { name: "Project" })).toBeFocused();
  await page.keyboard.press("Home");
  await expect(media).toBeFocused();
  await page.keyboard.press("ArrowRight");
  await page.keyboard.press("Enter");
  await expect(left.getByRole("tab", { name: "Surfaces" })).toHaveAttribute(
    "aria-selected",
    "true",
  );
  await expect(left.getByRole("tabpanel")).toContainText("Surfaces panel");
});

test("the Move menu moves a panel to another dock", async ({ page }) => {
  const left = dock(page, "Left");
  await left.getByRole("button", { name: "Move Media" }).click();
  const menu = page.getByRole("menu", { name: "Move Media" });
  await expect(menu.getByRole("menuitem")).toHaveText([
    "Move to right",
    "Move to bottom",
  ]);
  await expect(
    menu.getByRole("menuitem", { name: "Move to right" }),
  ).toBeFocused();
  await page.keyboard.press("ArrowDown");
  await expect(
    menu.getByRole("menuitem", { name: "Move to bottom" }),
  ).toBeFocused();
  await page.keyboard.press("ArrowUp");
  await page.keyboard.press("Enter");
  await expect(menu).toHaveCount(0);
  const right = dock(page, "Right");
  await expect(right.getByRole("tab", { name: "Media" })).toHaveAttribute(
    "aria-selected",
    "true",
  );
  await expect(left.getByRole("tab", { name: "Media" })).toHaveCount(0);
  await expect(right.getByRole("tabpanel")).toContainText("Media panel");
});

test("the Move menu opens from the tab's context menu and closes on Escape", async ({
  page,
}) => {
  const right = dock(page, "Right");
  await right.getByRole("tab", { name: "FX" }).click({ button: "right" });
  const menu = page.getByRole("menu", { name: "Move FX" });
  await expect(menu.getByRole("menuitem")).toHaveText([
    "Move to left",
    "Move to bottom",
  ]);
  await page.keyboard.press("Escape");
  await expect(menu).toHaveCount(0);
  await expect(right.getByRole("tab", { name: "FX" })).toBeFocused();

  // Outside click closes too.
  await right.getByRole("button", { name: "Move Mixer" }).click();
  await expect(page.getByRole("menu", { name: "Move Mixer" })).toBeVisible();
  await page.mouse.click(700, 300);
  await expect(page.getByRole("menu")).toHaveCount(0);

  // Shift+F10 on a focused tab opens it from the keyboard.
  await right.getByRole("tab", { name: "Mixer" }).focus();
  await page.keyboard.press("Shift+F10");
  const mixerMenu = page.getByRole("menu", { name: "Move Mixer" });
  await mixerMenu.getByRole("menuitem", { name: "Move to bottom" }).click();
  await expect(
    dock(page, "Bottom").getByRole("tab", { name: "Mixer" }),
  ).toHaveAttribute("aria-selected", "true");
});

test("the timeline offers no other dock", async ({ page }) => {
  const bottom = dock(page, "Bottom");
  await expect(
    bottom.getByRole("button", { name: "Move Timeline" }),
  ).toHaveCount(0);
  await bottom
    .getByRole("tab", { name: "Timeline" })
    .click({ button: "right" });
  await expect(page.getByRole("menu")).toHaveCount(0);
});

test("an empty dock renders nothing", async ({ page }) => {
  const left = dock(page, "Left");
  for (const name of ["Media", "Surfaces", "Scenes", "Project"]) {
    await left.getByRole("button", { name: "Move " + name }).click();
    await page.getByRole("menuitem", { name: "Move to right" }).click();
  }
  await expect(page.locator('[data-dock="left"]')).toHaveCount(0);
  await expect(dock(page, "Right").getByRole("tab")).toHaveCount(8);
});

test("tabs that do not fit scroll horizontally without wrapping", async ({
  page,
}) => {
  const list = dock(page, "Left").getByRole("tablist");
  const sizes = await list.evaluate((el) => ({
    scroll: el.scrollWidth,
    client: el.clientWidth,
    overflow: getComputedStyle(el).overflowX,
  }));
  expect(sizes.scroll).toBeGreaterThan(sizes.client);
  expect(sizes.overflow).toBe("auto");
  const tops = await dock(page, "Left")
    .getByRole("tab")
    .evaluateAll((els) => els.map((e) => e.getBoundingClientRect().top));
  expect(new Set(tops).size).toBe(1);
});

test("the panel body scrolls on its own", async ({ page }) => {
  const body = dock(page, "Left").getByRole("tabpanel");
  const sizes = await body.evaluate((el) => ({
    scroll: el.scrollHeight,
    client: el.clientHeight,
    overflow: getComputedStyle(el).overflowY,
  }));
  expect(sizes.overflow).toBe("auto");
  expect(sizes.scroll).toBeGreaterThan(sizes.client);
  const header = dock(page, "Left").getByRole("tablist");
  const before = await header.boundingBox();
  await body.evaluate((el) => (el.scrollTop = 200));
  expect(await header.boundingBox()).toEqual(before);
});
