import { expect, test, type Locator, type Page } from "@playwright/test";

const dock = (page: Page, name: string) =>
  page.getByRole("region", { name: `${name} dock` });
const tabs = (page: Page, name: string) => dock(page, name).getByRole("tab");
const log = (page: Page) => page.getByRole("list", { name: "Actions" });

async function centre(target: Locator) {
  const box = await target.boundingBox();
  if (!box) throw new Error("not visible");
  return { x: box.x + box.width / 2, y: box.y + box.height / 2 };
}

/** Presses on a tab and moves to `to` without releasing. */
async function press(page: Page, tab: Locator, to: { x: number; y: number }) {
  const from = await centre(tab);
  await page.mouse.move(from.x, from.y);
  await page.mouse.down();
  await page.mouse.move(to.x, to.y, { steps: 8 });
}

test.beforeEach(async ({ page }) => {
  page.on("pageerror", (error) => {
    throw error;
  });
  await page.goto("/?desktop&lab=dock-drag");
  await expect(tabs(page, "Left")).toHaveText([
    "Media",
    "Surfaces",
    "Scenes",
    "Project",
  ]);
});

test("a click on a tab still activates it and starts no drag", async ({
  page,
}) => {
  const scenes = dock(page, "Left").getByRole("tab", { name: "Scenes" });
  const at = await centre(scenes);
  await page.mouse.move(at.x, at.y);
  await page.mouse.down();
  await page.mouse.move(at.x + 3, at.y + 1);
  await page.mouse.up();
  await expect(scenes).toHaveAttribute("aria-selected", "true");
  await expect(log(page).getByRole("listitem")).toHaveText([
    '{"type":"activate","dock":"left","panel":"scenes"}',
  ]);
  await expect(page.locator(".dkTabGhost")).toHaveCount(0);
});

test("dragging a tab between two tabs of another dock moves it there", async ({
  page,
}) => {
  const media = dock(page, "Left").getByRole("tab", { name: "Media" });
  const tune = dock(page, "Right").getByRole("tab", { name: "Tune" });
  const crop = dock(page, "Right").getByRole("tab", { name: "Crop" });
  const a = await tune.boundingBox();
  const b = await crop.boundingBox();
  const between = { x: (a!.x + a!.width + b!.x) / 2, y: a!.y + a!.height / 2 };
  await press(page, media, between);

  await expect(page.getByTestId("dragging")).toHaveText("media");
  await expect(page.locator(".dkTabGhost")).toHaveText("Media");
  await expect(dock(page, "Right")).toHaveAttribute("data-drop", "ok");
  const marker = page.locator(".dkDropMarker");
  await expect(marker).toBeVisible();
  const m = await marker.boundingBox();
  expect(m!.x).toBeGreaterThan(a!.x + a!.width - 4);
  expect(m!.x).toBeLessThan(b!.x + 4);

  await page.mouse.up();
  await expect(tabs(page, "Right")).toHaveText([
    "Mixer",
    "Tune",
    "Media",
    "Crop",
    "FX",
  ]);
  await expect(tabs(page, "Left")).toHaveText([
    "Surfaces",
    "Scenes",
    "Project",
  ]);
  await expect(log(page).getByRole("listitem")).toHaveText([
    '{"type":"move","panel":"media","to":"right","index":2}',
  ]);
  await expect(page.getByTestId("dragging")).toHaveText("none");
  await expect(page.locator(".dkTabGhost")).toHaveCount(0);
  await expect(page.locator(".dkDropMarker")).toHaveCount(0);
  await expect(dock(page, "Right")).not.toHaveAttribute("data-drop", /.*/);
  // The drop did not also activate the pressed tab in its old dock.
  await expect(
    dock(page, "Right").getByRole("tab", { name: "Media" }),
  ).toHaveAttribute("aria-selected", "true");
});

test("a tab can be reordered inside its own dock", async ({ page }) => {
  const media = dock(page, "Left").getByRole("tab", { name: "Media" });
  const project = dock(page, "Left").getByRole("tab", { name: "Project" });
  const p = await project.boundingBox();
  await press(page, media, { x: p!.x + p!.width - 2, y: p!.y + p!.height / 2 });
  await page.mouse.up();
  await expect(tabs(page, "Left")).toHaveText([
    "Surfaces",
    "Scenes",
    "Project",
    "Media",
  ]);
  await expect(log(page).getByRole("listitem")).toHaveText([
    '{"type":"move","panel":"media","to":"left","index":3}',
  ]);
});

