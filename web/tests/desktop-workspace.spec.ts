import { expect, test, type Locator, type Page } from "@playwright/test";

// The dockable workspace: three docks around the preview, a splitter on each
// dock's inner edge, switchable layouts, and one timeline in the bottom dock.
test.beforeEach(async ({ page }) => {
  page.on("pageerror", (error) => {
    throw error;
  });
  await page.goto("/?desktop");
  await expect(page.locator("main.dtRoot")).toBeVisible();
});

const dock = (page: Page, id: "left" | "right" | "bottom") =>
  page.locator(`section[data-dock="${id}"]`);
const splitter = (page: Page, id: "left" | "right" | "bottom") =>
  page.getByRole("separator", { name: `Resize ${id} dock` });
const timeline = (page: Page) => page.getByRole("region", { name: "Timeline" });
const preview = (page: Page) => page.locator(".dtMain");
const layoutButton = (page: Page) =>
  page.getByRole("button", { name: /^Layout:/ });

async function box(loc: Locator) {
  const b = await loc.boundingBox();
  if (!b) throw new Error("element has no bounding box");
  return b;
}
async function drag(page: Page, handle: Locator, dx: number, dy: number) {
  const h = await box(handle);
  const x = h.x + h.width / 2,
    y = h.y + h.height / 2;
  await page.mouse.move(x, y);
  await page.mouse.down();
  await page.mouse.move(x + dx / 2, y + dy / 2, { steps: 5 });
  await page.mouse.move(x + dx, y + dy, { steps: 5 });
  await page.mouse.up();
}
async function applyLayout(page: Page, name: string) {
  await layoutButton(page).click();
  await page
    .getByRole("menu", { name: "Layouts" })
    .getByRole("menuitemradio", { name })
    .click();
  await expect(layoutButton(page)).toContainText(name);
}
function intersects(
  a: { x: number; y: number; width: number; height: number },
  b: { x: number; y: number; width: number; height: number },
) {
  return (
    a.x < b.x + b.width &&
    b.x < a.x + a.width &&
    a.y < b.y + b.height &&
    b.y < a.y + a.height
  );
}

test("every workspace has one timeline, and it never covers the preview", async ({
  page,
}) => {
  for (const mode of ["Map", "Deck", "Show"]) {
    await page
      .getByRole("tablist", { name: "Workspace" })
      .getByRole("tab", { name: mode })
      .click();
    await expect(timeline(page)).toHaveCount(1);
    await expect(
      page.getByRole("button", { name: /edit sequence/i }),
    ).toHaveCount(0);
    expect(
      intersects(await box(timeline(page)), await box(preview(page))),
    ).toBe(false);
  }
});

test("the bottom dock resizes by drag and keyboard, within its limits", async ({
  page,
}) => {
  const handle = splitter(page, "bottom");
  await expect(handle).toHaveAttribute("aria-orientation", "horizontal");
  const start = (await box(dock(page, "bottom"))).height;
  const canvas = (await box(preview(page))).height;
  await drag(page, handle, 0, -120);
  await expect
    .poll(async () => (await box(dock(page, "bottom"))).height)
    .toBeCloseTo(start + 120, -1);
  expect((await box(preview(page))).height).toBeLessThan(canvas);
  await drag(page, handle, 0, 80);
  await expect
    .poll(async () => (await box(dock(page, "bottom"))).height)
    .toBeCloseTo(start + 40, -1);
  // The preview keeps its minimum however far the handle is pulled.
  await drag(page, handle, 0, -2000);
  expect((await box(preview(page))).height).toBeGreaterThanOrEqual(219);
  // And the dock keeps its own.
  await drag(page, handle, 0, 2000);
  await expect
    .poll(async () => (await box(dock(page, "bottom"))).height)
    .toBeCloseTo(92, -1);
  await handle.focus();
  await page.keyboard.press("ArrowUp");
  await page.keyboard.press("ArrowUp");
  expect((await box(dock(page, "bottom"))).height).toBeGreaterThan(92);
  await page.keyboard.press("Enter");
  await expect
    .poll(async () => (await box(dock(page, "bottom"))).height)
    .toBeCloseTo(280, -1);
});

