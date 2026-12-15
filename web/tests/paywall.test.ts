import test from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import {
  FREE_TIER,
  METER_KEY,
  Paywall,
  UNLOCK_KEY,
  allowsAdding,
  charge,
  freshMeter,
  isOverCap,
  meterStatus,
  parseCharges,
  reconcile,
  type ClockSample,
  type MeterState,
} from "../src/paywall";

interface Step {
  op: string;
  seconds?: number;
  delta?: number;
  bootID?: string;
  offFor?: number;
  uptimeAfterBoot?: number;
  status?: string;
  remaining?: number;
  tamperEvents?: number;
}
interface Fixture {
  start: ClockSample;
  scenarios: { name: string; start?: ClockSample; steps: Step[] }[];
}

/** Same moves as Swift's ManualClock. */
const fakeClock = (
  start: ClockSample = { wall: 1_800_000_000, uptime: 1000, bootID: "boot-a" },
) => {
  const sample = { ...start };
  return {
    now: () => ({ ...sample }),
    advance(seconds: number) {
      sample.wall += seconds;
      sample.uptime += seconds;
    },
    setWall(delta: number) {
      sample.wall += delta;
    },
    reboot(bootID: string, offFor: number, uptimeAfterBoot: number) {
      sample.wall += offFor + uptimeAfterBoot;
      sample.uptime = uptimeAfterBoot;
      sample.bootID = bootID;
    },
  };
};

const fakeStorage = (initial: Record<string, string> = {}) => {
  const map = new Map(Object.entries(initial));
  return {
    get length() {
      return map.size;
    },
    clear: () => map.clear(),
    getItem: (k: string) => map.get(k) ?? null,
    key: (i: number) => [...map.keys()][i] ?? null,
    removeItem: (k: string) => void map.delete(k),
    setItem: (k: string, v: string) => void map.set(k, String(v)),
  } satisfies Storage;
};

const stored = (storage: Storage): MeterState =>
  JSON.parse(storage.getItem(METER_KEY)!);

/** The most any tab has claimed: exact usage or a live tab's pre-charge. What a reload counts. */
const claimed = (storage: Storage) => {
  const raw = storage.getItem(METER_KEY);
  return Math.max(stored(storage).usedSeconds, ...Object.values(parseCharges(raw)));
};

/** Shared storage that, like a browser, fires the storage event on every other tab after each write. */
const browserTabs = () => {
  const storage = fakeStorage();
  const tabs: Paywall[] = [];
  const setItem = storage.setItem;
  const tabStorage = (self: () => Paywall | undefined) =>
    ({
      ...storage,
      get length() {
        return storage.length;
      },
      setItem(k: string, v: string) {
        const before = storage.getItem(k);
        setItem(k, v);
        if (before === v) return;
        for (const t of tabs) if (t !== self()) t.syncFromStorage();
      },
    }) satisfies Storage;
  return {
    storage,
    open(clock: ReturnType<typeof fakeClock>) {
      let tab: Paywall | undefined;
      tab = new Paywall(tabStorage(() => tab), clock.now);
      tabs.push(tab);
      return tab;
    },
    close(tab: Paywall) {
      tab.flush();
      tabs.splice(tabs.indexOf(tab), 1);
    },
    crash(tab: Paywall) {
      tabs.splice(tabs.indexOf(tab), 1);
    },
  };
};

const need = <T>(v: T | undefined, label: string): T => {
  assert.notEqual(v, undefined, label + ": missing field");
  return v as T;
};

