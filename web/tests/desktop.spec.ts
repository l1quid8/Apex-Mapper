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

test("desktop shell lays out the docks, canvas and timeline", async ({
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
  for (const dock of ["left", "right", "bottom"])
    await expect(page.locator(`[data-dock="${dock}"]`)).toBeVisible();
  await expect(page.getByLabel("Slot name")).toBeVisible();
  await expect(page.getByRole("region", { name: "Timeline" })).toBeVisible();
  // One transport and one scrubber for the whole window.
  await expect(page.getByRole("group", { name: "Transport" })).toHaveCount(1);
  await expect(page.getByRole("slider", { name: "Playhead" })).toHaveCount(1);
  await expect(page.getByRole("tab", { name: "Map" })).toHaveAttribute(
    "aria-selected",
    "false",
  );
  await expect(page.getByRole("tab", { name: "Deck" })).toHaveAttribute(
    "aria-selected",
    "true",
  );
  // The mapping workspace reads "Map", as on the phone; no tab says "Stage".
  await expect(
    page.getByRole("tablist", { name: "Workspace" }).getByRole("tab"),
  ).toHaveText(["Map", "Deck", "Show"]);
  await expect.poll(() => painted(page), { timeout: 10000 }).toBe(true);
});

test("workspaces switch the canvas without unmounting the shell", async ({
  page,
}) => {
  await page.getByRole("tab", { name: "Map" }).click();
  await expect(page.locator("main.dtRoot")).toHaveAttribute(
    "data-mode",
    "stage",
  );
  // The status bar uses the tab's wording, not the internal mode name.
  await expect(page.locator(".dtStatus")).toContainText("Map");
  await expect(page.locator(".dtStatus")).not.toContainText("Stage");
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
  // Canvas lives in the Output settings popover.
  await output.getByRole("button", { name: "Output settings" }).click();
  await output.getByLabel("Canvas").selectOption("4:3");
  await page.keyboard.press("Escape");
  await expect(
    output.getByRole("status", { name: "Output summary" }),
  ).toContainText("4:3");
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
  const transport = page.getByRole("group", { name: "Transport" });
  await timeline.getByRole("button", { name: /Add Scene 1/ }).click();
  await expect(timeline.locator(".dkClip")).toHaveCount(1);
  await transport.getByRole("button", { name: "Play" }).click();
  await expect(transport.getByRole("button", { name: "Pause" })).toBeVisible();
  // Space pauses again wherever focus is outside a field.
  await page.locator(".dtStatus").click();
  await page.keyboard.press("Space");
  await expect(transport.getByRole("button", { name: "Play" })).toBeVisible();
  // The ruler scrubs; S splits the clip under the playhead.
  const ruler = timeline.locator(".dkRuler");
  const box = (await ruler.boundingBox())!;
  await page.mouse.click(box.x + 108, box.y + box.height / 2);
  await page.locator(".dtStatus").click();
  await page.keyboard.press("s");
  await expect(timeline.locator(".dkClip")).toHaveCount(2);
  await page.getByRole("button", { name: "Undo", exact: true }).click();
  await expect(timeline.locator(".dkClip")).toHaveCount(1);
});

test("surfaces list adds, duplicates and deletes a mapped surface", async ({
  page,
}) => {
  // Unlocked, so the free-tier shape cap stays out of the way (paywall.spec.ts covers it).
  await page.getByRole("button", { name: "Apex Mapper menu" }).click();
  await page.getByRole("menuitem", { name: /Free tier/ }).click();
  await page.getByLabel("Pretend unlocked").check();
  await page.getByRole("button", { name: "Close settings" }).click();
  await page.getByRole("tab", { name: "Surfaces", exact: true }).click();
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
  const inspector = page.locator('[data-dock="right"]');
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

test("library previews, search, solid color and crop use the desktop workspace", async ({
  page,
}) => {
  await expect(page.locator(".deckTools,.slots,.capsule")).toHaveCount(0);
  for (const selector of [".dtTileArt canvas", ".dtSlot canvas"]) {
    await expect
      .poll(
        () =>
          page
            .locator(selector)
            .first()
            .evaluate((c: HTMLCanvasElement) =>
              c
                .getContext("2d")!
                .getImageData(0, 0, c.width, c.height)
                .data.some((v, i) => i % 4 !== 3 && v > 32),
            ),
        { timeout: 10000 },
      )
      .toBe(true);
  }
  await page
    .getByPlaceholder("Search visuals and media")
    .fill("Calibration Grid");
  await expect(page.locator(".dtTile")).toHaveCount(1);
  await page.getByRole("button", { name: "Apply", exact: true }).click();
  await expect(page.locator(".dtSlot.on strong")).toHaveText("solid:#22d3ee");
  await page.getByRole("tab", { name: "Crop" }).click();
  await expect(page.locator(".dtFrame .drawing")).toBeVisible();
  await page.getByLabel("Close crop").click();
  await expect(page.getByLabel("Slot name")).toBeVisible();
  await page.getByRole("button", { name: "Collapse right dock" }).click();
  await expect(page.getByLabel("Slot name")).toHaveCount(0);
  await page.getByRole("button", { name: "Expand right dock" }).click();
  await expect(page.getByLabel("Slot name")).toBeVisible();
});

test("desktop import, reload, removal and relink", async ({ page }) => {
  const file = {
    name: "wall.png",
    mimeType: "image/png",
    buffer: Buffer.from(
      "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==",
      "base64",
    ),
  };
  await page.locator(".dtFile input").first().setInputFiles(file);
  const slot = page.locator(".dtSlot.on strong");
  await expect(slot).toHaveText(file.name);
  await page.reload();
  await expect(slot).toHaveText(file.name);
  const tile = page.locator(".dtTile").filter({ hasText: file.name });
  await expect(tile).toBeVisible();
  await page.getByRole("button", { name: /Remove wall.png from/ }).click();
  await expect(tile).toHaveCount(0);
  await page.getByLabel(/Missing · wall.png/).setInputFiles(file);
  await expect(tile).toBeVisible();
});

test("undo enables right after adding a mixer slot in Show", async ({
  page,
}) => {
  await page.getByRole("tab", { name: "Show" }).click();
  const undo = page.getByRole("button", { name: "Undo", exact: true });
  await expect(undo).toBeDisabled();
  await page.getByRole("button", { name: "Slot", exact: true }).click();
  await expect(undo).toBeEnabled();
  await undo.click();
  await expect(undo).toBeDisabled();
});
