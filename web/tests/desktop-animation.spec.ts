import { expect, test, type Page } from "@playwright/test";

// Split pieces on one shared row: the seam stays put, both halves keep their
// own curve and bends, and only the piece under the finger moves.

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
  slotID?: string;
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

// Splitting an animated clip on the timeline. The playhead is put on a key so
// the row has two non-flat segments, the second one is bent, then the playhead
// moves off the key so the cut lands inside the bent segment.
async function animatedBent(page: Page) {
  await addClip(page);
  await mixerDiamond(page).click();
  await expect(keys(page)).toHaveCount(2);
  await seek(page, CLIP / 2);
  await mixerSlider(page).fill("0.4");
  await expect(keys(page)).toHaveCount(3);
  await header(page, "Opacity")
    .getByRole("button", { name: /^Expand / })
    .click();
  const handle = rows(page)
    .first()
    .getByRole("slider", { name: "Bend, segment 2 of 2" });
  await handle.focus();
  await page.keyboard.press("Shift+ArrowUp");
  await page.keyboard.press("Shift+ArrowUp");
  await expect(handle).toHaveAttribute("aria-valuetext", "+50%");
  await seek(page, CLIP * 0.75);
}
const laneKeys = (clip: SavedClip) =>
  clip.apexParamLanes[0]?.keyframes.map((k) => ({ ...k })) ?? [];

/** The two pieces on the row, left first. */
const pieces = (page: Page) => rows(page).first().locator(".dkLaneClip");

async function splitAtPlayhead(page: Page) {
  await page.locator(".dtStatus").click();
  await page.keyboard.press("s");
  await expect(clips(page)).toHaveCount(2);
}

test("splitting an animated clip keeps one row, aligned to both pieces", async ({
  page,
}) => {
  await animatedBent(page);
  await splitAtPlayhead(page);

  // One row, still expanded, holding both pieces. Before the shared rows a
  // split stacked a second copy of the row underneath.
  await expect(rows(page)).toHaveCount(1);
  await expect(rows(page).first()).toHaveAttribute("data-expanded", "true");
  await expect(pieces(page)).toHaveCount(2);

  // Each piece sits exactly over its clip, edge to edge at the cut.
  const lb = (await pieces(page).nth(0).boundingBox())!;
  const rb = (await pieces(page).nth(1).boundingBox())!;
  const lc = (await clips(page).nth(0).boundingBox())!;
  const rc = (await clips(page).nth(1).boundingBox())!;
  expect(Math.abs(lb.x - lc.x)).toBeLessThanOrEqual(1);
  expect(Math.abs(lb.width - lc.width)).toBeLessThanOrEqual(1);
  expect(Math.abs(rb.x - rc.x)).toBeLessThanOrEqual(1);
  expect(Math.abs(rb.width - rc.width)).toBeLessThanOrEqual(1);
  expect(lb.x + lb.width).toBeCloseTo(rb.x, 1);

  // The bent segment was refitted on both sides of the cut: the left piece's
  // two segments and the right piece's one both carry a bend, and the cut lands
  // on the same value either side.
  await expect(pieces(page).nth(0).locator(".dkLaneBend")).toHaveCount(2);
  await expect(pieces(page).nth(1).locator(".dkLaneBend")).toHaveCount(1);
  const seam = async (piece: number, end: "start" | "end") => {
    const text = (await pieces(page)
      .nth(piece)
      .locator("polyline")
      .getAttribute("points"))!;
    const list = text.trim().split(/\s+/);
    // The line runs edge to edge, so its last point is the seam itself.
    const pair = end === "end" ? list[list.length - 1] : list[0];
    return Number(pair.split(",")[1]);
  };
  expect(await seam(0, "end")).toBeCloseTo(await seam(1, "start"), 1);
  // The saved halves agree on the cut's value too.
  await expect.poll(async () => (await savedClips(page)).length).toBe(2);
  const saved = await savedClips(page);
  expect(laneKeys(saved[0]).at(-1)!.value).toBeCloseTo(
    laneKeys(saved[1])[0].value,
    4,
  );
});

