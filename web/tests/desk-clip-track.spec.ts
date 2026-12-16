import { expect, test, type Page } from "@playwright/test";

// Lab: three clips (Scene 1 3 s, Scene 2 2 s, Scene 3 4 s) at 100 px/s, the
// playhead at 2100 ticks (3.5 s), active scene Scene 2.
const clip = (page: Page, n: number) =>
  page.getByRole("button", { name: new RegExp(", clip " + n + " of \\d+$") });
const order = (page: Page) => page.getByLabel("Clip order");
const undoSteps = (page: Page) => page.getByLabel("Undo steps");

async function open(page: Page) {
  page.on("pageerror", (error) => {
    throw error;
  });
  await page.goto("/?desktop&lab=clip-track");
  await expect(clip(page, 3)).toBeVisible();
}
async function box(page: Page, selector: string) {
  const b = await page.locator(selector).boundingBox();
  if (!b) throw new Error("no box for " + selector);
  return b;
}

test("one button per clip on the shared axis with scene name, duration and colour", async ({
  page,
}) => {
  await open(page);
  await expect(clip(page, 1)).toHaveAccessibleName(
    "Scene 1, 3.00s, clip 1 of 3",
  );
  await expect(clip(page, 2)).toContainText("Scene 2");
  await expect(clip(page, 2)).toContainText("2.00s");
  const a = (await clip(page, 1).boundingBox())!;
  const b = (await clip(page, 2).boundingBox())!;
  const c = (await clip(page, 3).boundingBox())!;
  expect(Math.round(b.x - a.x)).toBe(300);
  expect(Math.round(c.x - b.x)).toBe(200);
  const track = await box(page, ".dkClipTrack");
  expect(Math.round(track.height)).toBe(44);
  const colour = await page
    .locator(".dkClip")
    .nth(1)
    .evaluate((el) => getComputedStyle(el).getPropertyValue("--dk-scene"));
  expect(colour.trim().toLowerCase()).toBe("#34d399");
});

test("click selects without moving the playhead; empty track clears", async ({
  page,
}) => {
  await open(page);
  await clip(page, 3).click();
  await expect(page.getByLabel("Selected clip")).toHaveText("Scene 3 #3");
  await expect(clip(page, 3)).toHaveAttribute("aria-pressed", "true");
  await expect(page.getByLabel("Playhead ticks")).toHaveText("2100");
  const track = await box(page, ".dkClipTrack");
  // Past the last clip (9 s) and the add button.
  await page.mouse.click(track.x + track.width - 4, track.y + 20);
  await expect(page.getByLabel("Selected clip")).toHaveText("none");
  // A small wobble is still a click, not a reorder.
  const a = (await clip(page, 1).boundingBox())!;
  await page.mouse.move(a.x + 40, a.y + 20);
  await page.mouse.down();
  await page.mouse.move(a.x + 43, a.y + 20);
  await page.mouse.up();
  await expect(page.getByLabel("Selected clip")).toHaveText("Scene 1 #1");
  await expect(order(page)).toHaveText(
    "Scene 1:1800:0 | Scene 2:1200:0 | Scene 3:2400:0",
  );
});

test("dragging the body reorders with live feedback and one undo step", async ({
  page,
}) => {
  await open(page);
  const a = (await clip(page, 1).boundingBox())!;
  await page.mouse.move(a.x + 150, a.y + 20);
  await page.mouse.down();
  // Centre of clip 1 (150 px) past the centre of Scene 2 (400 px) but not Scene 3 (700 px).
  for (const x of [160, 200, 300, 420])
    await page.mouse.move(a.x + x, a.y + 20);
  await expect(page.locator(".dkClipMarker")).toBeVisible();
  // Scene 2 has slid left into the first slot.
  await expect
    .poll(async () => {
      const slid = (await page.locator(".dkClip").nth(1).boundingBox())!;
      return Math.round(slid.x - a.x);
    })
    .toBe(0);
  await expect(order(page)).toHaveText(
    "Scene 1:1800:0 | Scene 2:1200:0 | Scene 3:2400:0",
  );
  await page.mouse.up();
  await expect(page.locator(".dkClipMarker")).toHaveCount(0);
  await expect(order(page)).toHaveText(
    "Scene 2:1200:0 | Scene 1:1800:0 | Scene 3:2400:0",
  );
  await expect(undoSteps(page)).toHaveText("1");
  await expect(page.getByLabel("Playhead ticks")).toHaveText("2100");
  // Escape cancels a drag in progress.
  const s3 = (await clip(page, 3).boundingBox())!;
  await page.mouse.move(s3.x + 50, s3.y + 20);
  await page.mouse.down();
  await page.mouse.move(s3.x - 300, s3.y + 20);
  await page.mouse.move(s3.x - 600, s3.y + 20);
  await page.keyboard.press("Escape");
  await page.mouse.up();
  await expect(order(page)).toHaveText(
    "Scene 2:1200:0 | Scene 1:1800:0 | Scene 3:2400:0",
  );
  await expect(undoSteps(page)).toHaveText("1");
});