test("shared meter scenarios", () => {
  const url = new URL(
    "../../docs/paywall/meter-scenarios.json",
    import.meta.url,
  );
  const fixture: Fixture = JSON.parse(readFileSync(url, "utf8"));
  assert.ok(fixture.scenarios.length > 0);
  for (const scenario of fixture.scenarios) {
    const clock = fakeClock(scenario.start ?? fixture.start);
    let state = freshMeter(clock.now());
    for (const [index, step] of scenario.steps.entries()) {
      const label = `${scenario.name} — step ${index + 1} (${step.op})`;
      switch (step.op) {
        case "charge": {
          const now = clock.now();
          state = charge(reconcile(state, now), need(step.seconds, label), now);
          break;
        }
        case "reconcile":
          state = reconcile(state, clock.now());
          break;
        case "setUsed":
          state = { ...state, usedSeconds: need(step.seconds, label) };
          break;
        case "advance":
          clock.advance(need(step.seconds, label));
          break;
        case "setWall":
          clock.setWall(need(step.delta, label));
          break;
        case "reboot":
          clock.reboot(
            need(step.bootID, label),
            need(step.offFor, label),
            need(step.uptimeAfterBoot, label),
          );
          break;
        case "expect": {
          const status = meterStatus(state, clock.now());
          const expected = need(step.remaining, label);
          assert.equal(status.kind, step.status, label);
          assert.ok(
            Math.abs(status.remaining - expected) < 0.001,
            `${label}: remaining ${status.remaining}, expected ${expected}`,
          );
          if (step.tamperEvents !== undefined)
            assert.equal(
              reconcile(state, clock.now()).tamperEvents,
              step.tamperEvents,
              label,
            );
          break;
        }
        default:
          assert.fail(`${label}: unknown op`);
      }
    }
  }
});

test("allowsAdding/isOverCap table", () => {
  assert.equal(allowsAdding(1, 3, "free"), true);
  assert.equal(allowsAdding(1, 4, "free"), false);
  assert.equal(allowsAdding(3, 2, "free"), false);
  assert.equal(allowsAdding(1, 4, "pending"), false);
  assert.equal(allowsAdding(40, 40, "unlocked"), true);
  assert.equal(allowsAdding(0, 9, "free"), true);
  assert.equal(isOverCap(5, "free"), true);
  assert.equal(isOverCap(4, "free"), false);
  assert.equal(isOverCap(5, "pending"), false);
  assert.equal(isOverCap(5, "unlocked"), false);
});

test("tick charges only while live", () => {
  const clock = fakeClock();
  const paywall = new Paywall(fakeStorage(), clock.now);
  paywall.tick(1);
  assert.equal(paywall.state.usedSeconds, 0);
  paywall.setOutputLive(true);
  for (let i = 0; i < 30; i++) {
    clock.advance(1);
    paywall.tick(1);
  }
  assert.deepEqual(paywall.status, { kind: "allowance", remaining: 570 });
  paywall.setOutputLive(false);
  paywall.tick(1);
  assert.equal(paywall.state.usedSeconds, 30);
  paywall.setPretendUnlocked(true);
  paywall.setOutputLive(true);
  paywall.tick(1);
  assert.equal(paywall.state.usedSeconds, 30);
});

test("tick clamps to 2 s", () => {
  const paywall = new Paywall(fakeStorage(), fakeClock().now);
  paywall.setOutputLive(true);
  paywall.tick(500);
  assert.equal(paywall.state.usedSeconds, 2);
  paywall.tick(-5);
  paywall.tick(NaN);
  assert.equal(paywall.state.usedSeconds, 2);
});

test("precharge is stored ahead of usage", () => {
  const storage = fakeStorage();
  const clock = fakeClock();
  const paywall = new Paywall(storage, clock.now);
  paywall.setOutputLive(true);
  for (let i = 0; i < 40; i++) {
    clock.advance(0.7);
    paywall.tick(0.7);
    const used = claimed(storage);
    assert.ok(used >= paywall.state.usedSeconds, `step ${i}: ${used}`);
    assert.ok(stored(storage).usedSeconds <= paywall.state.usedSeconds, "usage is stored exact");
    assert.ok(used <= paywall.state.usedSeconds + FREE_TIER.precharge);
  }
  // Closing the tab now reloads at least the in-memory usage.
  const reloaded = new Paywall(storage, clock.now);
  assert.ok(reloaded.state.usedSeconds >= paywall.state.usedSeconds);
});

