import { expect, test, type Page } from "@playwright/test";

const button = (page: Page, name: string) =>
  page.getByRole("button", { name, exact: true });
const dialog = (page: Page) => page.getByRole("alertdialog");
const result = (page: Page) => page.getByRole("status", { name: "Result" });

test.beforeEach(async ({ page }) => {
  page.on("pageerror", (error) => {
    throw error;
  });
  // A native dialog would hang the projector loop: fail loudly if one opens.
  page.on("dialog", (native) => {
    throw new Error("Native " + native.type() + ": " + native.message());
  });
});

test.describe("lab", () => {
  test.beforeEach(async ({ page }) => {
    await page.goto("/?desktop&lab=dialogs");
    await expect(page.getByTestId("lab-dialogs")).toBeVisible();
  });

  test("a notice shows once with two hosts and gives focus back", async ({
    page,
  }) => {
    await button(page, "Show notice").focus();
    await page.keyboard.press("Enter");
    await expect(dialog(page)).toHaveCount(1);
    await expect(dialog(page)).toHaveAccessibleName("About scenes");
    await expect(dialog(page)).toHaveAccessibleDescription(
      /Surfaces are shared/,
    );
    await expect(button(page, "OK")).toBeFocused();
    await page.keyboard.press("Enter");
    await expect(dialog(page)).toHaveCount(0);
    await expect(result(page)).toHaveText("notice closed");
    await expect(button(page, "Show notice")).toBeFocused();
  });

  test("a destructive confirm defaults to cancel", async ({ page }) => {
    const open = async () => {
      await button(page, "Ask to delete").click();
      await expect(dialog(page)).toHaveAccessibleName("Clear saved media?");
    };
    await open();
    await expect(button(page, "Cancel")).toBeFocused();
    await page.keyboard.press("Enter");
    await expect(result(page)).toHaveText("delete false");

    await open();
    await page.keyboard.press("Escape");
    await expect(dialog(page)).toHaveCount(0);
    await expect(result(page)).toHaveText("delete false");
    await expect(page.getByRole("status", { name: "Keys outside" })).toHaveText(
      "0",
    );

    await open();
    await page.mouse.click(5, 5);
    await expect(dialog(page)).toHaveCount(0);
    await expect(result(page)).toHaveText("delete false");

    await open();
    await expect(button(page, "Delete files")).toHaveClass(/danger/);
    await button(page, "Delete files").click();
    await expect(result(page)).toHaveText("delete true");
  });

  test("a plain confirm focuses its action and keeps Tab inside", async ({
    page,
  }) => {
    await button(page, "Ask to replace").click();
    await expect(button(page, "Replace")).toBeFocused();
    await page.keyboard.press("Tab");
    await expect(button(page, "Cancel")).toBeFocused();
    await page.keyboard.press("Tab");
    await expect(button(page, "Replace")).toBeFocused();
    await page.keyboard.press("Shift+Tab");
    await expect(button(page, "Cancel")).toBeFocused();
    await page.keyboard.press("Shift+Tab");
    await expect(button(page, "Replace")).toBeFocused();
    await page.keyboard.press("Enter");
    await expect(result(page)).toHaveText("replace true");
  });

  test("requests queue and show one at a time", async ({ page }) => {
    await button(page, "Ask twice").click();
    await expect(dialog(page)).toHaveCount(1);
    await expect(dialog(page)).toHaveAccessibleName("First?");
    await button(page, "Yes").click();
    await expect(dialog(page)).toHaveCount(1);
    await expect(dialog(page)).toHaveAccessibleName("Second?");
    await button(page, "Cancel").click();
    await expect(dialog(page)).toHaveCount(0);
    await expect(result(page)).toHaveText("first true · second false");
  });

  test("the projector loop keeps running while a dialog is open", async ({
    page,
  }) => {
    await button(page, "Ask to delete").click();
    const frames = await page.evaluate(
      () =>
        new Promise<number>((done) => {
          let n = 0;
          const tick = () =>
            ++n === 10 ? done(n) : requestAnimationFrame(tick);
          requestAnimationFrame(tick);
        }),
    );
    expect(frames).toBe(10);
    await expect(dialog(page)).toBeVisible();
  });

  test("with no host a request toasts and resolves false", async ({ page }) => {
    await page.getByRole("checkbox", { name: "Mount hosts" }).uncheck();
    await button(page, "Ask to delete").click();
    await expect(dialog(page)).toHaveCount(0);
    await expect(result(page)).toHaveText("delete false");
    await expect(page.getByRole("status", { name: "Toast" })).toContainText(
      "Clear saved media?",
    );
  });

  test("a request open when the last host goes away is cancelled", async ({
    page,
  }) => {
    await button(page, "Ask later").click();
    await expect(dialog(page)).toHaveCount(1);
    await page.evaluate(() =>
      (
        window as unknown as { dialogLabHosts: (on: boolean) => void }
      ).dialogLabHosts(false),
    );
    await expect(dialog(page)).toHaveCount(0);
    await expect(result(page)).toHaveText("later false");
  });
});

