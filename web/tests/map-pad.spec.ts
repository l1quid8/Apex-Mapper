import { test, expect, type Page } from "@playwright/test";
import type { Project } from "../src/document";

test.use({
  viewport: { width: 393, height: 852 },
  hasTouch: true,
  isMobile: true,
});
const button = (page: Page, name: string) =>
  page.getByRole("button", { name, exact: true });
const key = "apex.map-pad.mapping.v1";
const read = (page: Page): Promise<Project> =>
  page.evaluate((k) => JSON.parse(localStorage.getItem(k) || "null"), key);
const pin = async (page: Page, index = 0) => {
  const box = (await page.locator(".drawing > g").nth(index).boundingBox())!;
  return { x: box.x + box.width / 2, y: box.y + box.height / 2 };
};
async function swipe(page: Page, x: number, y: number, dx: number, dy: number) {
  const client = await page.context().newCDPSession(page);
  try {
    for (let i = 0; i <= 5; i++)
      await client.send("Input.dispatchTouchEvent", {
        type: i === 0 ? "touchStart" : i === 5 ? "touchEnd" : "touchMove",
        touchPoints:
          i === 5 ? [] : [{ x: x + (dx * i) / 4, y: y + (dy * i) / 4, id: 1 }],
      });
  } finally {
    await client.detach();
  }
}
async function pad(page: Page, dx: number, dy: number) {
  const box = (await page.locator(".mapPlane").boundingBox())!;
  await swipe(page, box.x + box.width / 2, box.y + box.height / 2, dx, dy);
}
test.beforeEach(async ({ page }) => {
  page.on("pageerror", (e) => {
    throw e;
  });
  await page.goto("/?map-pad");
  await expect(button(page, "Play")).toHaveAttribute("aria-pressed", "true");
  await button(page, "Map").tap();
  await expect(page.locator(".mapPlane")).toBeVisible();
});
test.afterEach(async ({ page }) => {
  await expect(page.locator("pre[role=alert]")).toHaveCount(0);
});

