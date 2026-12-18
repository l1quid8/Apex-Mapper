import { expect, test, type Locator, type Page } from "@playwright/test";

// Timeline rows resize by dragging their bottom edge: the audio card and every
// effect row, freely between the row's minimum and 480px.

/** A silent mono 16-bit PCM WAV of the given length. */
function silentWav(seconds: number, rate = 8000): Buffer {
  const samples = Math.round(seconds * rate),
    data = samples * 2,
    b = Buffer.alloc(44 + data);
  b.write("RIFF", 0);
  b.writeUInt32LE(36 + data, 4);
  b.write("WAVE", 8);
  b.write("fmt ", 12);
  b.writeUInt32LE(16, 16);
  b.writeUInt16LE(1, 20);
  b.writeUInt16LE(1, 22);
  b.writeUInt32LE(rate, 24);
  b.writeUInt32LE(rate * 2, 28);
  b.writeUInt16LE(2, 32);
  b.writeUInt16LE(16, 34);
  b.write("data", 36);
  b.writeUInt32LE(data, 40);
  return b;
}

async function heightOf(loc: Locator) {
  const box = await loc.boundingBox();
  if (!box) throw new Error("element has no bounding box");
  return box.height;
}

async function drag(page: Page, handle: Locator, dy: number) {
  // A row taller than the timeline's scroll viewport moves the handle below
  // the fold; scroll it back into view before the next drag.
  await handle.scrollIntoViewIfNeeded();
  const b = (await handle.boundingBox())!;
  const x = b.x + b.width / 2,
    y = b.y + b.height / 2;
  await page.mouse.move(x, y);
  await page.mouse.down();
  await page.mouse.move(x, y + dy / 2, { steps: 4 });
  await page.mouse.move(x, y + dy, { steps: 4 });
  await page.mouse.up();
}

const now = async (s: Locator) => Number(await s.getAttribute("aria-valuenow"));

test.describe("audio row", () => {
  test.beforeEach(async ({ page }) => {
    page.on("pageerror", (error) => {
      throw error;
    });
    await page.goto("/?desktop&lab=audio-row");
    await expect(
      page.getByRole("group", { name: "Audio track" }),
    ).toBeVisible();
  });

  test("drags taller, redraws the waveform at the new height, and resets", async ({
    page,
  }) => {
    const chooser = page.waitForEvent("filechooser");
    await page.getByRole("button", { name: "Add audio" }).click();
    await (
      await chooser
    ).setFiles({
      name: "silence.wav",
      mimeType: "audio/wav",
      buffer: silentWav(2),
    });
    const wave = page.getByTestId("audio-waveform");
    await expect(wave).toBeVisible();

    const track = page.getByRole("group", { name: "Audio track" });
    const header = page.getByRole("group", { name: "Audio header" });
    const handle = page.getByRole("separator", {
      name: "Resize audio track",
    });
    await expect(handle).toHaveAttribute("aria-orientation", "horizontal");
    await expect(handle).toHaveAttribute("aria-valuemin", "32");
    await expect(handle).toHaveAttribute("aria-valuemax", "480");
    expect(await now(handle)).toBe(32);
    expect(await heightOf(track)).toBe(32);
    expect(await heightOf(header)).toBe(32);

    await drag(page, handle, 140);
    await expect.poll(() => heightOf(track)).toBeCloseTo(172, 0);
    expect(await heightOf(header)).toBeCloseTo(172, 0);
    expect(await now(handle)).toBe(Math.round(await heightOf(track)));
    // The canvas backing store matches its new CSS height, so the waveform
    // was redrawn instead of stretched from the old 24px card.
    const box = (await wave.boundingBox())!;
    const backing = await wave.evaluate((c: HTMLCanvasElement) => ({
      height: c.height,
      dpr: window.devicePixelRatio || 1,
    }));
    expect(box.height).toBeGreaterThan(150);
    expect(backing.height).toBeGreaterThan(150);
    expect(backing.height).toBeCloseTo(box.height * backing.dpr, 0);

    await handle.dblclick();
    await expect.poll(() => heightOf(track)).toBeCloseTo(32, 0);
    expect(await heightOf(header)).toBeCloseTo(32, 0);
  });

  test("clamps to 32…480px and resizes from the keyboard", async ({ page }) => {
    const track = page.getByRole("group", { name: "Audio track" });
    const handle = page.getByRole("separator", {
      name: "Resize audio track",
    });
    await drag(page, handle, -120);
    await expect.poll(() => heightOf(track)).toBeCloseTo(32, 0);
    await drag(page, handle, 900);
    await expect.poll(() => heightOf(track)).toBeCloseTo(480, 0);

    await handle.focus();
    await page.keyboard.press("ArrowUp");
    expect(await now(handle)).toBe(472);
    await page.keyboard.press("ArrowDown");
    expect(await now(handle)).toBe(480);
    await page.keyboard.press("Shift+ArrowUp");
    expect(await now(handle)).toBe(448);
    await page.keyboard.press("Home");
    expect(await now(handle)).toBe(32);
    await page.keyboard.press("End");
    expect(await now(handle)).toBe(480);
    await page.keyboard.press("Enter");
    expect(await now(handle)).toBe(32);
    await expect.poll(() => heightOf(track)).toBeCloseTo(32, 0);
  });
});

