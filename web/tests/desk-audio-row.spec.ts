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

/**
 * A WAV whose amplitude alternates loud and quiet every quarter. The wave is
 * a 500 Hz square (an 8-sample half-period at 8 kHz) so it sits well below
 * the decode resampler's cut-off instead of fading out as a Nyquist tone.
 */
function loudQuietWav(seconds: number, rate = 8000): Buffer {
  const b = silentWav(seconds, rate),
    samples = Math.round(seconds * rate),
    quarter = Math.max(1, Math.floor(samples / 4));
  for (let i = 0; i < samples; i++) {
    const amp = Math.floor(i / quarter) % 2 === 0 ? 24000 : 4000;
    const sign = Math.floor(i / 8) % 2 === 0 ? 1 : -1;
    b.writeInt16LE(sign * amp, 44 + i * 2);
  }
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

test("the audio card draws the waveform inside the bar on the timeline scale", async ({
  page,
}) => {
  await choose(page, "Add audio", {
    name: "tone.wav",
    mimeType: "audio/wav",
    buffer: loudQuietWav(2),
  });
  await expect(page.getByRole("status")).toHaveText("Added tone.wav");
  const bar = page.getByTestId("audio-bar");
  const wave = page.getByTestId("audio-waveform");
  await expect(wave).toBeVisible();
  const barBox = (await bar.boundingBox())!;
  const waveBox = (await wave.boundingBox())!;
  // The waveform fills the card inside its 1px border, so its time axis
  // matches the bar's width (2 s at 72 px per second).
  expect(waveBox.x - barBox.x).toBeCloseTo(1, 0);
  expect(waveBox.y - barBox.y).toBeCloseTo(1, 0);
  expect(waveBox.width).toBeCloseTo(barBox.width - 2, 0);
  expect(waveBox.height).toBeCloseTo(barBox.height - 2, 0);
  expect(barBox.width).toBeCloseTo(144, 0);

  // Loud quarters reach near the card's top and bottom; quiet quarters stay
  // short, so the spikes follow the song's loudness over time.
  const shape = () =>
    page.evaluate(() => {
      const canvas = document.querySelector<HTMLCanvasElement>(
          '[data-testid="audio-waveform"]',
        )!,
        ctx = canvas.getContext("2d")!,
        { width: w, height: h } = canvas,
        data = ctx.getImageData(0, 0, w, h).data;
      const extent = (from: number, to: number) => {
        let max = 0,
          painted = 0;
        for (let x = Math.floor(w * from); x < Math.ceil(w * to); x++)
          for (let y = 0; y < h; y++)
            if (data[(y * w + x) * 4 + 3] > 0) {
              painted++;
              max = Math.max(max, Math.abs(y + 0.5 - h / 2));
            }
        return { max, painted };
      };
      const loud = [extent(0.05, 0.2), extent(0.55, 0.7)],
        quiet = [extent(0.3, 0.45), extent(0.8, 0.95)],
        span = (parts: { max: number; painted: number }[]) => ({
          max: Math.max(...parts.map((p) => p.max)) / h,
          painted: parts.reduce((n, p) => n + p.painted, 0),
        });
      return { loud: span(loud), quiet: span(quiet) };
    });
  await expect
    .poll(async () => (await shape()).loud.painted)
    .toBeGreaterThan(0);
  const s = await shape();
  expect(s.loud.max).toBeGreaterThan(0.4);
  expect(s.quiet.max).toBeGreaterThan(0);
  expect(s.loud.max).toBeGreaterThan(s.quiet.max * 2);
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
  // Without the file there are no samples yet, so the card points to Reimport.
  await expect(page.getByTestId("audio-waveform")).toHaveCount(0);
  await expect(page.getByTestId("audio-bar")).toContainText(
    "Reimport to show waveform",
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
  await expect(page.getByTestId("audio-waveform")).toBeVisible();
});

test("a saved track's waveform survives a reload before the file returns", async ({
  page,
}) => {
  await page.goto("/?desktop");
  await expect(page.locator("main.dtRoot")).toBeVisible();
  await page.getByRole("tab", { name: "Show", exact: true }).click();
  await choose(page, "Add audio", {
    name: "tone.wav",
    mimeType: "audio/wav",
    buffer: loudQuietWav(2),
  });
  await expect(page.locator("footer.dtStatus")).toContainText("Added tone.wav");
  await expect(page.getByTestId("audio-waveform")).toBeVisible();
  // Wait until the project itself has been saved, then reopen it.
  await expect
    .poll(() =>
      page.evaluate(() => {
        const key = Object.keys(localStorage).find((k) =>
          k.endsWith(".mapping.v1"),
        );
        const saved = key ? JSON.parse(localStorage.getItem(key)!) : null;
        return saved?.play?.show?.apexAudioTrack?.fileName ?? null;
      }),
    )
    .toBe("tone.wav");
  await page.reload();
  await expect(page.locator("main.dtRoot")).toBeVisible();
  await page.getByRole("tab", { name: "Show", exact: true }).click();
  await expect(page.getByTestId("audio-bar")).toContainText("tone.wav");
  // The file is gone for this session, so playing asks for Reimport, but the
  // saved peaks still draw the waveform on the shared timeline scale.
  await expect(
    page.getByRole("button", { name: "Reimport audio" }),
  ).toBeVisible();
  await expect(page.getByTestId("audio-waveform")).toBeVisible();
  await expect(page.getByTestId("audio-bar")).not.toContainText(
    "Reimport to show waveform",
  );
  // Missing-file styling must not inherit global `.missing` overlay rules
  // (`max-width: 92%`, `transform: translateX(-50%)`), which would shift and
  // shrink the audio bar out of sync with the timeline axis.
  const aligned = await page.evaluate(() => {
    const bar = document.querySelector<HTMLElement>(
        '[data-testid="audio-bar"]',
      )!,
      scroll = bar.closest<HTMLElement>(".dkTlScroll")!,
      br = bar.getBoundingClientRect(),
      sr = scroll.getBoundingClientRect();
    return {
      offsetLeft: br.left - (sr.left + scroll.clientLeft - scroll.scrollLeft),
      width: br.width,
      expectedWidth: parseFloat(bar.style.width),
      transform: getComputedStyle(bar).transform,
    };
  });
  expect(aligned.offsetLeft).toBeCloseTo(0, 0);
  expect(aligned.width).toBeCloseTo(aligned.expectedWidth, 0);
  expect(aligned.transform).toBe("none");
});

test("at full zoom the waveform paints the visible slice and follows scrolling", async ({
  page,
}) => {
  await page.goto("/?desktop");
  await expect(page.locator("main.dtRoot")).toBeVisible();
  await page.getByRole("tab", { name: "Show", exact: true }).click();
  await choose(page, "Add audio", {
    name: "long.wav",
    mimeType: "audio/wav",
    buffer: loudQuietWav(160),
  });
  await expect(page.locator("footer.dtStatus")).toContainText("Added long.wav");
  await expect(page.getByTestId("audio-waveform")).toBeVisible();

  // Zoom all the way in: 160 s at 480 px/s is 76,800 px, wider than a canvas
  // can be, so only the visible slice may be drawn.
  const slider = page.getByRole("slider", { name: "Timeline zoom" });
  await slider.focus();
  await page.keyboard.press("End");
  await expect(slider).toHaveAttribute("aria-valuetext", "480 px per second");

  const inspect = () =>
    page.evaluate(() => {
      const canvas = document.querySelector<HTMLCanvasElement>(
          '[data-testid="audio-waveform"]',
        )!,
        context = canvas.getContext("2d")!,
        { width: w, height: h } = canvas,
        data = context.getImageData(0, 0, w, h).data;
      let painted = 0,
        max = 0;
      for (let x = 0; x < w; x++)
        for (let y = 0; y < h; y++)
          if (data[(y * w + x) * 4 + 3] > 0) {
            painted++;
            max = Math.max(max, Math.abs(y + 0.5 - h / 2) / h);
          }
      const scroll = canvas.closest<HTMLElement>(".dkTlScroll")!,
        sr = scroll.getBoundingClientRect(),
        cr = canvas.getBoundingClientRect();
      return {
        width: w,
        cssWidth: cr.width,
        viewportWidth: scroll.clientWidth,
        dpr: window.devicePixelRatio || 1,
        painted,
        max,
        coversLeft: cr.left <= sr.left + 1,
        coversRight: cr.right >= sr.left + scroll.clientWidth - 1,
      };
    });

  await expect
    .poll(async () => {
      const s = await inspect();
      return s.painted > 0 && s.coversLeft && s.coversRight;
    })
    .toBe(true);
  const start = await inspect();
  expect(start.cssWidth).toBeLessThanOrEqual(start.viewportWidth + 520);
  expect(start.width).toBeLessThanOrEqual(
    Math.ceil((start.viewportWidth + 520) * start.dpr),
  );
  // 0–40 s is the loud quarter of the test tone.
  expect(start.max).toBeGreaterThan(0.4);

  // Scroll into the quiet quarter (40–80 s): the painted window moves with the
  // viewport and shows the quieter part of the same aligned waveform.
  await page.evaluate(() => {
    const scroll = document.querySelector<HTMLElement>(".dkTlScroll")!;
    scroll.scrollLeft = 50 * 480;
  });
  await expect
    .poll(async () => {
      const s = await inspect();
      return s.max < start.max / 2 && s.coversLeft && s.coversRight;
    })
    .toBe(true);
  const scrolled = await inspect();
  expect(scrolled.painted).toBeGreaterThan(0);
  expect(scrolled.cssWidth).toBeLessThanOrEqual(scrolled.viewportWidth + 520);
  expect(scrolled.max).toBeGreaterThan(0);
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
