import { expect, test } from "@playwright/test";

// "Follow song" in the audio header traces the selected curve from the song's
// loudness as ordinary keyframes, in one undoable step.

/** Mono 16-bit PCM WAV: silent for `quiet` seconds, then a loud square wave. */
function stepWav(seconds: number, quiet: number, rate = 8000): Buffer {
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
  for (let i = 0; i < samples; i++)
    b.writeInt16LE(
      i / rate < quiet ? 0 : (i >> 4) % 2 ? 20000 : -20000,
      44 + i * 2,
    );
  return b;
}

test("Follow song traces the selected curve from the song and undoes in one step", async ({
  page,
}) => {
  page.on("pageerror", (error) => {
    throw error;
  });
  await page.goto("/?desktop");
  await expect(page.locator("main.dtRoot")).toBeVisible();
  const timeline = page.getByRole("region", { name: "Timeline" });
  const follow = timeline.getByRole("button", { name: "Follow song" });

  // A 4-second track, silent for its first 1.5 seconds, beside a 3-second show.
  const chooser = page.waitForEvent("filechooser");
  await timeline.getByRole("button", { name: "Add audio" }).click();
  await (
    await chooser
  ).setFiles({
    name: "song.wav",
    mimeType: "audio/wav",
    buffer: stepWav(4, 1.5),
  });
  await expect(page.getByTestId("audio-waveform")).toBeVisible();
  // No curve rows yet, so there is nothing to follow the song.
  await expect(follow).toHaveCount(0);

  await timeline.getByRole("button", { name: /Add Scene 1/ }).click();
  const inspector = page.locator('[data-dock="right"]');
  await inspector.getByRole("tab", { name: "Tune" }).click();
  await page.locator(".tuner").getByTitle("Precision mixer").click();
  await inspector
    .locator(".tuner .dtAnimate")
    .and(page.getByRole("button", { name: /Animate .*opacity/i }))
    .click();
  const row = timeline.getByRole("group", {
    name: "Opacity keyframes",
    exact: true,
  });
  const keys = row.locator(".dkLaneKey");
  await expect(keys).toHaveCount(2);

  // With no curve selected the button explains what it needs.
  await timeline.locator(".dkClipBody").first().click();
  await expect(follow).toBeDisabled();
  await expect(follow).toHaveAttribute(
    "title",
    "Select a curve to make it follow the song",
  );

  await timeline
    .getByRole("group", { name: "Opacity", exact: true })
    .getByRole("button", { name: "Opacity", exact: true })
    .click();
  await expect(follow).toBeEnabled();
  await expect(follow).toHaveAttribute(
    "title",
    "Make the Opacity curve follow the song",
  );
  await follow.click();

  // Silent start sits at 0; the loud part reaches the curve's previous top.
  await expect.poll(() => keys.count()).toBeGreaterThan(2);
  const values = await keys.evaluateAll((els) =>
    els.map((e) => Number(e.getAttribute("aria-valuenow"))),
  );
  expect(values[0]).toBe(0);
  expect(Math.max(...values)).toBeGreaterThan(0.5);
  expect(values.at(-1)).toBe(Math.max(...values));

  // One undo puts the hand-made curve back.
  await page.locator("body").click({ position: { x: 1, y: 1 } });
  await page.keyboard.press("ControlOrMeta+z");
  await expect(keys).toHaveCount(2);
});
