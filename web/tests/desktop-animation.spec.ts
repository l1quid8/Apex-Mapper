import { expect, test, type Page } from "@playwright/test";

test.beforeEach(async ({ page }) => {
  page.on("pageerror", (error) => {
    throw error;
  });
  await page.goto("/?desktop");
  await expect(page.locator("main.dtRoot")).toBeVisible();
});

const inspector = (page: Page) =>
  page.getByRole("complementary", { name: "Inspector" });
const timeline = (page: Page) => page.locator(".dtTimeline");
const editor = (page: Page) => timeline(page).locator(".dtCurveEditor");
const keyframes = (page: Page) => editor(page).locator("[data-keyframe]");

async function addClip(page: Page) {
  await page
    .getByRole("region", { name: "Timeline" })
    .getByRole("button", { name: /Add Scene 1/ })
    .click();
  await expect(page.locator(".dtClip")).toHaveCount(1);
  // Select the clip so lanes attach to it.
  await page.locator(".dtClip").first().click();
}

async function openTune(page: Page) {
  await inspector(page).getByRole("tab", { name: "Tune" }).click();
  await expect(inspector(page).locator(".tuner")).toBeVisible();
}

const tuneOpacityAnimate = (page: Page) =>
  inspector(page)
    .locator(".tuner .dtAnimate")
    .and(page.getByRole("button", { name: /Animate .*opacity/i }));

async function addFX(page: Page) {
  await inspector(page).getByRole("tab", { name: "FX" }).click();
  await inspector(page).getByTitle("Add pre-crop effect").click();
  await inspector(page).locator(".effects .palette button").first().click();
  await expect(inspector(page).locator(".effects .params")).toBeVisible();
}

const fxAnimate = (page: Page) =>
  inspector(page).locator(".effects .params .dtAnimate").first();

// The diamond keys the playhead without opening anything; the curve editor
// opens from the selected clip's Curves button.
async function openCurve(page: Page, name: RegExp) {
  await timeline(page)
    .locator(".clipActions")
    .getByRole("button", { name: "Curves", exact: true })
    .click();
  await expect(editor(page)).toBeVisible();
  await editor(page).getByRole("button", { name }).click();
}

// Reads the persisted project from the recovery snapshot (debounced flush).
async function savedClip(page: Page) {
  return page.evaluate(() => {
    const key = Object.keys(localStorage).find((k) =>
      k.endsWith(".mapping.v1"),
    );
    if (!key) return null;
    const doc = JSON.parse(localStorage.getItem(key)!);
    return doc?.play?.show?.clips?.[0] ?? null;
  });
}
async function opacityKeys(page: Page) {
  const clip = await savedClip(page);
  const lane = clip?.apexParamLanes?.find(
    (l: { param: string }) => l.param === "opacity",
  );
  return (lane?.keyframes ?? []) as { time: number; value: number }[];
}

async function dragKeyframe(page: Page, index: number, dy: number) {
  const box = (await keyframes(page).nth(index).boundingBox())!;
  const x = box.x + box.width / 2,
    y = box.y + box.height / 2;
  await page.mouse.move(x, y);
  await page.mouse.down();
  await page.mouse.move(x, y + dy / 2, { steps: 4 });
  await page.mouse.move(x, y + dy, { steps: 4 });
  await page.mouse.up();
}

test("Tune animate button creates an opacity lane with two keyframes", async ({
  page,
}) => {
  await addClip(page);
  await openTune(page);
  const btn = tuneOpacityAnimate(page);
  await expect(btn).toHaveAttribute("aria-pressed", "false");
  await expect(btn).toHaveAttribute("data-animated", "false");
  await btn.click();
  // The playhead sits on the first keyframe, so the diamond reads as keyed.
  await expect(btn).toHaveAttribute("aria-pressed", "true");
  await expect(btn).toHaveAttribute("data-animated", "true");
  await expect(editor(page)).toHaveCount(0);
  await expect.poll(async () => (await opacityKeys(page)).length).toBe(2);
  await openCurve(page, /^opacity$/i);
  await expect(keyframes(page)).toHaveCount(2);
});

test("FX dial animate button creates an effect lane with two keyframes", async ({
  page,
}) => {
  await addClip(page);
  await addFX(page);
  const btn = fxAnimate(page);
  await expect(btn).toHaveAttribute("aria-label", /^Animate /);
  await expect(btn).toHaveAttribute("aria-pressed", "false");
  await btn.click();
  await expect(btn).toHaveAttribute("aria-pressed", "true");
  await expect(editor(page)).toHaveCount(0);
  await expect
    .poll(async () => (await savedClip(page))?.apexFXLanes?.length ?? 0)
    .toBe(1);
  const fx = (await savedClip(page)).apexFXLanes[0];
  expect(fx.keyframes).toHaveLength(2);
});

test("dragging a keyframe vertically changes its value and Undo restores it", async ({
  page,
}) => {
  await addClip(page);
  await openTune(page);
  await tuneOpacityAnimate(page).click();
  await openCurve(page, /^opacity$/i);
  await expect(keyframes(page)).toHaveCount(2);
  await expect.poll(async () => (await opacityKeys(page)).length).toBe(2);
  const before = (await opacityKeys(page))[1].value;
  await dragKeyframe(page, 1, 40);
  await expect
    .poll(async () => (await opacityKeys(page))[1]?.value)
    .not.toBe(before);
  // Screen y grows downward, so dragging down lowers the value.
  expect((await opacityKeys(page))[1].value).toBeLessThan(before);
  await page.getByRole("button", { name: "Undo", exact: true }).click();
  await expect
    .poll(async () => (await opacityKeys(page))[1]?.value)
    .toBeCloseTo(before, 5);
});

