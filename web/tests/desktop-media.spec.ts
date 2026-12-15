import { test, expect, type Page } from "@playwright/test";

// 1x1 transparent PNG.
const PNG = Buffer.from(
  "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==",
  "base64",
);

// White clip that fades in from black, so a frozen frame 0 looks different
// from a running video.
const WEBM = Buffer.from(
  "GkXfo59ChoEBQveBAULygQRC84EIQoKEd2VibUKHgQJChYECGFOAZwEAAAAAAARFEU2bdLpNu4tTq4QVSalmU6yBoU27i1OrhBZUrmtTrIHYTbuMU6uEElTDZ1OsggE0TbuMU6uEHFO7a1OsggQv7AEAAAAAAABZAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAVSalmsirXsYMPQkBNgI1MYXZmNjMuMTYuMTAwV0GNTGF2ZjYzLjE2LjEwMESJiECfQAAAAAAAFlSua9euAQAAAAAAAE7XgQFzxYgE0wNdIu5lhJyBACK1nIN1bmSIgQCGhVZfVlA4g4EBI+ODhAX14QDgkLCBQLqBQJqBAlWwhFW5gQFV7oEA7AEAAAAAAAACAAASVMNn/HNzoGPAgGfImkWjh0VOQ09ERVJEh41MYXZmNjMuMTYuMTAwc3PWY8CLY8WIBNMDXSLuZYRnyKFFo4dFTkNPREVSRIeUTGF2YzYzLjI0LjEwMCBsaWJ2cHhnyKFFo4hEVVJBVElPTkSHkzAwOjAwOjAyLjAwMDAwMDAwMAAfQ7Z1QnTngQCjqoEAAIDwAgCdASpAAEAAAEcIhYWIhYSIAgIABnA8QmAKsiD3MAD+/6tQgKOdgQBkADECAAEQEAAYABnX9AwAASwGAKYA/v+VHACjnYEAyAAxAgABEBAAGAAZ1/QMAAEsBgCmAP7/Y2gAo52BASwAMQIAARAQABgAGdf0DAABLAYApgD+/vwkAKOdgQGQADECAAEQEAAYABnX9AwAASwGAKYA/v7ItgCjnYEB9AAxAgABEBAAGAAZ1/QMAAEsBgCmAP7+V7AAo52BAlgAMQIAARAQABgAGdf0DAABLAYApgD+/VboAKOcgQK8ADECAAEQEAAYABnX9AwAASwGAKYA/vtmQKOcgQMgADECAAEQEAAYABnX9AwAASwGAKYA/vdUgKOcgQOEADECAAEQEAAYABnX9AwAASwGAKYA/u/aQKOcgQPoADECAAEQEAAYABnX9AwAASwGAKYA/tc8AKOcgQRMADECAAEQEAAYABnX9AwAASwGAKYA/utaAKOcgQSwADECAAEQEAAYABnX9AwAASwGAKYA/vOAAKOcgQUUADECAAEQEAAYABnX9AwAASwGAKYA/vnagKOcgQV4ADECAAEQEAAYABnX9AwAASwGAKYA/vyyIKOdgQXcADECAAEQEAAYABnX9AwAASwGAKYA/v3xQACjnYEGQAAxAgABEBAAGAAZ1/QMAAEsBgCmAP7+nCAAo52BBqQAMQIAARAQABgAGdf0DAABLAYApgD+/usUAKOdgQcIADECAAEQEAAYABnX9AwAASwGAKYA/v84KACjnYEHbAAxAgABEBAAGAAZ1/QMAAEsBgCmAP7/gFQAHFO7a5G7j7OBALeK94EB8YIBtfCBAw==",
  "base64",
);

const ready = async (page: Page) => {
  await expect(page.locator(".slot")).toBeVisible();
};

async function boot(page: Page, query: string) {
  await page.goto(query);
  await page.getByTitle("Fluid").click();
  await page.getByTitle("Workbench", { exact: true }).click();
  await ready(page);
}

const vaultOpen = async (page: Page) =>
  page
    .getByRole("heading", { name: "Visual vault" })
    .isVisible()
    .catch(() => false);

/** Opens the vault only when it is closed; a failed import leaves it open. */
async function openVault(page: Page) {
  if (!(await vaultOpen(page)))
    await page.getByRole("button", { name: "Vault", exact: true }).click();
  await expect(
    page.getByRole("heading", { name: "Visual vault" }),
  ).toBeVisible();
}

const tile = (page: Page, name: string) =>
  page.locator(".mediaTile").filter({ hasText: name });

/** Imports one photo, then reopens the vault because a successful pick closes it. */
async function importPng(page: Page, name = "probe.png") {
  await openVault(page);
  await page
    .locator('.vault input[type="file"]')
    .first()
    .setInputFiles({ name, mimeType: "image/png", buffer: PNG });
  // A successful save closes the vault; wait for that before reopening it.
  await expect(page.getByRole("heading", { name: "Visual vault" })).toHaveCount(
    0,
  );
  await openVault(page);
  await expect(tile(page, name)).toHaveCount(1);
}

