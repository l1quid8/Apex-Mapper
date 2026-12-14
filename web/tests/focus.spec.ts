import { expect, test, type Page } from "@playwright/test";
import type { Project } from "../src/document";

const recovery = "apex.focus.mapping.v1";
const saved = (page: Page): Promise<Project | null> =>
  page.evaluate(
    (key) => JSON.parse(localStorage.getItem(key) || "null"),
    recovery,
  );
test.use({
  viewport: { width: 393, height: 852 },
  hasTouch: true,
  isMobile: true,
});
test.beforeEach(async ({ page }) => {
  page.on("pageerror", (error) => {
    throw error;
  });
  await page.goto("/?focus");
  await expect(page.locator(".focusImage")).toBeVisible();
});
test.afterEach(async ({ page }) => {
  await expect(page.locator("pre[role=alert]")).toHaveCount(0);
});

test("phone and landscape use the available screen and keep every primary control in reach", async ({
  page,
}) => {
  for (const [width, height] of [
    [393, 852],
    [320, 568],
    [375, 667],
    [430, 932],
    [852, 393],
    [568, 320],
    [1180, 820],
  ]) {
    await page.setViewportSize({ width, height });
    await expect(page.locator(".frame")).toHaveCSS("width", width + "px");
    await expect(page.locator(".workspace > nav")).toHaveCount(0);
    await expect(page.locator(".workspace > footer")).toHaveCount(0);
    await expect(page.locator(".orb,.capsule,.deckTools,.slots")).toHaveCount(
      0,
    );
    const invalid = await page
      .locator(".frame button,.frame input")
      .evaluateAll((nodes) =>
        nodes.flatMap((node) => {
          const r = node.getBoundingClientRect();
          const hit = document.elementFromPoint(
            r.left + r.width / 2,
            r.top + r.height / 2,
          );
          return r.width < 43.9 ||
            r.height < 43.9 ||
            r.x < -0.5 ||
            r.y < -0.5 ||
            r.right > innerWidth + 0.5 ||
            r.bottom > innerHeight + 0.5 ||
            !node.contains(hit)
            ? [node.outerHTML.slice(0, 135)]
            : [];
        }),
      );
    expect(invalid, JSON.stringify({ width, height })).toEqual([]);
    const preview = (await page.locator(".focusImage").boundingBox())!;
    const pad = (await page.locator(".focusField").boundingBox())!;
    expect(preview.height).toBeGreaterThan(120);
    expect(pad.height).toBeGreaterThanOrEqual(145);
    expect(
      preview.y + preview.height <= pad.y + 1 ||
        preview.x + preview.width <= pad.x + 1,
    ).toBeTruthy();
  }
});

test("local surface fit enlarges the preview without creating an edit", async ({
  page,
}) => {
  const width = () =>
    page.locator("canvas.stage").evaluate((canvas: HTMLCanvasElement) => {
      const ctx = canvas.getContext("2d")!;
      const pixels = ctx.getImageData(0, 0, canvas.width, canvas.height).data;
      let lo = canvas.width,
        hi = 0;
      for (let i = 0; i < pixels.length; i += 4)
        if (pixels[i] + pixels[i + 1] + pixels[i + 2] > 50) {
          const x = (i / 4) % canvas.width;
          lo = Math.min(x, lo);
          hi = Math.max(x, hi);
        }
      return hi - lo;
    });
  await expect.poll(width).toBeGreaterThan(200);
  await page.locator(".focusFit").tap();
  await expect.poll(width).toBeLessThan(155);
  await expect(page.getByLabel("Undo", { exact: true })).toBeDisabled();
  await page.getByLabel("Hide HUD").tap();
  await page.locator(".restore").tap();
  await expect(page.locator(".focusFit")).toHaveText("Fit surfaces");
});

test("Map, Play and Show are directly accessible and a new show can start with one tap", async ({
  page,
}) => {
  const go = async (label: string) =>
    page.locator(".focusNav").getByText(label, { exact: true }).tap();
  await go("Map");
  await expect(page.locator(".stageRail")).toBeVisible();
  await page.getByTitle("Shape Forge").tap();
  await page.locator(".halo").getByText("Circle").tap();
  await go("Show");
  await expect(page.locator(".sequence .transport")).toHaveCount(0);
  await page.locator(".addScene").tap();
  await expect(page.locator(".clip")).toHaveCount(1);
  await page.getByLabel("Scrub show").fill("900");
  await page.getByText("Open scene", { exact: true }).tap();
  await page.locator(".backShow").tap();
  await expect(page.getByLabel("Scrub show")).toHaveValue("900");
  await go("Play");
  await expect(page.locator(".focusField")).toBeVisible();
});

