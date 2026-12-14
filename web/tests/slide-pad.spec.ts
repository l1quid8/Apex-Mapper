import { expect, test, type Page } from "@playwright/test";
import type { Project } from "../src/document";

const focusKey = "apex.focus.mapping.v1";
const saved = (page: Page, key = focusKey): Promise<Project | null> =>
  page.evaluate((k) => JSON.parse(localStorage.getItem(k) || "null"), key);

test.use({
  viewport: { width: 393, height: 852 },
  hasTouch: true,
  isMobile: true,
});

test("Slide 2D pad drags diagonally, updates readout, undoes in one step, and double-click stops", async ({
  page,
}) => {
  page.on("pageerror", (error) => {
    throw error;
  });
  await page.goto("/?focus");
  await expect(page.locator(".focusImage")).toBeVisible();

  await page.getByRole("button", { name: /^FX/ }).click();
  await page.getByRole("button", { name: "Slide", exact: true }).click();

  const pad = page.locator(".slidePadPlane");
  const readout = page.locator(".slidePadHead output");
  await expect(pad).toBeVisible();
  await expect(readout).toHaveText("Left 25");

  // Legacy-compatible initial state: speedY is absent until set (autosave debounces 250ms)
  await expect
    .poll(async () => (await saved(page))?.play.slots[0]?.fxStack.length ?? 0)
    .toBe(1);
  let doc = (await saved(page))!;
  let slide = doc.play.slots[doc.play.activeSlotIndex].fxStack[0];
  expect(slide.params.speed).toBeCloseTo(0.25, 2);
  expect(slide.params.speedY).toBeUndefined();

  // Drag diagonally toward upper-right (picture moves up-right: speed < 0, speedY > 0)
  const box = (await pad.boundingBox())!;
  const startX = box.x + box.width * 0.5;
  const startY = box.y + box.height * 0.5;
  const targetX = box.x + box.width * 0.8;
  const targetY = box.y + box.height * 0.2;

  await page.mouse.move(startX, startY);
  await page.mouse.down();
  await page.mouse.move(targetX, targetY, { steps: 6 });
  await page.mouse.up();

  await expect(readout).toHaveText(/^Up-right \d+$/);
  await expect
    .poll(async () => {
      const d = await saved(page);
      const fx = d?.play.slots[d.play.activeSlotIndex]?.fxStack[0];
      return {
        x: fx?.params.speed ?? 0,
        y: fx?.params.speedY ?? 0,
      };
    })
    .toMatchObject({
      x: expect.any(Number),
      y: expect.any(Number),
    });
  await expect
    .poll(async () => {
      const d = await saved(page);
      return d?.play.slots[d.play.activeSlotIndex]?.fxStack[0]?.params.speedY ?? 0;
    })
    .toBeGreaterThan(0.3);

  doc = (await saved(page))!;
  slide = doc.play.slots[doc.play.activeSlotIndex].fxStack[0];
  expect(slide.params.speed).toBeLessThan(-0.3);
  expect(slide.params.speedY).toBeGreaterThan(0.3);

  // One Undo restores the whole drag back to initial Left 25 with no speedY
  await page.keyboard.press("Meta+z").catch(() => {});
  await expect
    .poll(async () => {
      const d = await saved(page);
      return d?.play.slots[d.play.activeSlotIndex]?.fxStack[0]?.params.speedY;
    })
    .toBeUndefined();
  doc = (await saved(page))!;
  slide = doc.play.slots[doc.play.activeSlotIndex].fxStack[0];
  expect(slide.params.speed).toBeCloseTo(0.25, 2);
  expect(slide.params.speedY).toBeUndefined();

  // Reopen Effects (undo closes open panels) and verify readout + keyboard nudge + double-click stop
  await page.getByRole("button", { name: /^FX/ }).click();
  await expect(readout).toHaveText("Left 25");

  await pad.focus();
  await page.keyboard.press("ArrowUp");
  await page.keyboard.press("ArrowUp");
  await expect(readout).toHaveText("Up-left 25");
  await expect
    .poll(async () => {
      const d = await saved(page);
      return d?.play.slots[d.play.activeSlotIndex]?.fxStack[0]?.params.speedY ?? 0;
    })
    .toBeCloseTo(0.1, 2);

  await pad.dblclick();
  await expect(readout).toHaveText("Stopped");
  await expect
    .poll(async () => {
      const d = await saved(page);
      const fx = d?.play.slots[d.play.activeSlotIndex]?.fxStack[0];
      return [fx?.params.speed, fx?.params.speedY];
    })
    .toEqual([0, 0]);
});

