import { expect, test, type Locator } from "@playwright/test";

// The selected parameter or effect curve can be drawn over the audio card's
// waveform, on the shared timeline axis, and is remembered across sessions.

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

/** Number of non-transparent pixels currently painted on a canvas. */
function painted(canvas: Locator) {
  return canvas.evaluate((c: HTMLCanvasElement) => {
    const ctx = c.getContext("2d");
    if (!ctx || !c.width || !c.height) return 0;
    const data = ctx.getImageData(0, 0, c.width, c.height).data;
    let count = 0;
    for (let i = 3; i < data.length; i += 4) if (data[i] > 0) count++;
    return count;
  });
}

/** Most common opaque pixel colour currently painted on a canvas. */
function strokeColor(canvas: Locator) {
  return canvas.evaluate((c: HTMLCanvasElement) => {
    const ctx = c.getContext("2d");
    if (!ctx || !c.width || !c.height) return "";
    const data = ctx.getImageData(0, 0, c.width, c.height).data;
    const counts = new Map<string, number>();
    for (let i = 0; i < data.length; i += 4) {
      if (data[i + 3] < 250) continue;
      const key = `${data[i]},${data[i + 1]},${data[i + 2]}`;
      counts.set(key, (counts.get(key) ?? 0) + 1);
    }
    let best = "",
      top = 0;
    for (const [key, count] of counts)
      if (count > top) {
        best = key;
        top = count;
      }
    return best;
  });
}

async function aligned(a: Locator, b: Locator) {
  const [ra, rb] = await Promise.all([a.boundingBox(), b.boundingBox()]);
  if (!ra || !rb) return false;
  return (
    Math.abs(ra.x - rb.x) <= 1 &&
    Math.abs(ra.y - rb.y) <= 1 &&
    Math.abs(ra.width - rb.width) <= 1 &&
    Math.abs(ra.height - rb.height) <= 1
  );
}

test("overlays the selected curve on the waveform, aligning at full zoom, and remembers the toggle", async ({
  page,
}) => {
  page.on("pageerror", (error) => {
    throw error;
  });
  await page.goto("/?desktop");
  await expect(page.locator("main.dtRoot")).toBeVisible();
  const timeline = page.getByRole("region", { name: "Timeline" });
  const toggle = timeline.getByRole("button", { name: "Curve on waveform" });

  // A 4-second track beside a 3-second show.
  const chooser = page.waitForEvent("filechooser");
  await timeline.getByRole("button", { name: "Add audio" }).click();
  await (
    await chooser
  ).setFiles({
    name: "song.wav",
    mimeType: "audio/wav",
    buffer: silentWav(4),
  });
  const wave = page.getByTestId("audio-waveform");
  await expect(wave).toBeVisible();
  // No animation rows yet, so there is nothing to overlay.
  await expect(toggle).toBeDisabled();

  await timeline.getByRole("button", { name: /Add Scene 1/ }).click();
  await expect(timeline.locator(".dkClip")).toHaveCount(1);
  const inspector = page.locator('[data-dock="right"]');
  await inspector.getByRole("tab", { name: "Tune" }).click();
  await page.locator(".tuner").getByTitle("Precision mixer").click();
  const animate = (name: RegExp) =>
    inspector
      .locator(".tuner .dtAnimate")
      .and(page.getByRole("button", { name }));
  await animate(/Animate .*opacity/i).click();
  await animate(/Animate .*brightness/i).click();
  await expect(timeline.locator(".dkLaneRow")).toHaveCount(2);
  await expect(toggle).toBeEnabled();

  // Click the clip to clear the lane selection, then switch the overlay on:
  // it picks the first row so a curve shows straight away.
  await timeline.locator(".dkClipBody").first().click();
  await expect(timeline.locator(".dkLaneRow").first()).toHaveAttribute(
    "data-selected",
    "false",
  );
  await toggle.click();
  await expect(toggle).toHaveAttribute("aria-pressed", "true");
  const overlay = page.getByTestId("audio-curve-overlay");
  await expect(overlay).toBeVisible();
  await expect(overlay).toHaveAttribute("data-overlay-label", "Opacity");
  await expect(page.getByTestId("audio-overlay-label")).toHaveText("Opacity");
  await expect(timeline.locator(".dkLaneRow").first()).toHaveAttribute(
    "data-selected",
    "true",
  );
  await expect.poll(() => painted(overlay)).toBeGreaterThan(0);
  expect(await aligned(overlay, wave)).toBe(true);

  // Picking the other row swaps the curve drawn over the song.
  await timeline
    .getByRole("group", { name: "Brightness", exact: true })
    .getByRole("button", { name: "Brightness", exact: true })
    .click();
  await expect(overlay).toHaveAttribute("data-overlay-label", "Brightness");
  await expect(page.getByTestId("audio-overlay-label")).toHaveText(
    "Brightness",
  );

  // Picking a new accent colour repaints the drawn curve right away.
  await expect.poll(() => strokeColor(overlay)).toBe("216,255,62");
  await page.getByRole("button", { name: "Apex Mapper menu" }).click();
  await page
    .getByRole("menu", { name: "Apex Mapper" })
    .getByRole("menuitem", { name: "Appearance & Accent" })
    .click();
  await page
    .getByRole("radio", { name: "Accent #22D3EE", exact: true })
    .click();
  await page.keyboard.press("Escape");
  await expect.poll(() => strokeColor(overlay)).toBe("34,211,238");

  // Full zoom and a scroll: the visible slice stays painted and aligned.
  const slider = page.getByRole("slider", { name: "Timeline zoom" });
  await slider.focus();
  await page.keyboard.press("End");
  await expect(slider).toHaveAttribute("aria-valuetext", "480 px per second");
  const scroller = timeline.locator(".dkTlScroll");
  const before = (await overlay.boundingBox())!.x;
  await scroller.evaluate((el) => {
    el.scrollLeft = 500;
  });
  await expect
    .poll(async () => Math.abs((await overlay.boundingBox())!.x - before))
    .toBeGreaterThan(1);
  await expect.poll(() => painted(overlay)).toBeGreaterThan(0);
  expect(await aligned(overlay, wave)).toBe(true);
  expect(
    await page.evaluate(() =>
      localStorage.getItem("mapper.timeline.waveOverlay.v1"),
    ),
  ).toBe("1");

  // Turning it off removes the curve and remembers the choice.
  await toggle.click();
  await expect(toggle).toHaveAttribute("aria-pressed", "false");
  await expect(overlay).toHaveCount(0);
  await expect(page.getByTestId("audio-overlay-label")).toHaveCount(0);
  expect(
    await page.evaluate(() =>
      localStorage.getItem("mapper.timeline.waveOverlay.v1"),
    ),
  ).toBe("0");
});
