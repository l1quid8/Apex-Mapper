import { expect, test, type Page } from "@playwright/test";

type Track = {
  fileName: string;
  displayName: string;
  durationSeconds: number;
  volume: number;
};
type LabApp = {
  doc: { play: { show: { apexAudioTrack?: Track } } };
  undoStack: { label: string }[];
  grouping: boolean;
};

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
  b.writeUInt16LE(1, 20); // PCM
  b.writeUInt16LE(1, 22); // mono
  b.writeUInt32LE(rate, 24);
  b.writeUInt32LE(rate * 2, 28);
  b.writeUInt16LE(2, 32);
  b.writeUInt16LE(16, 34);
  b.write("data", 36);
  b.writeUInt32LE(data, 40);
  return b;
}

const track = (page: Page) =>
  page.evaluate(
    () =>
      (window as unknown as { labApp: LabApp }).labApp.doc.play.show
        .apexAudioTrack ?? null,
  );
const undoLabels = (page: Page) =>
  page.evaluate(() =>
    (window as unknown as { labApp: LabApp }).labApp.undoStack.map(
      (s) => s.label,
    ),
  );

async function choose(
  page: Page,
  button: string,
  file: { name: string; mimeType: string; buffer: Buffer },
) {
  const chooser = page.waitForEvent("filechooser");
  await page.getByRole("button", { name: button }).click();
  await (await chooser).setFiles(file);
}

test.beforeEach(async ({ page }) => {
  page.on("pageerror", (error) => {
    throw error;
  });
  page.on("dialog", (dialog) => {
    throw new Error("Native dialog opened: " + dialog.message());
  });
  await page.goto("/?desktop&lab=audio-row");
  await expect(page.getByRole("group", { name: "Audio track" })).toBeVisible();
});

test("imports a WAV, draws it on the shared axis and hatches the overrun", async ({
  page,
}) => {
  const header = page.getByRole("group", { name: "Audio header" });
  expect((await header.boundingBox())!.width).toBeCloseTo(176, 0);
  expect(
    (await page.getByRole("group", { name: "Audio track" }).boundingBox())!
      .height,
  ).toBeCloseTo(32, 0);
  await expect(page.getByTestId("audio-bar")).toHaveCount(0);
  await choose(page, "Add audio", {
    name: "silence.wav",
    mimeType: "audio/wav",
    buffer: silentWav(2),
  });
  await expect(page.getByRole("status")).toHaveText("Added silence.wav");
  const t = await track(page);
  expect(t).toMatchObject({
    fileName: "silence.wav",
    displayName: "silence.wav",
    volume: 1,
  });
  expect(t!.durationSeconds).toBeCloseTo(2, 2);
  expect(await undoLabels(page)).toEqual(["Import audio"]);
  await expect(page.getByRole("button", { name: "Add audio" })).toHaveCount(0);
  await expect(header).toContainText("silence.wav");
  // The lab show is one second long at 72 px per second.
  const bar = page.getByTestId("audio-bar");
  await expect(bar).toContainText("silence.wav");
  expect((await bar.boundingBox())!.width).toBeCloseTo(144, 0);
  const over = page.getByTestId("audio-overrun");
  const box = (await over.boundingBox())!,
    barBox = (await bar.boundingBox())!;
  expect(box.x - barBox.x).toBeCloseTo(72, 0);
  expect(box.width).toBeCloseTo(72, 0);
});

