import { expect, test, type Page } from "@playwright/test";

// Animate from the slider: the diamond keys the playhead and an animated
// slider writes keyframes, all without leaving the workspace. These tests
// assert on the saved document and slider values, not on which workspace is
// active, so they hold whether or not Inspector tabs switch workspaces.

type Key = { id: string; time: number; value: number };
type Lane = {
  slotID: string;
  param?: string;
  effect?: string;
  key?: string;
  keyframes: Key[];
};
type Doc = {
  play: {
    slots: { slotID: string; opacity: number }[];
    activeSlotIndex: number;
    show: {
      activeSceneID: string;
      scenes: {
        id: string;
        name: string;
        slots: { slotID: string; opacity: number }[];
      }[];
      clips: {
        sceneID: string;
        durationTicks: number;
        apexParamLanes: Lane[];
        apexFXLanes?: Lane[];
      }[];
    };
  };
};

test.beforeEach(async ({ page }) => {
  page.on("pageerror", (error) => {
    throw error;
  });
  await page.goto("/?desktop");
  await expect(page.locator("main.dtRoot")).toBeVisible();
});

const inspector = (page: Page) => page.locator('[data-dock="right"]');

async function saved(page: Page): Promise<Doc | null> {
  return page.evaluate(() => {
    const key = Object.keys(localStorage).find((k) =>
      k.endsWith(".mapping.v1"),
    );
    return key ? JSON.parse(localStorage.getItem(key)!) : null;
  });
}
const lanes = async (page: Page) =>
  (await saved(page))?.play.show.clips.flatMap((c) => [
    ...c.apexParamLanes,
    ...(c.apexFXLanes ?? []),
  ]) ?? [];
const opacityLane = async (page: Page) =>
  (await lanes(page)).find((l) => l.param === "opacity");

/** Adds one 3 s clip of the active scene, then optionally rewrites the saved project and reloads. */
async function seed(page: Page, change?: (doc: Doc) => void) {
  await page
    .getByRole("region", { name: "Timeline" })
    .getByRole("button", { name: /Add Scene 1/ })
    .click();
  await expect
    .poll(async () => (await saved(page))?.play.show.clips.length)
    .toBe(1);
  if (!change) return;
  const doc = (await saved(page))!;
  change(doc);
  // The app saves on pagehide, so write the project before it boots again.
  await page.addInitScript((text) => {
    if (sessionStorage.getItem("seeded")) return;
    sessionStorage.setItem("seeded", "1");
    const key = Object.keys(localStorage).find((k) =>
      k.endsWith(".mapping.v1"),
    )!;
    localStorage.setItem(key, text);
  }, JSON.stringify(doc));
  await page.reload();
  await expect(page.locator("main.dtRoot")).toBeVisible();
}

/** Moves the playhead to a fraction of the whole timeline with the ruler. */
async function seek(page: Page, fraction: number) {
  const box = (await page.locator(".dkRuler").boundingBox())!;
  // The ruler runs 240px past the end of the show.
  await page.mouse.click(
    box.x + (box.width - 240) * fraction,
    box.y + box.height / 2,
  );
}

async function openTuneMixer(page: Page) {
  await inspector(page).getByRole("tab", { name: "Tune" }).click();
  await expect(page.locator(".tuner")).toBeVisible();
  await page.locator(".tuner").getByTitle("Precision mixer").click();
}
const tuneSlider = (page: Page, k: string) =>
  page.locator(".tuner .mixer").getByLabel(k, { exact: true });
const tuneDiamond = (page: Page, k: string) =>
  page.locator(".tuner .mixer").getByRole("button", {
    name: "Animate " + k[0].toUpperCase() + k.slice(1),
    exact: true,
  });

