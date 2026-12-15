import { test, expect, type Page } from "@playwright/test";

// 1x1 transparent PNG.
const PNG =
  "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==";

// White clip that fades in from black, so a frozen frame 0 looks different
// from a running video.
const WEBM =
  "GkXfo59ChoEBQveBAULygQRC84EIQoKEd2VibUKHgQJChYECGFOAZwEAAAAAAARFEU2bdLpNu4tTq4QVSalmU6yBoU27i1OrhBZUrmtTrIHYTbuMU6uEElTDZ1OsggE0TbuMU6uEHFO7a1OsggQv7AEAAAAAAABZAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAVSalmsirXsYMPQkBNgI1MYXZmNjMuMTYuMTAwV0GNTGF2ZjYzLjE2LjEwMESJiECfQAAAAAAAFlSua9euAQAAAAAAAE7XgQFzxYgE0wNdIu5lhJyBACK1nIN1bmSIgQCGhVZfVlA4g4EBI+ODhAX14QDgkLCBQLqBQJqBAlWwhFW5gQFV7oEA7AEAAAAAAAACAAASVMNn/HNzoGPAgGfImkWjh0VOQ09ERVJEh41MYXZmNjMuMTYuMTAwc3PWY8CLY8WIBNMDXSLuZYRnyKFFo4dFTkNPREVSRIeUTGF2YzYzLjI0LjEwMCBsaWJ2cHhnyKFFo4hEVVJBVElPTkSHkzAwOjAwOjAyLjAwMDAwMDAwMAAfQ7Z1QnTngQCjqoEAAIDwAgCdASpAAEAAAEcIhYWIhYSIAgIABnA8QmAKsiD3MAD+/6tQgKOdgQBkADECAAEQEAAYABnX9AwAASwGAKYA/v+VHACjnYEAyAAxAgABEBAAGAAZ1/QMAAEsBgCmAP7/Y2gAo52BASwAMQIAARAQABgAGdf0DAABLAYApgD+/vwkAKOdgQGQADECAAEQEAAYABnX9AwAASwGAKYA/v7ItgCjnYEB9AAxAgABEBAAGAAZ1/QMAAEsBgCmAP7+V7AAo52BAlgAMQIAARAQABgAGdf0DAABLAYApgD+/VboAKOcgQK8ADECAAEQEAAYABnX9AwAASwGAKYA/vtmQKOcgQMgADECAAEQEAAYABnX9AwAASwGAKYA/vdUgKOcgQOEADECAAEQEAAYABnX9AwAASwGAKYA/u/aQKOcgQPoADECAAEQEAAYABnX9AwAASwGAKYA/tc8AKOcgQRMADECAAEQEAAYABnX9AwAASwGAKYA/utaAKOcgQSwADECAAEQEAAYABnX9AwAASwGAKYA/vOAAKOcgQUUADECAAEQEAAYABnX9AwAASwGAKYA/vnagKOcgQV4ADECAAEQEAAYABnX9AwAASwGAKYA/vyyIKOdgQXcADECAAEQEAAYABnX9AwAASwGAKYA/v3xQACjnYEGQAAxAgABEBAAGAAZ1/QMAAEsBgCmAP7+nCAAo52BBqQAMQIAARAQABgAGdf0DAABLAYApgD+/usUAKOdgQcIADECAAEQEAAYABnX9AwAASwGAKYA/v84KACjnYEHbAAxAgABEBAAGAAZ1/QMAAEsBgCmAP7/gFQAHFO7a5G7j7OBALeK94EB8YIBtfCBAw==";

/** Runs one snippet against a fresh Studio in the page and returns its result. */
const run = <T>(page: Page, body: string, arg?: unknown) =>
  page.evaluate(
    async ({ body, arg }: { body: string; arg?: unknown }) => {
      // @ts-expect-error the dev server serves sources as plain ES modules.
      const { Studio } = await import("/src/store.ts");
      const bytes = (b64: string) =>
        Uint8Array.from(atob(b64), (c) => c.charCodeAt(0));
      const app = new Studio();
      // The constructor starts a background restore; wait for it to finish so a
      // test never reads a half-loaded library.
      while (app.mediaRestoring) await new Promise((r) => setTimeout(r, 20));
      const fn = new Function(
        "app",
        "bytes",
        "arg",
        "return (async () => {" + body + "})()",
      ) as (a: unknown, b: (v: string) => Uint8Array, c: unknown) => Promise<T>;
      return fn(app, bytes, arg);
    },
    { body, arg },
  );