test("volume moves by keyboard and one drag is one undo step", async ({
  page,
}) => {
  await choose(page, "Add audio", {
    name: "silence.wav",
    mimeType: "audio/wav",
    buffer: silentWav(1),
  });
  const volume = page.getByRole("slider", { name: "Audio volume" });
  await expect(volume).toHaveValue("1");
  await volume.focus();
  await page.keyboard.press("ArrowLeft");
  expect((await track(page))!.volume).toBeCloseTo(0.99, 5);
  expect(await undoLabels(page)).toEqual(["Import audio", "Volume"]);

  const box = (await volume.boundingBox())!,
    y = box.y + box.height / 2;
  await page.mouse.move(box.x + box.width - 2, y);
  await page.mouse.down();
  for (const f of [0.8, 0.6, 0.4, 0.2])
    await page.mouse.move(box.x + box.width * f, y, { steps: 3 });
  await page.mouse.up();
  expect((await track(page))!.volume).toBeLessThan(0.4);
  expect(await undoLabels(page)).toEqual(["Import audio", "Volume", "Volume"]);
  expect(
    await page.evaluate(
      () => (window as unknown as { labApp: LabApp }).labApp.grouping,
    ),
  ).toBe(false);
});

test("remove clears the track and offers Add audio again", async ({ page }) => {
  await choose(page, "Add audio", {
    name: "silence.wav",
    mimeType: "audio/wav",
    buffer: silentWav(1),
  });
  await page.getByRole("button", { name: "Remove audio" }).click();
  expect(await track(page)).toBeNull();
  await expect(page.getByTestId("audio-bar")).toHaveCount(0);
  await expect(page.getByRole("button", { name: "Add audio" })).toBeFocused();
  expect(await undoLabels(page)).toEqual(["Import audio", "Remove audio"]);
});

test("a non-audio file and an undecodable file toast and change nothing", async ({
  page,
}) => {
  await choose(page, "Add audio", {
    name: "notes.txt",
    mimeType: "text/plain",
    buffer: Buffer.from("not audio"),
  });
  await expect(page.getByRole("status")).toHaveText(
    "Unsupported audio file · notes.txt",
  );
  await choose(page, "Add audio", {
    name: "broken.wav",
    mimeType: "audio/wav",
    buffer: Buffer.from("RIFF junk that is not a wave file at all"),
  });
  await expect(page.getByRole("status")).toHaveText(
    "Cannot decode audio in this browser",
  );
  expect(await track(page)).toBeNull();
  expect(await undoLabels(page)).toEqual([]);
});

test("a track saved without its file offers Reimport", async ({ page }) => {
  await page.evaluate(() => {
    const app = (window as unknown as { labApp: LabApp & { refresh(): void } })
      .labApp;
    app.doc.play.show.apexAudioTrack = {
      fileName: "gone.wav",
      displayName: "gone.wav",
      durationSeconds: 3,
      volume: 0.5,
    };
    app.refresh();
  });
  await expect(page.getByRole("slider", { name: "Audio volume" })).toHaveValue(
    "0.5",
  );
  await choose(page, "Reimport audio", {
    name: "gone.wav",
    mimeType: "audio/wav",
    buffer: silentWav(1),
  });
  await expect(page.getByRole("status")).toHaveText("Added gone.wav");
  await expect(
    page.getByRole("button", { name: "Reimport audio" }),
  ).toHaveCount(0);
});

test("changing the volume keeps the show playing", async ({ page }) => {
  await choose(page, "Add audio", {
    name: "silence.wav",
    mimeType: "audio/wav",
    buffer: silentWav(1),
  });
  type Playing = {
    labApp: {
      isPlaying: boolean;
      isLooping: boolean;
      togglePlay(): void;
      doc: { play: { show: { clips: unknown[] } } };
    };
  };
  // The import itself pauses; start playback once it has landed.
  await expect.poll(() => track(page)).toBeTruthy();
  const clips = await page.evaluate(() => {
    const app = (window as unknown as Playing).labApp;
    app.isLooping = true;
    app.togglePlay();
    return app.doc.play.show.clips.length;
  });
  expect(clips).toBeGreaterThan(0);
  const volume = page.getByRole("slider", { name: "Audio volume" });
  await volume.focus();
  await page.keyboard.press("ArrowLeft");
  expect((await track(page))!.volume).toBeCloseTo(0.99, 5);
  expect(
    await page.evaluate(() => (window as unknown as Playing).labApp.isPlaying),
  ).toBe(true);
});