test("the keyframe at the cut drags only its own piece", async ({ page }) => {
  await animatedBent(page);
  await splitAtPlayhead(page);
  await expect.poll(async () => (await savedClips(page)).length).toBe(2);
  const before = await savedClips(page);
  const rightBefore = laneKeys(before[1]);

  // The left piece's last key sits against the cut; dragging it down must not
  // move the right piece's first key, which starts at the same place.
  const last = pieces(page)
    .nth(0)
    .getByRole("slider", { name: /^Keyframe 3 of 3/ });
  const box = (await last.boundingBox())!;
  const x = box.x + box.width / 2,
    y = box.y + box.height / 2;
  await page.mouse.move(x, y);
  await page.mouse.down();
  await page.mouse.move(x, y + 26, { steps: 4 });
  await page.mouse.up();

  await expect
    .poll(
      async () =>
        (await savedClips(page))[0].apexParamLanes[0].keyframes[2].value,
    )
    .toBeLessThan(before[0].apexParamLanes[0].keyframes[2].value - 0.2);
  expect(laneKeys((await savedClips(page))[1])).toEqual(rightBefore);
  await expect(clips(page)).toHaveCount(2);
});

test("two curves stay two rows through a split, and Undo restores the clip", async ({
  page,
}) => {
  await addClip(page);
  await mixerDiamond(page).click();
  await seek(page, CLIP / 2);
  await mixerSlider(page).fill("0.4");
  await inspector(page).getByRole("tab", { name: "FX" }).click();
  await inspector(page).getByTitle("Add pre-crop effect").click();
  await inspector(page).locator(".effects .palette button").first().click();
  await inspector(page).locator(".effects .params .dtAnimate").first().click();
  await expect(rows(page)).toHaveCount(2);
  await expect
    .poll(async () => (await savedClips(page))[0]?.apexFXLanes?.length ?? 0)
    .toBe(1);

  await splitAtPlayhead(page);
  // Two curves on two rows, not four.
  await expect(rows(page)).toHaveCount(2);
  for (let i = 0; i < 2; i++)
    await expect(rows(page).nth(i).locator(".dkLaneClip")).toHaveCount(2);

  await page.getByRole("button", { name: "Undo", exact: true }).click();
  await expect(clips(page)).toHaveCount(1);
  await expect(rows(page)).toHaveCount(2);
  for (let i = 0; i < 2; i++)
    await expect(rows(page).nth(i).locator(".dkLaneClip")).toHaveCount(1);
  const saved = await savedClips(page);
  expect(saved).toHaveLength(1);
  expect(saved[0].apexParamLanes[0].keyframes).toHaveLength(3);
  // The FX dial was keyed at the playhead too, so it keeps its three keys.
  expect(saved[0].apexFXLanes![0].keyframes).toHaveLength(3);
});

test("shortcuts step across a split seam and split the right half cleanly", async ({
  page,
}) => {
  await animatedBent(page);
  // Select the Opacity row before splitting at 75% (tick 1350).
  await header(page, "Opacity")
    .getByRole("button", { name: "Opacity", exact: true })
    .click();
  await splitAtPlayhead(page);

  // Right after splitting, the row stays selected and J/L step across the cut.
  const playhead = page.getByRole("slider", { name: "Playhead" });
  await page.keyboard.press("l");
  await expect(playhead).toHaveAttribute("aria-valuenow", String(CLIP));
  await page.keyboard.press("j");
  const cut = Number(await playhead.getAttribute("aria-valuenow"));
  expect(cut).toBeGreaterThan(CLIP / 2);
  expect(cut).toBeLessThan(CLIP);
  // One more J skips the coincident cut key and reaches the left half's mid key.
  await page.keyboard.press("j");
  expect(Number(await playhead.getAttribute("aria-valuenow"))).toBeLessThan(
    cut - 100,
  );

  // Seeking into the right half and pressing S splits the right half instead of
  // refusing because of a stale left-clip selection.
  await seek(page, Math.round((cut + CLIP) / 2));
  await page.locator(".dtStatus").click();
  await page.keyboard.press("s");
  await expect(clips(page)).toHaveCount(3);
  await expect(rows(page)).toHaveCount(1);
  await expect(pieces(page)).toHaveCount(3);
});

