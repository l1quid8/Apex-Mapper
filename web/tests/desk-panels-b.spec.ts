import { expect, test, type Page } from "@playwright/test";

// Scenes and Surfaces panels on the lab bench: /?desktop&lab=panels-b.
// The lab wraps each panel in a region sized by ?w and ?h, standing in for a dock body.

type Show = {
  scenes: { id: string; name: string; color: string }[];
  clips: { id: string; sceneID: string }[];
  activeSceneID: string;
};
type Lab = {
  labApp: {
    doc: {
      play: { show: Show };
      mapping: {
        warpViews: {
          warpID: string;
          isSelected: boolean;
          isVisible: boolean;
        }[];
      };
    };
    undo: () => void;
  };
};

const show = (page: Page) =>
  page.evaluate(() =>
    JSON.parse(JSON.stringify((window as unknown as Lab).labApp.doc.play.show)),
  ) as Promise<Show>;
const warps = (page: Page) =>
  page.evaluate(() =>
    JSON.parse(
      JSON.stringify((window as unknown as Lab).labApp.doc.mapping.warpViews),
    ),
  ) as Promise<Lab["labApp"]["doc"]["mapping"]["warpViews"]>;

async function open(page: Page, query = "") {
  page.on("pageerror", (error) => {
    throw error;
  });
  await page.goto("/?desktop&lab=panels-b" + query);
  await expect(page.getByRole("region", { name: "Scenes" })).toBeVisible();
}
const scenes = (page: Page) => page.getByRole("region", { name: "Scenes" });
const surfaces = (page: Page) => page.getByRole("region", { name: "Surfaces" });
const button = (scope: ReturnType<typeof scenes>, name: string) =>
  scope.getByRole("button", { name, exact: true });
// A blocked Delete is aria-disabled but stays focusable so it can explain
// itself; Playwright will not click aria-disabled controls, so use the keyboard.
async function press(target: ReturnType<typeof button>) {
  await target.focus();
  await target.press("Enter");
}

test("scene cues capture, rename, duplicate, colour, recall and add to the timeline", async ({
  page,
}) => {
  await open(page);
  const panel = scenes(page);
  const items = panel.getByRole("listitem");
  const first = (await show(page)).scenes;
  await expect(items).toHaveCount(first.length);

  await button(panel, "Capture scene").click();
  await expect(items).toHaveCount(first.length + 1);
  const captured = (await show(page)).scenes.at(-1)!;

  // Rename inline: Enter commits.
  await button(panel, "Rename " + captured.name).click();
  const field = panel.getByRole("textbox", { name: "Scene name" });
  await expect(field).toBeFocused();
  await field.fill("Finale");
  await field.press("Enter");
  await expect(field).toHaveCount(0);
  expect((await show(page)).scenes.at(-1)!.name).toBe("Finale");
  await expect(button(panel, "Rename Finale")).toBeFocused();

  // Escape cancels and keeps the old name.
  await button(panel, "Rename Finale").click();
  await panel.getByRole("textbox", { name: "Scene name" }).fill("Nope");
  await panel.getByRole("textbox", { name: "Scene name" }).press("Escape");
  await expect(panel.getByRole("textbox", { name: "Scene name" })).toHaveCount(
    0,
  );
  expect((await show(page)).scenes.at(-1)!.name).toBe("Finale");
  await expect(button(panel, "Rename Finale")).toBeFocused();

  await button(panel, "Duplicate Finale").click();
  await expect(items).toHaveCount(first.length + 2);
  expect((await show(page)).scenes.map((s) => s.name).slice(-2)).toEqual([
    "Finale",
    "Finale copy",
  ]);

  const colours = panel.getByRole("group", {
    name: "Colour of Finale",
    exact: true,
  });
  await colours.getByRole("button", { name: "Rose" }).click();
  await expect(colours.getByRole("button", { name: "Rose" })).toHaveAttribute(
    "aria-pressed",
    "true",
  );
  let s = await show(page);
  const finale = s.scenes.find((x) => x.name === "Finale")!;
  expect(finale.color).toBe("#F43F5E");

  await button(panel, "Recall Finale").click();
  await expect(button(panel, "Recall Finale")).toHaveAttribute(
    "aria-pressed",
    "true",
  );
  expect((await show(page)).activeSceneID).toBe(finale.id);

  await button(panel, "Add Finale to timeline").click();
  s = await show(page);
  expect(s.clips.map((c) => c.sceneID)).toEqual([finale.id]);
  await expect(items.filter({ hasText: "Finale" }).first()).toContainText("×1");
});

