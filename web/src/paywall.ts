// Free tier for Aperture. A port of ios/Packages/ApexCore/Sources/ApexCore/FreeTier.swift and
// OutputMeterPolicy.swift; both must pass docs/paywall/meter-scenarios.json. Rules: docs/paywall.md.
// Web has no App Store, so "unlocked" only comes from the Workbench pretend switch.

export const FREE_TIER = {
  shapeCap: 4,
  outputAllowance: 600,
  lockDuration: 86_400,
  rollbackTolerance: 300,
  precharge: 5,
} as const;

export type Entitlement = "pending" | "free" | "unlocked";
export type PaywallReason = "shapeCap" | "overCapProject" | "outputLocked" | "manual";

/** One reading of the clocks. wall: seconds since 1970. uptime: seconds since this page loaded. */
export interface ClockSample {
  wall: number;
  uptime: number;
  bootID: string;
}

export interface MeterLock {
  startedWall: number;
  startedUptime: number;
  bootID: string;
}

/** Same JSON shape as Swift's OutputMeterState.encoded(). */
export interface MeterState {
  version: 1;
  usedSeconds: number;
  lock: MeterLock | null;
  highWaterWall: number;
  tamperEvents: number;
}

export type MeterStatus =
  | { kind: "allowance"; remaining: number }
  | { kind: "locked"; remaining: number; until: number };

export function allowsAdding(adding: number, existing: number, entitlement: Entitlement) {
  if (entitlement === "unlocked" || adding <= 0) return true;
  return existing + adding <= FREE_TIER.shapeCap;
}

export function isOverCap(shapeCount: number, entitlement: Entitlement) {
  return entitlement === "free" && shapeCount > FREE_TIER.shapeCap;
}

export function freshMeter(s: ClockSample): MeterState {
  return { version: 1, usedSeconds: 0, lock: null, highWaterWall: s.wall, tamperEvents: 0 };
}

const lockAt = (s: ClockSample): MeterLock => ({
  startedWall: s.wall,
  startedUptime: s.uptime,
  bootID: s.bootID,
});

function sameBoot(lock: MeterLock, s: ClockSample) {
  if (lock.bootID && s.bootID) return lock.bootID === s.bootID;
  return s.uptime >= lock.startedUptime;
}

function sanitized(state: MeterState): MeterState {
  const used = Number.isFinite(state.usedSeconds) ? state.usedSeconds : FREE_TIER.outputAllowance;
  return {
    ...state,
    usedSeconds: Math.min(Math.max(used, 0), FREE_TIER.outputAllowance),
    tamperEvents: Math.max(state.tamperEvents || 0, 0),
  };
}

/** See OutputMeterPolicy.reconcile in Swift. */
export function reconcile(state: MeterState, s: ClockSample): MeterState {
  const next = sanitized(state);
  const woundBack = s.wall < next.highWaterWall - FREE_TIER.rollbackTolerance;
  const lock = next.lock;
  if (lock) {
    if (sameBoot(lock, s)) {
      if (Math.max(0, s.uptime - lock.startedUptime) >= FREE_TIER.lockDuration) {
        next.lock = null;
        next.usedSeconds = 0;
      }
    } else if (woundBack) {
      next.tamperEvents += 1;
      next.lock = lockAt(s);
    } else {
      const elapsed = Math.max(0, s.wall - lock.startedWall);
      if (elapsed >= FREE_TIER.lockDuration) {
        next.lock = null;
        next.usedSeconds = 0;
      } else {
        next.lock = { startedWall: lock.startedWall, startedUptime: s.uptime - elapsed, bootID: s.bootID };
      }
    }
  } else if (next.usedSeconds >= FREE_TIER.outputAllowance) {
    next.lock = lockAt(s);
  }
  if (s.wall > next.highWaterWall) next.highWaterWall = s.wall;
  return next;
}

/** See OutputMeterPolicy.charge in Swift. Reconcile first. */
export function charge(state: MeterState, seconds: number, s: ClockSample): MeterState {
  if (state.lock || !Number.isFinite(seconds) || seconds <= 0) return state;
  const used = Math.min(FREE_TIER.outputAllowance, state.usedSeconds + seconds);
  return { ...state, usedSeconds: used, lock: used >= FREE_TIER.outputAllowance ? lockAt(s) : null };
}

export function meterStatus(state: MeterState, s: ClockSample): MeterStatus {
  const current = reconcile(state, s);
  if (!current.lock)
    return { kind: "allowance", remaining: Math.max(0, FREE_TIER.outputAllowance - current.usedSeconds) };
  const remaining = Math.max(0, FREE_TIER.lockDuration - Math.max(0, s.uptime - current.lock.startedUptime));
  return { kind: "locked", remaining, until: s.wall + remaining };
}

/** Reads the stored JSON. Unreadable or unknown versions start fresh. */
export function parseMeter(raw: string | null, s: ClockSample): MeterState {
  try {
    const v = raw ? JSON.parse(raw) : null;
    if (v && v.version === 1 && typeof v.usedSeconds === "number" && typeof v.highWaterWall === "number")
      return { version: 1, usedSeconds: v.usedSeconds, lock: v.lock ?? null, highWaterWall: v.highWaterWall, tamperEvents: v.tamperEvents ?? 0 };
  } catch {
    // Fall through to a fresh meter.
  }
  return freshMeter(s);
}

/** A page load is a "boot": uptime restarts and so does this ID. */
const pageBootID =
  typeof crypto !== "undefined" && "randomUUID" in crypto ? crypto.randomUUID() : String(Math.random());

export const systemClock = (): ClockSample => ({
  wall: Date.now() / 1000,
  uptime: (typeof performance !== "undefined" ? performance.now() : 0) / 1000,
  bootID: pageBootID,
});

/** Device-wide keys, shared by every study variant so switching variant can't reset the meter. */
export const METER_KEY = "apex.paywall.meter.v1";
export const UNLOCK_KEY = "apex.paywall.unlocked";

/** Runtime meter: counts projected seconds, pre-charges storage, publishes status. Task 10 implements. */
export class Paywall {
  entitlement: Entitlement = "free";
  status: MeterStatus = { kind: "allowance", remaining: FREE_TIER.outputAllowance };
  live = false;
  state: MeterState;
  constructor(
    readonly storage: Storage | null,
    readonly clock: () => ClockSample = systemClock,
  ) {
    const now = clock();
    this.state = reconcile(parseMeter(storage?.getItem(METER_KEY) ?? null, now), now);
    this.status = meterStatus(this.state, now);
    if (storage?.getItem(UNLOCK_KEY) === "1") this.entitlement = "unlocked";
  }
  /** Starts or stops counting. Stopping writes the exact usage. */
  setOutputLive(live: boolean) {
    this.live = live;
  }
  /** Adds elapsed monotonic seconds of live output, clamped to 0..2. Called from the render loop. */
  tick(_elapsedSeconds: number) {}
  reconcileNow() {}
  /** Writes the exact usage, dropping any pre-charge (page hidden, output stopped). */
  flush() {}
  /** Workbench switch. Persisted under UNLOCK_KEY. */
  setPretendUnlocked(_on: boolean) {}
  debugReset() {}
  debugSetUsed(_seconds: number) {}
  debugExpireLock() {}
}