/* ── review regressions: menu split, gaps, slots, tiny pieces ─────────── */

test("splitting from the clip menu keeps the curve selected on the right half", async ({
  page,
}) => {
  await animatedBent(page);
  const head = header(page, "Opacity");
  const name = head.getByRole("button", { name: "Opacity", exact: true });
  await name.click();
  await expect(name).toHaveAttribute("aria-pressed", "true");

  // Right-click the clip and take Split from the menu, not the S shortcut.
  await clips(page).first().click({ button: "right" });
  const menu = page.getByRole("menu", { name: "Clip actions" });
  const split = menu.getByRole("menuitem", { name: /Split at playhead/ });
  await expect(split).toBeVisible();
  await split.click();
  await expect(clips(page)).toHaveCount(2);

  // The row is still selected, and J steps back off the cut to the left
  // half's middle key instead of doing nothing.
  await expect(name).toHaveAttribute("aria-pressed", "true");
  await page.locator(".dtStatus").click();
  const playhead = page.getByRole("slider", { name: "Playhead" });
  expect(Number(await playhead.getAttribute("aria-valuenow"))).toBe(
    CLIP * 0.75,
  );
  await page.keyboard.press("j");
  await expect(playhead).toHaveAttribute("aria-valuenow", String(CLIP / 2));
});

/** The whole stored project, the way `savedClips` reads just the clips. */
async function savedDoc(page: Page): Promise<any> {
  return page.evaluate(() => {
    const key = Object.keys(localStorage).find((k) =>
      k.endsWith(".mapping.v1"),
    );
    return key ? JSON.parse(localStorage.getItem(key)!) : null;
  });
}

/**
 * Rewrites the stored project and reloads into it. The live page flushes its
 * own copy on pagehide, so the seed is written by an init script in the next
 * document, after that flush and before the app reads the project back. An
 * optional `scale` sets the timeline zoom for a show that would not fit.
 */
async function reseed(page: Page, edit: (doc: any) => void, scale?: number) {
  await expect.poll(async () => (await savedDoc(page)) !== null).toBe(true);
  const doc = await savedDoc(page);
  edit(doc);
  await page.addInitScript(
    ({ seed, pps }: { seed: string; pps: number | null }) => {
      if (localStorage.getItem("test.seeded")) return;
      localStorage.setItem("test.seeded", "1");
      const key =
        Object.keys(localStorage).find((k) => k.endsWith(".mapping.v1")) ??
        "aperture.mapping.v1";
      localStorage.setItem(key, seed);
      if (pps !== null)
        localStorage.setItem("mapper.timeline.scale", String(pps));
    },
    { seed: JSON.stringify(doc), pps: scale ?? null },
  );
  await page.reload();
  await expect(page.locator("main.dtRoot")).toBeVisible();
}

