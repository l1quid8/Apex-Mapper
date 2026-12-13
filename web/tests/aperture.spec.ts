import { test, expect, type Page, type Locator } from "@playwright/test";
import type { Project } from "../src/document";
const doc = async (p: Page): Promise<Project> =>
  JSON.parse(await p.locator("textarea").inputValue());
const mode = async (p: Page, name: string) => {
  await p.locator(".orb").click();
  await p.locator(".ringArcs").getByText(name, { exact: true }).click();
};
const button = (p: Page | Locator, name: string) =>
  p.getByRole("button", { name, exact: true });
async function drag(p: Page, el: Locator, dx: number, dy: number) {
  const r = (await el.boundingBox())!;
  const a = r.x + r.width / 2,
    b = r.y + r.height / 2;
  await p.mouse.move(a, b);
  await p.mouse.down();
  await p.mouse.move(a + dx, b + dy, { steps: 6 });
  await p.mouse.up();
}
test.beforeEach(async ({ page }) => {
  page.on("pageerror", (e) => {
    throw e;
  });
  await page.goto("/");
  await expect(page.locator(".slot")).toBeVisible();
});
test.afterEach(async ({ page }) => {
  await expect(page.locator("pre[role=alert]")).toHaveCount(0);
});
test("all 49 visual sources are distinct. FX order, projective mesh and masks affect pixels", async ({
  page,
}) => {
  const stats = await page.evaluate(async () => {
    const load = (url: string) => import(url);
    const [{ GPU }, { preset }, { names, effects }, { mesh }] =
      await Promise.all(
        [
          "/src/gpu.ts",
          "/src/document.ts",
          "/src/catalog.ts",
          "/src/gpu.ts",
        ].map(load),
      );
    const gpu = new GPU(),
      gl = gpu.gl,
      d = preset(2),
      s = d.play.slots[0],
      w = d.mapping.warpViews[0];
    const map = new Map(),
      data = new Uint8Array(160 * 90 * 4);
    function pixels(raw = false) {
      gpu.render(d, 160, 90, 1.327, map, raw ? s : undefined, raw);
      gl.readPixels(0, 0, 160, 90, gl.RGBA, gl.UNSIGNED_BYTE, data);
      let hash = 7,
        sum = 0;
      for (let i = 0; i < data.length; i++)
        if (i % 4 !== 3) {
          hash = (Math.imul(hash, 31) + data[i]) | 0;
          sum += data[i];
        }
      return { hash, sum };
    }
    const shaders = names.map((name: string) => {
      s.input.name = name;
      return pixels(true);
    });
    s.input.name = names[0];
    s.cropRect = { x: 0.14, y: 0.17, w: 0.67, h: 0.7 };
    const bare = pixels();
    const fx = effects.map((e: { kind: string }) => {
      s.fxStack = [{ kind: e.kind, params: {}, isEnabled: true }];
      return pixels().hash;
    });
    s.fxStack = [{ kind: "fx_tile", params: { tiles: 3 }, isEnabled: true }];
    const post = pixels();
    s.fxCropSplitIndex = 1;
    const pre = pixels();
    s.maskWarpIDs = [w.warpID];
    s.maskInverse = true;
    const empty = pixels();
    s.maskInverse = false;
    const filled = pixels();
    w.apexShapeGeometry.edgePoints.push({
      position: { x: 0.5, y: 0.33 },
      side: 0,
      id: "a",
      curve: 0.65,
    });
    const bent = pixels();
    return {
      distinct: new Set(shaders.map((s: { hash: number }) => s.hash)).size,
      black: shaders.filter((s: { sum: number }) => !s.sum).length,
      fx: new Set(fx).size,
      unchanged: fx.indexOf(bare.hash),
      pre,
      post,
      empty,
      filled,
      bent,
      count: mesh(w).length,
      err: gl.getError(),
    };
  });
  expect(stats.distinct).toBe(49);
  expect(stats.black).toBe(0);
  expect(stats.fx).toBe(12);
  expect(stats.unchanged).toBe(-1);
  expect(stats.pre.hash).not.toBe(stats.post.hash);
  expect(stats.empty.sum).toBe(0);
  expect(stats.filled.sum).toBeGreaterThan(0);
  expect(stats.bent.hash).not.toBe(stats.filled.hash);
  expect(stats.count).toBe(12000);
  expect(stats.err).toBe(0);
});
test("phone mapping, transform, bend, precision grouping and undo", async ({
  page: p,
}) => {
  await p.getByTitle("Phone", { exact: true }).click();
  await mode(p, "Stage");
  await p.getByTitle("Shape Forge").click();
  await button(p, "Square").click();
  const before = await doc(p);
  expect(before.mapping.warpViews).toHaveLength(4);
  await p.getByTitle("Surface tools").click();
  await button(p.locator(".halo"), "Bend").click();
  await button(p, "+ Top").click();
  expect(
    (await doc(p)).mapping.warpViews[3].apexShapeGeometry.edgePoints[0].curve,
  ).toBe(0.65);
  await drag(p, p.locator(".drawing g").last(), 17, 12);
  const pre = (await doc(p)).mapping.warpViews[3];
  expect(pre.points).not.toEqual(before.mapping.warpViews[3].points);
  await button(p.locator(".coach"), "↖ Precision").click();
  await button(p, "Nudge right").click();
  const after = (await doc(p)).mapping.warpViews[3];
  expect(after.points[0].x - pre.points[0].x).toBeCloseTo(1 / 1920, 8);
  await p.keyboard.press("Control+z");
  expect((await doc(p)).mapping.warpViews[3].points).toEqual(pre.points);
});
test("Vault audition, category search, crop, effects and stage-only UI", async ({
  page: p,
}) => {
  await button(p.locator(".deckTools"), "Vault").click();
  await p.getByPlaceholder("Search visuals").fill("winter snow");
  const tile = button(p, "First Snow"),
    saved = await doc(p);
  await tile.hover();
  await p.mouse.down();
  await expect(p.locator(".vault")).toHaveCSS("opacity", "0.15");
  expect(await doc(p)).toEqual(saved);
  await p.mouse.up();
  await expect(p.locator(".vault")).toHaveCSS("opacity", "1");
  await tile.click();
  expect((await doc(p)).play.slots[0].input.name).toBe("firstSnow");
  await button(p.locator(".deckTools"), "Crop").click();
  await button(p, "Center").click();
  expect((await doc(p)).play.slots[0].cropRect.w).toBe(0.5);
  await button(p, "Close crop").click();
  await button(p.locator(".deckTools"), "FX").click();
  await p.getByTitle("Add pre-crop effect").click();
  await button(p, "Tile").click();
  await p.getByTitle("Add post-crop effect").click();
  await button(p, "Kaleidoscope").click();
  expect((await doc(p)).play.slots[0].fxCropSplitIndex).toBe(1);
  await p.getByTitle("Cross crop gate").click();
  expect((await doc(p)).play.slots[0].fxCropSplitIndex).toBe(2);
  await p.keyboard.press("h");
  await expect(p.locator(".orb")).toHaveCount(0);
  await p.locator(".restore").click();
  await expect(p.locator(".orb")).toBeVisible();
});
test("timeline, split, unique scene, exact return and recovery", async ({
  page: p,
}) => {
  await mode(p, "Show");
  await p.locator(".addScene").click();
  await button(p.locator(".clipActions"), "Curves").click();
  await p.getByLabel("Add parameter curve").selectOption("hue");
  await p.locator(".automation svg").click({ position: { x: 48, y: 64 } });
  expect(
    (await doc(p)).play.show.clips[0].apexParamLanes[1].keyframes,
  ).toHaveLength(3);
  await p.getByLabel("Scrub show").fill("1440");
  await button(p, "Split").click();
  const clips = (await doc(p)).play.show.clips;
  expect(clips.map((c) => c.durationTicks)).toEqual([1440, 360]);
  expect(clips[1].sourceStartTicks).toBe(1440);
  await button(p, "Make unique").click();
  expect((await doc(p)).play.show.scenes).toHaveLength(2);
  await button(p, "Open scene").click();
  await button(p, "Return to timeline").click();
  await expect(p.getByLabel("Scrub show")).toHaveValue("1440");
  await p.getByTitle("Play", { exact: true }).click();
  await expect(p.getByLabel("Scrub show")).toHaveValue("1800");
  await p.reload();
  expect((await doc(p)).play.show.clips).toHaveLength(2);
});
test("stencil, explicit none, live JSON validation, external grid and device frames", async ({
  page: p,
}) => {
  await button(p, "Project vault").click();
  await button(p, "Preferences").click();
  await p.getByLabel("Mask mode").check();
  await button(p, "Close").click();
  await p.getByTitle("Patch", { exact: true }).click();
  await button(p, "Clear").click();
  expect((await doc(p)).play.slots[0].apexExplicitSelection).toBe(true);
  await button(p, "Cutout").click();
  await p.getByTitle("Patch surface 1").click();
  expect((await doc(p)).play.slots[0].maskWarpIDs).toHaveLength(1);
  await button(p, "Close patch").click();
  await p.getByTitle("Grid", { exact: true }).click();
  await expect
    .poll(() =>
      p.locator("#projector").evaluate((el: HTMLCanvasElement) => {
        const c = el.getContext("2d")!;
        return c.getImageData(el.width / 2, el.height / 2, 1, 1).data[0];
      }),
    )
    .toBeGreaterThan(100);
  for (const [label, w, h] of [
    ["Phone", 393, 852],
    ["Landscape", 852, 393],
    ["iPad", 1180, 820],
  ] as const) {
    await p.getByTitle(label, { exact: true }).click();
    expect(
      await p
        .locator(".frame")
        .evaluate((el) => [el.clientWidth, el.clientHeight]),
    ).toEqual([w, h]);
  }
  await p.getByText("Document & history").click();
  const before = await doc(p);
  await p.locator("textarea").fill("{}");
  await button(p, "Apply JSON").click();
  await expect(p.locator("aside .danger")).toContainText("Expected mapping");
  await button(p, "Revert").click();
  expect(await doc(p)).toEqual(before);
});
