import { expect, test, type Page } from "@playwright/test";

// The lab seeds clips A (Scene 1), B (Scene 2), C (Scene 1) of 3s, 2s, 1s.
async function open(page: Page) {
  page.on("pageerror", (error) => {
    throw error;
  });
  await page.goto("/?desktop&lab=clip-menu");
  await expect(page.getByTestId("clip-order")).toHaveText("A B C");
}
const clip = (page: Page, name: string) =>
  page.getByRole("button", { name: "Clip " + name, exact: true });
const menu = (page: Page) => page.getByRole("menu", { name: "Clip actions" });
const entry = (page: Page, name: string) =>
  menu(page).getByRole("menuitem", { name });

test("right-click opens the clip menu with the first enabled item focused", async ({
  page,
}) => {
  await open(page);
  await clip(page, "B").click({ button: "right" });
  await expect(menu(page)).toBeVisible();
  await expect(menu(page).getByRole("menuitem")).toHaveText([
    /Split at playhead\s*S/,
    /Duplicate\s*⌘D/,
    /Delete\s*⌫/,
    "Open scene",
    "Make unique",
    "Move left",
    "Move right",
  ]);
  await expect(menu(page).getByRole("separator")).toHaveCount(2);
  // The playhead sits at 0, outside B, so Split is disabled and skipped.
  await expect(entry(page, "Split at playhead")).toHaveAttribute(
    "aria-disabled",
    "true",
  );
  await expect(entry(page, "Make unique")).toHaveAttribute(
    "aria-disabled",
    "true",
  );
  await expect(entry(page, "Duplicate")).toBeFocused();
});

test("arrows, Home, End and type-ahead move between enabled items", async ({
  page,
}) => {
  await open(page);
  await clip(page, "B").click({ button: "right" });
  const k = page.keyboard;
  await k.press("ArrowDown");
  await expect(entry(page, "Delete")).toBeFocused();
  await k.press("ArrowDown");
  await expect(entry(page, "Open scene")).toBeFocused();
  // Make unique is disabled, so it is skipped.
  await k.press("ArrowDown");
  await expect(entry(page, "Move left")).toBeFocused();
  await k.press("End");
  await expect(entry(page, "Move right")).toBeFocused();
  await k.press("ArrowDown");
  await expect(entry(page, "Duplicate")).toBeFocused();
  await k.press("ArrowUp");
  await expect(entry(page, "Move right")).toBeFocused();
  await k.press("Home");
  await expect(entry(page, "Duplicate")).toBeFocused();
  await k.press("m");
  await expect(entry(page, "Move left")).toBeFocused();
  await k.press("M");
  await expect(entry(page, "Move right")).toBeFocused();
  await k.press("o");
  await expect(entry(page, "Open scene")).toBeFocused();
});

test("Enter runs the item, closes the menu and returns focus to the clip", async ({
  page,
}) => {
  await open(page);
  await clip(page, "B").focus();
  await page.keyboard.press("Shift+F10");
  await expect(entry(page, "Duplicate")).toBeFocused();
  await page.keyboard.press("m");
  await page.keyboard.press("Enter");
  await expect(menu(page)).toHaveCount(0);
  await expect(page.getByTestId("clip-order")).toHaveText("B A C");
  await expect(clip(page, "B")).toBeFocused();
  await expect(page.getByTestId("undo-count")).toHaveText("1");
  await page.keyboard.press("Shift+F10");
  await entry(page, "Move right").focus();
  await page.keyboard.press(" ");
  await expect(page.getByTestId("clip-order")).toHaveText("A B C");
  await expect(clip(page, "B")).toBeFocused();
});

test("a click runs an item; disabled items do nothing", async ({ page }) => {
  await open(page);
  await clip(page, "A").click({ button: "right" });
  await entry(page, "Move left").click({ force: true });
  await expect(menu(page)).toBeVisible();
  await expect(page.getByTestId("clip-order")).toHaveText("A B C");
  await entry(page, "Delete").click();
  await expect(menu(page)).toHaveCount(0);
  await expect(page.getByTestId("clip-order")).toHaveText("B C");
});

test("split is offered once the playhead is inside the clip", async ({
  page,
}) => {
  await open(page);
  await page.getByRole("button", { name: "Playhead to 1.5s" }).click();
  await clip(page, "A").click({ button: "right" });
  await expect(entry(page, "Split at playhead")).toBeFocused();
  await page.keyboard.press("Enter");
  await expect(page.getByTestId("clip-count")).toHaveText("4");
});

test("Escape, Tab, an outside click, scroll and window blur all close it", async ({
  page,
}) => {
  await open(page);
  await clip(page, "C").click({ button: "right" });
  await page.keyboard.press("Escape");
  await expect(menu(page)).toHaveCount(0);
  await expect(clip(page, "C")).toBeFocused();

  await clip(page, "C").click({ button: "right" });
  await page.keyboard.press("Tab");
  await expect(menu(page)).toHaveCount(0);
  await expect(clip(page, "C")).toBeFocused();

  await clip(page, "C").click({ button: "right" });
  await page.getByTestId("clip-order").click();
  await expect(menu(page)).toHaveCount(0);

  await clip(page, "C").click({ button: "right" });
  await page.getByTestId("scroller").evaluate((el) => {
    el.scrollTop = 40;
    el.dispatchEvent(new Event("scroll"));
  });
  await expect(menu(page)).toHaveCount(0);

  await clip(page, "C").click({ button: "right" });
  await page.evaluate(() => window.dispatchEvent(new Event("blur")));
  await expect(menu(page)).toHaveCount(0);
  await expect(page.getByTestId("clip-order")).toHaveText("A B C");
});

test("the menu stays inside the viewport near the bottom-right corner", async ({
  page,
}) => {
  await open(page);
  await page.getByTestId("corner").click({ button: "right" });
  const box = (await menu(page).boundingBox())!;
  const view = page.viewportSize()!;
  expect(box.x).toBeGreaterThanOrEqual(0);
  expect(box.y).toBeGreaterThanOrEqual(0);
  expect(box.x + box.width).toBeLessThanOrEqual(view.width);
  expect(box.y + box.height).toBeLessThanOrEqual(view.height);
  expect(box.height).toBeGreaterThan(100);
});