const plays = (page: Page) =>
  page.evaluate(() => (window as unknown as { __plays?: number }).__plays ?? 0);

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

test.afterEach(async ({ page }) => {
  await expect(page.locator("pre[role=alert]")).toHaveCount(0);
});

test("an imported file survives a reload in the desktop shell", async ({
  page,
}) => {
  await boot(page, "/?desktop&mockup");
  await importPng(page);
  expect(await keys(page)).toContain("probe.png");

  await page.reload();
  await page.getByTitle("Workbench", { exact: true }).click();
  await ready(page);
  await openVault(page);
  // The tile comes back from IndexedDB, not from memory.
  await expect(tile(page, "probe.png")).toHaveCount(1);
  await expect(page.locator(".mediaTile.missing")).toHaveCount(0);
});

test("a saved file can be deleted, and the project slot asks to be relinked", async ({
  page,
}) => {
  await boot(page, "/?desktop&mockup");
  await importPng(page);
  await tile(page, "probe.png")
    .getByRole("button", { name: /Remove probe\.png/ })
    .click();
  // The file is gone from disk, but the project slot still names it, so the
  // tile stays and turns into a Relink prompt instead of vanishing.
  const missing = tile(page, "probe.png");
  await expect(missing).toContainText("File not on this device");
  expect(await keys(page)).not.toContain("probe.png");
  await missing
    .locator('input[type="file"]')
    .setInputFiles({ name: "probe.png", mimeType: "image/png", buffer: PNG });
  await expect(tile(page, "probe.png")).toContainText("probe.png");
  await expect(page.locator(".mediaTile.missing")).toHaveCount(0);
  expect(await keys(page)).toContain("probe.png");
});

test("a saved video plays, before and after a restart", async ({ page }) => {
  // Counts real play() calls so a frozen first frame cannot pass this test.
  await page.addInitScript(() => {
    const w = window as unknown as { __plays: number };
    w.__plays = 0;
    const play = HTMLMediaElement.prototype.play;
    HTMLMediaElement.prototype.play = function (this: HTMLMediaElement) {
      w.__plays++;
      return play.call(this);
    };
  });
  await boot(page, "/?desktop&mockup");
  await openVault(page);
  await page
    .locator('.vault input[type="file"]')
    .first()
    .setInputFiles({ name: "clip.webm", mimeType: "video/webm", buffer: WEBM });
  // A successful save closes the vault; wait for that before reopening it.
  await expect(page.getByRole("heading", { name: "Visual vault" })).toHaveCount(
    0,
  );
  await openVault(page);
  await expect(tile(page, "clip.webm")).toHaveCount(1);
  await expect.poll(() => plays(page)).toBeGreaterThan(0);
  expect(await keys(page)).toContain("clip.webm");

  await page.reload();
  await page.getByTitle("Workbench", { exact: true }).click();
  await ready(page);
  // A reload resets the counter, so the restored file must start on its own.
  await expect.poll(() => plays(page)).toBeGreaterThan(0);
  await expect(page.locator(".mediaTile.missing")).toHaveCount(0);
});

test("a file that cannot be decoded is reported and never saved", async ({
  page,
}) => {
  await boot(page, "/?desktop&mockup");
  await openVault(page);
  await page
    .locator('.vault input[type="file"]')
    .first()
    .setInputFiles({
      name: "broken.mp4",
      mimeType: "video/mp4",
      buffer: Buffer.from("this is not a video"),
    });
  await openVault(page);
  await expect(tile(page, "broken.mp4")).toContainText("cannot be decoded");
  // A bad file must not come back on every restart.
  expect(await keys(page)).not.toContain("broken.mp4");
});

test("a closed library reopens instead of failing forever", async ({
  page,
}) => {
  await boot(page, "/?desktop&mockup");
  await importPng(page);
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
  await openVault(page);
  await page
    .locator('.vault input[type="file"]')
    .first()
    .setInputFiles({ name: "second.png", mimeType: "image/png", buffer: PNG });
  await expect(page.getByRole("heading", { name: "Visual vault" })).toHaveCount(
    0,
  );
  await openVault(page);
  await expect(tile(page, "second.png")).toHaveCount(1);
  expect(await keys(page)).toEqual(["second.png"]);
});

test("the browser build keeps media in memory only", async ({ page }) => {
  await boot(page, "/?mockup");
  await importPng(page);
  // Nothing is written to disk, and no missing-file warning appears.
  expect(await keys(page)).toEqual([]);
  await expect(page.locator(".mediaTile.missing")).toHaveCount(0);
});
