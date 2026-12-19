import { test, expect, type Page } from "@playwright/test";

const button = (p: Page, name: string) =>
  p.getByRole("button", { name, exact: true });
const prefs = async (p: Page) => {
  await button(p, "Project vault").click();
  await button(p, "Preferences").click();
};
const theme = (p: Page) =>
  p.locator("html").evaluate((el) => el.getAttribute("data-theme"));
const bg = (p: Page) =>
  p.locator("html").evaluate((el) => getComputedStyle(el).backgroundColor);

async function open(p: Page) {
  await p.goto("/?mockup");
  await p.getByTitle("Fluid").click();
  await p.getByTitle("Workbench", { exact: true }).click();
  await expect(p.locator(".slot")).toBeVisible();
}

test("appearance switches the interface, follows system, persists and defaults to dark", async ({
  page: p,
}) => {
  await open(p);
  // Dark is the default, so nobody's app changes until they choose.
  expect(await theme(p)).toBe("dark");
  expect(await bg(p)).toBe("rgb(8, 10, 14)");

  await prefs(p);
  const group = p.getByRole("radiogroup", { name: "Appearance" });
  await expect(group.getByRole("radio")).toHaveText([
    "Light",
    "Dark",
    "System",
  ]);
  await expect(group.getByRole("radio", { name: "Dark" })).toHaveAttribute(
    "aria-checked",
    "true",
  );

  const lightBtn = group.getByRole("radio", { name: "Light" });
  await lightBtn.click();
  expect(await theme(p)).toBe("light");
  expect(await bg(p)).toBe("rgb(242, 243, 245)");

  // Hovering the active pill preserves its accent fill and ink.
  await lightBtn.hover();
  await expect(lightBtn).toHaveCSS("background-color", "rgb(216, 255, 62)");
  await expect(lightBtn).toHaveCSS("color", "rgb(17, 22, 9)");

  // The setting survives a reload.
  await open(p);
  expect(await theme(p)).toBe("light");
  expect(await bg(p)).toBe("rgb(242, 243, 245)");

  // The stage and the projector canvas stay dark in light mode.
  expect(
    await p
      .locator(".frame")
      .evaluate((el) => getComputedStyle(el).backgroundColor),
  ).toBe("rgb(0, 0, 0)");

  await prefs(p);
  await p
    .getByRole("radiogroup", { name: "Appearance" })
    .getByRole("radio", { name: "System" })
    .click();
  expect(await theme(p)).toBeNull();

  await p.emulateMedia({ colorScheme: "light" });
  expect(await bg(p)).toBe("rgb(242, 243, 245)");
  await p.emulateMedia({ colorScheme: "dark" });
  expect(await bg(p)).toBe("rgb(8, 10, 14)");

  await p
    .getByRole("radiogroup", { name: "Appearance" })
    .getByRole("radio", { name: "Dark" })
    .click();
  expect(await theme(p)).toBe("dark");
  expect(await bg(p)).toBe("rgb(8, 10, 14)");
});

test("a light accent still reads as accent text on a light panel", async ({
  page: p,
}) => {
  await open(p);
  await prefs(p);
  await p
    .getByRole("radiogroup", { name: "Appearance" })
    .getByRole("radio", { name: "Light" })
    .click();
  await p.getByRole("radio", { name: "Accent #D8FF3E", exact: true }).click();
  const dark = await p
    .locator(".frame")
    .evaluate((el) => getComputedStyle(el).backgroundColor);
  expect(dark).toBe("rgb(0, 0, 0)");
  // The darkened accent is used for text, so it is not the raw Laser Volt.
  const text = await p
    .locator(".orbAnchor small")
    .first()
    .evaluate((el) => getComputedStyle(el).color);
  expect(text).not.toBe("rgb(216, 255, 62)");
  expect(text).toBe("rgb(91, 107, 26)");
});

