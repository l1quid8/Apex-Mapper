import { expect, test, type Page } from "@playwright/test";

// Phones panel on the lab bench: /?desktop&lab=phones. The panel talks to the
// preload bridge in window.mapperRemote, so the test installs a fake bridge
// before load and records every manage() call.

type Status = {
  enabled: boolean;
  name: string;
  address: string;
  fingerprint: string;
  pairing?: { qr: string; code: string; expiresAt: number };
  pending?: { id: string; name: string };
  devices: {
    id: string;
    name: string;
    online: boolean;
    controlling: boolean;
    ping?: number;
  }[];
  error?: string;
};

type Fake = {
  status: Status;
  calls: { action: string; id?: string }[];
};

const fingerprint = "0123456789abcdef0123456789abcdef";
const base = (): Status => ({
  enabled: true,
  name: "MacBook Pro",
  address: "192.168.1.20:47800",
  fingerprint,
  devices: [],
});

/** Installs the fake bridge and seeds the first status. */
async function open(page: Page, seed: Status = base(), query = "") {
  page.on("pageerror", (error) => {
    throw error;
  });
  await page.addInitScript((first) => {
    const fake: Fake = { status: first as Status, calls: [] };
    (window as unknown as { fakeRemote: Fake }).fakeRemote = fake;
    (window as unknown as { mapperRemote: unknown }).mapperRemote = {
      status: () => Promise.resolve(fake.status),
      manage: (action: string, id?: string) => {
        fake.calls.push({ action, id });
        return Promise.resolve(fake.status);
      },
      onStatus: () => () => {},
    };
  }, seed);
  await page.goto("/?desktop&lab=phones" + query);
  await expect(
    page.getByRole("region", { name: "Phones", exact: true }),
  ).toBeVisible();
}

const panel = (page: Page) =>
  page.getByRole("region", { name: "Phones", exact: true });
const calls = (page: Page) =>
  page.evaluate(
    () =>
      (window as unknown as { fakeRemote: Fake }).fakeRemote.calls as {
        action: string;
        id?: string;
      }[],
  );

async function push(page: Page, next: Status) {
  await page.evaluate((status) => {
    (window as unknown as { fakeRemote: Fake }).fakeRemote.status = status;
  }, next);
}

test("turning Phones on and off goes through the bridge", async ({ page }) => {
  await open(page, { ...base(), enabled: false });
  const region = panel(page);
  await expect(region.getByText("Off", { exact: true })).toBeVisible();
  await expect(region.getByText(/no host bridge/i)).toHaveCount(0);
  await region.getByRole("button", { name: "Turn on" }).click();
  expect((await calls(page)).map((c) => c.action)).toEqual(["enable"]);
});

test("the self block shows name, address and a shortened fingerprint", async ({
  page,
}) => {
  await open(page);
  const region = panel(page);
  await expect(region.getByText("MacBook Pro")).toBeVisible();
  await expect(region.getByText("192.168.1.20:47800")).toBeVisible();
  await expect(region.getByText("0123 cdef")).toBeVisible();
  await expect(region.getByText(fingerprint)).toHaveCount(0);
});

test("a pairing code shows the QR canvas, the digits and a live countdown", async ({
  page,
}) => {
  await open(page, {
    ...base(),
    pairing: {
      qr: JSON.stringify({
        v: 1,
        address: "192.168.1.20:47800",
        code: "135790",
      }),
      code: "135790",
      expiresAt: Date.now() + 90_000,
    },
  });
  const region = panel(page);
  await expect(
    region.getByRole("img", { name: "Pairing QR code" }),
  ).toBeVisible();
  await expect(region.getByText("135790")).toBeVisible();
  const timer = region.getByRole("timer");
  await expect(timer).toHaveText(/^1:[0-2][0-9]$/);
  await expect(timer).toHaveText(/^1:[0-2][0-9]$/, { timeout: 3000 });
});

test("an expired code reads Expired and New code asks again", async ({
  page,
}) => {
  await open(page, {
    ...base(),
    pairing: { qr: "{}", code: "135790", expiresAt: Date.now() - 1000 },
  });
  const region = panel(page);
  await expect(region.getByRole("timer")).toHaveText("Expired");
  await region.getByRole("button", { name: "New code" }).click();
  expect((await calls(page)).map((c) => c.action)).toEqual(["pair"]);
});

test("a pending phone offers deny, take control and approve view only", async ({
  page,
}) => {
  await open(page, {
    ...base(),
    devices: [
      {
        id: "a",
        name: "Studio iPad",
        online: true,
        controlling: true,
        ping: 12,
      },
    ],
    pending: { id: "b", name: "My iPhone" },
  });
  const region = panel(page);
  const ask = region.getByRole("group", { name: "Pairing request" });
  await expect(ask.getByText("My iPhone wants to pair")).toBeVisible();
  await ask.getByRole("button", { name: "Take control" }).click();
  await ask.getByRole("button", { name: "Approve view only" }).click();
  await ask.getByRole("button", { name: "Deny" }).click();
  expect(await calls(page)).toEqual([
    { action: "transfer", id: "b" },
    { action: "approve", id: "b" },
    { action: "deny", id: "b" },
  ]);
});