test("flush writes exact usage", () => {
  const storage = fakeStorage();
  const paywall = new Paywall(storage, fakeClock().now);
  paywall.setOutputLive(true);
  paywall.tick(1.5);
  assert.equal(claimed(storage), 1.5 + FREE_TIER.precharge);
  paywall.flush();
  assert.equal(claimed(storage), 1.5);
  assert.deepEqual(parseCharges(storage.getItem(METER_KEY)), {});
  paywall.tick(1);
  paywall.setOutputLive(false);
  assert.equal(stored(storage).usedSeconds, 2.5);
});

test("reaching the allowance locks and status says locked", () => {
  const storage = fakeStorage();
  const clock = fakeClock();
  const paywall = new Paywall(storage, clock.now);
  paywall.setOutputLive(true);
  for (let i = 0; i < 300; i++) {
    clock.advance(2);
    paywall.tick(2);
  }
  assert.equal(paywall.status.kind, "locked");
  assert.equal(paywall.status.remaining, FREE_TIER.lockDuration);
  assert.notEqual(stored(storage).lock, null);
  clock.advance(FREE_TIER.lockDuration);
  paywall.reconcileNow();
  assert.deepEqual(paywall.status, { kind: "allowance", remaining: 600 });
  assert.equal(stored(storage).lock, null);
});

test("a stored used-up allowance locks on construction", () => {
  const clock = fakeClock();
  // Killed at 598 s with the 5 s pre-charge stored (capped at 600).
  const killed = { ...freshMeter(clock.now()), usedSeconds: 600 };
  const storage = fakeStorage({ [METER_KEY]: JSON.stringify(killed) });
  const paywall = new Paywall(storage, clock.now);
  assert.equal(paywall.status.kind, "locked");
  assert.equal(paywall.status.remaining, FREE_TIER.lockDuration);
  // The lock is stored, so a reload an hour later keeps its start.
  clock.reboot("boot-b", 3600, 10);
  const later = new Paywall(storage, clock.now);
  assert.equal(later.status.kind, "locked");
  assert.equal(later.status.remaining, FREE_TIER.lockDuration - 3610);
});

test("pretend unlock persists and flips entitlement", () => {
  const storage = fakeStorage();
  const paywall = new Paywall(storage, fakeClock().now);
  assert.equal(paywall.entitlement, "free");
  paywall.setPretendUnlocked(true);
  assert.equal(paywall.entitlement, "unlocked");
  assert.equal(storage.getItem(UNLOCK_KEY), "1");
  assert.equal(new Paywall(storage, fakeClock().now).entitlement, "unlocked");
  paywall.setPretendUnlocked(false);
  assert.equal(storage.getItem(UNLOCK_KEY), null);
  assert.equal(new Paywall(storage, fakeClock().now).entitlement, "free");
});

test("debug hooks", () => {
  const storage = fakeStorage();
  const paywall = new Paywall(storage, fakeClock().now);
  paywall.debugSetUsed(590);
  assert.deepEqual(paywall.status, { kind: "allowance", remaining: 10 });
  assert.equal(stored(storage).usedSeconds, 590);
  paywall.debugSetUsed(600);
  assert.equal(paywall.status.kind, "locked");
  paywall.debugExpireLock();
  assert.deepEqual(paywall.status, { kind: "allowance", remaining: 600 });
  paywall.debugSetUsed(300);
  paywall.debugReset();
  assert.deepEqual(paywall.status, { kind: "allowance", remaining: 600 });
  assert.equal(stored(storage).usedSeconds, 0);
});

test("unreadable storage starts fresh", () => {
  for (const raw of ["{not json", '{"version":99}', "null", ""]) {
    const paywall = new Paywall(
      fakeStorage({ [METER_KEY]: raw }),
      fakeClock().now,
    );
    assert.deepEqual(
      paywall.status,
      { kind: "allowance", remaining: 600 },
      raw,
    );
  }
  const throwing = {
    ...fakeStorage(),
    getItem: () => {
      throw new Error("denied");
    },
    setItem: () => {
      throw new Error("denied");
    },
  } as Storage;
  const paywall = new Paywall(throwing, fakeClock().now);
  paywall.setOutputLive(true);
  paywall.tick(1);
  paywall.setPretendUnlocked(true);
  assert.equal(paywall.state.usedSeconds, 1);
});

