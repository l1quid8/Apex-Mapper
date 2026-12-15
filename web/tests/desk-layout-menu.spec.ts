import { expect, test, type Page } from "@playwright/test";

const open = async (page: Page) => {
  await page.goto("/?desktop&lab=layout-menu");
  const button = page.getByRole("button", { name: /^Layout:/ });
  await expect(button).toBeVisible();
  return button;
};
const menu = (page: Page) => page.getByRole("menu", { name: "Layouts" });
const store = async (page: Page) =>
  JSON.parse((await page.getByTestId("layout-store").textContent()) ?? "{}");

test.beforeEach(({ page }) => {
  page.on("pageerror", (error) => {
    throw error;
  });
});

test("lists the built-in layouts and switches between them", async ({
  page,
}) => {
  const button = await open(page);
  await expect(button).toHaveAccessibleName("Layout: Standard");
  await expect(button).toHaveAttribute("aria-expanded", "false");
  await button.click();
  await expect(button).toHaveAttribute("aria-expanded", "true");
  const radios = menu(page).getByRole("menuitemradio");
  await expect(radios).toHaveText(["Standard", "Edit", "Perform", "Mapping"]);
  await expect(
    menu(page).getByRole("menuitemradio", { name: "Standard" }),
  ).toHaveAttribute("aria-checked", "true");
  await expect(
    menu(page).getByRole("menuitemradio", { name: "Edit" }),
  ).toHaveAttribute("aria-checked", "false");
  await expect(menu(page).getByRole("separator")).toHaveCount(1);
  await expect(
    menu(page).getByRole("menuitem", { name: "Save layout as…" }),
  ).toBeVisible();
  await expect(
    menu(page).getByRole("menuitem", { name: "Reset current layout" }),
  ).toBeVisible();

  await menu(page).getByRole("menuitemradio", { name: "Edit" }).click();
  await expect(menu(page)).toHaveCount(0);
  await expect(button).toHaveAccessibleName("Layout: Edit");
  await expect(button).toBeFocused();
  expect((await store(page)).current.name).toBe("Edit");
});

test("arrow keys move, Escape closes and focus returns", async ({ page }) => {
  const button = await open(page);
  await button.focus();
  await page.keyboard.press("ArrowDown");
  await expect(menu(page)).toBeVisible();
  // Focus starts on the current layout.
  await expect(
    menu(page).getByRole("menuitemradio", { name: "Standard" }),
  ).toBeFocused();
  await page.keyboard.press("ArrowDown");
  await expect(
    menu(page).getByRole("menuitemradio", { name: "Edit" }),
  ).toBeFocused();
  await page.keyboard.press("End");
  await expect(
    menu(page).getByRole("menuitem", { name: "Reset current layout" }),
  ).toBeFocused();
  await page.keyboard.press("ArrowDown");
  await expect(
    menu(page).getByRole("menuitemradio", { name: "Standard" }),
  ).toBeFocused();
  await page.keyboard.press("ArrowUp");
  await expect(
    menu(page).getByRole("menuitem", { name: "Reset current layout" }),
  ).toBeFocused();
  await page.keyboard.press("Home");
  await page.keyboard.press("ArrowDown");
  await page.keyboard.press("ArrowDown");
  await page.keyboard.press("Enter");
  await expect(menu(page)).toHaveCount(0);
  await expect(button).toHaveAccessibleName("Layout: Perform");
  await expect(button).toBeFocused();

  await page.keyboard.press("Enter");
  await expect(menu(page)).toBeVisible();
  await page.keyboard.press("Escape");
  await expect(menu(page)).toHaveCount(0);
  await expect(button).toBeFocused();
  await expect(button).toHaveAccessibleName("Layout: Perform");
});

test("an outside click closes the menu", async ({ page }) => {
  const button = await open(page);
  await button.click();
  await expect(menu(page)).toBeVisible();
  await page.mouse.click(1000, 800);
  await expect(menu(page)).toHaveCount(0);
  await expect(button).toHaveAccessibleName("Layout: Standard");
  // Tabbing out of the open menu closes it too.
  await button.click();
  await expect(
    menu(page).getByRole("menuitemradio", { name: "Standard" }),
  ).toBeFocused();
  await page.keyboard.press("Tab");
  await expect(menu(page)).toHaveCount(0);
});

