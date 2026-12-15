import { expect, test, type Page } from "@playwright/test";

test.beforeEach(async ({ page }) => {
  page.on("pageerror", (error) => {
    throw error;
  });
});

async function addEffects(page: Page, count: number) {
  const inspector = page.getByRole("complementary", { name: "Inspector" });
  await inspector.getByRole("tab", { name: "FX" }).click();
  for (let i = 0; i < count; i++) {
    await inspector.getByTitle("Add post-crop effect").click();
    await inspector.locator(".palette button").nth(i).click();
  }
  await expect(inspector.locator("[data-node]")).toHaveCount(count);
  return inspector;
}

// 1360 = max inspector width (320px); 1100 = min (264px, <=1180 media query).
for (const width of [1360, 1100]) {
  test(`FX chain stays inside the inspector at ${width}px`, async ({
    page,
  }) => {
    await page.setViewportSize({ width, height: 960 });
    await page.goto("/?desktop");
    await expect(page.locator("main.dtRoot")).toBeVisible();
    const inspector = await addEffects(page, 4);
    const panel = inspector.locator(".effects");
    await expect(panel).toBeVisible();
    const box = (await inspector.boundingBox())!;
    const inside = async (selector: string) => {
      const items = inspector.locator(selector);
      const n = await items.count();
      for (let i = 0; i < n; i++) {
        const b = (await items.nth(i).boundingBox())!;
        expect(b.x).toBeGreaterThanOrEqual(box.x - 0.5);
        expect(b.x + b.width).toBeLessThanOrEqual(box.x + box.width + 0.5);
      }
      return n;
    };
    const fits = async () => {
      const o = await panel.evaluate((el) => ({
        scroll: el.scrollWidth,
        client: el.clientWidth,
      }));
      expect(o.scroll).toBeLessThanOrEqual(o.client);
    };
    await fits();
    expect(await inside(".effects [data-node]")).toBe(4);
    await inside(".effects .signal button");
    for (let i = 0; i < 4; i++) {
      await inspector.locator(`[data-node="${i}"]`).click();
      await fits();
      await inside(".effects .params label");
      await inside(".effects .params input[type=range]");
      await inside(".effects .params button");
    }
  });
}
