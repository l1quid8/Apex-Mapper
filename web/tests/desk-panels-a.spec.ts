import { expect, test, type Locator, type Page } from "@playwright/test";

// 1x1 PNG.
const PNG = {
  name: "wall.png",
  mimeType: "image/png",
  buffer: Buffer.from(
    "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==",
    "base64",
  ),
};

type Lab = {
  slot: { input: { name: string } };
  doc: { name: string };
  preferences: Record<string, unknown>;
  undo: () => void;
};
const lab = <T>(page: Page, read: (app: Lab) => T) =>
  page.evaluate(
    (source) =>
      new Function("app", "return (" + source + ")(app)")(
        (window as unknown as { labApp: Lab }).labApp,
      ),
    read.toString(),
  ) as Promise<T>;

test.beforeEach(async ({ page }) => {
  page.on("pageerror", (error) => {
    throw error;
  });
  await page.goto("/?desktop&lab=panels-a");
});

async function show(
  page: Page,
  panel: "Media" | "Project",
  w: number,
  h: number,
) {
  await page.getByRole("radio", { name: panel, exact: true }).check();
  await page.getByLabel("Panel width").fill(String(w));
  await page.getByLabel("Panel height").fill(String(h));
  const frame = page.getByTestId("panel-frame");
  await expect(frame).toHaveCSS("width", w + "px");
  await expect(frame).toHaveCSS("height", h + "px");
  return frame;
}

/** Scrolls the control into view inside its panel and checks it sits in the frame. */
async function reachable(frame: Locator, control: Locator) {
  await expect(control).toBeVisible();
  await control.scrollIntoViewIfNeeded();
  const outer = (await frame.boundingBox())!;
  const box = (await control.boundingBox())!;
  expect(box.width).toBeGreaterThan(0);
  expect(box.x).toBeGreaterThanOrEqual(outer.x - 1);
  expect(box.x + box.width).toBeLessThanOrEqual(outer.x + outer.width + 1);
  expect(box.y).toBeGreaterThanOrEqual(outer.y - 1);
  expect(box.y + box.height).toBeLessThanOrEqual(outer.y + outer.height + 1);
}

/**
 * Nothing pushes the panel wider than its dock: every element outside a
 * clipping box sits inside the frame, and no scroll area scrolls sideways
 * (the chip strip does on purpose; ellipsis names clip, they do not scroll).
 */
const overflow = (frame: Locator) =>
  frame.evaluate((root) => {
    const outer = root.getBoundingClientRect();
    const clipped = (el: Element) => {
      for (let p = el.parentElement; p && p !== root; p = p.parentElement)
        if (getComputedStyle(p).overflowX !== "visible") return true;
      return false;
    };
    return [...root.querySelectorAll("*")]
      .filter((el) => {
        const style = getComputedStyle(el);
        if (style.display === "none" || style.display === "contents")
          return false;
        if (el.closest(".dtChips")) return false;
        const box = el.getBoundingClientRect();
        const outside =
          !clipped(el) &&
          box.width > 0 &&
          (box.left < outer.left - 1 || box.right > outer.right + 1);
        const scrolls =
          ["auto", "scroll"].includes(style.overflowX) &&
          el.scrollWidth > el.clientWidth + 1;
        return outside || scrolls;
      })
      .map((el) => el.className || el.tagName);
  });

const columns = (page: Page) =>
  page
    .locator(".dkTileGrid")
    .evaluate(
      (grid) => getComputedStyle(grid).gridTemplateColumns.split(" ").length,
    );

const sizes: [number, number][] = [
  [200, 720],
  [288, 900],
  [560, 900],
  [1360, 92],
  [1360, 280],
  [1360, 720],
];

test("media panel works without its own heading", async ({ page }) => {
  const frame = await show(page, "Media", 288, 900);
  const panel = frame.getByRole("region", { name: "Media library" });
  await expect(panel).toBeVisible();
  await expect(panel.getByRole("heading")).toHaveCount(0);
  await expect(panel).toContainText("0 imported");

  await panel
    .getByPlaceholder("Search visuals and media")
    .fill("Calibration Grid");
  await expect(panel.locator(".dtTile")).toHaveCount(1);
  const videos = panel.getByRole("button", { name: "Videos", exact: true });
  await videos.click();
  await expect(videos).toHaveAttribute("aria-pressed", "true");
  await expect(
    panel.getByText("No matches. Try a shorter search."),
  ).toBeVisible();
  await panel.getByPlaceholder("Search visuals and media").fill("");
  await panel.getByRole("button", { name: "All", exact: true }).click();

  await panel.getByRole("button", { name: "Apply", exact: true }).click();
  expect(await lab(page, (app) => app.slot.input.name)).toBe("solid:#22d3ee");
});

