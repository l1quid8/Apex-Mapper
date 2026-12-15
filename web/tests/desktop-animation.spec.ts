import { expect, test, type Page } from "@playwright/test";

// Animation in the dockable workspace: the diamond beside a slider keys the
// playhead, and every animated parameter is a row under its clip on the
// timeline's one time axis.
test.beforeEach(async ({ page }) => {
  page.on("pageerror", (error) => {
    throw error;
  });
  await page.goto("/?desktop");
  await expect(page.locator("main.dtRoot")).toBeVisible();
});

const inspector = (page: Page) => page.locator('[data-dock="right"]');
const timeline = (page: Page) => page.getByRole("region", { name: "Timeline" });
const clips = (page: Page) => timeline(page).locator(".dkClip");
const rows = (page: Page) => timeline(page).locator(".dkLaneRow");
const keys = (page: Page) => rows(page).first().locator(".dkLaneKey");
const header = (page: Page, name: string) =>
  timeline(page).getByRole("group", { name, exact: true });
const mixerDiamond = (page: Page) =>
  inspector(page)
    .locator(".dtMixer .dtAnimate")
    .and(page.getByRole("button", { name: /Animate .*opacity/i }));
const mixerSlider = (page: Page) =>
  inspector(page).locator(".dtMixerParam input[type=range]");

/** Clips are 3 s (1800 ticks) each. */
const CLIP = 1800;

async function addClip(page: Page, count = 1) {
  for (let i = 0; i < count; i++)
    await timeline(page)
      .getByRole("button", { name: /Add Scene 1/ })
      .click();
  await expect(clips(page)).toHaveCount(count);
}

/** Moves the playhead with the ruler, the timeline's only scrubber. */
async function seek(page: Page, ticks: number) {
  const ruler = (await timeline(page).locator(".dkRuler").boundingBox())!;
  const clip = (await clips(page).first().boundingBox())!;
  await page.mouse.click(
    ruler.x + (ticks * clip.width) / CLIP,
    ruler.y + ruler.height / 2,
  );
}

async function openTune(page: Page) {
  await inspector(page).getByRole("tab", { name: "Tune" }).click();
  await expect(inspector(page).locator(".tuner")).toBeVisible();
}
const tuneOpacityAnimate = (page: Page) =>
  inspector(page)
    .locator(".tuner .dtAnimate")
    .and(page.getByRole("button", { name: /Animate .*opacity/i }));

type SavedLane = {
  param?: string;
  keyframes: { time: number; value: number }[];
};
type SavedClip = { apexParamLanes: SavedLane[]; apexFXLanes?: SavedLane[] };

// Reads the persisted project from the recovery snapshot (debounced flush).
async function savedClips(page: Page): Promise<SavedClip[]> {
  return page.evaluate(() => {
    const key = Object.keys(localStorage).find((k) =>
      k.endsWith(".mapping.v1"),
    );
    const doc = key ? JSON.parse(localStorage.getItem(key)!) : null;
    return doc?.play?.show?.clips ?? [];
  });
}
async function opacityKeys(page: Page, clip = 0) {
  const lane = (await savedClips(page))[clip]?.apexParamLanes.find(
    (l) => l.param === "opacity",
  );
  return lane?.keyframes ?? [];
}

test("the Tune diamond adds an Opacity row under the clip without moving anything", async ({
  page,
}) => {
  await addClip(page);
  await openTune(page);
  const height = (await timeline(page).boundingBox())!.height;
  const btn = tuneOpacityAnimate(page);
  await expect(btn).toHaveAttribute("aria-pressed", "false");
  await expect(btn).toHaveAttribute("data-animated", "false");
  await btn.click();
  // The playhead sits on the first keyframe, so the diamond reads as keyed.
  await expect(btn).toHaveAttribute("aria-pressed", "true");
  await expect(btn).toHaveAttribute("data-animated", "true");
  await expect.poll(async () => (await opacityKeys(page)).length).toBe(2);
  await expect(header(page, "Opacity")).toBeVisible();
  await expect(keys(page)).toHaveCount(2);
  // Tune is still open, the workspace did not change, the timeline kept its
  // height.
  await expect(inspector(page).locator(".tuner")).toBeVisible();
  await expect(page.locator("main.dtRoot")).toHaveAttribute(
    "data-mode",
    "deck",
  );
  expect((await timeline(page).boundingBox())!.height).toBe(height);
});