test.describe("phone", () => {
  test.use({
    viewport: { width: 393, height: 852 },
    hasTouch: true,
    isMobile: true,
  });

  test("loading a starter asks first and cancel keeps the project", async ({
    page,
  }) => {
    await page.goto("/?map-pad");
    await button(page, "Project vault").tap();
    const name = page.locator(".projectName");
    const before = await name.textContent();
    await page.locator(".starter").filter({ hasText: "Dual Panels" }).tap();
    await expect(dialog(page)).toHaveAccessibleName(
      "Replace this project with Dual Panels?",
    );
    await button(page, "Cancel").tap();
    await expect(dialog(page)).toHaveCount(0);
    await expect(name).toHaveText(before!);
    await page.locator(".starter").filter({ hasText: "Dual Panels" }).tap();
    await button(page, "Replace").tap();
    await expect(dialog(page)).toHaveCount(0);
    await expect(button(page, "Play")).toHaveAttribute("aria-pressed", "true");
  });
});

test.describe("phone scenes", () => {
  test.use({
    viewport: { width: 393, height: 852 },
    hasTouch: true,
    isMobile: true,
  });

  test.beforeEach(async ({ page }) => {
    await page.goto("/?map-pad");
    await expect(button(page, "Play")).toHaveAttribute("aria-pressed", "true");
    await button(page, "Show").tap();
    // One clip on the timeline so the first scene is in use.
    await button(page, "Add Scene 1 to timeline").tap();
    await page.locator(".sceneCue").tap();
    await expect(button(page, "About scenes")).toBeVisible();
  });

  test("about scenes uses the app dialog", async ({ page }) => {
    await button(page, "About scenes").tap();
    await expect(dialog(page)).toHaveAccessibleName("About scenes");
    await expect(dialog(page)).toHaveAccessibleDescription(
      /Surfaces are shared across all scenes/,
    );
    await button(page, "OK").tap();
    await expect(dialog(page)).toHaveCount(0);
  });

  test("the last scene cannot be deleted", async ({ page }) => {
    const cards = page.locator(".sceneCards article");
    await expect(cards).toHaveCount(1);
    await cards.getByRole("button", { name: "Delete", exact: true }).tap();
    await expect(dialog(page)).toHaveAccessibleName("Cannot delete scene");
    await expect(dialog(page)).toHaveAccessibleDescription(
      "Cannot delete the last remaining scene.",
    );
    await button(page, "OK").tap();
    await expect(cards).toHaveCount(1);
  });

  test("a blocked scene delete names the scene", async ({ page }) => {
    await button(page, "Capture new scene").tap();
    await expect(page.locator(".sceneCards article")).toHaveCount(2);
    const card = page.locator(".sceneCards article").first();
    const name = (await card.locator("h3").textContent())!;
    const cards = await page.locator(".sceneCards article").count();
    await card.getByRole("button", { name: "Delete", exact: true }).tap();
    await expect(dialog(page)).toHaveAccessibleName("Cannot delete scene");
    await expect(dialog(page)).toHaveAccessibleDescription(
      new RegExp("^" + name + " is still used by \\d+ timeline clips?\\.$"),
    );
    await button(page, "OK").tap();
    await expect(dialog(page)).toHaveCount(0);
    await expect(page.locator(".sceneCards article")).toHaveCount(cards);
  });
});
