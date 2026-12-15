import { expect, test, type Page } from "@playwright/test";

const TICKS = 600;

async function open(page: Page) {
  page.on("pageerror", (error) => {
    throw error;
  });
  await page.goto("/?desktop&lab=ruler");
  const ruler = page.getByRole("slider", { name: "Playhead" });
  await expect(ruler).toBeVisible();
  const end = Number(await page.getByTestId("lab-end").textContent());
  return { ruler, end };
}
const playhead = async (page: Page) =>
  Number(await page.getByTestId("lab-playhead").textContent());

test("the ruler is 24px tall, as wide as the show plus a 240px tail, with labelled seconds", async ({
  page,
}) => {
  const { ruler, end } = await open(page);
  const box = (await ruler.boundingBox())!;
  expect(box.height).toBe(24);
  expect(Math.abs(box.width - (Math.ceil((end / TICKS) * 72) + 240))).toBe(0);
  const labels = page.locator(".dkRulerLabel");
  await expect(labels.nth(0)).toHaveText("0:00");
  await expect(labels.nth(1)).toHaveText("0:01");
  await expect(labels.nth(5)).toHaveText("0:05");
  const a = (await labels.nth(1).boundingBox())!;
  const b = (await labels.nth(2).boundingBox())!;
  expect(Math.round(b.x - a.x)).toBe(72);
  await expect(ruler).toHaveAttribute("aria-valuetext", "00:00.00");
  await expect(ruler).toHaveAttribute("aria-valuemax", String(end));
});

test("zooming in switches to half-second labels and zooming out to wider steps", async ({
  page,
}) => {
  await open(page);
  const zoom = page.getByRole("slider", { name: "Lab zoom" });
  await zoom.fill("480");
  const labels = page.locator(".dkRulerLabel");
  await expect(labels.nth(1)).toHaveText("0:00.5");
  await expect(labels.nth(3)).toHaveText("0:01.5");
  await zoom.fill("8");
  await expect(labels.nth(1)).toHaveText("0:10");
});

test("pointer down seeks, dragging scrubs with capture, and the end clamps", async ({
  page,
}) => {
  const { ruler, end } = await open(page);
  const box = (await ruler.boundingBox())!;
  const y = box.y + box.height / 2;
  await page.mouse.move(box.x + 144, y);
  await page.mouse.down();
  expect(await playhead(page)).toBe(2 * TICKS);
  await expect(ruler).toHaveAttribute("aria-valuetext", "00:02.00");
  await expect(ruler).toBeFocused();
  // Capture keeps the drag even when the pointer leaves the ruler vertically.
  await page.mouse.move(box.x + 36, y + 200);
  expect(await playhead(page)).toBe(TICKS / 2);
  await page.mouse.move(box.x - 50, y);
  expect(await playhead(page)).toBe(0);
  await page.mouse.move(box.x + box.width - 2, y);
  expect(await playhead(page)).toBe(end);
  await page.mouse.up();
  // After release, moving the pointer no longer scrubs.
  await page.mouse.move(box.x + 72, y);
  expect(await playhead(page)).toBe(end);
});

test("the playhead marker and the overlay line sit at the playhead", async ({
  page,
}) => {
  const { ruler } = await open(page);
  const box = (await ruler.boundingBox())!;
  await page.mouse.click(box.x + 108, box.y + 12);
  expect(await playhead(page)).toBe(1.5 * TICKS);
  const line = (await page.locator(".dkPlayhead").boundingBox())!;
  expect(Math.round(line.x - box.x)).toBe(108);
  expect(line.width).toBe(1);
  expect(line.height).toBe(24 + 44);
  const head = (await page.locator(".dkRulerHead").boundingBox())!;
  // The marker is centred on the 1px line, which spans 108…109.
  expect(head.x + head.width / 2).toBeCloseTo(line.x + line.width / 2, 1);
});

test("arrows step a frame, Shift steps a second, Home and End jump to the ends", async ({
  page,
}) => {
  const { ruler, end } = await open(page);
  await ruler.focus();
  await page.keyboard.press("ArrowRight");
  expect(await playhead(page)).toBe(20);
  await page.keyboard.press("Shift+ArrowRight");
  expect(await playhead(page)).toBe(620);
  await page.keyboard.press("ArrowLeft");
  expect(await playhead(page)).toBe(600);
  await expect(ruler).toHaveAttribute("aria-valuetext", "00:01.00");
  await page.keyboard.press("End");
  expect(await playhead(page)).toBe(end);
  await page.keyboard.press("ArrowRight");
  expect(await playhead(page)).toBe(end);
  await page.keyboard.press("Home");
  expect(await playhead(page)).toBe(0);
  await page.keyboard.press("Shift+ArrowLeft");
  expect(await playhead(page)).toBe(0);
});

test("the ruler is reachable with Tab and shows a focus ring", async ({
  page,
}) => {
  const { ruler } = await open(page);
  await page.getByRole("slider", { name: "Lab zoom" }).focus();
  await page.keyboard.press("Tab");
  await expect(ruler).toBeFocused();
  const outline = await ruler.evaluate(
    (el) => getComputedStyle(el).outlineStyle,
  );
  expect(outline).toBe("solid");
});