test("stepping back over an unanimated clip keeps walking through the gap", async ({
  page,
}) => {
  await addClip(page);
  await mixerDiamond(page).click();
  await seek(page, CLIP / 2);
  await mixerSlider(page).fill("0.4");
  await expect.poll(async () => (await opacityKeys(page)).length).toBe(3);

  // Three 3-second clips on one scene: the middle one shows no curve at all,
  // so the Opacity row has a gap between clips 1 and 3.
  await reseed(page, (doc) => {
    const [one] = doc.play.show.clips;
    const plain = structuredClone(one);
    plain.id = "clip-plain";
    plain.apexParamLanes = [];
    const third = structuredClone(one);
    third.id = "clip-third";
    third.apexParamLanes = third.apexParamLanes.map((lane: any, i: number) => ({
      ...lane,
      id: "lane-third-" + i,
      keyframes: lane.keyframes.map((k: any, j: number) => ({
        ...k,
        id: "key-third-" + i + "-" + j,
      })),
    }));
    doc.play.show.clips = [one, plain, third];
  });
  await expect(clips(page)).toHaveCount(3);
  await expect(rows(page)).toHaveCount(1);

  const playhead = page.getByRole("slider", { name: "Playhead" });
  const prev = header(page, "Opacity").getByRole("button", {
    name: "Previous Opacity keyframe",
  });
  await seek(page, CLIP + CLIP / 2);
  expect(Number(await playhead.getAttribute("aria-valuenow"))).toBe(
    CLIP + CLIP / 2,
  );
  // Back once lands on clip 1's end key; back again must move on to its middle
  // key rather than returning to the same tick.
  await prev.click();
  await expect(playhead).toHaveAttribute("aria-valuenow", String(CLIP));
  await prev.click();
  await expect(playhead).toHaveAttribute("aria-valuenow", String(CLIP / 2));
  await prev.click();
  await expect(playhead).toHaveAttribute("aria-valuenow", "0");

  // The J shortcut takes the same path from the gap.
  await seek(page, CLIP + CLIP / 2);
  await header(page, "Opacity")
    .getByRole("button", { name: "Opacity", exact: true })
    .click();
  await page.locator(".dtStatus").click();
  await page.keyboard.press("j");
  await expect(playhead).toHaveAttribute("aria-valuenow", String(CLIP));
  await page.keyboard.press("j");
  await expect(playhead).toHaveAttribute("aria-valuenow", String(CLIP / 2));
});

test("lanes on different slots get their own rows and their own Remove", async ({
  page,
}) => {
  await addClip(page);
  await mixerDiamond(page).click();
  await expect(keys(page)).toHaveCount(2);

  // Give the scene a named Foreground and Backdrop slot: clip 1 animates
  // Foreground opacity, clip 2 Backdrop opacity. Sharing one row made the
  // header act on one slot while its Remove deleted the other's curve. Rows
  // are named for the parameter alone (no slot name), numbered apart.
  await reseed(page, (doc) => {
    const scene = doc.play.show.scenes[0];
    const foreground = scene.slots[0];
    foreground.name = "Foreground";
    const backdrop = structuredClone(foreground);
    backdrop.slotID = "slot-backdrop";
    backdrop.name = "Backdrop";
    scene.slots.push(backdrop);

    const [one] = doc.play.show.clips;
    const two = structuredClone(one);
    two.id = "clip-backdrop";
    two.apexParamLanes = two.apexParamLanes.map((lane: any) => ({
      ...lane,
      id: "lane-backdrop",
      slotID: backdrop.slotID,
      keyframes: lane.keyframes.map((k: any, j: number) => ({
        ...k,
        id: "key-backdrop-" + j,
      })),
    }));
    doc.play.show.clips = [one, two];
  });
  await expect(clips(page)).toHaveCount(2);
  await expect(rows(page)).toHaveCount(2);
  const foregroundRow = header(page, "Opacity");
  const backdropRow = header(page, "Opacity · 2");
  await expect(foregroundRow).toBeVisible();
  await expect(backdropRow).toBeVisible();

  // Over clip 2, Backdrop's Remove deletes clip 2's curve and leaves clip 1's.
  await seek(page, CLIP + CLIP / 2);
  await backdropRow
    .getByRole("button", { name: "Remove Opacity · 2 animation" })
    .click();
  await expect(rows(page)).toHaveCount(1);
  await expect
    .poll(async () =>
      (await savedClips(page)).map((c) => c.apexParamLanes.length),
    )
    .toEqual([1, 0]);
  expect((await savedClips(page))[0].apexParamLanes[0].slotID).not.toBe(
    "slot-backdrop",
  );
});