test("end handle trims, snaps to the playhead and whole seconds, Alt disables", async ({
  page,
}) => {
  await open(page);
  const end = await box(page, ".dkClip >> nth=0 >> [data-trim=end]");
  await expect(page.locator(".dkClip >> nth=0 >> [data-trim=end]")).toHaveCSS(
    "cursor",
    "ew-resize",
  );
  expect(Math.round(end.width)).toBe(8);
  const x = end.x + end.width / 2,
    y = end.y + end.height / 2;
  // Clip 1 ends at 300 px; the playhead is at 350 px. 346 px snaps to it.
  await page.mouse.move(x, y);
  await page.mouse.down();
  await page.mouse.move(x + 20, y);
  await page.mouse.move(x + 46, y);
  await page.mouse.up();
  await expect(order(page)).toContainText("Scene 1:2100:0 |");
  await expect(undoSteps(page)).toHaveText("1");
  // Near 4 s (400 px) snaps to the whole second.
  await page.mouse.move(x + 50, y);
  await page.mouse.down();
  await page.mouse.move(x + 96, y);
  await page.mouse.up();
  await expect(order(page)).toContainText("Scene 1:2400:0 |");
  await expect(undoSteps(page)).toHaveText("2");
  // Alt: no snapping. 400 px -> 397 px is 2382 ticks.
  await page.keyboard.down("Alt");
  await page.mouse.move(x + 100, y);
  await page.mouse.down();
  await page.mouse.move(x + 97, y);
  await page.mouse.up();
  await page.keyboard.up("Alt");
  await expect(order(page)).toContainText("Scene 1:2382:0 |");
  await expect(undoSteps(page)).toHaveText("3");
  await expect(page.getByLabel("Playhead ticks")).toHaveText("2100");
});

test("Escape abandons a trim and leaves nothing to undo", async ({ page }) => {
  await open(page);
  const before = await order(page).textContent();
  const end = await box(page, ".dkClip >> nth=0 >> [data-trim=end]");
  const x = end.x + end.width / 2,
    y = end.y + end.height / 2;
  await page.mouse.move(x, y);
  await page.mouse.down();
  await page.mouse.move(x + 40, y);
  await page.mouse.move(x + 90, y);
  await expect(order(page)).not.toHaveText(before!);
  await page.keyboard.press("Escape");
  await page.mouse.up();
  await expect(order(page)).toHaveText(before!);
  await expect(undoSteps(page)).toHaveText("0");
});

test("start handle trims and moves the source start by the same amount", async ({
  page,
}) => {
  await open(page);
  const start = await box(page, ".dkClip >> nth=1 >> [data-trim=start]");
  const x = start.x + start.width / 2,
    y = start.y + start.height / 2;
  await page.keyboard.down("Alt");
  await page.mouse.move(x, y);
  await page.mouse.down();
  await page.mouse.move(x + 25, y);
  await page.mouse.move(x + 50, y);
  await page.mouse.up();
  await page.keyboard.up("Alt");
  await expect(order(page)).toHaveText(
    "Scene 1:1800:0 | Scene 2:900:300 | Scene 3:2400:0",
  );
  await expect(undoSteps(page)).toHaveText("1");
  // Dragging left past the source start stops the source at 0.
  await page.keyboard.down("Alt");
  await page.mouse.move(x, y);
  await page.mouse.down();
  await page.mouse.move(x - 80, y);
  await page.mouse.up();
  await page.keyboard.up("Alt");
  await expect(order(page)).toHaveText(
    "Scene 1:1800:0 | Scene 2:1380:0 | Scene 3:2400:0",
  );
});

test("right-click and the menu keys call onMenu", async ({ page }) => {
  await open(page);
  const b = (await clip(page, 2).boundingBox())!;
  await page.mouse.click(b.x + 30, b.y + 10, { button: "right" });
  await expect(page.getByLabel("Last menu")).toHaveText(
    "Scene 2 #2 at " + Math.round(b.x + 30) + "," + Math.round(b.y + 10),
  );
  await clip(page, 3).focus();
  await page.keyboard.press("Shift+F10");
  await expect(page.getByLabel("Last menu")).toContainText("Scene 3 #3 at ");
  await clip(page, 1).focus();
  await page.keyboard.press("ContextMenu");
  await expect(page.getByLabel("Last menu")).toContainText("Scene 1 #1 at ");
});

test("keyboard reorders and trims a focused clip", async ({ page }) => {
  await open(page);
  await clip(page, 1).focus();
  await page.keyboard.press("Alt+ArrowRight");
  await expect(order(page)).toHaveText(
    "Scene 2:1200:0 | Scene 1:1800:0 | Scene 3:2400:0",
  );
  await expect(clip(page, 2)).toBeFocused();
  await expect(clip(page, 2)).toContainText("Scene 1");
  await page.keyboard.press("Alt+ArrowLeft");
  await page.keyboard.press("Alt+ArrowLeft");
  await expect(order(page)).toHaveText(
    "Scene 1:1800:0 | Scene 2:1200:0 | Scene 3:2400:0",
  );
  await expect(clip(page, 1)).toBeFocused();
  await page.keyboard.press("Shift+ArrowLeft");
  await page.keyboard.press("Shift+ArrowLeft");
  await page.keyboard.press("Shift+ArrowRight");
  await expect(order(page)).toContainText("Scene 1:1780:0 |");
  await expect(page.getByLabel("Playhead ticks")).toHaveText("2100");
});

test("the add button appends a 3-second clip of the active scene", async ({
  page,
}) => {
  await open(page);
  const add = page.getByRole("button", { name: "+ Add Scene 2" });
  await add.click();
  await expect(order(page)).toHaveText(
    "Scene 1:1800:0 | Scene 2:1200:0 | Scene 3:2400:0 | Scene 2:1800:0",
  );
  await expect(clip(page, 4)).toBeVisible();
  const c3 = (await clip(page, 3).boundingBox())!;
  const c4 = (await clip(page, 4).boundingBox())!;
  expect(Math.round(c4.x - c3.x)).toBe(400);
  await expect(undoSteps(page)).toHaveText("1");
});