test("the diamond adds and removes a keyframe at the playhead without changing workspace or timeline", async ({
  page,
}) => {
  await seed(page);
  await openTuneMixer(page);
  await seek(page, 0.5);
  const workspace = await page
    .getByRole("tablist", { name: "Workspace" })
    .getByRole("tab", { selected: true })
    .textContent();
  const height = (await page.locator(".dkTimeline").boundingBox())!.height;
  const diamond = tuneDiamond(page, "opacity");
  await expect(diamond).toHaveAttribute("aria-pressed", "false");
  await expect(diamond).toHaveAttribute("data-animated", "false");

  await diamond.click();
  await expect(diamond).toHaveAttribute("aria-pressed", "true");
  await expect(diamond).toHaveAttribute("data-animated", "true");
  await expect
    .poll(async () => (await opacityLane(page))?.keyframes.length)
    .toBe(3);
  const keys = (await opacityLane(page))!.keyframes;
  expect(keys[0].time).toBe(0);
  expect(keys[1].time).toBeCloseTo(0.5, 1);
  expect(keys[2].time).toBe(1);
  expect(new Set(keys.map((k) => k.value)).size).toBe(1);

  // Nothing else moved: same workspace, same timeline height. The parameter
  // shows up as a row under its clip on the shared time axis.
  await expect(
    page
      .getByRole("tablist", { name: "Workspace" })
      .getByRole("tab", { selected: true }),
  ).toHaveText(workspace!);
  await expect(
    page.getByRole("group", { name: "Opacity", exact: true }),
  ).toBeVisible();
  await expect(page.locator(".dkLaneRow .dkLaneKey")).toHaveCount(3);
  expect((await page.locator(".dkTimeline").boundingBox())!.height).toBe(
    height,
  );
  await expect(page.locator(".tuner")).toBeVisible();

  await diamond.click();
  await expect(diamond).toHaveAttribute("aria-pressed", "false");
  await expect(diamond).toHaveAttribute("data-animated", "true");
  await expect
    .poll(async () => (await opacityLane(page))?.keyframes.length)
    .toBe(2);

  // Undo restores the removed key.
  await page.getByRole("button", { name: "Undo", exact: true }).click();
  await expect
    .poll(async () => (await opacityLane(page))?.keyframes.length)
    .toBe(3);
});

test("moving an animated slider writes a key at the playhead and the slider follows the curve", async ({
  page,
}) => {
  await seed(page);
  await openTuneMixer(page);
  await seek(page, 0);
  await tuneDiamond(page, "opacity").click();
  await expect
    .poll(async () => (await opacityLane(page))?.keyframes.length)
    .toBe(2);
  const base = (await saved(page))!.play.slots[0].opacity;

  await seek(page, 0.5);
  await tuneSlider(page, "opacity").fill("0.2");
  await expect
    .poll(async () => (await opacityLane(page))?.keyframes.length)
    .toBe(3);
  const keys = (await opacityLane(page))!.keyframes;
  expect(keys.map((k) => k.value)).toEqual([base, 0.2, base]);
  expect(keys[1].time).toBeCloseTo(0.5, 1);
  // The base value is untouched; the curve carries the change.
  expect((await saved(page))!.play.slots[0].opacity).toBe(base);
  await expect(tuneDiamond(page, "opacity")).toHaveAttribute(
    "aria-pressed",
    "true",
  );

  const read = async () =>
    Number(await tuneSlider(page, "opacity").inputValue());
  expect(await read()).toBeCloseTo(0.2, 2);
  await seek(page, 0.25);
  await expect.poll(read).toBeCloseTo((base + 0.2) / 2, 1);
  await expect(tuneDiamond(page, "opacity")).toHaveAttribute(
    "aria-pressed",
    "false",
  );
  await seek(page, 0.98);
  await expect.poll(read).toBeGreaterThan(0.9 * base);
});