test("an FX dial diamond adds an effect row", async ({ page }) => {
  await addClip(page);
  await inspector(page).getByRole("tab", { name: "FX" }).click();
  await inspector(page).getByTitle("Add pre-crop effect").click();
  await inspector(page).locator(".effects .palette button").first().click();
  const btn = inspector(page).locator(".effects .params .dtAnimate").first();
  await expect(btn).toHaveAttribute("aria-label", /^Animate /);
  await expect(btn).toHaveAttribute("aria-pressed", "false");
  await btn.click();
  await expect(btn).toHaveAttribute("aria-pressed", "true");
  await expect
    .poll(async () => (await savedClips(page))[0]?.apexFXLanes?.length ?? 0)
    .toBe(1);
  expect((await savedClips(page))[0].apexFXLanes![0].keyframes).toHaveLength(2);
  await expect(rows(page)).toHaveCount(1);
});

test("a lane row and its curve share the clip's place on the time axis", async ({
  page,
}) => {
  await addClip(page, 2);
  // Key the middle of the second clip.
  await seek(page, CLIP + CLIP / 2);
  await mixerDiamond(page).click();
  await expect.poll(async () => (await opacityKeys(page, 1)).length).toBe(3);
  const clip = (await clips(page).nth(1).boundingBox())!;
  const ruler = (await timeline(page).locator(".dkRulerHead").boundingBox())!;
  const aligned = async () => {
    const lane = (await rows(page)
      .first()
      .locator(".dkLaneClip")
      .boundingBox())!;
    expect(Math.abs(lane.x - clip.x)).toBeLessThanOrEqual(1);
    expect(Math.abs(lane.width - clip.width)).toBeLessThanOrEqual(1);
    const key = (await keys(page).nth(1).boundingBox())!;
    expect(
      Math.abs(key.x + key.width / 2 - (ruler.x + ruler.width / 2)),
    ).toBeLessThanOrEqual(2);
  };
  await aligned();
  await header(page, "Opacity")
    .getByRole("button", { name: /^Expand / })
    .click();
  await expect(rows(page).first()).toHaveAttribute("data-expanded", "true");
  await aligned();
});

test("dragging a keyframe changes its value in one undo step", async ({
  page,
}) => {
  await addClip(page);
  await seek(page, CLIP / 2);
  await mixerDiamond(page).click();
  await expect.poll(async () => (await opacityKeys(page)).length).toBe(3);
  await header(page, "Opacity")
    .getByRole("button", { name: /^Expand / })
    .click();
  const key = keys(page).nth(1);
  await key.scrollIntoViewIfNeeded();
  const box = (await key.boundingBox())!;
  const x = box.x + box.width / 2,
    y = box.y + box.height / 2;
  await page.mouse.move(x, y);
  await page.mouse.down();
  await page.mouse.move(x, y + 20, { steps: 4 });
  await page.mouse.move(x, y + 40, { steps: 4 });
  await page.mouse.up();
  await expect
    .poll(async () => (await opacityKeys(page))[1]?.value)
    .toBeLessThan(0.9);
  // The slider beside the diamond shows the curve under the playhead.
  expect(Number(await mixerSlider(page).inputValue())).toBeLessThan(0.9);
  await page.getByRole("button", { name: "Undo", exact: true }).click();
  await expect.poll(async () => (await opacityKeys(page))[1]?.value).toBe(1);
  expect(await opacityKeys(page)).toHaveLength(3);
});

test("double-click adds a keyframe and Delete removes the focused one", async ({
  page,
}) => {
  await addClip(page);
  await mixerDiamond(page).click();
  await expect(keys(page)).toHaveCount(2);
  const lane = (await rows(page).first().locator(".dkLaneClip").boundingBox())!;
  await page.mouse.dblclick(lane.x + lane.width / 3, lane.y + lane.height / 2);
  await expect(keys(page)).toHaveCount(3);
  await expect.poll(async () => (await opacityKeys(page)).length).toBe(3);
  await keys(page).nth(1).focus();
  await page.keyboard.press("Delete");
  await expect(keys(page)).toHaveCount(2);
  // The first and last keyframes stay.
  await keys(page).first().focus();
  await page.keyboard.press("Backspace");
  await expect(keys(page)).toHaveCount(2);
  await expect(clips(page)).toHaveCount(1);
});