test("storage null (no localStorage) still works in memory", () => {
  const clock = fakeClock();
  const paywall = new Paywall(null, clock.now);
  paywall.setOutputLive(true);
  for (let i = 0; i < 5; i++) {
    clock.advance(1);
    paywall.tick(1);
  }
  paywall.flush();
  paywall.setPretendUnlocked(true);
  assert.equal(paywall.entitlement, "unlocked");
  assert.deepEqual(paywall.status, { kind: "allowance", remaining: 595 });
});

/** Counts writes to a fake Storage. */
const counted = (storage: Storage) => {
  const counter = { writes: 0 };
  const setItem = storage.setItem;
  storage.setItem = (k: string, v: string) => {
    counter.writes++;
    setItem(k, v);
  };
  return counter;
};

test("two tabs: a stale tab flushing after the other locks keeps the lock", () => {
  const storage = fakeStorage();
  const start = { wall: 1_800_000_000, uptime: 1000 };
  const clockA = fakeClock({ ...start, bootID: "tab-a" });
  const clockB = fakeClock({ ...start, uptime: 5, bootID: "tab-b" });
  const stale = new Paywall(storage, clockA.now);
  const active = new Paywall(storage, clockB.now);
  active.setOutputLive(true);
  for (let i = 0; i < 300; i++) {
    clockA.advance(2);
    clockB.advance(2);
    active.tick(2);
  }
  assert.equal(active.status.kind, "locked");
  // Unchanged: hiding the stale tab writes nothing.
  const counter = counted(storage);
  stale.flush();
  assert.equal(counter.writes, 0);
  assert.notEqual(stored(storage).lock, null);
  // Changed: the stale tab merges instead of overwriting.
  stale.setOutputLive(true);
  stale.tick(1);
  stale.setOutputLive(false);
  assert.notEqual(stored(storage).lock, null);
  assert.equal(stored(storage).usedSeconds, 600);
  assert.equal(stale.status.kind, "locked");
  assert.equal(new Paywall(storage, clockA.now).status.kind, "locked");
  // The storage event path picks up the other tab too.
  const other = new Paywall(storage, clockA.now);
  other.debugReset();
  active.syncFromStorage();
  assert.equal(active.status.kind, "locked", "a sync never loosens");
});

test("two tabs: usage from both adds up and the unlock syncs", () => {
  const storage = fakeStorage();
  const a = new Paywall(
    storage,
    fakeClock({ wall: 1_800_000_000, uptime: 1, bootID: "a" }).now,
  );
  const b = new Paywall(
    storage,
    fakeClock({ wall: 1_800_000_000, uptime: 2, bootID: "b" }).now,
  );
  b.setOutputLive(true);
  for (let i = 0; i < 50; i++) b.tick(2);
  b.setOutputLive(false);
  a.syncFromStorage();
  assert.equal(a.state.usedSeconds, 100);
  b.setPretendUnlocked(true);
  a.syncFromStorage();
  assert.equal(a.entitlement, "unlocked");
});

test("no writes while locked and live over many ticks", () => {
  const storage = fakeStorage();
  const clock = fakeClock();
  const paywall = new Paywall(storage, clock.now);
  const counter = counted(storage);
  paywall.debugSetUsed(590);
  paywall.setOutputLive(true);
  counter.writes = 0;
  for (let i = 0; i < 1000; i++) {
    clock.advance(0.016);
    paywall.tick(0.016);
  }
  // Near the cap the pre-charge is capped at 600, so writes stop well before it.
  assert.ok(counter.writes <= 4, `${counter.writes} writes near the cap`);
  paywall.debugSetUsed(600);
  assert.equal(paywall.status.kind, "locked");
  counter.writes = 0;
  for (let i = 0; i < 1000; i++) {
    clock.advance(0.016);
    paywall.tick(0.016);
  }
  assert.equal(counter.writes, 0);
});

