import { expect, test, type Page } from "@playwright/test";

// Phones popover & Settings Phones section on the lab bench: /?desktop&lab=phones.
// The persistent useRemote() hook talks to window.mapperRemote, so each test
// installs a fake bridge before load and records every manage() call.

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
  listeners: ((status: Status) => void)[];
};

const fingerprint = "0123456789abcdef0123456789abcdef";
const base = (): Status => ({
  enabled: true,
  name: "MacBook Pro",
  address: "192.168.1.20:47800",
  fingerprint,
  devices: [],
});

async function open(page: Page, seed: Status = base(), query = "") {
  page.on("pageerror", (error) => {
    throw error;
  });
  await page.addInitScript((first) => {
    const fake: Fake = { status: first as Status, calls: [], listeners: [] };
    (window as unknown as { fakeRemote: Fake }).fakeRemote = fake;
    (window as unknown as { mapperRemote: unknown }).mapperRemote = {
      status: () => Promise.resolve(fake.status),
      manage: (action: string, id?: string) => {
        fake.calls.push({ action, id });
        return Promise.resolve(fake.status);
      },
      onStatus: (cb: (status: Status) => void) => {
        fake.listeners.push(cb);
        return () => {
          const i = fake.listeners.indexOf(cb);
          if (i >= 0) fake.listeners.splice(i, 1);
        };
      },
    };
  }, seed);
  await page.goto("/?desktop&lab=phones" + query);
  if (!query.includes("closed=1")) {
    await expect(
      page.getByRole("dialog", { name: "Phones", exact: true }),
    ).toBeVisible();
  }
}

const popover = (page: Page) =>
  page.getByRole("dialog", { name: "Phones", exact: true });
const calls = (page: Page) =>
  page.evaluate(
    () =>
      (window as unknown as { fakeRemote: Fake }).fakeRemote.calls as {
        action: string;
        id?: string;
      }[],
  );

test("turning Phones on and off goes through the bridge", async ({ page }) => {
  await open(page, { ...base(), enabled: false });
  const dialog = popover(page);
  await expect(dialog.getByText("Off", { exact: true })).toBeVisible();
  await expect(dialog.getByText(/no host bridge/i)).toHaveCount(0);
  await dialog.getByRole("button", { name: "Turn on" }).click();
  expect((await calls(page)).map((c) => c.action)).toEqual(["enable"]);
});

test("durable machine details (name, address, full fingerprint) live in Settings", async ({
  page,
}) => {
  await open(page);
  await popover(page)
    .getByRole("button", { name: /Machine details/ })
    .click();
  const settings = page.getByRole("dialog", { name: "Settings", exact: true });
  await expect(settings).toBeVisible();
  await expect(settings.getByText("MacBook Pro")).toBeVisible();
  await expect(settings.getByText("192.168.1.20:47800")).toBeVisible();
  await expect(settings.getByText(fingerprint)).toBeVisible();
});

test("a pairing code shows the QR canvas, digits, live countdown, and survives close/reopen", async ({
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
  const dialog = popover(page);
  await expect(
    dialog.getByRole("img", { name: "Pairing QR code" }),
  ).toBeVisible();
  await expect(dialog.getByText("135790")).toBeVisible();
  const timer = dialog.getByRole("timer");
  await expect(timer).toHaveText(/^1:[0-2][0-9]$/);

  // Closing and reopening the popover keeps the same pairing session alive.
  await page.keyboard.press("Escape");
  await expect(dialog).toHaveCount(0);
  await page.getByRole("button", { name: /^Phones/ }).click();
  await expect(dialog).toBeVisible();
  await expect(dialog.getByText("135790")).toBeVisible();
  await expect(
    dialog.getByRole("img", { name: "Pairing QR code" }),
  ).toBeVisible();
});

test("an expired code reads Expired and New code asks again", async ({
  page,
}) => {
  await open(page, {
    ...base(),
    pairing: { qr: "{}", code: "135790", expiresAt: Date.now() - 1000 },
  });
  const dialog = popover(page);
  await expect(dialog.getByRole("timer")).toHaveText("Expired");
  await dialog.getByRole("button", { name: "New code" }).click();
  expect((await calls(page)).map((c) => c.action)).toEqual(["pair"]);
});

test("a pending approval raises a floating banner when the popover is closed", async ({
  page,
}) => {
  await open(
    page,
    { ...base(), pending: { id: "a", name: "First phone" } },
    "&closed=1",
  );
  const banner = page.getByRole("region", {
    name: "Incoming pairing request",
  });
  await expect(banner).toBeVisible();
  await expect(banner.getByText("First phone wants to pair")).toBeVisible();
  await banner.getByRole("button", { name: "Approve control" }).click();
  expect(await calls(page)).toEqual([{ action: "approve", id: "a" }]);
});

test("a second phone is approved as view only", async ({ page }) => {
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
  const dialog = popover(page);
  const ask = dialog.getByRole("group", { name: "Pairing request" });
  await expect(ask.getByText("My iPhone wants to pair")).toBeVisible();
  await ask.getByRole("button", { name: "Approve view only" }).click();
  await ask.getByRole("button", { name: "Deny" }).click();
  expect(await calls(page)).toEqual([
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
  const dialog = popover(page);
  await expect(dialog.getByText("3 paired · 1 controlling")).toBeVisible();
  await expect(dialog.getByText("Controlling · 12 ms")).toBeVisible();
  await expect(dialog.getByText("View only · —")).toBeVisible();
  await expect(dialog.getByText("Offline · —")).toBeVisible();
  await expect(
    dialog.getByRole("button", { name: "Give control" }),
  ).toHaveCount(1);
  await dialog.getByRole("button", { name: "Revoke Garage iPhone" }).click();
  expect(await calls(page)).toEqual([{ action: "revoke", id: "c" }]);
});

test("volt primary buttons in Phones use dark --volt-ink text", async ({
  page,
}) => {
  await open(page);
  const pairBtn = popover(page).getByRole("button", { name: "Pair a phone" });
  await expect(pairBtn).toBeVisible();
  await expect(pairBtn).toHaveCSS("background-color", "rgb(216, 255, 62)");
  await expect(pairBtn).toHaveCSS("color", "rgb(17, 22, 9)");
});

test("a bridge error is explained in words", async ({ page }) => {
  await open(page, { ...base(), error: "expired" });
  await expect(popover(page).getByRole("alert")).toHaveText(/expired/i);
});

test("without a bridge the popover says so and stays inert", async ({
  page,
}) => {
  await page.goto("/?desktop&lab=phones");
  const dialog = popover(page);
  await expect(dialog.getByText(/needs the desktop app/i)).toBeVisible();
  await expect(
    dialog.getByRole("button", { name: /Turn on|Pair/ }),
  ).toHaveCount(0);
});
