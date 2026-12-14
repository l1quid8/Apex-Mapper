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
    await expect(page.locator(".workspace > nav")).toBeHidden();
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