test("a scene used by clips explains inline why it cannot be deleted", async ({
  page,
}) => {
  await open(page);
  const panel = scenes(page);
  const name = (await show(page)).scenes[0].name;
  await button(panel, "Capture scene").click();
  await button(panel, "Add " + name + " to timeline").click();
  await button(panel, "Add " + name + " to timeline").click();
  const del = button(panel, "Delete " + name);
  await expect(del).toHaveAttribute("aria-disabled", "true");
  await press(del);
  const reason = panel.getByRole("status");
  await expect(reason).toContainText(name);
  await expect(reason).toContainText("2 clips");
  expect((await show(page)).scenes).toHaveLength(2);

  // The captured scene is unused, so it deletes, and undo brings it back.
  const captured = (await show(page)).scenes[1].name;
  await button(panel, "Delete " + captured).click();
  await expect(panel.getByRole("listitem")).toHaveCount(1);
  await page.evaluate(() => (window as unknown as Lab).labApp.undo());
  await expect(panel.getByRole("listitem")).toHaveCount(2);
});

test("the last scene cannot be deleted", async ({ page }) => {
  await open(page);
  const panel = scenes(page);
  const s = await show(page);
  expect(s.scenes).toHaveLength(1);
  await press(button(panel, "Delete " + s.scenes[0].name));
  await expect(panel.getByRole("status")).toContainText(s.scenes[0].name);
  expect((await show(page)).scenes).toHaveLength(1);
});

test("About scenes is a collapsible inline help line", async ({ page }) => {
  await open(page);
  const panel = scenes(page);
  const about = button(panel, "About scenes");
  await expect(about).toHaveAttribute("aria-expanded", "false");
  await expect(panel.getByText(/Surfaces are shared/)).toHaveCount(0);
  await about.focus();
  await page.keyboard.press("Enter");
  await expect(about).toHaveAttribute("aria-expanded", "true");
  await expect(panel.getByText(/Surfaces are shared/)).toBeVisible();
  await about.click();
  await expect(panel.getByText(/Surfaces are shared/)).toHaveCount(0);
});

test("surfaces select, hide, add, duplicate and delete", async ({ page }) => {
  await open(page);
  const panel = surfaces(page);
  const rows = panel.getByRole("listitem");
  const before = (await warps(page)).length;
  await expect(rows).toHaveCount(before);

  const second = rows.nth(1).getByRole("button").first();
  await second.click();
  await expect(second).toHaveAttribute("aria-pressed", "true");
  expect((await warps(page))[1].isSelected).toBe(true);

  const hide = rows.nth(1).getByRole("button", { name: /^Hide / });
  await hide.click();
  expect((await warps(page))[1].isVisible).toBe(false);
  await expect(
    rows.nth(1).getByRole("button", { name: /^Show / }),
  ).toBeVisible();

  // Free tier caps surfaces at 4, so make room before adding two.
  await button(panel, "Delete").click();
  await expect(rows).toHaveCount(before - 1);
  await button(panel, "Add").click();
  await expect(rows).toHaveCount(before);
  await expect(rows.last().getByRole("button").first()).toHaveAttribute(
    "aria-pressed",
    "true",
  );
  await button(panel, "Duplicate").click();
  await expect(rows).toHaveCount(before + 1);
  expect((await warps(page)).at(-1)!.isSelected).toBe(true);
});

for (const [w, h] of [
  [200, 700],
  [560, 700],
  [1200, 92],
  [1200, 720],
]) {
  test(`both panels fit a ${w}×${h} dock`, async ({ page }) => {
    await open(page, `&w=${w}&h=${h}`);
    // Real content: several scenes, one on the timeline.
    const panel = scenes(page);
    await button(panel, "Capture scene").click();
    await button(panel, "Capture scene").click();
    const name = (await show(page)).scenes[0].name;
    await button(panel, "Add " + name + " to timeline").click();
    await press(button(panel, "Delete " + name));
    for (const region of [scenes(page), surfaces(page)]) {
      const box = (await region.boundingBox())!;
      expect(Math.round(box.width)).toBe(w);
      expect(Math.round(box.height)).toBe(h);
      const report = await region.evaluate((root) => {
        const r = root.getBoundingClientRect();
        // No horizontal scrollbars anywhere (ellipsis truncation is fine).
        const wide = [...root.querySelectorAll<HTMLElement>("*")].filter(
          (el) =>
            ["auto", "scroll"].includes(getComputedStyle(el).overflowX) &&
            el.scrollWidth > el.clientWidth + 1,
        );
        const outside: string[] = [];
        for (const b of root.querySelectorAll<HTMLElement>("button,input")) {
          b.scrollIntoView({ block: "nearest", inline: "nearest" });
          const q = b.getBoundingClientRect();
          const rr = root.getBoundingClientRect();
          if (q.left < rr.left - 0.5 || q.right > rr.right + 0.5)
            outside.push(b.getAttribute("aria-label") ?? b.textContent ?? "");
          if (q.top < rr.top - 0.5 || q.bottom > rr.bottom + 0.5)
            outside.push(b.getAttribute("aria-label") ?? b.textContent ?? "");
        }
        return {
          overflowX: root.scrollWidth > r.width + 1,
          wide: wide.map((el) => el.className),
          outside,
        };
      });
      expect(report.overflowX).toBe(false);
      expect(report.wide).toEqual([]);
      expect(report.outside).toEqual([]);
    }
  });
}