test("side docks resize by dragging their inner edge and the preview keeps its room", async ({
  page,
}) => {
  const left = (await box(dock(page, "left"))).width;
  await drag(page, splitter(page, "left"), 90, 0);
  await expect
    .poll(async () => (await box(dock(page, "left"))).width)
    .toBeCloseTo(left + 90, -1);
  const right = (await box(dock(page, "right"))).width;
  await drag(page, splitter(page, "right"), -100, 0);
  await expect
    .poll(async () => (await box(dock(page, "right"))).width)
    .toBeCloseTo(right + 100, -1);
  await drag(page, splitter(page, "right"), -2000, 0);
  await drag(page, splitter(page, "left"), 2000, 0);
  expect((await box(preview(page))).width).toBeGreaterThanOrEqual(359);
});

test("dock sizes, tabs and the chosen layout survive a reload", async ({
  page,
}) => {
  await drag(page, splitter(page, "bottom"), 0, -100);
  await dock(page, "left").getByRole("tab", { name: "Scenes" }).click();
  const height = (await box(dock(page, "bottom"))).height;
  await expect(layoutButton(page)).toContainText("Standard");
  await page.reload();
  await expect(page.locator("main.dtRoot")).toBeVisible();
  await expect
    .poll(async () => (await box(dock(page, "bottom"))).height)
    .toBeCloseTo(height, 0);
  await expect(
    dock(page, "left").getByRole("tab", { name: "Scenes" }),
  ).toHaveAttribute("aria-selected", "true");
});

test("the timeline height chosen before docks existed is kept", async ({
  page,
}) => {
  await page.evaluate(() => {
    localStorage.removeItem("mapper.layout.v1");
    localStorage.setItem("mapper.timeline.height", "340");
  });
  await page.reload();
  await expect(page.locator("main.dtRoot")).toBeVisible();
  await expect
    .poll(async () => (await box(dock(page, "bottom"))).height)
    .toBeCloseTo(340, 0);
});

test("layouts rearrange the docks from one menu", async ({ page }) => {
  await applyLayout(page, "Perform");
  for (const id of ["left", "right"] as const)
    await expect(dock(page, id)).toHaveAttribute("data-collapsed", "true");
  const wide = (await box(preview(page))).width;
  await applyLayout(page, "Mapping");
  await expect(dock(page, "bottom")).toHaveAttribute("data-collapsed", "true");
  await expect(
    dock(page, "left").getByRole("tab", { name: "Surfaces" }),
  ).toHaveAttribute("aria-selected", "true");
  await expect(
    dock(page, "right").getByRole("tab", { name: "Scenes" }),
  ).toBeVisible();
  await applyLayout(page, "Standard");
  for (const id of ["left", "right", "bottom"] as const)
    await expect(dock(page, id)).toHaveAttribute("data-collapsed", "false");
  expect((await box(preview(page))).width).toBeLessThan(wide);
});

test("a panel moves to another dock from its menu and by dragging its tab", async ({
  page,
}) => {
  await dock(page, "left").getByRole("button", { name: "Move Media" }).click();
  await page.getByRole("menuitem", { name: "Move to right" }).click();
  await expect(
    dock(page, "right").getByRole("tab", { name: "Media" }),
  ).toHaveAttribute("aria-selected", "true");
  await expect(
    dock(page, "right").getByRole("region", { name: "Media library" }),
  ).toBeVisible();
  await expect(layoutButton(page)).toContainText("Standard");

  const from = await box(
    dock(page, "left").getByRole("tab", { name: "Scenes" }),
  );
  const to = await box(
    dock(page, "bottom").getByRole("tab", { name: "Timeline" }),
  );
  await page.mouse.move(from.x + from.width / 2, from.y + from.height / 2);
  await page.mouse.down();
  await page.mouse.move(to.x + to.width + 80, to.y + to.height / 2, {
    steps: 10,
  });
  await page.mouse.up();
  await expect(
    dock(page, "bottom").getByRole("tab", { name: "Scenes" }),
  ).toHaveAttribute("aria-selected", "true");
  // The timeline only docks at the bottom and is still one click away.
  await dock(page, "bottom").getByRole("tab", { name: "Timeline" }).click();
  await expect(timeline(page)).toBeVisible();
});