test("WebGL vertical slide moves picture UP when speedY is positive", async ({
  page,
}) => {
  page.on("pageerror", (error) => {
    throw error;
  });
  await page.goto("/?focus");
  await expect(page.locator(".focusImage")).toBeVisible();

  // Verify the transpiled WebGL Slide shader wraps vertically with positive speedY moving pixels UP:
  // Use a split top-black / bottom-bright image on the live GPU renderer via module import.
  const movedUp = await page.evaluate(async () => {
    const gpuMod = "/src/gpu.ts";
    const docMod = "/src/document.ts";
    const { GPU } = await import(/* @vite-ignore */ gpuMod);
    const { preset } = await import(/* @vite-ignore */ docMod);

    // 32x32 image: top half pure red (y < 16), bottom half pure blue (y >= 16)
    const imgCanvas = document.createElement("canvas");
    imgCanvas.width = 32;
    imgCanvas.height = 32;
    const ictx = imgCanvas.getContext("2d")!;
    ictx.fillStyle = "#ff0000";
    ictx.fillRect(0, 0, 32, 16);
    ictx.fillStyle = "#0000ff";
    ictx.fillRect(0, 16, 32, 16);
    const img = new Image();
    img.src = imgCanvas.toDataURL();
    await new Promise<void>((res) => {
      img.onload = () => res();
    });

    const doc = preset(2); // Calibration Quad covering full frame
    doc.mapping.warpViews[0].points = [
      { x: 0, y: 0 },
      { x: 1, y: 0 },
      { x: 1, y: 1 },
      { x: 0, y: 1 },
    ];
    const slot = doc.play.slots[0];
    slot.input = { kind: "image", name: "split-test" };
    slot.apexAdjust = {
      speed: 0.5,
      density: 0.5,
      hue: 0,
      saturation: 0.5,
      brightness: 0.5,
      glow: 0,
      solidColorHex: "",
    };
    slot.fxCropSplitIndex = 0;
    slot.fxStack = [
      {
        kind: "fx_slide",
        isEnabled: true,
        params: { speed: 0, speedY: 0.25, intensity: 1 },
      },
    ];

    const gpu = new GPU();
    const media = new Map<string, HTMLImageElement>([["split-test", img]]);
    // At t = 0, y = 40% from top (red half).
    // At t = 1 with speedY = +0.25, uv.y = 0.40 samples uv.y = 0.65 (bottom blue half moved UP into y = 40%!).
    gpu.render(doc, 64, 64, 0, media);
    const out = document.createElement("canvas");
    out.width = 64;
    out.height = 64;
    const octx = out.getContext("2d")!;
    octx.drawImage(gpu.canvas, 0, 0);
    const px0 = octx.getImageData(32, 24, 1, 1).data; // y=24 is 37.5% from top (red)

    gpu.render(doc, 64, 64, 1.0, media);
    octx.drawImage(gpu.canvas, 0, 0);
    const px1 = octx.getImageData(32, 24, 1, 1).data; // after +0.25 shift, samples 62.5% from top (blue)

    return {
      t0: [px0[0], px0[1], px0[2]],
      t1: [px1[0], px1[1], px1[2]],
    };
  });

  expect(movedUp.t0[0]).toBeGreaterThan(200); // red at t=0
  expect(movedUp.t0[2]).toBeLessThan(30);
  expect(movedUp.t1[2]).toBeGreaterThan(200); // blue moved UP into top half at t=1
  expect(movedUp.t1[0]).toBeLessThan(30);
});
