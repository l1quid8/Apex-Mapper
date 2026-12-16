import { expect, test, type Page } from "@playwright/test";

const log = (page: Page) =>
  page.getByRole("list", { name: "Fired commands" }).getByRole("listitem");

async function open(page: Page) {
  page.on("pageerror", (error) => {
    throw error;
  });
  await page.goto("/?desktop&lab=shortcuts");
  await expect(page.getByRole("heading", { name: "Shortcuts" })).toBeVisible();
}

test("each binding fires its command from the workspace", async ({ page }) => {
  await open(page);
  const presses: [string, string][] = [
    ["Space", "playPause"],
    ["s", "split"],
    ["Delete", "delete"],
    ["Backspace", "delete"],
    ["ControlOrMeta+d", "duplicate"],
    ["ControlOrMeta+z", "undo"],
    ["Shift+ControlOrMeta+z", "redo"],
    ["ArrowLeft", "prevFrame"],
    ["ArrowRight", "nextFrame"],
    ["Shift+ArrowLeft", "prevSecond"],
    ["Shift+ArrowRight", "nextSecond"],
    ["Home", "home"],
    ["End", "end"],
    ["=", "zoomIn"],
    ["-", "zoomOut"],
    ["Shift+z", "zoomFit"],
    ["k", "toggleKey"],
    ["j", "prevKey"],
    ["l", "nextKey"],
    ["ControlOrMeta+1", "toggleLeft"],
    ["ControlOrMeta+2", "toggleBottom"],
    ["ControlOrMeta+3", "toggleRight"],
    ["h", "blackout"],
    ["Escape", "escape"],
  ];
  for (const [key] of presses) await page.keyboard.press(key);
  await expect(log(page)).toHaveText(presses.map(([, command]) => command));
});

test("a text field, select or rename input keeps Space and Delete", async ({
  page,
}) => {
  await open(page);
  const name = page.getByRole("textbox", { name: "Clip name" });
  await name.fill("Intro");
  await name.press("End");
  await name.press("Space");
  await name.press("s");
  await name.press("Backspace");
  await name.press("Delete");
  await expect(name).toHaveValue("Intro ");
  await name.press("ControlOrMeta+z");
  const blend = page.getByRole("combobox", { name: "Blend" });
  await blend.focus();
  await blend.press("Delete");
  await blend.press("Backspace");
  await blend.press("h");
  const rename = page.getByRole("textbox", { name: "Rename scene" });
  await rename.fill("Scene");
  await rename.press("Space");
  await rename.press("Backspace");
  await rename.press("Escape");
  await expect(rename).toHaveValue("Scene");
  await page.getByRole("menuitem", { name: "Rename" }).focus();
  await page.keyboard.press("Delete");
  await page.keyboard.press("Space");
  await expect(log(page)).toHaveCount(0);
});

test("a focused button gets Space and a focused slider gets its arrows", async ({
  page,
}) => {
  await open(page);
  await page.getByRole("button", { name: "Press me" }).focus();
  await page.keyboard.press("Space");
  await page.keyboard.press("s");
  await expect(log(page)).toHaveText(["clicked", "split"]);
  const opacity = page.getByRole("slider", { name: "Opacity" });
  await opacity.focus();
  await page.keyboard.press("ArrowRight");
  await page.keyboard.press("ArrowRight");
  await expect(opacity).toHaveValue("52");
  await page.keyboard.press("Space");
  await page.keyboard.press("Delete");
  await expect(log(page)).toHaveText([
    "clicked",
    "split",
    "playPause",
    "delete",
  ]);
});

test("holding a key repeats only frame and second steps", async ({ page }) => {
  await open(page);
  await page.keyboard.down("s");
  await page.keyboard.down("s");
  await page.keyboard.up("s");
  await page.keyboard.down("ArrowRight");
  await page.keyboard.down("ArrowRight");
  await page.keyboard.down("ArrowRight");
  await page.keyboard.up("ArrowRight");
  await expect(log(page)).toHaveText([
    "split",
    "nextFrame",
    "nextFrame",
    "nextFrame",
  ]);
});

test("the Stage nudge keeps the arrows through skip", async ({ page }) => {
  await open(page);
  await page.getByRole("button", { name: "Stage nudge" }).click();
  await page.locator("body").focus();
  await page.keyboard.press("ArrowLeft");
  await page.keyboard.press("s");
  await expect(log(page)).toHaveText(["nudge", "split"]);
});

test("disabled shortcuts do nothing", async ({ page }) => {
  await open(page);
  await page.getByRole("button", { name: "Shortcuts enabled" }).click();
  await page.locator("body").focus();
  await page.keyboard.press("s");
  await page.keyboard.press("h");
  await expect(log(page)).toHaveCount(0);
});

test("the shortcut sheet lists every binding", async ({ page }) => {
  await open(page);
  const sheet = page.getByRole("table", { name: "Keyboard shortcuts" });
  await expect(sheet.getByRole("row")).toHaveCount(24);
  await expect(
    sheet.getByRole("row", { name: "Split clip at playhead" }),
  ).toContainText("S");
});