test("Focus saves independently of the original Aperture link", async ({
  page,
}) => {
  await page.evaluate(() =>
    localStorage.setItem("aperture.mapping.v1", "sentinel"),
  );
  await page.getByLabel("Opacity", { exact: true }).fill("42");
  await expect
    .poll(async () => (await saved(page))?.play.slots[0].opacity)
    .toEqual(0.42);
  await page.reload();
  await expect(page.getByLabel("Opacity", { exact: true })).toHaveValue("42");
  expect(
    await page.evaluate(() => localStorage.getItem("aperture.mapping.v1")),
  ).toBe("sentinel");
});
test("each two-axis drag changes one pair, undoes once and remembers the selected pair", async ({
  page,
}) => {
  for (const [name, x, y] of [
    ["Color", "hue", "saturation"],
    ["Motion", "speed", "density"],
    ["Light", "brightness", "glow"],
  ] as const) {
    await page.getByText(name, { exact: true }).tap();
    const plane = page.locator(".xyPlane");
    const r = (await plane.boundingBox())!;
    await page.mouse.move(r.x + 20, r.y + 30);
    await page.mouse.down();
    await page.mouse.move(r.x + r.width * 0.7, r.y + r.height * 0.24, {
      steps: 6,
    });
    await page.mouse.up();
    await expect
      .poll(async () => (await saved(page))?.play.slots[0].apexAdjust[y])
      .toBeGreaterThan(0.72);
    const doc = (await saved(page))!;
    const active = doc.play.show.scenes.find(
      (s) => s.id === doc.play.show.activeSceneID,
    )!;
    const values = doc.play.slots[0].apexAdjust;
    expect(values[x]).toBeCloseTo(x === "speed" ? 0.44 : 0.72, 1);
    expect(active.slots[0].apexAdjust).toEqual(values);
    await page.getByLabel("Undo", { exact: true }).tap();
    await expect(page.getByLabel("Undo", { exact: true })).toBeDisabled();
    await page.getByLabel("Redo", { exact: true }).tap();
    await expect(page.getByText(name, { exact: true })).toHaveAttribute(
      "aria-pressed",
      "true",
    );
    await page.getByLabel("Undo", { exact: true }).tap();
  }
  await page.getByLabel("More", { exact: true }).tap();
  await page.getByRole("dialog").getByText("Mixer").tap();
  await expect(page.locator(".mixer input")).toHaveCount(7);
  await page.getByLabel("Close tuner").tap();
  await expect(page.getByText("Light", { exact: true })).toHaveAttribute(
    "aria-pressed",
    "true",
  );
});

test("effects, replacement, layers, patch and HUD are reachable without learning a gesture", async ({
  page,
}) => {
  await page.getByLabel("FX", { exact: true }).tap();
  await page.locator(".palette").getByText("Tile", { exact: true }).tap();
  await page.getByTitle("Cross crop gate").tap();
  await page.getByLabel("Close effects").tap();
  await expect
    .poll(async () => (await saved(page))?.play.slots[0].fxCropSplitIndex)
    .toBe(1);
  await page.locator(".pickVisual").tap();
  await page.getByPlaceholder("Search visuals").fill("warp stars");
  await page.locator(".visualTile").first().tap();
  await expect(page.locator(".pickVisual")).toContainText("Warp Stars");
  await page.getByLabel("Layers", { exact: true }).tap();
  await page.getByText("Duplicate", { exact: true }).tap();
  await expect(page.locator(".slotFan canvas")).toHaveCount(2);
  await page.locator(".slotFan button").nth(1).tap();
  await page.getByLabel("More", { exact: true }).tap();
  await page.getByText("Assign surfaces", { exact: true }).tap();
  await page.getByTitle("Patch surface 1").tap();
  await page.getByLabel("Close patch").tap();
  await expect(page.locator(".focusField")).toBeVisible();
});

test("empty effects rack allows raw source and split comparison", async ({
  page,
}) => {
  await page.getByLabel("FX", { exact: true }).tap();
  const lens = page.locator(".effects .lens");
  await expect(lens).toBeVisible({ timeout: 1200 });
  await lens.getByText("Raw", { exact: true }).tap();
  await expect(lens.locator(".on")).toHaveText("Raw");
  await lens.getByText("Split", { exact: true }).tap();
  await page.getByLabel("Close effects").tap();
  await expect(page.getByLabel("Split wipe")).toBeVisible();
  await page.locator(".focusFit").tap();
  await expect(page.getByLabel("Split wipe")).toHaveCount(0);
  await expect(page.getByLabel("Undo", { exact: true })).toBeDisabled();
});

