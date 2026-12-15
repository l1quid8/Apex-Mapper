import { expect, test, type Page } from "@playwright/test";

// The wide desktop workspace only mounts for ?desktop, and must never render
// the phone shell or the simulated projector frame.
test.beforeEach(async ({ page }) => {
  page.on("pageerror", (error) => {
    throw error;
  });
  await page.goto("/?desktop");
  await expect(page.locator("main.dtRoot")).toBeVisible();
});
test.afterEach(async ({ page }) => {
  await expect(page.locator("pre[role=alert]")).toHaveCount(0);
});

const stage = (page: Page) => page.locator("canvas.dtStage");

async function painted(page: Page) {
  return page.evaluate(() => {
    const canvas = document.querySelector<HTMLCanvasElement>("canvas.dtStage");
    if (!canvas) return false;
    const gl = document.createElement("canvas");
    gl.width = canvas.width;
    gl.height = canvas.height;
    const ctx = gl.getContext("2d")!;
    ctx.drawImage(canvas, 0, 0);
    const data = ctx.getImageData(0, 0, gl.width, gl.height).data;
    for (let i = 0; i < data.length; i += 4)
      if (data[i] + data[i + 1] + data[i + 2] > 24) return true;
    return false;
  });
}

test("desktop shell lays out library, canvas, inspector and timeline", async ({
  page,
}) => {
  await expect(page.locator(".frame")).toHaveCount(0);
  await expect(
    page.getByRole("region", { name: "Projector output" }),
  ).toBeVisible();
  await expect(page.locator("#desktop-output")).toHaveCount(1);
  await expect(
    page.getByRole("region", { name: "Media library" }),
  ).toBeVisible();
  await expect(
    page.getByRole("complementary", { name: "Inspector" }),
  ).toBeVisible();
  await expect(page.getByRole("region", { name: "Timeline" })).toBeVisible();
  await expect(page.getByRole("tab", { name: "Stage" })).toHaveAttribute(
    "aria-selected",
    "false",
  );
  await expect(page.getByRole("tab", { name: "Deck" })).toHaveAttribute(
    "aria-selected",
    "true",
  );
  await expect.poll(() => painted(page), { timeout: 10000 }).toBe(true);
});

test("workspaces switch the canvas without unmounting the shell", async ({
  page,
}) => {
  await page.getByRole("tab", { name: "Stage" }).click();
  await expect(page.locator("main.dtRoot")).toHaveAttribute(
    "data-mode",
    "stage",
  );
  await expect(page.locator(".drawing").first()).toBeVisible();
  await page.getByRole("tab", { name: "Show" }).click();
  await expect(page.locator("main.dtRoot")).toHaveAttribute(
    "data-mode",
    "show",
  );
  await page.getByRole("tab", { name: "Deck" }).click();
  await expect(page.locator("main.dtRoot")).toHaveAttribute(
    "data-mode",
    "deck",
  );
});

test("media tiles replace the slot and the inspector mixer follows", async ({
  page,
}) => {
  const tile = page
    .locator(".dtTile")
    .filter({ hasText: "Calibration" })
    .first();
  await tile.click();
  await expect(page.locator(".dtSlot.on strong")).not.toHaveText(
    "Prism Surface",
  );
  await expect(page.locator(".dtStatus")).toContainText("Calibration");
});

test("projector output toolbar drives aspect, grid and connection", async ({
  page,
}) => {
  const output = page.getByRole("region", { name: "Projector output" });
  await output.getByLabel("Canvas").selectOption("4:3");
  await expect(output.locator(".dtChip")).toContainText("Connected");
  const grid = output.getByRole("button", { name: "Grid", exact: true });
  await grid.click();
  await expect(grid).toHaveAttribute("aria-pressed", "true");
  const connect = output.getByRole("button", {
    name: "Disconnect",
    exact: true,
  });
  await connect.click();
  await expect(output.locator(".dtChip")).toContainText("Offline");
  await expect.poll(() => painted(page), { timeout: 10000 }).toBe(true);
});

test("timeline adds a scene clip, plays and splits", async ({ page }) => {
  const timeline = page.getByRole("region", { name: "Timeline" });
  await timeline.getByRole("button", { name: /Add Scene 1/ }).click();
  await expect(timeline.locator(".dtClip")).toHaveCount(1);
  await timeline.getByRole("button", { name: "Play" }).click();
  await expect(timeline.getByRole("button", { name: "Pause" })).toBeVisible();
  await timeline.getByRole("button", { name: "Pause" }).click();
  const ruler = timeline.locator(".dtRuler");
  const box = (await ruler.boundingBox())!;
  await page.mouse.click(box.x + box.width / 2, box.y + box.height / 2);
  await timeline.getByRole("button", { name: "Split" }).click();
  await expect(timeline.locator(".dtClip")).toHaveCount(2);
});

test("surfaces list adds, duplicates and deletes a mapped surface", async ({
  page,
}) => {
  // Unlocked, so the free-tier shape cap stays out of the way (paywall.spec.ts covers it).
  await page.getByLabel("Pretend unlocked").check();
  const surfaces = page.getByRole("region", { name: "Surfaces" });
  const count = surfaces.locator(".dtSurface");
  const before = await count.count();
  await surfaces.getByRole("button", { name: "Add", exact: true }).click();
  await expect(count).toHaveCount(before + 1);
  await surfaces
    .getByRole("button", { name: "Duplicate", exact: true })
    .click();
  await expect(count).toHaveCount(before + 2);
  await surfaces.getByRole("button", { name: "Delete", exact: true }).click();
  await expect(count).toHaveCount(before + 1);
});

test("inspector tabs embed tune, crop and FX controls", async ({ page }) => {
  const inspector = page.getByRole("complementary", { name: "Inspector" });
  await inspector.getByRole("tab", { name: "Tune" }).click();
  await expect(inspector.locator(".tuner")).toBeVisible();
  await expect(inspector.locator(".tuner .pad")).toBeVisible();
  await inspector.getByRole("tab", { name: "Crop" }).click();
  await expect(inspector.locator(".cropMenu")).toBeVisible();
  await inspector.getByRole("tab", { name: "FX" }).click();
  await expect(inspector.locator(".effects")).toBeVisible();
  await inspector.getByRole("tab", { name: "Mixer" }).click();
  await expect(inspector.getByLabel("Slot name")).toBeVisible();
});

test("the phone shell is unchanged without the desktop flag", async ({
  page,
}) => {
  await page.goto("/?mockup");
  await expect(page.locator(".frame")).toBeVisible();
  await expect(page.locator("main.dtRoot")).toHaveCount(0);
  await expect(page.locator("canvas.stage")).toBeVisible();
});