test("a tool's tab stays open across workspaces and its Close goes back to the Mixer", async ({
  page,
}) => {
  await dock(page, "right").getByRole("tab", { name: "Tune" }).click();
  await expect(page.locator(".tuner")).toBeVisible();
  for (const mode of ["Show", "Deck"]) {
    await page
      .getByRole("tablist", { name: "Workspace" })
      .getByRole("tab", { name: mode })
      .click();
    await expect(page.locator(".tuner")).toBeVisible();
  }
  await dock(page, "right").getByRole("tab", { name: "Crop" }).click();
  await expect(page.locator(".dtFrame .drawing")).toBeVisible();
  await page.getByLabel("Close crop").click();
  await expect(page.getByLabel("Slot name")).toBeVisible();
  await expect(page.locator(".dtFrame .drawing")).toHaveCount(0);
});

const workspace = (page: Page, mode: string) =>
  page.getByRole("tablist", { name: "Workspace" }).getByRole("tab", {
    name: mode,
  });

test("a reload with Crop open comes back, and its box stays off Stage and a hidden HUD", async ({
  page,
}) => {
  const cropBox = page.locator(".dtFrame .cropBox");
  await dock(page, "right").getByRole("tab", { name: "Crop" }).click();
  await expect(cropBox).toBeVisible();
  await page.reload();
  await expect(page.locator("main.dtRoot")).toBeVisible();
  await expect(dock(page, "right").locator(".cropMenu")).toBeVisible();
  await expect(cropBox).toBeVisible();
  // Show crops the scene under the playhead the same way.
  await workspace(page, "Show").click();
  await expect(cropBox).toBeVisible();
  await page.getByRole("button", { name: "Hide HUD" }).click();
  await expect(cropBox).toHaveCount(0);
  await page.getByRole("button", { name: "Restore HUD" }).click();
  await expect(cropBox).toBeVisible();
  // Stage keeps its own handles; the Crop tab stays open beside them.
  await workspace(page, "Map").click();
  await expect(cropBox).toHaveCount(0);
  await expect(dock(page, "right").locator(".cropMenu")).toBeVisible();
  await page.reload();
  await expect(page.locator("main.dtRoot")).toBeVisible();
  await expect(cropBox).toHaveCount(0);
});

test("opening a tool in Stage leaves the next press on the canvas alone", async ({
  page,
}) => {
  await workspace(page, "Map").click();
  const tune = dock(page, "right").getByRole("tab", { name: "Tune" });
  await tune.click();
  await expect(page.locator(".tuner")).toBeVisible();
  const frame = await box(page.locator(".dtFrame"));
  await page.mouse.click(frame.x + frame.width / 2, frame.y + frame.height / 2);
  await expect(tune).toHaveAttribute("aria-selected", "true");
  await expect(page.locator(".tuner")).toBeVisible();
  // The tool is live again once the workspace has a use for it.
  await workspace(page, "Deck").click();
  await dock(page, "right").getByRole("tab", { name: "Crop" }).click();
  await expect(page.locator(".dtFrame .cropBox")).toBeVisible();
});

test("Open scene from Stage goes to Show on that clip", async ({ page }) => {
  await timeline(page)
    .getByRole("button", { name: /Add Scene 1/ })
    .click();
  await workspace(page, "Map").click();
  await timeline(page)
    .locator(".dkClip")
    .first()
    .getByRole("button")
    .click({ button: "right" });
  await page
    .getByRole("menu", { name: "Clip actions" })
    .getByRole("menuitem", { name: "Open scene" })
    .click();
  await expect(workspace(page, "Show")).toHaveAttribute(
    "aria-selected",
    "true",
  );
  await expect(page.getByLabel("Slot name")).toBeVisible();
});

