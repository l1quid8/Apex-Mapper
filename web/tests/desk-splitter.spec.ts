import { expect, test, type Locator, type Page } from "@playwright/test";
import { dockLimits } from "../src/desk/contracts";

const now = async (s: Locator) => Number(await s.getAttribute("aria-valuenow"));

const bodyStyle = (page: Page) =>
  page.evaluate(() => ({
    cursor: document.body.style.cursor,
    userSelect: document.body.style.userSelect,
  }));

test.beforeEach(async ({ page }) => {
  page.on("pageerror", (error) => {
    throw error;
  });
  await page.goto("/?desktop&lab=splitter");
});

test("each splitter is a labelled, focusable separator with its range", async ({
  page,
}) => {
  for (const [dock, orientation] of [
    ["left", "vertical"],
    ["right", "vertical"],
    ["bottom", "horizontal"],
  ] as const) {
    const s = page.getByRole("separator", {
      name: `Resize ${dock} dock`,
    });
    await expect(s).toHaveAttribute("aria-orientation", orientation);
    // [data-dock] is the dock root's contract (tab drag looks docks up by it).
    await expect(s).toHaveAttribute("data-splitter", dock);
    await expect(s).not.toHaveAttribute("data-dock");
    await expect(s).toHaveAttribute("tabindex", "0");
    await expect(s).toHaveAttribute(
      "aria-valuemin",
      String(dockLimits[dock].min),
    );
    await expect(s).toHaveAttribute(
      "aria-valuemax",
      String(dockLimits[dock].max),
    );
    await expect(s).toHaveAttribute(
      "aria-valuenow",
      String(dockLimits[dock].initial),
    );
    const box = (await s.boundingBox())!;
    expect(orientation === "vertical" ? box.width : box.height).toBe(6);
  }
});

test("arrow keys step 16px, Shift 64px, in the direction that grows each dock", async ({
  page,
}) => {
  const left = page.getByRole("separator", { name: "Resize left dock" });
  await left.focus();
  await page.keyboard.press("ArrowRight");
  expect(await now(left)).toBe(288 + 16);
  await page.keyboard.press("Shift+ArrowLeft");
  expect(await now(left)).toBe(288 + 16 - 64);
  // The left dock's on-screen width follows.
  const pane = page.getByTestId("pane-left");
  expect((await pane.boundingBox())!.width).toBe(240);

  const right = page.getByRole("separator", { name: "Resize right dock" });
  await right.focus();
  await page.keyboard.press("ArrowLeft");
  expect(await now(right)).toBe(320 + 16);
  await page.keyboard.press("ArrowRight");
  await page.keyboard.press("ArrowRight");
  expect(await now(right)).toBe(320 - 16);

  const bottom = page.getByRole("separator", { name: "Resize bottom dock" });
  await bottom.focus();
  await page.keyboard.press("ArrowUp");
  expect(await now(bottom)).toBe(280 + 16);
  await page.keyboard.press("Shift+ArrowDown");
  expect(await now(bottom)).toBe(280 + 16 - 64);
  // Cross-axis keys do nothing.
  await page.keyboard.press("ArrowLeft");
  expect(await now(bottom)).toBe(232);
});

test("Home and End jump to the limits, Enter restores the initial size, and steps clamp", async ({
  page,
}) => {
  const left = page.getByRole("separator", { name: "Resize left dock" });
  await left.focus();
  await page.keyboard.press("End");
  expect(await now(left)).toBe(520);
  await page.keyboard.press("Shift+ArrowRight");
  expect(await now(left)).toBe(520);
  await page.keyboard.press("Home");
  expect(await now(left)).toBe(200);
  await page.keyboard.press("ArrowLeft");
  expect(await now(left)).toBe(200);
  await page.keyboard.press("Enter");
  expect(await now(left)).toBe(288);
});

test("dragging grows left to the right, right to the left, bottom upward, and clamps", async ({
  page,
}) => {
  const drag = async (name: string, dx: number, dy: number) => {
    const s = page.getByRole("separator", { name });
    const b = (await s.boundingBox())!;
    const x = b.x + b.width / 2;
    const y = b.y + b.height / 2;
    await page.mouse.move(x, y);
    await page.mouse.down();
    await page.mouse.move(x + dx / 2, y + dy / 2);
    await page.mouse.move(x + dx, y + dy);
    await page.mouse.up();
    return now(s);
  };
  expect(await drag("Resize left dock", 50, 0)).toBe(338);
  expect(await drag("Resize right dock", -40, 0)).toBe(360);
  expect(await drag("Resize bottom dock", 0, -30)).toBe(310);
  expect(await drag("Resize left dock", -400, 0)).toBe(200);
  expect(await drag("Resize bottom dock", 0, -900)).toBe(720);
});

test("a drag sets the cursor and blocks text selection, then restores both", async ({
  page,
}) => {
  const s = page.getByRole("separator", { name: "Resize left dock" });
  const b = (await s.boundingBox())!;
  const x = b.x + b.width / 2;
  const y = b.y + b.height / 2;
  await page.mouse.move(x, y);
  await page.mouse.down();
  await page.mouse.move(x + 10, y);
  expect(await bodyStyle(page)).toEqual({
    cursor: "col-resize",
    userSelect: "none",
  });
  await expect(s).toHaveAttribute("data-dragging", "true");
  await page.mouse.up();
  expect(await bodyStyle(page)).toEqual({ cursor: "", userSelect: "" });
  await expect(s).not.toHaveAttribute("data-dragging", "true");

  const bottom = page.getByRole("separator", { name: "Resize bottom dock" });
  const bb = (await bottom.boundingBox())!;
  await page.mouse.move(bb.x + bb.width / 2, bb.y + bb.height / 2);
  await page.mouse.down();
  await page.mouse.move(bb.x + bb.width / 2, bb.y + bb.height / 2 - 10);
  expect((await bodyStyle(page)).cursor).toBe("row-resize");
  // A cancelled pointer (for example the OS taking it) also restores.
  await bottom.dispatchEvent("pointercancel", { pointerId: 1 });
  expect(await bodyStyle(page)).toEqual({ cursor: "", userSelect: "" });
  await expect(bottom).not.toHaveAttribute("data-dragging", "true");
  const size = await now(bottom);
  await page.mouse.move(bb.x + bb.width / 2, bb.y - 100);
  expect(await now(bottom)).toBe(size);
  await page.mouse.up();
});

test("double-click restores the initial size", async ({ page }) => {
  const right = page.getByRole("separator", { name: "Resize right dock" });
  await right.focus();
  await page.keyboard.press("End");
  expect(await now(right)).toBe(560);
  await right.dblclick();
  expect(await now(right)).toBe(320);
});

test("the line highlights on hover and focus", async ({ page }) => {
  const s = page.getByRole("separator", { name: "Resize left dock" });
  const line = () =>
    s.evaluate((el) => getComputedStyle(el, "::before").backgroundColor);
  const idle = await line();
  await s.hover();
  const hovered = "rgb(34, 211, 238)"; // var(--cyan)
  await expect.poll(line).toBe(hovered);
  await page.mouse.move(600, 10);
  await expect.poll(line).toBe(idle);
  await s.focus();
  await expect.poll(line).toBe(hovered);
});
