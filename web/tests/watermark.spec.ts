import { test, expect, type Browser, type Page } from "@playwright/test";
import { METER_KEY } from "../src/paywall";

// A used-up allowance with no lock locks on load, so the watermark is on from the first frame.
const lockedMeter = JSON.stringify({
  version: 1,
  usedSeconds: 600,
  lock: null,
  highWaterWall: 0,
  tamperEvents: 0,
});

async function open(browser: Browser, meter: string | null) {
  const p = await (await browser.newContext()).newPage();
  p.on("pageerror", (e) => {
    throw e;
  });
  if (meter)
    await p.addInitScript(
      ([key, value]) => localStorage.setItem(key, value),
      [METER_KEY, meter],
    );
  await p.goto("/?mockup");
  await p.getByTitle("Fluid").click();
  await p.getByTitle("Workbench", { exact: true }).click();
  await expect(p.locator(".slot")).toBeVisible();
  // A flat red source, so any mark pixel stands out.
  const png = Buffer.from(
    await p.evaluate(() => {
      const c = document.createElement("canvas");
      const ctx = c.getContext("2d")!;
      ctx.fillStyle = "#ff2020";
      ctx.fillRect(0, 0, c.width, c.height);
      return c.toDataURL().split(",")[1];
    }),
    "base64",
  );
  await p
    .locator(".deckTools")
    .getByRole("button", { name: "Vault", exact: true })
    .click();
  await p
    .locator(".vault input[type=file]")
    .setInputFiles({ name: "wall.png", mimeType: "image/png", buffer: png });
  await expect(p.locator(".vault")).toHaveCount(0);
  // Output-resolution pixels, so the mark covers thousands of them.
  await p.getByLabel("Full-resolution buffer").check();
  return p;
}

/** Share of pixels that are neither the red content nor black background. */
const marked = (p: Page, target: string) =>
  p.locator(target).evaluate((el: HTMLCanvasElement) => {
    const data = el
      .getContext("2d")!
      .getImageData(0, 0, el.width, el.height).data;
    let red = 0,
      other = 0;
    for (let i = 0; i < data.length; i += 4) {
      const [r, g, b] = [data[i], data[i + 1], data[i + 2]];
      if (r > 150 && g < 90 && b < 90) red++;
      else if (r + g + b > 60) other++;
    }
    return { red, other, share: other / (data.length / 4) };
  });

test("the projector carries the watermark while locked and the editor stays clean", async ({
  browser,
}) => {
  const clean = await open(browser, null),
    locked = await open(browser, lockedMeter);
  // Both projectors show the red content.
  for (const p of [clean, locked])
    await expect
      .poll(async () => (await marked(p, "#projector")).red)
      .toBeGreaterThan(1000);
  const base = await marked(clean, "#projector");
  await expect
    .poll(async () => (await marked(locked, "#projector")).other)
    .toBeGreaterThan(base.other + 2000);
  // The editor preview has no mark on either page.
  const editorClean = await marked(clean, ".stage"),
    editorLocked = await marked(locked, ".stage");
  expect(Math.abs(editorLocked.share - editorClean.share)).toBeLessThan(0.002);
  for (const p of [clean, locked])
    await expect(p.locator("pre[role=alert]")).toHaveCount(0);
});