test("the end key of a very short piece can be dragged on its own", async ({
  page,
}) => {
  await addClip(page);
  await mixerDiamond(page).click();
  await expect(keys(page)).toHaveCount(2);
  await header(page, "Opacity")
    .getByRole("button", { name: /^Expand / })
    .click();
  await expect(rows(page).first()).toHaveAttribute("data-expanded", "true");

  // Split 0.15 s (90 ticks) from the end: at the default zoom the right piece
  // is under 12 px wide, too narrow to draw its two end keys apart, so both
  // sit at its centre. Grabbing right of centre must reach the end key.
  await seek(page, CLIP - 90);
  await page.locator(".dtStatus").click();
  await page.keyboard.press("s");
  await expect(clips(page)).toHaveCount(2);
  await expect(pieces(page)).toHaveCount(2);
  await expect.poll(async () => (await savedClips(page)).length).toBe(2);
  const before = await opacityKeys(page, 1);
  expect(before.map((k) => k.value)).toEqual([1, 1]);

  const piece = (await pieces(page).nth(1).boundingBox())!;
  expect(piece.width).toBeLessThan(12);
  const x = piece.x + piece.width / 2 + 1.5;
  const y = piece.y + 8; // the expanded plot's top inset, where value 1 sits
  await page.mouse.move(x, y);
  await page.mouse.down();
  await page.mouse.move(x, y + 26, { steps: 4 });
  await page.mouse.up();

  // The end key moved; the start key, drawn at the same spot, did not.
  await expect
    .poll(async () => (await opacityKeys(page, 1))[1]?.value)
    .toBeLessThan(0.9);
  expect((await opacityKeys(page, 1))[0].value).toBe(1);
});

test("two slots sharing a name get numbered rows that Remove keeps apart", async ({
  page,
}) => {
  await addClip(page);
  await mixerDiamond(page).click();
  await expect(keys(page)).toHaveCount(2);

  // Both slots of the scene are called "Layer". Clip 1 animates slot 1's
  // opacity, clip 2 slot 2's. Rows show only the parameter name, so the
  // second is numbered "· 2"; sharing one row let Remove delete the other
  // slot's curve.
  await reseed(page, (doc) => {
    const scene = doc.play.show.scenes[0];
    const first = scene.slots[0];
    first.name = "Layer";
    const second = structuredClone(first);
    second.slotID = "slot-second-layer";
    second.name = "Layer";
    scene.slots.push(second);

    const [one] = doc.play.show.clips;
    const two = structuredClone(one);
    two.id = "clip-second-layer";
    two.apexParamLanes = two.apexParamLanes.map((lane: any) => ({
      ...lane,
      id: "lane-second-layer",
      slotID: second.slotID,
      keyframes: lane.keyframes.map((k: any, j: number) => ({
        ...k,
        id: "key-second-" + j,
      })),
    }));
    doc.play.show.clips = [one, two];
  });
  await expect(clips(page)).toHaveCount(2);
  await expect(rows(page)).toHaveCount(2);
  const firstRow = header(page, "Opacity");
  const secondRow = header(page, "Opacity · 2");
  await expect(firstRow).toBeVisible();
  await expect(secondRow).toBeVisible();

  // Select the first slot's curve, move the playhead over the second clip,
  // then Remove from the selected row: it deletes its own slot's curve only.
  await seek(page, CLIP / 2);
  const firstName = firstRow.getByRole("button", {
    name: "Opacity",
    exact: true,
  });
  await firstName.click();
  await expect(firstName).toHaveAttribute("aria-pressed", "true");
  await seek(page, CLIP + CLIP / 2);
  await firstRow
    .getByRole("button", { name: "Remove Opacity animation" })
    .click();
  await expect(rows(page)).toHaveCount(1);
  // The surviving row is the second slot's, now unnumbered since it is alone.
  await expect(header(page, "Opacity")).toBeVisible();
  await expect
    .poll(async () =>
      (await savedClips(page)).map((c) => c.apexParamLanes.length),
    )
    .toEqual([0, 1]);
  expect((await savedClips(page))[1].apexParamLanes[0].slotID).toBe(
    "slot-second-layer",
  );
});