test("double-click adds a keyframe and Delete/Backspace removes the focused one", async ({
  page,
}) => {
  await addClip(page);
  await openTune(page);
  await tuneOpacityAnimate(page).click();
  await openCurve(page, /^opacity$/i);
  await expect(keyframes(page)).toHaveCount(2);
  const box = (await editor(page).locator("svg").boundingBox())!;
  await page.mouse.dblclick(box.x + box.width / 2, box.y + box.height / 2);
  await expect(keyframes(page)).toHaveCount(3);
  const mid = keyframes(page).nth(1);
  await mid.focus();
  await expect(mid).toBeFocused();
  await page.keyboard.press("Delete");
  await expect(keyframes(page)).toHaveCount(2);
  await page.mouse.dblclick(box.x + box.width / 2, box.y + box.height / 2);
  await expect(keyframes(page)).toHaveCount(3);
  await keyframes(page).nth(1).focus();
  await page.keyboard.press("Backspace");
  await expect(keyframes(page)).toHaveCount(2);
});

test("scrubbing the playhead changes the animated control's value", async ({
  page,
}) => {
  await addClip(page);
  await inspector(page).getByRole("tab", { name: "Mixer" }).click();
  const btn = inspector(page)
    .locator(".dtMixer .dtAnimate")
    .and(page.getByRole("button", { name: /Animate .*opacity/i }));
  await btn.click();
  await openCurve(page, /^opacity$/i);
  await expect(keyframes(page)).toHaveCount(2);
  // Make the lane non-flat: pull the last keyframe down.
  await dragKeyframe(page, 1, 50);
  const slider = inspector(page).locator(".dtMixer input[type=range]");
  const box = (await page.locator(".dtTimeline .dtRuler").boundingBox())!;
  const at = async (f: number) => {
    await page.mouse.click(box.x + box.width * f, box.y + box.height / 2);
    return Number(await slider.inputValue());
  };
  const early = await at(0.05);
  await expect.poll(async () => await at(0.95)).not.toBeCloseTo(early, 2);
});

test("clicking animate again on an end keyframe keeps the lane", async ({
  page,
}) => {
  await addClip(page);
  await openTune(page);
  const btn = tuneOpacityAnimate(page);
  await btn.click();
  await expect(btn).toHaveAttribute("aria-pressed", "true");
  await expect.poll(async () => (await opacityKeys(page)).length).toBe(2);
  // The first and last keyframes cannot be removed.
  await btn.click();
  await expect(btn).toHaveAttribute("aria-pressed", "true");
  await expect(btn).toHaveAttribute("data-animated", "true");
  expect(await opacityKeys(page)).toHaveLength(2);
  await expect(editor(page)).toHaveCount(0);
});

test("animation persists across reload", async ({ page }) => {
  await addClip(page);
  await openTune(page);
  await tuneOpacityAnimate(page).click();
  await openCurve(page, /^opacity$/i);
  await expect(keyframes(page)).toHaveCount(2);
  await dragKeyframe(page, 1, 40);
  await expect.poll(async () => (await opacityKeys(page)).length).toBe(2);
  await expect
    .poll(async () => (await opacityKeys(page))[1]?.value)
    .toBeLessThan(1);
  const saved = await opacityKeys(page);
  await page.reload();
  await expect(page.locator("main.dtRoot")).toBeVisible();
  await expect(page.locator(".dtClip")).toHaveCount(1);
  expect(await opacityKeys(page)).toEqual(saved);
  await page.locator(".dtClip").first().click();
  await openTune(page);
  await expect(tuneOpacityAnimate(page)).toHaveAttribute(
    "aria-pressed",
    "true",
  );
  await openCurve(page, /^opacity$/i);
  await expect(keyframes(page)).toHaveCount(2);
});

test("animating targets the playhead occurrence of a repeated scene", async ({
  page,
}) => {
  await addClip(page);
  await timeline(page)
    .getByRole("button", { name: /Add Scene 1/ })
    .click();
  await expect(timeline(page).locator(".dtClip")).toHaveCount(2);
  await openTune(page);
  await timeline(page)
    .locator(".dtClip")
    .last()
    .locator("button")
    .first()
    .click();
  await tuneOpacityAnimate(page).click();
  await expect
    .poll(async () =>
      page.evaluate(() => {
        const key = Object.keys(localStorage).find((k) =>
          k.endsWith(".mapping.v1"),
        );
        const doc = key ? JSON.parse(localStorage.getItem(key)!) : null;
        if (!doc) return null;
        return doc.play.show.clips.map(
          (c: { apexParamLanes: unknown[] }) => c.apexParamLanes.length,
        );
      }),
    )
    .toEqual([0, 1]);
  await timeline(page)
    .locator(".dtClip")
    .first()
    .locator("button")
    .first()
    .click();
  await expect(tuneOpacityAnimate(page)).toHaveAttribute(
    "aria-pressed",
    "false",
  );
  await expect(tuneOpacityAnimate(page)).toHaveAttribute(
    "data-animated",
    "false",
  );
  await timeline(page)
    .locator(".dtClip")
    .last()
    .locator("button")
    .first()
    .click();
  await expect(tuneOpacityAnimate(page)).toHaveAttribute(
    "aria-pressed",
    "true",
  );
});