test("an animated slider writes a key at the playhead and follows the curve", async ({
  page,
}) => {
  await addClip(page);
  await mixerDiamond(page).click();
  await expect(keys(page)).toHaveCount(2);
  await seek(page, CLIP / 2);
  await mixerSlider(page).fill("0.4");
  await expect.poll(async () => (await opacityKeys(page)).length).toBe(3);
  await expect(mixerDiamond(page)).toHaveAttribute("aria-pressed", "true");
  await seek(page, 0);
  await expect(mixerSlider(page)).toHaveValue("1");
  await expect(header(page, "Opacity").locator("output")).toHaveText("100%");
  await seek(page, CLIP / 2);
  await expect(mixerSlider(page)).toHaveValue("0.4");
  await expect(header(page, "Opacity").locator("output")).toHaveText("40%");
});

test("the lane header keys, steps between keyframes and removes the animation", async ({
  page,
}) => {
  await addClip(page);
  await mixerDiamond(page).click();
  const head = header(page, "Opacity");
  const toggle = head.getByRole("button", {
    name: "Opacity keyframe at playhead",
  });
  await expect(toggle).toHaveAttribute("aria-pressed", "true");
  await seek(page, CLIP / 2);
  await expect(toggle).toHaveAttribute("aria-pressed", "false");
  await toggle.click();
  await expect(keys(page)).toHaveCount(3);
  await expect(toggle).toHaveAttribute("aria-pressed", "true");
  // K, J and L act on the selected lane.
  await head.getByRole("button", { name: "Opacity", exact: true }).click();
  await page.locator(".dtStatus").click();
  await page.keyboard.press("k");
  await expect(keys(page)).toHaveCount(2);
  await page.keyboard.press("l");
  await expect(page.getByRole("timer", { name: "Playhead" })).toContainText(
    /^0:03\.00|^00:03/,
  );
  await page.keyboard.press("j");
  await expect(page.getByRole("slider", { name: "Playhead" })).toHaveAttribute(
    "aria-valuenow",
    "0",
  );
  await head.getByRole("button", { name: "Remove Opacity animation" }).click();
  await expect(rows(page)).toHaveCount(0);
  await expect.poll(async () => (await opacityKeys(page)).length).toBe(0);
  await page.getByRole("button", { name: "Undo", exact: true }).click();
  await expect(rows(page)).toHaveCount(1);
});

test("clicking the diamond again on an end keyframe keeps the lane", async ({
  page,
}) => {
  await addClip(page);
  await openTune(page);
  const btn = tuneOpacityAnimate(page);
  await btn.click();
  await expect(btn).toHaveAttribute("aria-pressed", "true");
  await expect.poll(async () => (await opacityKeys(page)).length).toBe(2);
  await btn.click();
  await expect(btn).toHaveAttribute("aria-pressed", "true");
  await expect(btn).toHaveAttribute("data-animated", "true");
  expect(await opacityKeys(page)).toHaveLength(2);
});

test("the first diamond on an empty timeline makes a clip and keys it live", async ({
  page,
}) => {
  await expect(clips(page)).toHaveCount(0);
  await mixerDiamond(page).click();
  await expect(clips(page)).toHaveCount(1);
  await expect(keys(page)).toHaveCount(2);
  // The new clip is under the playhead, so the slider already keys the curve.
  await mixerSlider(page).fill("0.5");
  await expect.poll(async () => (await opacityKeys(page))[0]?.value).toBe(0.5);
});

test("animation persists across reload", async ({ page }) => {
  await addClip(page);
  await mixerDiamond(page).click();
  await seek(page, CLIP / 2);
  await mixerSlider(page).fill("0.25");
  await expect.poll(async () => (await opacityKeys(page)).length).toBe(3);
  const saved = await opacityKeys(page);
  await page.reload();
  await expect(page.locator("main.dtRoot")).toBeVisible();
  await expect(clips(page)).toHaveCount(1);
  expect(await opacityKeys(page)).toEqual(saved);
  await expect(keys(page)).toHaveCount(3);
});

test("animating targets the playhead occurrence of a repeated scene", async ({
  page,
}) => {
  await addClip(page, 2);
  await openTune(page);
  await seek(page, CLIP + 300);
  await tuneOpacityAnimate(page).click();
  await expect
    .poll(async () =>
      (await savedClips(page)).map((c) => c.apexParamLanes.length),
    )
    .toEqual([0, 1]);
  await seek(page, 300);
  await expect(tuneOpacityAnimate(page)).toHaveAttribute(
    "data-animated",
    "false",
  );
  await seek(page, CLIP + 300);
  await expect(tuneOpacityAnimate(page)).toHaveAttribute(
    "aria-pressed",
    "true",
  );
});
