import { expect, test, type Locator, type Page } from "@playwright/test";
import { METER_KEY } from "../src/paywall";

// A used-up allowance with no lock locks on load, so the watermark is on.
const lockedMeter = JSON.stringify({
  version: 1,
  usedSeconds: 600,
  lock: null,
  highWaterWall: 0,
  tamperEvents: 0,
});

async function open(page: Page, locked = false) {
  page.on("pageerror", (error) => {
    throw error;
  });
  if (locked)
    await page.addInitScript(
      ([key, value]) => localStorage.setItem(key, value),
      [METER_KEY, lockedMeter],
    );
  await page.goto("/?desktop&lab=output-bar");
  const bar = page.getByRole("region", { name: "Projector output" });
  await expect(bar).toBeVisible();
  return bar;
}

const settingsButton = (bar: Locator) =>
  bar.getByRole("button", { name: "Output settings" });

test("the bar keeps connection, output toggle and a one-line summary", async ({
  page,
}) => {
  const bar = await open(page);
  await expect(page.locator("#desktop-output")).toHaveCount(1);
  await expect(bar.locator(".dtChip")).toContainText("Connected");
  await expect(bar.getByRole("status", { name: "Output summary" })).toHaveText(
    "1920×1080 · 16:9 · 0°",
  );
  // Canvas, Rotation and Render size live in the popover, not the bar.
  for (const name of ["Canvas", "Rotation", "Render size"])
    await expect(bar.getByLabel(name)).toHaveCount(0);
  await bar.getByRole("button", { name: "Disconnect", exact: true }).click();
  await expect(bar.locator(".dtChip")).toContainText("Offline");
  await bar.getByRole("button", { name: "Connect", exact: true }).click();
  await expect(bar.locator(".dtChip")).toContainText("Connected");
  const grid = bar.getByRole("button", { name: "Grid", exact: true });
  await grid.click();
  await expect(grid).toHaveAttribute("aria-pressed", "true");
});

test("output settings popover edits canvas, rotation and render size", async ({
  page,
}) => {
  const bar = await open(page);
  const button = settingsButton(bar);
  await expect(button).toHaveAttribute("aria-expanded", "false");
  await expect(button).toHaveAttribute("aria-haspopup", "dialog");
  await button.click();
  const dialog = page.getByRole("dialog", { name: "Output settings" });
  await expect(dialog).toBeVisible();
  await expect(button).toHaveAttribute("aria-expanded", "true");
  await expect(dialog.getByLabel("Canvas")).toBeFocused();

  await dialog.getByLabel("Canvas").selectOption("4:3");
  await expect(bar.getByRole("status", { name: "Output summary" })).toHaveText(
    "1920×1080 · 4:3 · 0°",
  );
  // The aspect is a document change, so it undoes.
  await page.evaluate(() =>
    (window as unknown as { labApp: { undo(): void } }).labApp.undo(),
  );
  await expect(bar.getByRole("status", { name: "Output summary" })).toHaveText(
    "1920×1080 · 16:9 · 0°",
  );

  await dialog.getByLabel("Rotation").selectOption("Vertical Left");
  await expect(bar.getByRole("status", { name: "Output summary" })).toHaveText(
    "1080×1920 · 16:9 · 270°",
  );
  await dialog.getByLabel("Rotation").selectOption("Upside Down");
  await expect(bar.getByRole("status", { name: "Output summary" })).toHaveText(
    "1920×1080 · 16:9 · 180°",
  );
  await dialog.getByLabel("Render size").selectOption("4K");
  expect(
    await page.evaluate(
      () =>
        (
          window as unknown as {
            labApp: { preferences: { outputResolution: string } };
          }
        ).labApp.preferences.outputResolution,
    ),
  ).toBe("4K");
  await expect(dialog.getByLabel("Render size")).toHaveValue("4K");
});

test("Escape and an outside click close the popover and focus returns", async ({
  page,
}) => {
  const bar = await open(page);
  const button = settingsButton(bar);
  const dialog = page.getByRole("dialog", { name: "Output settings" });

  await button.focus();
  await page.keyboard.press("Enter");
  await expect(dialog).toBeVisible();
  await page.keyboard.press("Escape");
  await expect(dialog).toHaveCount(0);
  await expect(button).toBeFocused();
  await expect(button).toHaveAttribute("aria-expanded", "false");

  await button.click();
  await expect(dialog).toBeVisible();
  await page.getByTestId("output-bar-outside").click();
  await expect(dialog).toHaveCount(0);
  await expect(button).toBeFocused();

  // The trigger toggles it closed too.
  await button.click();
  await expect(dialog).toBeVisible();
  await button.click();
  await expect(dialog).toHaveCount(0);
});

for (const width of [1024, 1180, 1440]) {
  test(`watermark notice never covers a control at ${width}px`, async ({
    page,
  }) => {
    await page.setViewportSize({ width, height: 720 });
    const bar = await open(page, true);
    const chip = bar.getByRole("button", { name: /^Watermark on/ });
    await expect(chip).toBeVisible();
    // The shared floating banner gives way to the chip.
    await expect(page.locator(".paywallBanner")).toBeHidden();
    await settingsButton(bar).click();
    const dialog = page.getByRole("dialog", { name: "Output settings" });
    const notice = dialog.getByRole("note");
    await expect(notice).toContainText("Watermark on");
    const notices = [chip, notice];
    const controls = page
      .getByRole("region", { name: "Projector output" })
      .locator("button, select, input");
    const count = await controls.count();
    expect(count).toBeGreaterThan(5);
    for (const n of notices) {
      const nb = (await n.boundingBox())!;
      for (let i = 0; i < count; i++) {
        const control = controls.nth(i);
        if (!(await control.isVisible())) continue;
        // Controls inside the notice itself are part of it.
        if (
          await n.evaluate(
            (el, c) => el.contains(c),
            await control.elementHandle(),
          )
        )
          continue;
        const cb = (await control.boundingBox())!;
        const overlap =
          nb.x < cb.x + cb.width &&
          cb.x < nb.x + nb.width &&
          nb.y < cb.y + cb.height &&
          cb.y < nb.y + nb.height;
        expect(
          overlap,
          `notice overlaps ${await control.evaluate((el) => el.outerHTML.slice(0, 80))}`,
        ).toBe(false);
      }
    }
    // Everything stays inside the window.
    for (const n of [chip, notice, dialog]) {
      const b = (await n.boundingBox())!;
      expect(b.x).toBeGreaterThanOrEqual(0);
      expect(b.x + b.width).toBeLessThanOrEqual(width);
    }
    for (const name of ["Canvas", "Rotation", "Render size"])
      await dialog.getByLabel(name).click({ trial: true, timeout: 3000 });
    // The chip opens the unlock sheet, like the banner did.
    await page.keyboard.press("Escape");
    await chip.click();
    await expect(page.locator(".paywallSheet")).toBeVisible();
  });
}