const keys = (page: Page) =>
  page.evaluate(
    () =>
      new Promise<string[]>((resolve, reject) => {
        const open = indexedDB.open("apex-mapper-desktop", 1);
        open.onerror = () => reject(open.error);
        open.onsuccess = () => {
          const db = open.result;
          if (!db.objectStoreNames.contains("media")) {
            db.close();
            resolve([]);
            return;
          }
          const request = db
            .transaction("media", "readonly")
            .objectStore("media")
            .getAllKeys();
          request.onsuccess = () => {
            db.close();
            resolve(request.result as string[]);
          };
          request.onerror = () => reject(request.error);
        };
      }),
  );

test.beforeEach(async ({ page }) => {
  page.on("pageerror", (e) => {
    throw e;
  });
});

test("a desktop import is written to the library and rebuilt after a restart", async ({
  page,
}) => {
  await page.goto("/?desktop");
  const saved = await run<{ ok: boolean; has: boolean; entries: string[] }>(
    page,
    `
      const file = new File([bytes(arg)], "probe.png", { type: "image/png" });
      const ok = await app.remember("probe.png", file, "image");
      return { ok, has: app.media.has("probe.png"), entries: [...app.mediaEntries.keys()] };
    `,
    PNG,
  );
  expect(saved.ok).toBe(true);
  expect(saved.has).toBe(true);
  expect(saved.entries).toEqual(["probe.png"]);
  expect(await keys(page)).toContain("probe.png");

  // A fresh Studio is what a restart looks like: nothing in memory, everything
  // read back from disk.
  const restored = await run<{ has: boolean; missing: number }>(
    page,
    `
      return { has: app.media.has("probe.png"), missing: app.missing.length };
    `,
  );
  expect(restored.has).toBe(true);
  expect(restored.missing).toBe(0);
});

test("a restored video is started, not just decoded", async ({ page }) => {
  await page.goto("/?desktop");
  await run(
    page,
    `
      const file = new File([bytes(arg)], "clip.webm", { type: "video/webm" });
      return await app.remember("clip.webm", file, "video");
    `,
    WEBM,
  );
  expect(await keys(page)).toContain("clip.webm");

  // Counts real play() calls so a frozen first frame cannot pass.
  await page.addInitScript(() => {
    const w = window as unknown as { __plays: number };
    w.__plays = 0;
    const play = HTMLMediaElement.prototype.play;
    HTMLMediaElement.prototype.play = function (this: HTMLMediaElement) {
      w.__plays++;
      return play.call(this);
    };
  });
  await page.reload();
  const state = await run<{ playing: boolean; plays: number }>(
    page,
    `
      const v = app.media.get("clip.webm");
      return { playing: v instanceof HTMLVideoElement && !v.paused, plays: window.__plays ?? 0 };
    `,
  );
  expect(state.playing).toBe(true);
  expect(state.plays).toBeGreaterThan(0);
});

test("a file that cannot be decoded is reported and never saved", async ({
  page,
}) => {
  await page.goto("/?desktop");
  const result = await run<{ ok: boolean; error: string }>(
    page,
    `
      const file = new File(["this is not a video"], "broken.mp4", { type: "video/mp4" });
      const ok = await app.remember("broken.mp4", file, "video");
      return { ok, error: app.mediaErrors.get("broken.mp4") ?? "" };
    `,
  );
  expect(result.ok).toBe(false);
  expect(result.error).toContain("cannot be decoded");
  // A bad file must not come back on every restart.
  expect(await keys(page)).not.toContain("broken.mp4");
});