test.describe("effect rows", () => {
  const timeline = (page: Page) =>
    page.getByRole("region", { name: "Timeline" });

  test.beforeEach(async ({ page }) => {
    page.on("pageerror", (error) => {
      throw error;
    });
    await page.goto("/?desktop");
    await expect(page.locator("main.dtRoot")).toBeVisible();
    // Add a clip and key its opacity so one effect row exists.
    await timeline(page)
      .getByRole("button", { name: /Add Scene 1/ })
      .click();
    const inspector = page.locator('[data-dock="right"]');
    await inspector.getByRole("tab", { name: "Tune" }).click();
    await inspector
      .locator(".tuner .dtAnimate")
      .and(page.getByRole("button", { name: /Animate .*opacity/i }))
      .click();
    await expect(timeline(page).locator(".dkLaneRow")).toHaveCount(1);
  });

  test("dragging the row edge expands the curve freely, and the caret toggles", async ({
    page,
  }) => {
    const row = timeline(page).locator(".dkLaneRow").first();
    const head = timeline(page).locator(".dkTlHeadCell").first();
    const handle = page.getByRole("separator", { name: "Resize Opacity row" });
    const caret = timeline(page)
      .getByRole("group", { name: "Opacity", exact: true })
      .getByRole("button", { name: "Expand Opacity" });
    await expect(row).toHaveAttribute("data-expanded", "false");
    expect(await heightOf(row)).toBe(26);
    expect(await heightOf(head)).toBe(26);
    await expect(handle).toHaveAttribute("aria-valuemin", "26");
    await expect(handle).toHaveAttribute("aria-valuemax", "480");

    await drag(page, handle, 94);
    await expect.poll(() => heightOf(row)).toBeCloseTo(120, 0);
    await expect(row).toHaveAttribute("data-expanded", "true");
    expect(await heightOf(head)).toBeCloseTo(120, 0);
    await expect(row.locator(".dkLaneCurve")).toHaveCount(1);
    await expect(caret).toHaveAttribute("aria-expanded", "true");

    // No snapping to the default: drag further and the plot follows.
    await drag(page, handle, 120);
    await expect.poll(() => heightOf(row)).toBeCloseTo(240, 0);
    expect(await heightOf(head)).toBeCloseTo(240, 0);
    expect(await now(handle)).toBe(Math.round(await heightOf(row)));

    // The caret still collapses to one thin row and reopens at the default.
    await caret.click();
    await expect.poll(() => heightOf(row)).toBeCloseTo(26, 0);
    await expect(row).toHaveAttribute("data-expanded", "false");
    expect(await heightOf(head)).toBeCloseTo(26, 0);
    await caret.click();
    await expect.poll(() => heightOf(row)).toBeCloseTo(120, 0);
    await expect(row).toHaveAttribute("data-expanded", "true");

    // Double-click returns a dragged row to its default height.
    await drag(page, handle, 100);
    await expect.poll(() => heightOf(row)).toBeCloseTo(220, 0);
    await handle.dblclick();
    await expect.poll(() => heightOf(row)).toBeCloseTo(120, 0);
  });

  test("keyboard arrows expand a collapsed row and clamp it", async ({
    page,
  }) => {
    const row = timeline(page).locator(".dkLaneRow").first();
    const handle = page.getByRole("separator", { name: "Resize Opacity row" });
    await expect(row).toHaveAttribute("data-expanded", "false");
    await handle.focus();
    // Growing downward opens the curve even without pressing the caret.
    await page.keyboard.press("ArrowDown");
    expect(await now(handle)).toBe(34);
    await expect(row).toHaveAttribute("data-expanded", "true");
    await expect(row.locator(".dkLaneCurve")).toHaveCount(1);
    await page.keyboard.press("Shift+ArrowDown");
    expect(await now(handle)).toBe(66);
    await page.keyboard.press("End");
    expect(await now(handle)).toBe(480);
    await page.keyboard.press("Home");
    expect(await now(handle)).toBe(26);
    await expect(row).toHaveAttribute("data-expanded", "false");
  });
});