test("media panel imports, lists, removes and relinks a file", async ({
  page,
}) => {
  const frame = await show(page, "Media", 288, 900);
  const panel = frame.getByRole("region", { name: "Media library" });
  await panel.locator(".dtFile input").first().setInputFiles(PNG);
  await expect
    .poll(() => lab(page, (app) => app.slot.input.name))
    .toBe("wall.png");
  const tile = panel.locator(".dtTile").filter({ hasText: "wall.png" });
  await expect(tile).toBeVisible();
  await expect(panel).toContainText("1 imported");
  // The on-device library lives inside the panel now.
  await expect(panel.locator("summary")).toContainText(
    "Media library · 1 file",
  );
  await panel
    .getByRole("button", { name: "Remove wall.png from this device" })
    .click();
  await expect(tile).toHaveCount(0);
  // The slot still names the file, so the panel offers a relink.
  const relink = panel.getByLabel("Missing · wall.png");
  await expect(relink).toHaveCount(1);
  await relink.setInputFiles(PNG);
  await expect(tile).toBeVisible();
  await expect(panel.getByLabel("Missing · wall.png")).toHaveCount(0);
});

test("project panel renames, sets preferences and stays one undo step", async ({
  page,
}) => {
  const frame = await show(page, "Project", 288, 900);
  const panel = frame.getByRole("region", { name: "Project settings" });
  await expect(panel.getByRole("heading", { name: "Project" })).toHaveCount(0);
  const name = panel.getByLabel("Name", { exact: true });
  await name.fill("Gala");
  await name.press("Enter");
  expect(await lab(page, (app) => app.doc.name)).toBe("Gala");
  await lab(page, (app) => app.undo());
  await expect(name).toHaveValue(await lab(page, (app) => app.doc.name));
  expect(await lab(page, (app) => app.doc.name)).not.toBe("Gala");

  await panel.getByRole("button", { name: "30 fps" }).click();
  await expect(panel.getByRole("button", { name: "30 fps" })).toHaveAttribute(
    "aria-pressed",
    "true",
  );
  expect(await lab(page, (app) => app.preferences.targetFPS)).toBe(30);
  const border = panel.getByRole("checkbox", { name: "Outer border" });
  const before = await border.isChecked();
  await border.press("Space");
  await expect(border).toBeChecked({ checked: !before });
  expect(await lab(page, (app) => app.preferences.showBorder)).toBe(!before);
  await expect(panel.getByRole("button", { name: "Export" })).toBeVisible();
});

test("media panel fits every dock size and reflows its tiles", async ({
  page,
}) => {
  let last = 0;
  for (const [w, h] of sizes) {
    const frame = await show(page, "Media", w, h);
    const panel = frame.getByRole("region", { name: "Media library" });
    expect(await overflow(frame), `${w}x${h} overflow`).toEqual([]);
    for (const control of [
      panel.getByPlaceholder("Search visuals and media"),
      panel.getByRole("button", { name: "All", exact: true }),
      panel.locator(".dtFile").first(),
      panel.getByLabel("Solid colour"),
      panel.getByRole("button", { name: "Apply", exact: true }),
      panel.locator(".dtTile").first(),
    ])
      await reachable(frame, control);
    const count = await columns(page);
    expect(count, `${w}x${h} columns`).toBeGreaterThanOrEqual(2);
    if (h === 900) {
      // Same height, wider dock: more columns, never fewer.
      expect(count).toBeGreaterThanOrEqual(last);
      last = count;
    }
  }
  await show(page, "Media", 200, 720);
  expect(await columns(page)).toBe(2);
  await show(page, "Media", 560, 900);
  expect(await columns(page)).toBeGreaterThanOrEqual(4);
});

test("project panel fits every dock size", async ({ page }) => {
  for (const [w, h] of sizes) {
    const frame = await show(page, "Project", w, h);
    const panel = frame.getByRole("region", { name: "Project settings" });
    expect(await overflow(frame), `${w}x${h} overflow`).toEqual([]);
    for (const control of [
      panel.getByLabel("Name", { exact: true }),
      panel.getByRole("button", { name: "30 fps" }),
      panel.getByRole("button", { name: "60 fps" }),
      panel.getByRole("checkbox", { name: "Disable animations" }),
      panel.getByRole("button", { name: "Export" }),
    ])
      await reachable(frame, control);
  }
});

test("both panels are operable from the keyboard", async ({ page }) => {
  let frame = await show(page, "Media", 288, 900);
  const search = frame.getByPlaceholder("Search visuals and media");
  await search.focus();
  await page.keyboard.press("Tab");
  const all = frame.getByRole("button", { name: "All", exact: true });
  await expect(all).toBeFocused();
  await page.keyboard.press("Tab");
  await page.keyboard.press("Enter");
  await expect(all).toHaveAttribute("aria-pressed", "false");

  frame = await show(page, "Project", 288, 900);
  const name = frame.getByLabel("Name", { exact: true });
  await name.focus();
  await page.keyboard.press("Tab");
  const fps30 = frame.getByRole("button", { name: "30 fps" });
  await expect(fps30).toBeFocused();
  await page.keyboard.press("Enter");
  await expect(fps30).toHaveAttribute("aria-pressed", "true");
  expect(await lab(page, (app) => app.preferences.targetFPS)).toBe(30);
});