test("forget and forgetAll remove rows from disk", async ({ page }) => {
  await page.goto("/?desktop");
  await run(
    page,
    `
      const file = new File([bytes(arg)], "probe.png", { type: "image/png" });
      await app.remember("probe.png", file, "image");
      await app.forget("probe.png");
      return true;
    `,
    PNG,
  );
  expect(await keys(page)).not.toContain("probe.png");

  // A row the app cannot validate is still deletable through Clear.
  await page.evaluate(
    () =>
      new Promise<void>((resolve, reject) => {
        const open = indexedDB.open("apex-mapper-desktop", 1);
        open.onerror = () => reject(open.error);
        open.onsuccess = () => {
          const db = open.result;
          const request = db
            .transaction("media", "readwrite")
            .objectStore("media")
            .put({ name: "corrupt.mp4" });
          request.onsuccess = () => {
            db.close();
            resolve();
          };
          request.onerror = () => reject(request.error);
        };
      }),
  );
  expect(await keys(page)).toContain("corrupt.mp4");
  await run(page, "await app.forgetAll(); return true;");
  expect(await keys(page)).toEqual([]);
});

test("a closed library reopens instead of failing forever", async ({
  page,
}) => {
  await page.goto("/?desktop");
  await run(
    page,
    `
      const file = new File([bytes(arg)], "first.png", { type: "image/png" });
      await app.remember("first.png", file, "image");
      return true;
    `,
    PNG,
  );
  // Dropping the database closes the app's handle behind its back.
  await page.evaluate(
    () =>
      new Promise<void>((resolve, reject) => {
        const request = indexedDB.deleteDatabase("apex-mapper-desktop");
        request.onsuccess = () => resolve();
        request.onerror = () => reject(request.error);
        request.onblocked = () => reject(new Error("blocked"));
      }),
  );
  const again = await run<boolean>(
    page,
    `
      const file = new File([bytes(arg)], "second.png", { type: "image/png" });
      return await app.remember("second.png", file, "image");
    `,
    PNG,
  );
  expect(again).toBe(true);
  expect(await keys(page)).toEqual(["second.png"]);
});

test("the browser build keeps media in memory only", async ({ page }) => {
  await page.goto("/?mockup");
  const result = await run<{ vault: boolean; ok: boolean }>(
    page,
    `
      const file = new File([bytes(arg)], "probe.png", { type: "image/png" });
      return { vault: app.hasVault, ok: await app.remember("probe.png", file, "image") };
    `,
    PNG,
  );
  expect(result.vault).toBe(false);
  expect(result.ok).toBe(true);
  // Nothing is written to disk, and no missing-file warning appears.
  expect(await keys(page)).toEqual([]);
});

test("the desktop workspace imports, restores and relinks a file", async ({
  page,
}) => {
  await page.goto("/?desktop");
  await expect(page.getByRole("region", { name: "Media library" })).toBeVisible();
  const picker = page.locator('.dtImport input[type="file"]').first();
  await picker.setInputFiles({
    name: "panel.png",
    mimeType: "image/png",
    buffer: Buffer.from(PNG, "base64"),
  });
  const tile = page.locator(".dtTileWrap").filter({ hasText: "panel.png" });
  await expect(tile).toHaveCount(1);
  await expect(tile).not.toHaveClass(/missing/);
  expect(await keys(page)).toContain("panel.png");

  // Restart: the tile comes back from disk, not from memory.
  await page.reload();
  await expect(tile).toHaveCount(1);
  await expect(tile).not.toHaveClass(/missing/);

  // Delete the saved copy; the slot still names the file, so it offers Relink.
  await tile.getByRole("button", { name: /Remove panel\.png/ }).click();
  await expect(tile).toHaveClass(/missing/);
  await expect(tile).toContainText("File not on this device");
  expect(await keys(page)).not.toContain("panel.png");
  await tile.locator('input[type="file"]').setInputFiles({
    name: "panel.png",
    mimeType: "image/png",
    buffer: Buffer.from(PNG, "base64"),
  });
  await expect(tile).not.toHaveClass(/missing/);
  expect(await keys(page)).toContain("panel.png");
});