test("a tool moved away from the Mixer still closes its own panel, including in Stage", async ({
  page,
}) => {
  await dock(page, "right").getByRole("tab", { name: "Crop" }).click();
  await dock(page, "right").getByRole("button", { name: "Move Crop" }).click();
  await page.getByRole("menuitem", { name: "Move to left" }).click();
  await expect(dock(page, "left").locator(".cropMenu")).toBeVisible();
  await expect(dock(page, "right").locator(".tuner")).toBeVisible();
  await expect(page.locator(".dtFrame .cropBox")).toBeVisible();
  // Closing Tune on the right leaves Crop open on the left.
  await page.getByLabel("Close tuner").click();
  await expect(dock(page, "right").getByLabel("Slot name")).toBeVisible();
  await expect(dock(page, "left").locator(".cropMenu")).toBeVisible();
  await expect(page.locator(".dtFrame .cropBox")).toBeVisible();
  // Closing Crop on the left leaves the left dock on a non-tool tab.
  await page.getByLabel("Close crop").click();
  await expect(page.locator(".cropMenu")).toHaveCount(0);
  // A cleared panel reads "Ready" in the status bar, not "Stage clear".
  await expect(page.locator(".dtStatus")).toContainText("Ready");
  await expect(page.locator(".dtStatus")).not.toContainText("Stage");
  await expect(page.locator(".dtFrame .cropBox")).toHaveCount(0);
  await expect(
    dock(page, "left").getByRole("tab", { selected: true }),
  ).not.toHaveAccessibleName("Crop");
  // In Stage, Close effects still returns its dock to the Mixer.
  await workspace(page, "Map").click();
  await dock(page, "right").getByRole("tab", { name: "FX" }).click();
  await expect(dock(page, "right").locator(".effects")).toBeVisible();
  await page.getByLabel("Close effects").click();
  await expect(dock(page, "right").locator(".effects")).toHaveCount(0);
  await expect(dock(page, "right").getByLabel("Slot name")).toBeVisible();
});

test("cancelling a trim preserves redo and ignores competing edit shortcuts", async ({
  page,
}) => {
  const add = timeline(page).getByRole("button", { name: /Add Scene 1/ });
  await add.click();
  await add.click();
  await expect(timeline(page).locator(".dkClip")).toHaveCount(2);
  await page.getByRole("button", { name: "Undo", exact: true }).click();
  await expect(timeline(page).locator(".dkClip")).toHaveCount(1);
  const redo = page.getByRole("button", { name: "Redo", exact: true });
  await expect(redo).toBeEnabled();
  const clip = timeline(page).locator(".dkClip").first();
  await clip.getByRole("button").click();
  const before = await clip.locator(".dkClipTime").textContent();
  const handle = await box(clip.locator("[data-trim=end]"));
  const x = handle.x + handle.width / 2,
    y = handle.y + handle.height / 2;
  await page.mouse.move(x, y);
  await page.mouse.down();
  await page.mouse.move(x + 90, y);
  await expect(clip.locator(".dkClipTime")).not.toHaveText(before!);
  // Duplicate during an active trim must not fire.
  await page.keyboard.press(
    process.platform === "darwin" ? "Meta+d" : "Control+d",
  );
  await expect(timeline(page).locator(".dkClip")).toHaveCount(1);
  await page.keyboard.press("Escape");
  await page.mouse.up();
  await expect(timeline(page).locator(".dkClip")).toHaveCount(1);
  await expect(clip.locator(".dkClipTime")).toHaveText(before!);
  await expect(redo).toBeEnabled();
  await redo.click();
  await expect(timeline(page).locator(".dkClip")).toHaveCount(2);
});

test("pointercancel during a trim restores duration and preserves redo", async ({
  page,
}) => {
  const add = timeline(page).getByRole("button", { name: /Add Scene 1/ });
  await add.click();
  await add.click();
  await expect(timeline(page).locator(".dkClip")).toHaveCount(2);
  await page.getByRole("button", { name: "Undo", exact: true }).click();
  await expect(timeline(page).locator(".dkClip")).toHaveCount(1);
  const redo = page.getByRole("button", { name: "Redo", exact: true });
  await expect(redo).toBeEnabled();
  const clip = timeline(page).locator(".dkClip").first();
  const before = await clip.locator(".dkClipTime").textContent();
  const handle = await box(clip.locator("[data-trim=end]"));
  const x = handle.x + handle.width / 2,
    y = handle.y + handle.height / 2;
  const session = await page.context().newCDPSession(page);
  await session.send("Input.dispatchTouchEvent", {
    type: "touchStart",
    touchPoints: [{ x, y, id: 1 }],
  });
  await session.send("Input.dispatchTouchEvent", {
    type: "touchMove",
    touchPoints: [{ x: x + 90, y, id: 1 }],
  });
  await expect(clip.locator(".dkClipTime")).not.toHaveText(before!);
  await session.send("Input.dispatchTouchEvent", {
    type: "touchCancel",
    touchPoints: [],
  });
  await expect(clip.locator(".dkClipTime")).toHaveText(before!);
  await expect(redo).toBeEnabled();
  await redo.click();
  await expect(timeline(page).locator(".dkClip")).toHaveCount(2);
});