test("saves, renames and deletes a layout of the person's own", async ({
  page,
}) => {
  const button = await open(page);
  await button.click();
  await menu(page).getByRole("menuitem", { name: "Save layout as…" }).click();
  const field = menu(page).getByRole("textbox", { name: "Layout name" });
  await expect(field).toBeFocused();

  await field.press("Enter");
  await expect(menu(page).getByRole("alert")).toHaveText("Enter a name.");
  await field.fill("   ");
  await field.press("Enter");
  await expect(menu(page).getByRole("alert")).toHaveText("Enter a name.");
  await field.fill("perform");
  await field.press("Enter");
  await expect(menu(page).getByRole("alert")).toContainText("built-in");
  await field.fill("x".repeat(40));
  await expect(field).toHaveValue("x".repeat(32));
  expect((await store(page)).saved).toHaveLength(0);

  await field.fill("  My show  ");
  await field.press("Enter");
  await expect(menu(page)).toHaveCount(0);
  await expect(button).toBeFocused();
  await expect(button).toHaveAccessibleName("Layout: My show");
  expect(
    (await store(page)).saved.map((l: { name: string }) => l.name),
  ).toEqual(["My show"]);

  await button.click();
  await expect(menu(page).getByRole("menuitemradio")).toHaveText([
    "Standard",
    "Edit",
    "Perform",
    "Mapping",
    "My show",
  ]);
  await expect(
    menu(page).getByRole("menuitemradio", { name: "My show" }),
  ).toHaveAttribute("aria-checked", "true");
  // Built-in layouts have no Rename or Delete.
  await expect(
    menu(page).getByRole("menuitem", { name: /^Rename/ }),
  ).toHaveCount(1);

  await menu(page).getByRole("menuitem", { name: "Rename My show" }).click();
  const rename = menu(page).getByRole("textbox", {
    name: "New name for My show",
  });
  await expect(rename).toBeFocused();
  await expect(rename).toHaveValue("My show");
  await rename.fill("Edit");
  await rename.press("Enter");
  await expect(menu(page).getByRole("alert")).toContainText("built-in");
  // Escape in the field cancels the edit, not the menu.
  await rename.press("Escape");
  await expect(menu(page)).toBeVisible();
  await expect(
    menu(page).getByRole("menuitem", { name: "Rename My show" }),
  ).toBeFocused();
  await page.keyboard.press("Enter");
  await menu(page)
    .getByRole("textbox", { name: "New name for My show" })
    .fill("Gig");
  await page.keyboard.press("Enter");
  await expect(button).toHaveAccessibleName("Layout: Gig");
  expect(
    (await store(page)).saved.map((l: { name: string }) => l.name),
  ).toEqual(["Gig"]);

  // A rename cannot take another saved layout's name.
  await button.click();
  await menu(page).getByRole("menuitem", { name: "Save layout as…" }).click();
  await menu(page).getByRole("textbox", { name: "Layout name" }).fill("Live");
  await page.keyboard.press("Enter");
  await button.click();
  await menu(page).getByRole("menuitem", { name: "Rename Live" }).click();
  await menu(page)
    .getByRole("textbox", { name: "New name for Live" })
    .fill("gig");
  await page.keyboard.press("Enter");
  await expect(menu(page).getByRole("alert")).toContainText("already exists");
  await page.keyboard.press("Escape");
  await menu(page).getByRole("menuitem", { name: "Delete Live" }).click();
  await menu(page).getByRole("menuitem", { name: "Delete Gig" }).click();
  await expect(menu(page)).toBeVisible();
  await expect(menu(page).getByRole("menuitemradio")).toHaveCount(4);
  await expect(
    menu(page).getByRole("menuitemradio", { name: "Standard" }),
  ).toBeFocused();
  expect((await store(page)).saved).toHaveLength(0);
});

test("marks a modified layout and resets it", async ({ page }) => {
  const button = await open(page);
  await page.getByRole("button", { name: "Collapse left dock" }).click();
  await expect(button).toHaveAccessibleName("Layout: Standard, modified");
  await expect(button).toContainText("•");
  await button.click();
  await menu(page)
    .getByRole("menuitem", { name: "Reset current layout" })
    .click();
  await expect(menu(page)).toHaveCount(0);
  await expect(button).toHaveAccessibleName("Layout: Standard");
  await expect(button).not.toContainText("•");
  expect((await store(page)).current.docks.left.collapsed).toBe(false);
});
