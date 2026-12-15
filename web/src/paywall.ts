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
  /** Uptime and boot when highWaterWall was last seen. Absent in states written before these fields. */
  highWaterUptime?: number | null;
  highWaterBootID?: string | null;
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
  return {
    version: 1,
    usedSeconds: 0,
    lock: null,
    highWaterWall: s.wall,
    tamperEvents: 0,
    highWaterUptime: s.uptime,
    highWaterBootID: s.bootID,
  };
}

/** A new lock never starts before the wall floor. See OutputMeterPolicy.startLock in Swift. */
const lockAt = (s: ClockSample, floor: number): MeterLock => ({
  startedWall: Math.max(s.wall, floor),
  startedUptime: s.uptime,
  bootID: s.bootID,
});

/** See OutputMeterPolicy.wallFloor in Swift. */
export function wallFloor(state: MeterState, s: ClockSample) {
  const anchorUptime = state.highWaterUptime,
    anchorBoot = state.highWaterBootID;
  if (anchorUptime == null || anchorBoot == null) return state.highWaterWall;
  const same =
    anchorBoot && s.bootID ? anchorBoot === s.bootID : s.uptime >= anchorUptime;
  if (!same || s.uptime < anchorUptime) return state.highWaterWall;
  return state.highWaterWall + (s.uptime - anchorUptime);
}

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
  const floor = wallFloor(next, s);
  const woundBack = s.wall < floor - FREE_TIER.rollbackTolerance;
  const lock = next.lock;
  if (lock) {
    if (sameBoot(lock, s)) {
      if (Math.max(0, s.uptime - lock.startedUptime) >= FREE_TIER.lockDuration) {
        next.lock = null;
        next.usedSeconds = 0;
      }
    } else if (woundBack) {
      next.tamperEvents += 1;
      next.lock = lockAt(s, floor);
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
    next.lock = lockAt(s, floor);
  }
  next.highWaterWall = Math.max(s.wall, floor);
  next.highWaterUptime = s.uptime;
  next.highWaterBootID = s.bootID;
  return next;
}

/** See OutputMeterPolicy.charge in Swift. Reconcile first. */
export function charge(state: MeterState, seconds: number, s: ClockSample): MeterState {
  if (state.lock || !Number.isFinite(seconds) || seconds <= 0) return state;
  const used = Math.min(FREE_TIER.outputAllowance, state.usedSeconds + seconds);
  return { ...state, usedSeconds: used, lock: used >= FREE_TIER.outputAllowance ? lockAt(s, wallFloor(state, s)) : null };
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
      return {
        version: 1,
        usedSeconds: v.usedSeconds,
        lock: v.lock ?? null,
        highWaterWall: v.highWaterWall,
        tamperEvents: v.tamperEvents ?? 0,
        highWaterUptime: typeof v.highWaterUptime === "number" ? v.highWaterUptime : null,
        highWaterBootID: typeof v.highWaterBootID === "string" ? v.highWaterBootID : null,
      };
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

/** Runtime meter: counts projected seconds, pre-charges storage, publishes status. Mirrors iOS OutputMeter. */
export class Paywall {
  entitlement: Entitlement = "free";
  status: MeterStatus = {
    kind: "allowance",
    remaining: FREE_TIER.outputAllowance,
  };
  live = false;
  state: MeterState;
  /** Usage last written to storage, pre-charge included. */
  private storedUsage = 0;
  private storedLock = "null";
  constructor(
    readonly storage: Storage | null,
    readonly clock: () => ClockSample = systemClock,
  ) {
    const now = clock();
    this.state = reconcile(parseMeter(this.read(METER_KEY), now), now);
    this.status = meterStatus(this.state, now);
    if (this.read(UNLOCK_KEY) === "1") this.entitlement = "unlocked";
    // Store the reconciled state so a lock started here keeps its start time across reloads.
    this.save(false);
  }
  /** Starts or stops counting. Stopping writes the exact usage. */
  setOutputLive(live: boolean) {
    if (live === this.live) return;
    this.live = live;
    if (!live) this.flush();
  }
  /** Adds elapsed monotonic seconds of live output, clamped to 0..2. Called from the render loop. */
  tick(elapsedSeconds: number) {
    // Only free output counts; web has no separate liveness rule for the entitlement.
    if (!this.live || this.entitlement !== "free") return;
    const seconds = Number.isFinite(elapsedSeconds)
      ? Math.min(Math.max(elapsedSeconds, 0), 2)
      : 0;
    const now = this.clock();
    this.state = charge(reconcile(this.state, now), seconds, now);
    if (
      this.state.usedSeconds + 1 > this.storedUsage ||
      JSON.stringify(this.state.lock) !== this.storedLock
    )
      this.save(true);
    this.status = meterStatus(this.state, now);
  }
  reconcileNow() {
    const now = this.clock();
    const next = reconcile(this.state, now);
    const changed = JSON.stringify(next) !== JSON.stringify(this.state);
    this.state = next;
    if (changed) this.save(this.live);
    this.status = meterStatus(this.state, now);
  }
  /** Writes the exact usage, dropping any pre-charge (page hidden, output stopped). */
  flush() {
    this.save(false);
  }
  /** Workbench switch. Persisted under UNLOCK_KEY. */
  setPretendUnlocked(on: boolean) {
    this.entitlement = on ? "unlocked" : "free";
    try {
      if (on) this.storage?.setItem(UNLOCK_KEY, "1");
      else this.storage?.removeItem(UNLOCK_KEY);
    } catch {
      // In memory only.
    }
    if (on) this.flush();
  }
  debugReset() {
    this.edit(freshMeter(this.clock()));
  }
  debugSetUsed(seconds: number) {
    this.edit({ ...this.state, usedSeconds: seconds, lock: null });
  }
  debugExpireLock() {
    const lock = this.state.lock;
    if (!lock) return;
    const d = FREE_TIER.lockDuration;
    this.edit({
      ...this.state,
      lock: {
        ...lock,
        startedWall: lock.startedWall - d,
        startedUptime: lock.startedUptime - d,
      },
    });
  }

  private edit(state: MeterState) {
    const now = this.clock();
    this.state = reconcile(state, now);
    this.save(this.live);
    this.status = meterStatus(this.state, now);
  }
  /** Writes the state, ahead by the pre-charge when asked, so a closed tab can't refund usage. */
  private save(ahead: boolean) {
    const used = ahead
      ? Math.min(
          FREE_TIER.outputAllowance,
          this.state.usedSeconds + FREE_TIER.precharge,
        )
      : this.state.usedSeconds;
    this.storedUsage = used;
    this.storedLock = JSON.stringify(this.state.lock);
    try {
      this.storage?.setItem(
        METER_KEY,
        JSON.stringify({ ...this.state, usedSeconds: used }),
      );
    } catch {
      // Quota or privacy mode: keep counting in memory.
    }
  }
  private read(key: string) {
    try {
      return this.storage?.getItem(key) ?? null;
    } catch {
      return null;
    }
  }
}