test("auto fit, rotation and compact screens keep pins and controls reachable", async ({
  page,
}) => {
  await expect(page.locator(".stageRail,.halo,.zoom")).toHaveCount(0);
  const distance = async () => (await pin(page, 1)).x - (await pin(page, 3)).x;
  expect(await distance()).toBeGreaterThan(290);
  await button(page, "Full frame").tap();
  expect(await distance()).toBeLessThan(130);
  await button(page, "Fit surfaces").tap();
  await expect(button(page, "Undo")).toBeDisabled();
  for (const [width, height] of [
    [393, 852],
    [320, 568],
    [375, 667],
    [430, 932],
    [852, 393],
    [568, 320],
    [1180, 820],
    [768, 1024],
  ]) {
    await page.setViewportSize({ width, height });
    await expect(page.locator(".frame")).toHaveCSS("width", width + "px");
    await expect
      .poll(
        async () =>
          page.evaluate(() => {
            const image = document
              .querySelector(".mapImage")!
              .getBoundingClientRect();
            const issues: string[] = [];
            for (const el of document.querySelectorAll(
              ".frame button,.mapPlane,.drawing > g",
            )) {
              const r = el.getBoundingClientRect();
              const hit = document.elementFromPoint(
                r.x + r.width / 2,
                r.y + r.height / 2,
              );
              if (el.tagName === "g") {
                if (
                  r.x < image.x ||
                  r.y < image.y ||
                  r.bottom > image.bottom ||
                  r.right > image.right ||
                  !hit?.closest(".drawing")
                )
                  issues.push("pin");
              } else if (
                r.width < 43.9 ||
                r.height < 43.9 ||
                !el.contains(hit) ||
                r.x < -0.5 ||
                r.right > innerWidth + 0.5 ||
                r.bottom > innerHeight + 0.5
              )
                issues.push(el.outerHTML.slice(0, 80));
            }
            return issues;
          }),
        { message: width + "x" + height },
      )
      .toEqual([]);
  }
});
test("one gesture moves a face, selecting a pin isolates it and precision scales 10:1", async ({
  page,
}) => {
  const a = await pin(page),
    b = await pin(page, 1);
  await pad(page, 40, 20);
  expect((await pin(page)).x - a.x).toBeCloseTo(40, 0);
  expect((await pin(page, 1)).y - b.y).toBeCloseTo(20, 0);
  await button(page, "Undo").tap();
  await expect(button(page, "Undo")).toBeDisabled();
  await page.touchscreen.tap(a.x, a.y);
  await expect(button(page, "Corner 1")).toBeVisible();
  await button(page, "Precision").tap();
  await pad(page, 40, 20);
  expect((await pin(page)).x - a.x).toBeCloseTo(4, 0);
  expect((await pin(page, 1)).x).toBeCloseTo(b.x, 0);
  await button(page, "Undo").tap();
  await swipe(page, a.x, a.y, 22, 26);
  expect((await pin(page)).y - a.y).toBeCloseTo(26, 0);
  await button(page, "Undo").tap();
  await expect(button(page, "Undo")).toBeDisabled();
  await button(page, "Left").tap();
  await expect(button(page, "Surface")).toBeVisible();
  await expect(button(page, "Left")).toHaveAttribute("aria-pressed", "true");
});
test("warp reuses a curve, mask edits the active slot and recovery stays independent", async ({
  page,
}) => {
  await button(page, "Warp").tap();
  await pad(page, -12, 32);
  await pad(page, 8, 10);
  await expect
    .poll(
      async () =>
        (await read(page))?.mapping.warpViews[0].apexShapeGeometry.edgePoints
          .length,
    )
    .toBe(1);
  await button(page, "Mask").tap();
  await button(page, "Cutout").tap();
  await expect
    .poll(async () => (await read(page))?.play.slots[0].maskInverse)
    .toBe(true);
  const doc = await read(page);
  expect(doc.play.slots[0].maskWarpIDs).toEqual([
    doc.mapping.warpViews[0].warpID,
  ]);
  await page.reload();
  await expect(button(page, "Map")).toHaveAttribute("aria-pressed", "true");
  await button(page, "Mask").tap();
  await expect(button(page, "Cutout")).toHaveAttribute("aria-pressed", "true");
  await button(page, "Off").tap();
  await expect
    .poll(async () => (await read(page)).play.slots[0].maskWarpIDs)
    .toEqual([]);
  expect(
    await page.evaluate(() => localStorage.getItem("apex.focus.mapping.v1")),
  ).toBeNull();
  await button(page, "Show").tap();
  await expect
    .poll(async () =>
      page.evaluate(() => localStorage.getItem("apex.map-pad.workspace")),
    )
    .toBe("Show");
  await page.reload();
  await expect(button(page, "Show")).toHaveAttribute("aria-pressed", "true");
});
test("tools stay below the canvas and starters open their intended workspace", async ({
  page,
}) => {
  await button(page, "More surface tools").tap();
  await expect(page.locator(".halo")).toHaveCount(0);
  await button(page, "Duplicate").tap();
  await expect(page.locator(".mapFaces button")).toHaveCount(4);
  await button(page, "More surface tools").tap();
  await button(page, "Delete").tap();
  await expect(page.locator(".mapFaces button")).toHaveCount(3);
  await button(page, "Add surface").tap();
  await button(page, "Circle").tap();
  await expect(button(page, "Circle 4")).toHaveAttribute(
    "aria-pressed",
    "true",
  );
  page.on("dialog", (d) => d.accept());
  for (const [name, tab] of [
    ["Calibration Quad", "Map"],
    ["Dual Panels", "Play"],
    ["Starter Cube", "Play"],
  ]) {
    await button(page, "Project vault").tap();
    await page.locator(".starter").filter({ hasText: name }).tap();
    await expect(button(page, tab)).toHaveAttribute("aria-pressed", "true");
  }
});
