import { test, expect, type Page } from "@playwright/test";

// 1x1 transparent PNG.
const PNG = Buffer.from(
  "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==",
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

async function openVault(page: Page) {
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
  await openVault(page);
  await expect(tile(page, name)).toHaveCount(1);
}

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
  await expect(missing).toContainText("File not on this Mac");
  expect(await keys(page)).not.toContain("probe.png");
  await missing
    .locator('input[type="file"]')
    .setInputFiles({ name: "probe.png", mimeType: "image/png", buffer: PNG });
  await expect(tile(page, "probe.png")).toContainText("probe.png");
  await expect(page.locator(".mediaTile.missing")).toHaveCount(0);
  expect(await keys(page)).toContain("probe.png");
});

test("the browser build keeps media in memory only", async ({ page }) => {
  await boot(page, "/?mockup");
  await importPng(page);
  // Nothing is written to disk, and no missing-file warning appears.
  expect(await keys(page)).toEqual([]);
  await expect(page.locator(".mediaTile.missing")).toHaveCount(0);
});