test("the timeline cannot be dropped on a side dock", async ({ page }) => {
  const timeline = dock(page, "Bottom").getByRole("tab", { name: "Timeline" });
  await press(page, timeline, await centre(dock(page, "Left")));
  await expect(dock(page, "Left")).toHaveAttribute("data-drop", "no");
  await expect(page.locator(".dkDropMarker")).toBeHidden();
  await page.mouse.up();
  await expect(tabs(page, "Bottom")).toHaveText(["Timeline"]);
  await expect(log(page).getByRole("listitem")).toHaveCount(0);
  await expect(dock(page, "Left")).not.toHaveAttribute("data-drop", /.*/);
});

test("Escape cancels a drag with no move", async ({ page }) => {
  const media = dock(page, "Left").getByRole("tab", { name: "Media" });
  await press(page, media, await centre(dock(page, "Right")));
  await expect(dock(page, "Right")).toHaveAttribute("data-drop", "ok");
  await page.keyboard.press("Escape");
  await expect(page.locator(".dkTabGhost")).toHaveCount(0);
  await expect(dock(page, "Right")).not.toHaveAttribute("data-drop", /.*/);
  await expect(page.getByTestId("dragging")).toHaveText("none");
  await page.mouse.up();
  await expect(tabs(page, "Left")).toHaveCount(4);
  await expect(log(page).getByRole("listitem")).toHaveCount(0);
});

test("pointercancel cancels a drag with no move", async ({ page }) => {
  await page.evaluate(() =>
    window.addEventListener("pointerdown", (e) => {
      (window as unknown as { pid: number }).pid = e.pointerId;
    }),
  );
  const media = dock(page, "Left").getByRole("tab", { name: "Media" });
  await press(page, media, await centre(dock(page, "Right")));
  await expect(page.locator(".dkTabGhost")).toHaveCount(1);
  await page.evaluate(() =>
    window.dispatchEvent(
      new PointerEvent("pointercancel", {
        pointerId: (window as unknown as { pid: number }).pid,
        isPrimary: true,
      }),
    ),
  );
  await expect(page.locator(".dkTabGhost")).toHaveCount(0);
  await page.mouse.up();
  await expect(tabs(page, "Left")).toHaveCount(4);
  await expect(log(page).getByRole("listitem")).toHaveCount(0);
});

test("an empty dock with no element takes drops on its window edge", async ({
  page,
}) => {
  await page.getByRole("button", { name: "Empty right dock" }).click();
  await expect(dock(page, "Right")).toHaveCount(0);
  await expect(log(page).getByRole("listitem")).toHaveCount(4);
  const width = page.viewportSize()!.width;
  const media = dock(page, "Left").getByRole("tab", { name: "Media" });
  await press(page, media, { x: width - 6, y: 300 });
  const zone = page.locator(".dkDropZone");
  await expect(zone).toBeVisible();
  await expect(zone).toHaveAttribute("data-drop", "ok");
  await expect(zone).toHaveAttribute("data-zone", "right");
  await page.mouse.up();
  await expect(tabs(page, "Right")).toHaveText(["Media"]);
  await expect(log(page).getByRole("listitem").last()).toHaveText(
    '{"type":"move","panel":"media","to":"right","index":0}',
  );
});

test("a collapsed dock strip still takes drops", async ({ page }) => {
  await page.getByRole("button", { name: "Collapse left dock" }).click();
  await expect(dock(page, "Left")).toHaveAttribute("data-collapsed", "true");
  const fx = dock(page, "Right").getByRole("tab", { name: "FX" });
  await press(page, fx, await centre(dock(page, "Left")));
  await expect(dock(page, "Left")).toHaveAttribute("data-drop", "ok");
  await page.mouse.up();
  await expect(dock(page, "Left")).toHaveAttribute("data-collapsed", "false");
  await expect(
    dock(page, "Left").getByRole("tab", { name: "FX" }),
  ).toHaveAttribute("aria-selected", "true");
});