test("paired devices list their role and ping and can be revoked", async ({
  page,
}) => {
  await open(page, {
    ...base(),
    devices: [
      {
        id: "a",
        name: "Studio iPad",
        online: true,
        controlling: true,
        ping: 12,
      },
      { id: "b", name: "My iPhone", online: true, controlling: false },
      { id: "c", name: "Garage iPhone", online: false, controlling: false },
    ],
  });
  const region = panel(page);
  await expect(region.getByText("3 paired · 1 controlling")).toBeVisible();
  await expect(region.getByText("Controlling · 12 ms")).toBeVisible();
  await expect(region.getByText("View only · —")).toBeVisible();
  await expect(region.getByText("Offline · —")).toBeVisible();
  await expect(
    region.getByRole("button", { name: "Give control" }),
  ).toHaveCount(1);
  await region.getByRole("button", { name: "Revoke Garage iPhone" }).click();
  expect(await calls(page)).toEqual([{ action: "revoke", id: "c" }]);
});

test("manual entry needs an address and six digits before it sends", async ({
  page,
}) => {
  await open(page);
  const region = panel(page);
  await region.getByText("Enter a code instead").click();
  const send = region.getByRole("button", { name: "Send code" });
  await send.click();
  await expect(region.getByRole("alert")).toHaveText(/host address/i);
  expect(await calls(page)).toEqual([]);
  await region.getByLabel("Host address").fill("192.168.1.20:47800");
  await region.getByLabel("Six-digit code").fill("12 34-56");
  await region.getByLabel("Fingerprint on the phone").fill(fingerprint);
  await send.click();
  const [call] = await calls(page);
  expect(call.action).toBe("pair");
  expect(JSON.parse(call.id!)).toEqual({
    address: "192.168.1.20:47800",
    code: "123456",
    fingerprint,
  });
});

test("a bridge error is explained in words", async ({ page }) => {
  await open(page, { ...base(), error: "expired" });
  await expect(panel(page).getByRole("alert")).toHaveText(/expired/i);
});

test("without a bridge the panel says so and stays inert", async ({ page }) => {
  await page.goto("/?desktop&lab=phones");
  const region = panel(page);
  await expect(region.getByText(/needs the desktop app/i)).toBeVisible();
  await expect(region.getByRole("button")).toHaveCount(0);
});

test("the panel fits a narrow dock and a short dock without overflow", async ({
  page,
}) => {
  for (const [w, h] of [
    [200, 640],
    [288, 640],
    [520, 220],
    [560, 160],
  ]) {
    await open(page, base(), "&w=" + w + "&h=" + h);
    const frame = page.getByRole("region", { name: "Phones frame" });
    const body = panel(page);
    const sizes = await body.evaluate((node) => ({
      scroll: node.scrollWidth,
      client: node.clientWidth,
    }));
    expect(sizes.scroll).toBeLessThanOrEqual(sizes.client + 1);
    const box = await frame.boundingBox();
    expect(box!.width).toBe(w);
  }
});

test("the top-bar Phones button reveals the tab and opens a folded dock", async ({
  page,
}) => {
  page.on("pageerror", (error) => {
    throw error;
  });
  await page.goto("/?desktop");
  const left = page.locator('[data-dock="left"]');
  await expect(left.getByRole("tab", { name: "Phones" })).toBeVisible();
  // Fold the dock away first: the button must unfold it, not toggle it.
  await left.getByRole("button", { name: "Collapse left dock" }).click();
  await page.getByRole("button", { name: "Phones", exact: true }).click();
  await expect(left.getByRole("tab", { name: "Phones" })).toHaveAttribute(
    "aria-selected",
    "true",
  );
  await expect(
    page.getByRole("region", { name: "Phones", exact: true }),
  ).toBeVisible();
  // Pressing it again while Phones is already open keeps it open.
  await page.getByRole("button", { name: "Phones", exact: true }).click();
  await expect(
    page.getByRole("region", { name: "Phones", exact: true }),
  ).toBeVisible();
});

test("the Project panel has a Phones row that reveals the Phones tab", async ({
  page,
}) => {
  page.on("pageerror", (error) => {
    throw error;
  });
  await page.goto("/?desktop");
  const left = page.locator('[data-dock="left"]');
  await left.getByRole("tab", { name: "Project" }).click();
  await left
    .getByRole("button", { name: "Pair a phone or manage remotes" })
    .click();
  await expect(left.getByRole("tab", { name: "Phones" })).toHaveAttribute(
    "aria-selected",
    "true",
  );
});