test("shortcuts play, scrub, zoom and fold the docks", async ({ page }) => {
  await timeline(page)
    .getByRole("button", { name: /Add Scene 1/ })
    .click();
  const playhead = page.getByRole("slider", { name: "Playhead" });
  await page.locator(".dtStatus").click();
  await page.keyboard.press("Shift+ArrowRight");
  await expect(playhead).toHaveAttribute("aria-valuenow", "600");
  await page.keyboard.press("ArrowLeft");
  await expect(playhead).toHaveAttribute("aria-valuenow", "580");
  await page.keyboard.press("End");
  await expect(playhead).toHaveAttribute("aria-valuenow", "1800");
  // Play from the end starts over.
  await page.keyboard.press("Space");
  await expect(
    page
      .getByRole("group", { name: "Transport" })
      .getByRole("button", { name: "Pause" }),
  ).toBeVisible();
  await page.keyboard.press("Space");
  const clip = timeline(page).locator(".dkClip").first();
  const width = (await box(clip)).width;
  await page.keyboard.press("=");
  await expect.poll(async () => (await box(clip)).width).toBeGreaterThan(width);
  await page.keyboard.press("Shift+Z");
  const mod = process.platform === "darwin" ? "Meta" : "Control";
  await page.keyboard.press(mod + "+1");
  await expect(dock(page, "left")).toHaveAttribute("data-collapsed", "true");
  await page.keyboard.press(mod + "+1");
  await expect(dock(page, "left")).toHaveAttribute("data-collapsed", "false");
  await page.getByRole("button", { name: "Keyboard shortcuts" }).click();
  await expect(
    page.getByRole("table", { name: "Keyboard shortcuts" }),
  ).toContainText("Split clip at playhead");
});

test("a selected clip is edited from the timeline bar and its right-click menu", async ({
  page,
}) => {
  const add = timeline(page).getByRole("button", { name: /Add Scene 1/ });
  await add.click();
  const clip = timeline(page).locator(".dkClip");
  const playhead = page.getByRole("slider", { name: "Playhead" });
  // Selecting a clip does not move the playhead.
  await page.locator(".dtStatus").click();
  await page.keyboard.press("Shift+ArrowRight");
  await clip.first().getByRole("button").click();
  await expect(playhead).toHaveAttribute("aria-valuenow", "600");
  const duration = timeline(page).getByRole("textbox", {
    name: "Clip duration",
  });
  await expect(duration).toHaveValue("3.00");
  await duration.fill("4.5");
  await duration.press("Enter");
  await expect(clip.first()).toContainText("4.50s");
  await clip.first().getByRole("button").click({ button: "right" });
  const menu = page.getByRole("menu", { name: "Clip actions" });
  await menu.getByRole("menuitem", { name: "Duplicate" }).click();
  await expect(clip).toHaveCount(2);
  await clip.first().getByRole("button").click();
  await page.keyboard.press("Delete");
  await expect(clip).toHaveCount(1);
  await page.getByRole("button", { name: "Undo", exact: true }).click();
  await expect(clip).toHaveCount(2);
});

for (const [width, height] of [
  [1024, 700],
  [1100, 720],
  [1440, 900],
]) {
  test(`the preview keeps its room and clips stay visible at ${width}×${height}`, async ({
    page,
  }) => {
    await page.setViewportSize({ width, height });
    await timeline(page)
      .getByRole("button", { name: /Add Scene 1/ })
      .click();
    const stage = await box(preview(page));
    expect(stage.width).toBeGreaterThanOrEqual(359);
    expect(stage.height).toBeGreaterThanOrEqual(219);
    const clip = await box(timeline(page).locator(".dkClip").first());
    const frame = await box(timeline(page));
    expect(clip.y).toBeGreaterThanOrEqual(frame.y);
    expect(clip.y + clip.height).toBeLessThanOrEqual(frame.y + frame.height);
    const top = page.locator(".dtTop");
    expect(
      await top.evaluate((el) => el.scrollWidth <= el.clientWidth + 1),
    ).toBe(true);
  });
}