test("desktop Settings Appearance places Appearance directly above Accent color", async ({
  page: p,
}) => {
  await p.goto("/?desktop");
  await p.getByRole("button", { name: "Apex Mapper menu" }).click();
  await p.getByRole("menuitem", { name: "Appearance & Accent" }).click();
  const dialog = p.getByRole("dialog", { name: "Settings", exact: true });
  await expect(dialog).toBeVisible();
  const fields = dialog.locator(".dtField.wide > span");
  const labels = await fields.allTextContents();
  const appIdx = labels.indexOf("Appearance");
  const accIdx = labels.indexOf("Accent color");
  expect(appIdx).toBeGreaterThanOrEqual(0);
  expect(accIdx).toBe(appIdx + 1);

  await dialog
    .getByRole("radiogroup", { name: "Appearance" })
    .getByRole("radio", { name: "Light" })
    .click();
  expect(await theme(p)).toBe("light");
  expect(await bg(p)).toBe("rgb(242, 243, 245)");
  await dialog.getByRole("button", { name: "Close settings" }).click();

  // Desktop Layout selection checkmark clears 4.5:1 contrast in Light mode.
  await p.getByRole("button", { name: /^Layout:/ }).click();
  const checkContrast = await p
    .locator('.dkLmRadio[aria-checked="true"] .dkLmCheck')
    .evaluate(compositedContrast);
  expect(checkContrast).toBeGreaterThanOrEqual(4.5);
});

/** Composites ancestor backgrounds down to an opaque surface and returns WCAG contrast of `el`'s color. */
function compositedContrast(el: Element): number {
  const parse = (raw: string): [number, number, number, number] => {
    const m = raw.match(/[\d.]+/g);
    if (!m || m.length < 3) return [0, 0, 0, 0];
    const scale = raw.startsWith("color(") ? 255 : 1;
    return [
      Number(m[0]) * scale,
      Number(m[1]) * scale,
      Number(m[2]) * scale,
      m[3] !== undefined ? Number(m[3]) : 1,
    ];
  };
  const layers: [number, number, number, number][] = [];
  for (let cur: Element | null = el; cur; cur = cur.parentElement) {
    const [r, g, b, a] = parse(getComputedStyle(cur).backgroundColor);
    if (a > 0) layers.push([r, g, b, a]);
    if (a >= 1) break;
  }
  let bgRgb: [number, number, number] = [0, 0, 0];
  for (let i = layers.length - 1; i >= 0; i -= 1) {
    const [r, g, b, a] = layers[i];
    bgRgb = [
      r * a + bgRgb[0] * (1 - a),
      g * a + bgRgb[1] * (1 - a),
      b * a + bgRgb[2] * (1 - a),
    ];
  }
  const lum = ([r, g, b]: [number, number, number]) => {
    const lin = (v: number) => {
      const c = v / 255;
      return c <= 0.03928 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4;
    };
    return 0.2126 * lin(r) + 0.7152 * lin(g) + 0.0722 * lin(b);
  };
  const fg = parse(getComputedStyle(el).color);
  const l1 = lum([fg[0], fg[1], fg[2]]);
  const l2 = lum(bgRgb);
  return (Math.max(l1, l2) + 0.05) / (Math.min(l1, l2) + 0.05);
}

test("Focus Map Snap label clears 4.5:1 contrast in Light mode at rest, on hover, and while pressed", async ({
  page: p,
}) => {
  for (const [width, height] of [
    [393, 852],
    [852, 393],
    [1280, 720],
  ] as const) {
    await p.setViewportSize({ width, height });
    await p.goto("/?focus");
    await p.evaluate(() => {
      document.documentElement.setAttribute("data-theme", "light");
    });
    await p.locator(".focusNav").getByText("Map", { exact: true }).click();
    const snap = p.locator('.stageRail button[title="Snap"].on');
    await expect(snap).toBeVisible();
    await expect
      .poll(() => snap.evaluate(compositedContrast))
      .toBeGreaterThanOrEqual(4.5);

    const box = (await snap.boundingBox())!;
    await p.mouse.move(box.x + box.width / 2, box.y + box.height / 2);
    await p.waitForTimeout(220);
    expect(await snap.evaluate(compositedContrast)).toBeGreaterThanOrEqual(4.5);

    await p.mouse.down();
    await p.waitForTimeout(220);
    expect(await snap.evaluate(compositedContrast)).toBeGreaterThanOrEqual(4.5);
    await p.mouse.move(0, 0);
    await p.mouse.up();

    const idle = p.locator('.stageRail button[title="Layers"]');
    await expect
      .poll(() => idle.evaluate(compositedContrast))
      .toBeGreaterThanOrEqual(4.5);
  }
});
