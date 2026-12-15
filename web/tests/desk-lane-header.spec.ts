import { expect, test, type Page } from "@playwright/test";

async function open(page: Page) {
  page.on("pageerror", (error) => {
    throw error;
  });
  await page.goto("/?desktop&lab=lane-header");
  await expect(page.getByRole("group", { name: "Opacity" })).toBeVisible();
}

test("each lane shows a human label and its value in slider units", async ({
  page,
}) => {
  await open(page);
  for (const name of ["Opacity", "Hue", "Speed", "Tile Tiles"])
    await expect(page.getByRole("group", { name })).toBeVisible();
  const hue = page.getByRole("group", { name: "Hue" });
  const playhead = page.getByRole("slider", { name: "Lab playhead" });
  await playhead.fill("0");
  await expect(hue.getByRole("status")).toHaveText("0°");
  await playhead.fill("1");
  await expect(hue.getByRole("status")).toHaveText("360°");
  await playhead.fill("0.5");
  await expect(hue.getByRole("status")).toHaveText("180°");
  await expect(
    page.getByRole("group", { name: "Opacity" }).getByRole("status"),
  ).toHaveText("50%");
  await expect(
    page.getByRole("group", { name: "Speed" }).getByRole("status"),
  ).toHaveText("0");
});

test("header is the fixed column width and one lane tall, even expanded", async ({
  page,
}) => {
  await open(page);
  const header = page.getByRole("group", { name: "Opacity" });
  const before = await header.boundingBox();
  expect(before?.width).toBe(176);
  expect(before?.height).toBe(26);
  const caret = header.getByRole("button", { name: "Expand Opacity" });
  await expect(caret).toHaveAttribute("aria-expanded", "false");
  await caret.click();
  await expect(caret).toHaveAttribute("aria-expanded", "true");
  const row = page.getByTestId("lab-row-Opacity");
  expect((await row.boundingBox())?.height).toBe(120);
  const after = await header.boundingBox();
  expect(after?.height).toBe(26);
  expect(after?.y).toBe((await row.boundingBox())?.y);
});

test("diamond toggles a keyframe at the playhead and arrows step between keys", async ({
  page,
}) => {
  await open(page);
  const hue = page.getByRole("group", { name: "Hue" });
  const playhead = page.getByRole("slider", { name: "Lab playhead" });
  const diamond = hue.getByRole("button", { name: "Hue keyframe at playhead" });
  await playhead.fill("0.25");
  await expect(diamond).toHaveAttribute("aria-pressed", "false");
  await diamond.click();
  await expect(diamond).toHaveAttribute("aria-pressed", "true");
  await playhead.fill("0.6");
  await expect(diamond).toHaveAttribute("aria-pressed", "false");
  await hue.getByRole("button", { name: "Previous Hue keyframe" }).click();
  await expect(playhead).toHaveValue("0.25");
  await expect(diamond).toHaveAttribute("aria-pressed", "true");
  await diamond.click();
  await expect(diamond).toHaveAttribute("aria-pressed", "false");
  await hue.getByRole("button", { name: "Next Hue keyframe" }).click();
  await expect(playhead).toHaveValue("1");
  await expect(diamond).toHaveAttribute("aria-pressed", "true");
});

test("label selects the lane and remove drops it", async ({ page }) => {
  await open(page);
  const speed = page.getByRole("group", { name: "Speed" });
  const label = speed.getByRole("button", { name: "Speed", exact: true });
  await expect(label).toHaveAttribute("aria-pressed", "false");
  await label.click();
  await expect(label).toHaveAttribute("aria-pressed", "true");
  await expect(speed).toHaveAttribute("data-selected", "true");
  await speed.getByRole("button", { name: "Remove Speed animation" }).click();
  await expect(page.getByRole("group", { name: "Speed" })).toHaveCount(0);
});

test("every header control works from the keyboard", async ({ page }) => {
  await open(page);
  const tile = page.getByRole("group", { name: "Tile Tiles" });
  const caret = tile.getByRole("button", { name: "Expand Tile Tiles" });
  await caret.focus();
  await page.keyboard.press("Enter");
  await expect(caret).toHaveAttribute("aria-expanded", "true");
  await page.keyboard.press("Tab");
  const label = tile.getByRole("button", { name: "Tile Tiles", exact: true });
  await expect(label).toBeFocused();
  await page.keyboard.press("Space");
  await expect(label).toHaveAttribute("aria-pressed", "true");
  await page.keyboard.press("Tab");
  await expect(
    tile.getByRole("button", { name: "Previous Tile Tiles keyframe" }),
  ).toBeFocused();
  await page.keyboard.press("Tab");
  const diamond = tile.getByRole("button", {
    name: "Tile Tiles keyframe at playhead",
  });
  await expect(diamond).toBeFocused();
  await page.getByRole("slider", { name: "Lab playhead" }).fill("0.5");
  await diamond.focus();
  await page.keyboard.press("Enter");
  await expect(diamond).toHaveAttribute("aria-pressed", "true");
  await page.keyboard.press("Tab");
  await page.keyboard.press("Tab");
  await expect(
    tile.getByRole("button", { name: "Remove Tile Tiles animation" }),
  ).toBeFocused();
  await page.keyboard.press("Enter");
  await expect(page.getByRole("group", { name: "Tile Tiles" })).toHaveCount(0);
});