test("editing a scene reserves space above the phone preview for return", async ({
  page,
}) => {
  await page.locator(".focusNav").getByText("Show").tap();
  await page.locator(".addScene").tap();
  await page.getByText("Open scene", { exact: true }).tap();
  for (const [width, height] of [
    [393, 852],
    [320, 568],
    [852, 393],
  ]) {
    await page.setViewportSize({ width, height });
    await expect(page.locator(".frame")).toHaveCSS("width", width + "px");
    const back = (await page.locator(".backShow").boundingBox())!;
    const image = (await page.locator(".focusImage").boundingBox())!;
    expect(back.y + back.height).toBeLessThanOrEqual(image.y);
    expect(image.height).toBeGreaterThan(110);
  }
  await page.locator(".backShow").tap();
  await expect(page.locator(".clip")).toHaveCount(1);
});

test("pad arrow bursts undo together and stay separate from a new drag", async ({
  page,
}) => {
  const pad = page.locator(".xyPlane"),
    undo = page.getByLabel("Undo", { exact: true });
  await pad.focus();
  for (let i = 0; i < 12; i++)
    await page.keyboard.press(i % 2 ? "ArrowRight" : "ArrowUp");
  await expect(page.locator(".axisReadout output").last()).toHaveText("56%");
  await pad.tap({ position: { x: 32, y: 40 } });
  await undo.tap();
  await expect(page.locator(".axisReadout output").last()).toHaveText("56%");
  await undo.tap();
  await expect(undo).toBeDisabled({ timeout: 1200 });
});

test("Map fits the surfaces once and keeps the camera fixed through a corner edit", async ({
  page,
}) => {
  await page.locator(".focusNav").getByText("Map").tap();
  const fit = page.getByRole("button", { name: "Fit surfaces", exact: true });
  await expect(fit).toBeVisible({ timeout: 1200 });
  const face = page.locator(".drawing polygon").first();
  const before = (await face.boundingBox())!;
  await fit.tap();
  const after = (await face.boundingBox())!;
  expect(after.width).toBeGreaterThan(before.width * 1.5);
  const undo = page.getByLabel("Undo", { exact: true });
  await expect(undo).toBeDisabled();
  const pin = (await page.locator(".drawing g circle").first().boundingBox())!;
  const rect = page.locator(".drawing > rect").first();
  const frame = await rect.boundingBox();
  await page.mouse.move(pin.x + pin.width / 2, pin.y + pin.height / 2);
  await page.mouse.down();
  await page.mouse.move(
    pin.x + pin.width / 2 + 20,
    pin.y + pin.height / 2 + 18,
    { steps: 5 },
  );
  await page.mouse.up();
  await expect(undo).toBeEnabled();
  expect(await rect.boundingBox()).toEqual(frame);
  await undo.tap();
  await page.getByRole("button", { name: "Full frame", exact: true }).tap();
  expect((await face.boundingBox())!.width).toBeCloseTo(before.width);
  await fit.tap();
  await page.setViewportSize({ width: 852, height: 393 });
  await expect(fit).toBeVisible();
  await fit.tap();
  const landscape = (await face.boundingBox())!;
  expect(landscape.y).toBeGreaterThan(56);
  expect(landscape.y + landscape.height).toBeLessThan(393);
  await expect(undo).toBeDisabled();
});

test("two-finger swipes on the live preview undo and redo a pad edit", async ({
  page,
}) => {
  const pad = page.locator(".xyPlane");
  const output = page.locator(".axisReadout output").last();
  await pad.tap({ position: { x: 60, y: 24 } });
  const edited = await output.textContent();
  expect(edited).not.toBe("50%");
  const session = await page.context().newCDPSession(page);
  const box = (await page.locator(".focusImage").boundingBox())!;
  async function swipe(direction: number) {
    for (const delta of [0, 20, 60, 110, 160]) {
      const x = box.x + box.width / 2 + direction * (delta - 80);
      await session.send("Input.dispatchTouchEvent", {
        type: delta === 0 ? "touchStart" : "touchMove",
        touchPoints: [1, 2].map((id) => ({
          id,
          x,
          y: box.y + (box.height * id) / 3,
        })),
      });
    }
    await session.send("Input.dispatchTouchEvent", {
      type: "touchEnd",
      touchPoints: [],
    });
  }
  await swipe(-1);
  await expect(output).toHaveText("50%");
  await swipe(1);
  await expect(output).toHaveText(edited!);
});
