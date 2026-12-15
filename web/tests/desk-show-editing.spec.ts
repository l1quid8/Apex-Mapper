import { expect, test, type Page } from "@playwright/test";

const inspector = (page: Page) =>
  page.getByRole("complementary", { name: "Inspector" });
const workspace = (page: Page, name: string) =>
  page.getByRole("tablist", { name: "Workspace" }).getByRole("tab", { name });

type Doc = {
  lastMode: string;
  play: {
    show: {
      activeSceneID: string;
      scenes: {
        id: string;
        name: string;
        slots: { slotID: string; apexAdjust: Record<string, number> }[];
      }[];
      clips: {
        id: string;
        sceneID: string;
        durationTicks: number;
        apexParamLanes: unknown[];
      }[];
    };
  };
};

async function saved(page: Page) {
  return page.evaluate(() => {
    const key = Object.keys(localStorage).find((k) =>
      k.endsWith(".mapping.v1"),
    );
    return key ? JSON.parse(localStorage.getItem(key)!) : null;
  }) as Promise<Doc | null>;
}

test.beforeEach(async ({ page }) => {
  page.on("pageerror", (error) => {
    throw error;
  });
  await page.goto("/?desktop");
  await expect(page.locator("main.dtRoot")).toBeVisible();
  // Scene 1 on the timeline, then a second scene whose clip holds a flat
  // 30% opacity curve, so the preview's curve value is visible in the Mixer.
  await page
    .getByRole("region", { name: "Timeline" })
    .getByRole("button", { name: /Add Scene 1/ })
    .click();
  await expect
    .poll(async () => (await saved(page))?.play.show.clips.length)
    .toBe(1);
  const [key, text] = await page.evaluate(() => {
    const key = Object.keys(localStorage).find((k) =>
      k.endsWith(".mapping.v1"),
    )!;
    const doc = JSON.parse(localStorage.getItem(key)!);
    const show = doc.play.show,
      second = structuredClone(show.scenes[0]);
    second.id = crypto.randomUUID();
    second.name = "Scene 2";
    for (const s of second.slots) s.slotID = crypto.randomUUID();
    show.scenes.push(second);
    show.clips.push({
      id: crypto.randomUUID(),
      sceneID: second.id,
      durationTicks: show.clips[0].durationTicks,
      sourceStartTicks: 0,
      apexParamLanes: [
        {
          id: crypto.randomUUID(),
          slotID: second.slots[0].slotID,
          param: "opacity",
          keyframes: [0, 1].map((time) => ({
            id: crypto.randomUUID(),
            time,
            value: 0.3,
          })),
        },
      ],
    });
    doc.lastMode = "play";
    return [key, JSON.stringify(doc)];
  });
  // The app saves recovery on pagehide, so write the project as the next
  // page starts instead of before the reload.
  await page.addInitScript(([k, v]) => localStorage.setItem(k, v), [key, text]);
  await page.reload();
  await expect(page.locator(".dtClip")).toHaveCount(2);
});

test("Tune in Show edits the scene under the playhead and the preview stays live", async ({
  page,
}) => {
  await workspace(page, "Show").click();
  await expect(workspace(page, "Show")).toHaveAttribute(
    "aria-selected",
    "true",
  );
  // Park the playhead in the second clip.
  const ruler = (await page.locator(".dtTimeline .dtRuler").boundingBox())!;
  await page.mouse.click(
    ruler.x + ruler.width * 0.75,
    ruler.y + ruler.height / 2,
  );
  const opacity = inspector(page).locator(".dtMixer input[type=range]");
  await expect(opacity).toHaveValue("0.3");

  await inspector(page).getByRole("tab", { name: "Tune" }).click();
  await expect(inspector(page).locator(".tuner")).toBeVisible();
  await expect(workspace(page, "Show")).toHaveAttribute(
    "aria-selected",
    "true",
  );
  await inspector(page).locator(".tuner").getByTitle("Precision mixer").click();
  await inspector(page)
    .locator(".tuner .mixer")
    .getByLabel("brightness", { exact: true })
    .fill("0.9");

  await expect(workspace(page, "Show")).toHaveAttribute(
    "aria-selected",
    "true",
  );
  await expect
    .poll(async () => {
      const doc = (await saved(page))!;
      return doc.play.show.scenes.map((s) => s.slots[0].apexAdjust.brightness);
    })
    .toEqual([0.5, 0.9]);
  const doc = (await saved(page))!;
  expect(doc.play.show.activeSceneID).toBe(doc.play.show.scenes[1].id);

  // Still previewing the timeline: the Mixer reads the curve, not the base 100%.
  await inspector(page).getByRole("tab", { name: "Mixer" }).click();
  await expect(opacity).toHaveValue("0.3");
  await expect(workspace(page, "Show")).toHaveAttribute(
    "aria-selected",
    "true",
  );
});

test("Crop and FX tabs keep Show selected", async ({ page }) => {
  await workspace(page, "Show").click();
  for (const name of ["Crop", "FX", "Tune", "Mixer"]) {
    await inspector(page).getByRole("tab", { name }).click();
    await expect(inspector(page).getByRole("tab", { name })).toHaveAttribute(
      "aria-selected",
      "true",
    );
    await expect(workspace(page, "Show")).toHaveAttribute(
      "aria-selected",
      "true",
    );
  }
});

test("Undo in Show keeps the open inspector tool", async ({ page }) => {
  await workspace(page, "Show").click();
  await inspector(page).getByRole("tab", { name: "Tune" }).click();
  await inspector(page).locator(".tuner").getByTitle("Precision mixer").click();
  await inspector(page)
    .locator(".tuner .mixer")
    .getByLabel("brightness", { exact: true })
    .fill("0.8");
  await page.getByRole("button", { name: "Undo", exact: true }).click();
  await expect(inspector(page).locator(".tuner")).toBeVisible();
  await expect(
    inspector(page).getByRole("tab", { name: "Tune" }),
  ).toHaveAttribute("aria-selected", "true");
  await expect(workspace(page, "Show")).toHaveAttribute(
    "aria-selected",
    "true",
  );
});