test("a slider moved while the playhead is outside any clip of the scene changes the base value only", async ({
  page,
}) => {
  await seed(page, (doc) => {
    const show = doc.play.show;
    const scene = show.scenes.find((s) => s.id === show.activeSceneID)!;
    const other = structuredClone(scene);
    other.id = "other-scene";
    other.name = "Other";
    other.slots.forEach((s, i) => (s.slotID = "other-slot-" + i));
    show.scenes.push(other);
    const slotID = doc.play.slots[doc.play.activeSlotIndex].slotID;
    show.clips[0].apexParamLanes = [
      {
        slotID,
        param: "opacity",
        id: "lane",
        keyframes: [
          { id: "a", time: 0, value: 1 },
          { id: "b", time: 1, value: 1 },
        ],
      } as Lane,
    ];
    show.clips.push({
      ...structuredClone(show.clips[0]),
      sceneID: other.id,
      apexParamLanes: [],
      id: "other-clip",
    } as Doc["play"]["show"]["clips"][number]);
  });
  // The Mixer is the right dock's tab at launch.
  const slider = inspector(page).locator(".dtMixerParam input[type=range]");
  // Seeking recalls the scene under the playhead, so the edit lands there.
  await seek(page, 0.75);
  await slider.fill("0.3");
  await expect
    .poll(async () => (await saved(page))?.play.slots[0].opacity)
    .toBe(0.3);
  const doc = (await saved(page))!;
  expect(doc.play.show.activeSceneID).toBe("other-scene");
  const lane = doc.play.show.clips[0].apexParamLanes[0];
  expect(lane.keyframes.map((k) => [k.time, k.value])).toEqual([
    [0, 1],
    [1, 1],
  ]);
  const scene = doc.play.show.scenes.find(
    (s) => s.id === doc.play.show.activeSceneID,
  )!;
  expect(scene.slots[0].opacity).toBe(0.3);
  await expect(slider).toHaveValue("0.3");

  // Over the scene's own clip the slider shows the curve and keys it instead.
  await seek(page, 0.25);
  await expect(slider).toHaveValue("1");
  await slider.fill("0.6");
  await expect
    .poll(
      async () =>
        (await saved(page))?.play.show.clips[0].apexParamLanes[0].keyframes
          .length,
    )
    .toBe(3);
  // Keying leaves both scenes' base values alone.
  const after = (await saved(page))!;
  expect(after.play.slots[0].opacity).toBe(1);
  expect(
    after.play.show.scenes.find((s) => s.id === "other-scene")!.slots[0]
      .opacity,
  ).toBe(0.3);
});

test("an FX dial keys its effect lane and shows the curve in its own units", async ({
  page,
}) => {
  await seed(page);
  await inspector(page).getByRole("tab", { name: "FX" }).click();
  await inspector(page).getByTitle("Add post-crop effect").click();
  await inspector(page)
    .locator(".palette")
    .getByRole("button", { name: "Kaleidoscope", exact: true })
    .click();
  const row = inspector(page)
    .locator(".params .dtFxDial")
    .filter({
      has: page.getByRole("button", { name: "Animate Kaleidoscope Slices" }),
    });
  const slider = row.locator("input[type=range]");
  const diamond = row.getByRole("button", {
    name: "Animate Kaleidoscope Slices",
  });
  await seek(page, 0.5);
  await diamond.click();
  await expect(diamond).toHaveAttribute("aria-pressed", "true");
  const fx = async () =>
    (await lanes(page)).find((l) => l.effect === "fx_kaleido");
  await expect.poll(async () => (await fx())?.keyframes.length).toBe(3);
  expect((await fx())!.key).toBe("slices");

  await slider.fill("33");
  await expect
    .poll(async () => (await fx())?.keyframes[1].value)
    .toBeCloseTo(0.5, 5);
  await expect(slider).toHaveValue("33");
  await expect(row.locator("code")).toHaveText("33");
  // The effect's own parameter keeps its base value.
  const doc = (await saved(page))!;
  const slot = doc.play.slots[doc.play.activeSlotIndex] as unknown as {
    fxStack: { kind: string; params: Record<string, number> }[];
  };
  expect(slot.fxStack.find((x) => x.kind === "fx_kaleido")!.params.slices).toBe(
    6,
  );
  await seek(page, 0);
  await expect(slider).toHaveValue("6");
});