test("dragging a keyframe grabs it even with another key just below", async ({
  page,
}) => {
  await addClip(page);
  await mixerDiamond(page).click();
  await expect(keys(page)).toHaveCount(2);

  // Two keys clamp to the piece's left inset (5.75 px in) and sit 8 px apart
  // vertically. A time-based split between the two piled x's would give the
  // pointer to the later key even at the first key's centre.
  await reseed(page, (doc) => {
    doc.play.show.clips[0].apexParamLanes[0].keyframes = [
      { id: "key-top", time: 0, value: 0.5 },
      { id: "key-under", time: 0.02, value: 0.42 },
      { id: "key-end", time: 1, value: 0.5 },
    ];
  });
  await header(page, "Opacity")
    .getByRole("button", { name: /^Expand / })
    .click();
  await expect(rows(page).first()).toHaveAttribute("data-expanded", "true");

  const piece = (await pieces(page).first().boundingBox())!;
  expect(piece.width).toBeGreaterThan(200);
  // Drawn at 5.75 px in; expanded plot top inset 8 px, plot height 104 px.
  const x = piece.x + 5.75;
  const y = piece.y + 8 + (1 - 0.5) * 104;
  await page.mouse.move(x, y);
  await page.mouse.down();
  await page.mouse.move(x, y + 20, { steps: 4 });
  await page.mouse.up();

  // The top key moved down by 20/104; the key below it is untouched.
  await expect
    .poll(async () => (await opacityKeys(page))[0]?.value)
    .toBeLessThan(0.4);
  const after = await opacityKeys(page);
  expect(after[1].value).toBe(0.42);
  expect(after[2].value).toBe(0.5);
});

test("stepping back across a short gap after a long clip stops on its end key", async ({
  page,
}) => {
  await addClip(page);
  await mixerDiamond(page).click();
  await seek(page, CLIP / 2);
  await mixerSlider(page).fill("0.4");
  await expect.poll(async () => (await opacityKeys(page)).length).toBe(3);

  // A 30-second animated clip (18,000 ticks) keyed at 0 s, 15 s and 30 s, then
  // a 0.1-second unanimated clip (60 ticks). At 16 px/s the show fits.
  await reseed(
    page,
    (doc) => {
      const [one] = doc.play.show.clips;
      one.durationTicks = 18000;
      one.apexParamLanes[0].keyframes = [
        { id: "k0", time: 0, value: 1 },
        { id: "k1", time: 0.5, value: 0.4 },
        { id: "k2", time: 1, value: 1 },
      ];
      const gap = structuredClone(one);
      gap.id = "clip-gap";
      gap.durationTicks = 60;
      gap.apexParamLanes = [];
      doc.play.show.clips = [one, gap];
    },
    16,
  );
  await expect(clips(page)).toHaveCount(2);
  await expect(rows(page)).toHaveCount(1);

  // Stand at 30.1 s (18,060 ticks), in the 0.1 s clip that ends the show.
  const ruler = (await timeline(page).locator(".dkRuler").boundingBox())!;
  const clip = (await clips(page).first().boundingBox())!;
  await page.mouse.click(
    ruler.x + (18060 * clip.width) / 18000,
    ruler.y + ruler.height / 2,
  );
  const playhead = page.getByRole("slider", { name: "Playhead" });
  const at = Number(await playhead.getAttribute("aria-valuenow"));
  expect(at).toBeGreaterThan(18000);

  // Back lands on the 30 s key, not 15 s: the 60-tick gap is smaller than a
  // tolerance scaled to the 18,000-tick clip would have been (72 ticks).
  await header(page, "Opacity")
    .getByRole("button", { name: "Previous Opacity keyframe" })
    .click();
  await expect(playhead).toHaveAttribute("aria-valuenow", "18000");
});
