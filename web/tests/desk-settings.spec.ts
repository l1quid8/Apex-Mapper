import { expect, test } from "@playwright/test";

// Brand launcher menu, unified Settings dialog (⌘, / Ctrl+,), shared
// preferences including Mask mode, non-blocking rename dialog, and clean
// 3-tab left dock.
test.beforeEach(async ({ page }) => {
  page.on("pageerror", (error) => {
    throw error;
  });
  page.on("dialog", (native) => {
    throw new Error("Native dialog opened: " + native.message());
  });
  await page.goto("/?desktop");
  await expect(page.locator("main.dtRoot")).toBeVisible();
});

test("left dock keeps only the 3 creative tabs without Project or Phones", async ({
  page,
}) => {
  const left = page.locator('section[data-dock="left"]');
  await expect(left.getByRole("tab")).toHaveText([
    "Media",
    "Surfaces",
    "Scenes",
  ]);
});

test("brand menu jumps straight to each Settings section and Keyboard shortcuts", async ({
  page,
}) => {
  const brand = page.getByRole("button", { name: "Apex Mapper menu" });
  const dialog = page.getByRole("dialog", { name: "Settings", exact: true });

  await brand.click();
  const menu = page.getByRole("menu", { name: "Apex Mapper" });
  await expect(menu).toBeVisible();
  // Pure launcher: no inline checkboxes or radio switches inside the menu.
  await expect(menu.getByRole("radio")).toHaveCount(0);
  await expect(menu.getByRole("checkbox")).toHaveCount(0);
  await expect(menu.getByText(/^Version \d+\.\d+\.\d+/)).toBeVisible();

  await menu.getByRole("menuitem", { name: "Appearance & Accent" }).click();
  await expect(menu).toHaveCount(0);
  await expect(dialog).toBeVisible();
  await expect(
    dialog.getByRole("heading", { name: "Appearance" }),
  ).toBeVisible();

  await page.keyboard.press("Escape");
  await expect(dialog).toHaveCount(0);
  await expect(brand).toBeFocused();

  await brand.click();
  await page.getByRole("menuitem", { name: "Keyboard shortcuts" }).click();
  await expect(
    page.getByRole("table", { name: "Keyboard shortcuts" }),
  ).toContainText("Settings");
});

test("Cmd/Ctrl+, opens Settings General with Mask mode and frame rate controls", async ({
  page,
}) => {
  const mod = process.platform === "darwin" ? "Meta" : "Control";
  await page.locator(".dtStatus").click();
  await page.keyboard.press(mod + "+,");
  const dialog = page.getByRole("dialog", { name: "Settings", exact: true });
  await expect(dialog).toBeVisible();
  await expect(dialog.getByRole("heading", { name: "General" })).toBeVisible();

  // Target frame rate toggle + plain render-cost note.
  await expect(dialog.getByText(/double the render work/i)).toBeVisible();
  const fps30 = dialog.getByRole("button", { name: "30 fps" });
  await fps30.click();
  await expect(fps30).toHaveAttribute("aria-pressed", "true");

  // All 8 shared preferences, including Mask mode (previously unreachable on desktop).
  const mask = dialog.getByRole("checkbox", { name: "Mask mode" });
  await expect(mask).toBeVisible();
  await expect(mask).not.toBeChecked();
  await mask.check();
  await expect(mask).toBeChecked();

  // Persists across reload.
  await page.keyboard.press("Escape");
  await page.reload();
  await page.locator(".dtStatus").click();
  await page.keyboard.press(mod + "+,");
  await expect(dialog.getByRole("button", { name: "30 fps" })).toHaveAttribute(
    "aria-pressed",
    "true",
  );
  await expect(
    dialog.getByRole("checkbox", { name: "Mask mode" }),
  ).toBeChecked();
});

test("Rename project uses a non-blocking modal dialog instead of window.prompt", async ({
  page,
}) => {
  await page.locator(".dtProject").click();
  await page.getByRole("menuitem", { name: "Rename project" }).click();
  const input = page.getByRole("textbox", { name: "Project name" });
  await expect(input).toBeVisible();
  await input.fill("Stage Show");
  await input.press("Enter");
  await expect(page.locator(".dtProject")).toContainText("Stage Show");
});

test("Phones pairing survives dock tab and workspace switches", async ({
  page,
}) => {
  await page.addInitScript(() => {
    const status = {
      enabled: true,
      name: "Studio Mac",
      address: "192.168.1.44:47800",
      fingerprint: "abcdef0123456789abcdef0123456789",
      pairing: {
        qr: JSON.stringify({
          v: 1,
          address: "192.168.1.44:47800",
          code: "246810",
        }),
        code: "246810",
        expiresAt: Date.now() + 90_000,
      },
      devices: [],
    };
    (window as unknown as { mapperRemote: unknown }).mapperRemote = {
      status: () => Promise.resolve(status),
      manage: () => Promise.resolve(status),
      onStatus: () => () => {},
      publish: () => {},
      onCommand: () => () => {},
      ack: () => {},
    };
  });
  await page.goto("/?desktop");

  // Open popover and verify QR + code.
  await page.getByRole("button", { name: /^Phones/ }).click();
  const popover = page.getByRole("dialog", { name: "Phones", exact: true });
  await expect(popover.getByText("246810")).toBeVisible();

  // Switch tabs and workspace; pairing stays intact without resetting.
  await page.getByRole("tab", { name: "Surfaces" }).click();
  await page.getByRole("tab", { name: "Map" }).click();
  await page.getByRole("tab", { name: "Deck" }).click();

  await page.getByRole("button", { name: /^Phones/ }).click();
  await expect(popover.getByText("246810")).toBeVisible();
  await expect(
    popover.getByRole("img", { name: "Pairing QR code" }),
  ).toBeVisible();
});