test("reconcileNow clears an expired lock without output", () => {
  const storage = fakeStorage();
  const clock = fakeClock();
  const paywall = new Paywall(storage, clock.now);
  const counter = counted(storage);
  paywall.debugSetUsed(600);
  assert.equal(paywall.status.kind, "locked");
  counter.writes = 0;
  clock.advance(60);
  paywall.reconcileNow();
  assert.equal(counter.writes, 0, "nothing changed, nothing written");
  clock.advance(FREE_TIER.lockDuration);
  paywall.reconcileNow();
  assert.deepEqual(paywall.status, { kind: "allowance", remaining: 600 });
  assert.equal(counter.writes, 1);
  assert.equal(stored(storage).lock, null);
  assert.equal(stored(storage).usedSeconds, 0);
});

test("live tabs: two projecting windows don't compound each other's pre-charge", () => {
  const browser = browserTabs();
  const clockA = fakeClock({ wall: 1_800_000_000, uptime: 10, bootID: "a" });
  const clockB = fakeClock({ wall: 1_800_000_000, uptime: 20, bootID: "b" });
  const a = browser.open(clockA);
  const b = browser.open(clockB);
  a.setOutputLive(true);
  b.setOutputLive(true);
  // One minute at 60 fps in both windows at once.
  for (let i = 0; i < 3600; i++) {
    clockA.advance(1 / 60);
    clockB.advance(1 / 60);
    a.tick(1 / 60);
    b.tick(1 / 60);
  }
  assert.equal(a.status.kind, "allowance");
  assert.equal(b.status.kind, "allowance");
  assert.ok(a.state.usedSeconds <= 61, `a used ${a.state.usedSeconds}`);
  assert.ok(b.state.usedSeconds <= 61, `b used ${b.state.usedSeconds}`);
  assert.ok(stored(browser.storage).usedSeconds <= 61);
  a.setOutputLive(false);
  b.setOutputLive(false);
  assert.ok(claimed(browser.storage) <= 61, `${claimed(browser.storage)} claimed after both stop`);
});

test("live tabs: an idle tab never writes back another tab's pre-charge", () => {
  const browser = browserTabs();
  const clockA = fakeClock({ wall: 1_800_000_000, uptime: 10, bootID: "a" });
  const clockB = fakeClock({ wall: 1_800_000_000, uptime: 20, bootID: "b" });
  const a = browser.open(clockA);
  const idle = browser.open(clockB);
  a.setOutputLive(true);
  for (let i = 0; i < 10; i++) {
    clockA.advance(1);
    clockB.advance(1);
    a.tick(1);
  }
  assert.ok(idle.state.usedSeconds <= 10, `idle adopted ${idle.state.usedSeconds}`);
  a.setOutputLive(false);
  browser.close(idle);
  browser.close(a);
  assert.equal(claimed(browser.storage), 10);
  assert.equal(new Paywall(browser.storage, clockA.now).state.usedSeconds, 10);
});

test("live tabs: a tab that crashes mid-projection still forfeits its pre-charge", () => {
  const browser = browserTabs();
  const clockA = fakeClock({ wall: 1_800_000_000, uptime: 10, bootID: "a" });
  const clockB = fakeClock({ wall: 1_800_000_000, uptime: 20, bootID: "b" });
  const a = browser.open(clockA);
  const idle = browser.open(clockB);
  a.setOutputLive(true);
  for (let i = 0; i < 10; i++) {
    clockA.advance(1);
    a.tick(1);
  }
  browser.crash(a);
  // Ticks keep at least a second claimed ahead, and the idle tab's own writes keep that claim.
  browser.close(idle);
  const reloaded = new Paywall(browser.storage, clockB.now);
  assert.ok(
    reloaded.state.usedSeconds >= 11,
    `reload counted ${reloaded.state.usedSeconds}`,
  );
  // Projecting 598 s and crashing locks at the next load.
  const browser2 = browserTabs();
  const c = browser2.open(clockA);
  c.setOutputLive(true);
  for (let i = 0; i < 299; i++) {
    clockA.advance(2);
    c.tick(2);
  }
  browser2.crash(c);
  assert.equal(new Paywall(browser2.storage, clockA.now).status.kind, "locked");
});
