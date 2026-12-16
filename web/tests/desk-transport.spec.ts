import { expect, test, type Page } from "@playwright/test";
import type { Studio } from "../src/store";

type LabWindow = Window & { labApp: Studio };

const state = (page: Page) =>
  page.evaluate(() => {
    const app = (window as unknown as LabWindow).labApp;
    return {
      playing: app.isPlaying,
      looping: app.isLooping,
      preview: app.isTimelinePreviewActive,
      playhead: app.playheadTicks,
      durations: app.doc.play.show.clips.map((c) => c.durationTicks),
      undo: app.undoStack.length,
    };
  });

async function open(page: Page) {
  page.on("pageerror", (error) => {
    throw error;
  });
  await page.goto("/?desktop&lab=transport");
  await expect(page.getByRole("timer", { name: "Playhead" })).toHaveText(
    "0:00.00 / 0:03.00",
  );
}

test("play starts the show preview and pause stops it", async ({ page }) => {
  await open(page);
  const transport = page.getByRole("group", { name: "Transport" });
  await expect(transport).toBeVisible();
  const play = transport.getByRole("button", { name: "Play" });
  await play.click();
  expect(await state(page)).toMatchObject({ playing: true, preview: true });
  const pause = transport.getByRole("button", { name: "Pause" });
  await expect(pause).toBeVisible();
  await pause.click();
  expect((await state(page)).playing).toBe(false);
  await expect(transport.getByRole("button", { name: "Play" })).toBeVisible();
});

test("play at the end rewinds to the start first", async ({ page }) => {
  await open(page);
  await page.evaluate(() => {
    const app = (window as unknown as LabWindow).labApp;
    app.playheadTicks = 1800;
    app.refresh();
  });
  const timer = page.getByRole("timer", { name: "Playhead" });
  await expect(timer).toHaveText("0:03.00 / 0:03.00");
  await page.getByRole("button", { name: "Play" }).click();
  expect(await state(page)).toMatchObject({
    playing: true,
    preview: true,
    playhead: 0,
  });
  await expect(timer).toHaveText("0:00.00 / 0:03.00");
});

test("play mid-show keeps the playhead where it is", async ({ page }) => {
  await open(page);
  await page.evaluate(() => {
    const app = (window as unknown as LabWindow).labApp;
    app.playheadTicks = 900;
    app.refresh();
  });
  await expect(page.getByRole("timer", { name: "Playhead" })).toHaveText(
    "0:01.50 / 0:03.00",
  );
  await page.getByRole("button", { name: "Play" }).click();
  expect(await state(page)).toMatchObject({ playing: true, playhead: 900 });
});

test("restart jumps to zero and loop toggles", async ({ page }) => {
  await open(page);
  await page.evaluate(() => {
    const app = (window as unknown as LabWindow).labApp;
    app.playheadTicks = 1200;
    app.refresh();
  });
  await page.getByRole("button", { name: "Restart" }).click();
  expect(await state(page)).toMatchObject({ playhead: 0, preview: true });

  const loop = page.getByRole("button", { name: "Loop" });
  await expect(loop).toHaveAttribute("aria-pressed", "false");
  await loop.click();
  await expect(loop).toHaveAttribute("aria-pressed", "true");
  expect((await state(page)).looping).toBe(true);
  await loop.click();
  await expect(loop).toHaveAttribute("aria-pressed", "false");
  expect((await state(page)).looping).toBe(false);
});

test("the transport works from the keyboard", async ({ page }) => {
  await open(page);
  await page.getByRole("button", { name: "Restart" }).focus();
  await page.keyboard.press("Tab");
  await expect(page.getByRole("button", { name: "Play" })).toBeFocused();
  await page.keyboard.press("Enter");
  expect((await state(page)).playing).toBe(true);
  await expect(page.getByRole("button", { name: "Pause" })).toBeFocused();
  await page.keyboard.press("Space");
  expect((await state(page)).playing).toBe(false);
  await page.keyboard.press("Tab");
  await expect(page.getByRole("button", { name: "Loop" })).toBeFocused();
  await page.keyboard.press("Space");
  await expect(page.getByRole("button", { name: "Loop" })).toHaveAttribute(
    "aria-pressed",
    "true",
  );
});

test("an empty timeline disables play and restart", async ({ page }) => {
  await open(page);
  await page.evaluate(() => {
    const app = (window as unknown as LabWindow).labApp;
    app.doc.play.show.clips = [];
    app.refresh();
  });
  await expect(page.getByRole("timer", { name: "Playhead" })).toHaveText(
    "0:00.00 / 0:00.00",
  );
  await expect(page.getByRole("button", { name: "Play" })).toBeDisabled();
  await expect(page.getByRole("button", { name: "Restart" })).toBeDisabled();
  await expect(page.getByRole("button", { name: "Loop" })).toBeEnabled();
  expect((await state(page)).playing).toBe(false);
});

test("the duration field commits valid text and restores junk", async ({
  page,
}) => {
  await open(page);
  const field = page.getByRole("textbox", { name: "Clip duration" });
  await expect(field).toHaveValue("3.00");
  const before = (await state(page)).undo;

  await field.fill("1:02.5");
  await field.press("Enter");
  await expect(field).toHaveValue("62.50");
  expect(await state(page)).toMatchObject({
    durations: [37500],
    undo: before + 1,
  });
  await expect(page.getByRole("timer", { name: "Playhead" })).toHaveText(
    "0:00.00 / 1:02.50",
  );

  await field.fill("90f");
  await field.blur();
  await expect(field).toHaveValue("3.00");
  expect((await state(page)).durations).toEqual([1800]);

  await field.fill("soon");
  await expect(field).toHaveAttribute("aria-invalid", "true");
  await field.press("Enter");
  await expect(field).toHaveValue("3.00");
  await expect(field).toHaveAttribute("aria-invalid", "false");
  expect((await state(page)).durations).toEqual([1800]);

  await field.fill("7");
  await expect(field).toHaveAttribute("aria-invalid", "false");
  await field.press("Escape");
  await expect(field).toHaveValue("3.00");
  expect((await state(page)).durations).toEqual([1800]);

  await field.fill("-2");
  await field.blur();
  await expect(field).toHaveValue("3.00");
  expect((await state(page)).durations).toEqual([1800]);

  // Below the minimum (60 ticks = 0.1 s) clamps rather than rejects.
  await field.fill("0.02");
  await field.press("Enter");
  await expect(field).toHaveValue("0.10");
  expect((await state(page)).durations).toEqual([60]);
});

test("arrow keys step the duration by a frame or a second", async ({
  page,
}) => {
  await open(page);
  const field = page.getByRole("textbox", { name: "Clip duration" });
  await field.focus();
  await page.keyboard.press("ArrowUp");
  await expect(field).toHaveValue("3.03");
  expect((await state(page)).durations).toEqual([1820]);
  await page.keyboard.press("Shift+ArrowUp");
  await expect(field).toHaveValue("4.03");
  await page.keyboard.press("Shift+ArrowDown");
  await page.keyboard.press("ArrowDown");
  await expect(field).toHaveValue("3.00");
  expect((await state(page)).durations).toEqual([1800]);
  for (let i = 0; i < 4; i++) await page.keyboard.press("Shift+ArrowDown");
  await expect(field).toHaveValue("0.10");
  expect((await state(page)).durations).toEqual([60]);

  // Undo puts the field back on the document's value.
  await page.evaluate(() => (window as unknown as LabWindow).labApp.undo());
  await expect(field).not.toHaveValue("0.10");
});
