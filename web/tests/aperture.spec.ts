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
  await page.goto("/?mockup");
  await page.getByTitle("Fluid").click();
  await page.getByTitle("Workbench", { exact: true }).click();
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
  // Opening a clip's curves adds nothing on its own.
  await expect(p.locator(".automation > svg")).toHaveCount(0);
  expect((await doc(p)).play.show.clips[0].apexParamLanes).toHaveLength(0);
  await p.getByLabel("Add parameter curve").selectOption("hue");
  await p.locator(".automation > svg").click({ position: { x: 48, y: 64 } });
  expect(
    (await doc(p)).play.show.clips[0].apexParamLanes[0].keyframes,
  ).toHaveLength(3);
  // Effect curves leave the scene's effects alone and take tap-to-add points too.
  const fxBefore = (await doc(p)).play.show.scenes[0].slots[0].fxStack.map(
    (f) => f.kind,
  );
  await p
    .getByLabel("Add effect curve")
    .selectOption({ label: "Kaleidoscope Slices" });
  await p.locator(".automation > svg").click({ position: { x: 48, y: 8 } });
  const added = (await doc(p)).play.show;
  expect(added.scenes[0].slots[0].fxStack.map((f) => f.kind)).toEqual(fxBefore);
  expect(added.clips[0].apexFXLanes![0]).toMatchObject({
    effect: "fx_kaleido",
    key: "slices",
  });
  expect(added.clips[0].apexFXLanes![0].keyframes).toHaveLength(3);
  await expect(
    button(p.locator(".automation"), "Kaleidoscope Slices"),
  ).toBeVisible();
  await p.getByLabel("Scrub show").fill("1440");
  await button(p, "Split").click();
  expect((await doc(p)).play.show.clips[1].apexFXLanes).toHaveLength(1);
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
  await p.getByTitle("Fluid").click();
  await p.getByTitle("Workbench", { exact: true }).click();
  expect((await doc(p)).play.show.clips).toHaveLength(2);
});
test("curve bends: handle drag is one undo step, double-tap resets, inserts keep bends, flatten clears", async ({
  page: p,
}) => {
  await mode(p, "Show");
  await p.locator(".addScene").click();
  await button(p.locator(".clipActions"), "Curves").click();
  await p.getByLabel("Add parameter curve").selectOption("hue");
  const svg = p.locator(".automation > svg"),
    keys = async () =>
      (await doc(p)).play.show.clips[0].apexParamLanes[0].keyframes;
  // A flat curve has nothing to bend.
  await expect(svg.locator("[data-bend]")).toHaveCount(0);
  await svg.click({ position: { x: 48, y: 4 } });
  await expect(svg.locator("[data-bend]")).toHaveCount(2);
  const handle = svg.locator(`[data-bend="${(await keys())[1].id}"]`);
  const before = (await handle.boundingBox())!;
  expect(before.width).toBeCloseTo(before.height, 0);
  await drag(p, handle, 0, -30);
  const bent = (await keys())[1].bend!;
  expect(Math.abs(bent)).toBeGreaterThan(0.1);
  expect(await keys()).toHaveLength(3);
  expect((await handle.boundingBox())!.y).toBeLessThan(before.y - 20);
  // The whole drag is one undo step.
  await p.keyboard.press("Control+z");
  expect((await keys())[1].bend).toBeUndefined();
  await drag(p, handle, 0, -30);
  expect((await keys())[1].bend).toBeCloseTo(bent, 1);
  // Tapping empty space adds a key and leaves the bent segment alone.
  const r = (await svg.boundingBox())!;
  await svg.click({ position: { x: r.width * 0.9, y: r.height - 4 } });
  expect(await keys()).toHaveLength(4);
  expect((await keys())[1].bend).toBeCloseTo(bent, 1);
  // Double-tap resets the bend as its own step and inserts nothing.
  await handle.dblclick();
  expect(await keys()).toHaveLength(4);
  expect((await keys())[1].bend).toBeUndefined();
  await p.keyboard.press("Control+z");
  expect((await keys())[1].bend).toBeCloseTo(bent, 1);
  await button(p, "Flatten").click();
  expect((await keys()).every((k) => k.bend === undefined)).toBe(true);
  await expect(svg.locator("[data-bend]")).toHaveCount(0);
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

test("two-finger double tap uses the gap between releases and presses", async ({
  page: p,
}) => {
  await mode(p, "Stage");
  const f = (await p.locator(".frame").boundingBox())!;
  // Let the stage re-measure after the workbench reserved its gutter.
  await p.evaluate(
    () =>
      new Promise((r) => requestAnimationFrame(() => requestAnimationFrame(r))),
  );
  const session = await p.context().newCDPSession(p);
  for (let i = 0; i < 2; i++) {
    await session.send("Input.dispatchTouchEvent", {
      type: "touchStart",
      touchPoints: [
        { x: f.x + f.width * 0.35, y: f.y + f.height * 0.21, id: 0 },
        { x: f.x + f.width * 0.41, y: f.y + f.height * 0.21, id: 1 },
      ],
    });
    await session.send("Input.dispatchTouchEvent", {
      type: "touchEnd",
      touchPoints: [],
    });
  }
  await expect(p.locator(".restore")).toBeVisible();
  await p.locator(".restore").click();
  await expect(p.locator(".orb")).toBeVisible();
});
test("drag-to-patch, XY changes, raw wipe, FX crossing and recovery reset", async ({
  page: p,
}) => {
  const slot = p.locator(".slot.active");
  const r = (await slot.boundingBox())!,
    frame = (await p.locator(".frame").boundingBox())!;
  const target = {
    x: frame.x + frame.width * 0.5,
    y: frame.y + frame.height * 0.4,
  };
  await drag(
    p,
    slot,
    target.x - r.x - r.width / 2,
    target.y - r.y - r.height / 2,
  );
  expect((await doc(p)).play.slots[0].selectedWarpIDs).toHaveLength(2);
  await button(p.locator(".deckTools"), "Tune").click();
  await drag(p, p.locator(".pad"), 25, 21);
  expect((await doc(p)).play.slots[0].apexAdjust.hue).toBeGreaterThan(0.5);
  await button(p, "Split").click();
  const wipe = p.locator(".wipe");
  await expect(wipe).toBeVisible();
  const x = (await wipe.boundingBox())!.x;
  await drag(p, wipe, 35, 0);
  expect((await wipe.boundingBox())!.x).toBeGreaterThan(x + 20);
  await button(p, "Projector").click();
  await button(p, "Close tuner").click();
  await button(p.locator(".deckTools"), "FX").click();
  await p.getByTitle("Add pre-crop effect").click();
  await button(p, "Tile").click();
  const tile = p.locator("[data-node]").first(),
    a = (await tile.boundingBox())!,
    b = (await p.locator(".gate").boundingBox())!;
  await drag(p, tile, b.x + b.width + 15 - a.x - a.width / 2, 0);
  expect((await doc(p)).play.slots[0].fxCropSplitIndex).toBe(0);
  await p.getByTitle("About FX and crop").click();
  await expect(p.locator("canvas[data-example]")).toHaveCount(2);
  await button(p, "Close effects").click();
  await p.getByText("Simulations & recovery").click();
  await button(p, "Simulate corrupt recovery").click();
  expect((await doc(p)).play.slots[0].fxStack.length).toBe(0);
  await p.keyboard.press("Control+z");
  expect((await doc(p)).play.slots[0].fxStack.length).toBe(1);
  await button(p, "Clear recovery").click();
  await p.reload();
  await p.getByTitle("Fluid").click();
  await p.getByTitle("Workbench", { exact: true }).click();
  expect((await doc(p)).play.slots[0].fxStack.length).toBe(0);
});

test("imported photo survives as metadata, reports missing media after reload and opens replacement", async ({
  page: p,
}) => {
  const png = Buffer.from(
    await p.evaluate(() => {
      const c = document.createElement("canvas");
      const ctx = c.getContext("2d")!;
      ctx.fillStyle = "#ff2020";
      ctx.fillRect(0, 0, c.width, c.height);
      return c.toDataURL().split(",")[1];
    }),
    "base64",
  );
  await button(p.locator(".deckTools"), "Vault").click();
  await p
    .locator(".vault input[type=file]")
    .setInputFiles({ name: "wall.png", mimeType: "image/png", buffer: png });
  await expect(p.locator(".vault")).toHaveCount(0);
  for (const target of [".stage", "#projector"])
    await expect
      .poll(() =>
        p.locator(target).evaluate((el: HTMLCanvasElement) => {
          const c = el.getContext("2d")!;
          const [r, g] = c.getImageData(
            el.width / 2,
            el.height * 0.41,
            1,
            1,
          ).data;
          return r - g;
        }),
      )
      .toBeGreaterThan(100);
  const s = (await doc(p)).play.slots[0];
  expect(s.input).toMatchObject({
    kind: "image",
    name: "wall.png",
    ext: "png",
  });
  await expect
    .poll(() => p.evaluate(() => localStorage.getItem("aperture.mapping.v1")))
    .toContain("wall.png");
  await p.reload();
  await p.getByTitle("Fluid").click();
  await p.getByTitle("Workbench", { exact: true }).click();
  await expect(p.locator(".missing")).toContainText("wall.png");
  await button(p, "Replace").click();
  await p.getByPlaceholder("Search visuals").fill("warp stars");
  await button(p, "Warp Stars").click();
  await expect(p.locator(".missing")).toHaveCount(0);
  expect((await doc(p)).play.slots[0].input.kind).toBe("shader");
});
test("slot spine stays vertical and one scrub creates one undo entry", async ({
  page: p,
}) => {
  await p.locator(".slot.active").click();
  await button(p, "Duplicate").click();
  await button(p, "Duplicate").click();
  await button(p, "Close").click();
  const list = p.locator(".slotScroll .slot");
  const a = (await list.first().boundingBox())!,
    b = (await list.last().boundingBox())!;
  expect(a.x).toBeCloseTo(b.x, 1);
  expect(b.y - a.y).toBeGreaterThan(100);
  expect((await doc(p)).play.activeSlotIndex).toBe(2);
  await drag(p, list.last(), 0, -123);
  expect((await doc(p)).play.activeSlotIndex).toBe(0);
  await p.keyboard.press("Control+z");
  expect((await doc(p)).play.activeSlotIndex).toBe(2);
});

test("portrait capsule switches slots, patches upward, mirrors the orb and leaves the projection clear", async ({
  page: p,
}) => {
  await p.getByTitle("Phone", { exact: true }).click();
  const capsule = p.locator(".capsule"),
    slot = capsule.locator(".slot");
  await expect(slot).toBeVisible();
  await expect(p.locator(".slots")).toHaveCount(0);
  const r = (await p.locator(".frame").boundingBox())!;
  const bottom = r.y + r.height / 2 + (r.width * 9) / 32;
  for (const el of [capsule, p.locator(".deckTools")])
    expect((await el.boundingBox())!.y).toBeGreaterThan(bottom);
  await slot.click();
  await button(p, "Duplicate").click();
  await expect(p.locator(".slotFan button")).toHaveCount(2);
  await button(p.locator(".slotPanel"), "Hide").click();
  const hiddenSlot = p.locator(".slotFan button").last();
  await expect(hiddenSlot).toHaveAccessibleName(/, hidden$/);
  await expect(hiddenSlot.locator("svg")).toBeVisible();
  await button(p.locator(".slotPanel"), "Show").click();
  await expect(hiddenSlot.locator("svg")).toHaveCount(0);
  await p.locator(".slotFan button").first().click();
  await expect(p.locator(".slotFan")).toHaveCount(0);
  expect((await doc(p)).play.activeSlotIndex).toBe(0);
  await drag(p, slot, -54, 0);
  expect((await doc(p)).play.activeSlotIndex).toBe(1);
  await drag(p, slot, 54, 0);
  expect((await doc(p)).play.activeSlotIndex).toBe(0);
  const a = (await slot.boundingBox())!;
  const dx = r.x + r.width / 2 - a.x - a.width / 2,
    dy = r.y + r.height / 2 - a.y - a.height / 2;
  await drag(p, slot, dx, dy - r.width * 0.06);
  const first = (await doc(p)).play.slots[0];
  expect(first.selectedWarpIDs).toHaveLength(2);
  expect(first.fillViewEnabled).toBe(false);
  await drag(p, slot, dx, dy + (r.width * 9) / 32);
  expect((await doc(p)).play.slots[0].fillViewEnabled).toBe(true);
  await drag(p, p.locator(".orb"), -230, 0);
  expect((await capsule.boundingBox())!.x).toBeGreaterThan(r.x + 90);
  await p.getByTitle("Landscape", { exact: true }).click();
  await expect(p.locator(".slots")).toBeVisible();
  await expect(capsule).toHaveCount(0);
});
test("two-finger timeline zoom never reorders or trims after either contact lifts", async ({
  page: p,
}) => {
  await mode(p, "Show");
  await p.locator(".addScene").click();
  await button(p, "Duplicate").click();
  const original = (await doc(p)).play.show.clips;
  const session = await p.context().newCDPSession(p);
  for (const selector of [".clip button:first-child", ".trim"]) {
    const clip = p.locator(".clip").first();
    const before = (await clip.boundingBox())!.width;
    const a = (await p.locator(selector).first().boundingBox())!;
    const one = { x: a.x + a.width / 2, y: a.y + 22, id: 0 },
      two = { ...one, x: one.x + 145, id: 1 };
    await session.send("Input.dispatchTouchEvent", {
      type: "touchStart",
      touchPoints: [one, two],
    });
    await p.waitForTimeout(390);
    await session.send("Input.dispatchTouchEvent", {
      type: "touchMove",
      touchPoints: [
        { ...one, x: one.x + 95 },
        { ...two, x: two.x + 125 },
      ],
    });
    await expect
      .poll(async () => (await clip.boundingBox())!.width)
      .toBeGreaterThan(before);
    // CDP touchEnd lists the contact to release. Keep the original drag alive.
    await session.send("Input.dispatchTouchEvent", {
      type: "touchEnd",
      touchPoints: [{ ...two, x: two.x + 125 }],
    });
    await session.send("Input.dispatchTouchEvent", {
      type: "touchMove",
      touchPoints: [{ ...one, x: one.x + 200 }],
    });
    await session.send("Input.dispatchTouchEvent", {
      type: "touchEnd",
      touchPoints: [],
    });
    expect((await doc(p)).play.show.clips).toEqual(original);
  }
});

test("opacity ring clamps at the top and crop gestures do not trigger global undo", async ({
  page: p,
}) => {
  await button(p.locator(".deckTools"), "Tune").click();
  const pad = (await p.locator(".pad").boundingBox())!;
  const x = pad.x + pad.width / 2,
    y = pad.y + pad.height * 0.04;
  await p.mouse.move(x - 9, y);
  await p.mouse.down();
  await p.mouse.move(x + 9, y, { steps: 4 });
  await p.mouse.up();
  expect((await doc(p)).play.slots[0].opacity).toBe(1);
  await button(p.locator(".tuner"), "Close tuner").click();
  await button(p.locator(".deckTools"), "Crop").click();
  await button(p, "Center").click();
  const session = await p.context().newCDPSession(p);
  const points = (x: number) => [
    { x, y: 490, id: 0 },
    { x: x + 200, y: 490, id: 1 },
  ];
  await session.send("Input.dispatchTouchEvent", {
    type: "touchStart",
    touchPoints: points(380),
  });
  await session.send("Input.dispatchTouchEvent", {
    type: "touchMove",
    touchPoints: points(300),
  });
  await session.send("Input.dispatchTouchEvent", {
    type: "touchEnd",
    touchPoints: [],
  });
  await expect(p.locator(".cropMenu")).toBeVisible();
  expect((await doc(p)).play.slots[0].cropRect.w).toBeCloseTo(0.5);
});

test("small portrait phones keep the tool arc clear of 16:9 output and the orb", async ({
  page: p,
}) => {
  await p.getByTitle("Hide workbench").click();
  for (const [width, height] of [
    [320, 568],
    [375, 667],
    [393, 852],
    [430, 932],
  ]) {
    await p.setViewportSize({ width, height });
    await expect(p.locator(".capsule")).toBeVisible();
    const frame = (await p.locator(".frame").boundingBox())!,
      orb = (await p.locator(".orb").boundingBox())!;
    const bottom = frame.y + frame.height / 2 + (frame.width * 9) / 32;
    for (const el of await p
      .locator(".deckTools button, .capsule button")
      .all()) {
      const b = (await el.boundingBox())!;
      expect(b.width).toBeGreaterThanOrEqual(44);
      expect(b.height).toBeGreaterThanOrEqual(44);
      expect(b.y).toBeGreaterThan(bottom);
      expect(b.x + b.width < orb.x || b.y + b.height < orb.y).toBeTruthy();
    }
  }
});

test("portrait scene return and HUD have separate touch targets", async ({
  page: p,
}) => {
  await p.getByTitle("Phone", { exact: true }).click();
  await mode(p, "Show");
  await p.locator(".addScene").click();
  await p.getByLabel("Scrub show").fill("900");
  await button(p, "Open scene").click();
  const back = button(p, "Return to timeline");
  const hud = p.getByTitle("Hide HUD");
  const a = (await back.boundingBox())!,
    b = (await hud.boundingBox())!;
  expect(b.y).toBeCloseTo(a.y, 1);
  expect(b.x).toBeGreaterThanOrEqual(a.x + a.width);
  await hud.click();
  await p.locator(".restore").click();
  await back.click({ position: { x: 16, y: 22 } });
  await expect(p.getByLabel("Scrub show")).toHaveValue("900");
});

test("timeline accepts touch after releasing the audio row outside the sequencer", async ({
  page: p,
}) => {
  await mode(p, "Show");
  await p.locator(".addScene").click();
  await drag(p, p.locator(".audioRow"), 0, -220);
  const ruler = (await p.locator(".ruler").boundingBox())!;
  const session = await p.context().newCDPSession(p);
  await session.send("Input.dispatchTouchEvent", {
    type: "touchStart",
    touchPoints: [{ x: ruler.x + ruler.width / 2, y: ruler.y + 22 }],
  });
  await session.send("Input.dispatchTouchEvent", {
    type: "touchEnd",
    touchPoints: [],
  });
  await expect(p.getByLabel("Scrub show")).toHaveValue("900", {
    timeout: 1500,
  });
});

test("hides all mockup controls by default and restores them with ?mockup or Shift+M", async ({
  page: p,
}) => {
  for (const url of ["/", "/?focus"]) {
    await p.goto(url);
    await expect(p.locator(".workspace > nav")).toHaveCount(0);
    await expect(p.locator(".workspace > footer")).toHaveCount(0);
    await expect(p.locator("aside")).toHaveCount(0);
    await expect(p.locator(".frame")).toHaveClass(/\bdevice\b/);
    await p.getByLabel("Project vault").click();
    await expect(
      p.getByRole("button", { name: "Workbench", exact: true }),
    ).toHaveCount(0);
    await p.keyboard.press("Escape");
  }
  await p.setViewportSize({ width: 393, height: 852 });
  await expect(p.locator(".frame")).not.toHaveClass(/\bdevice\b/);
  await expect(p.locator(".frame")).toHaveCSS("width", "393px");
  await p.setViewportSize({ width: 1280, height: 720 });
  await p.keyboard.press("Shift+M");
  await expect(p.locator(".workspace > nav")).toBeVisible();
  await expect(p.locator(".workspace > footer")).toBeVisible();
  await p.getByTitle("Workbench", { exact: true }).click();
  await expect(p.locator("aside")).toBeVisible();
  await p.keyboard.press("Shift+M");
  await expect(p.locator(".workspace > nav")).toHaveCount(0);
  await expect(p.locator("aside")).toHaveCount(0);
});
