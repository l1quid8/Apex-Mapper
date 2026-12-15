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

/** The more restrictive of two reconciled states: more usage, any lock (the earliest), the later wall high-water mark. */
export function mergeMeter(a: MeterState, b: MeterState): MeterState {
  const lock =
    a.lock && b.lock
      ? a.lock.startedWall <= b.lock.startedWall
        ? a.lock
        : b.lock
      : (a.lock ?? b.lock);
  const high = b.highWaterWall > a.highWaterWall ? b : a;
  return {
    ...a,
    usedSeconds: Math.max(a.usedSeconds, b.usedSeconds),
    lock,
    highWaterWall: high.highWaterWall,
    highWaterUptime: high.highWaterUptime,
    highWaterBootID: high.highWaterBootID,
    tamperEvents: Math.max(a.tamperEvents, b.tamperEvents),
  };
}

const meaningful = (s: MeterState) =>
  JSON.stringify([s.usedSeconds, s.lock, s.tamperEvents]);

/**
 * Pre-charges kept beside the meter, one per live tab: the usage that tab has claimed ahead (absolute
 * seconds). usedSeconds stays exact, so tabs syncing usage never pick up, and compound, each other's
 * pre-charge. Only a page load folds them in, which is what makes a crashed or killed tab forfeit its own.
 */
export const CHARGES_FIELD = "charges";
type Charges = Record<string, number>;

export function parseCharges(raw: string | null): Charges {
  const out: Charges = {};
  try {
    const v = raw ? JSON.parse(raw)?.[CHARGES_FIELD] : null;
    if (v && typeof v === "object")
      for (const [k, n] of Object.entries(v))
        if (typeof n === "number" && Number.isFinite(n))
          out[k] = Math.min(Math.max(n, 0), FREE_TIER.outputAllowance);
  } catch {
    // No charges.
  }
  return out;
}

const tabID = () =>
  typeof crypto !== "undefined" && "randomUUID" in crypto
    ? crypto.randomUUID()
    : String(Math.random());

/** Runtime meter: counts projected seconds, pre-charges storage, publishes status. Mirrors iOS OutputMeter. */
export class Paywall {
  entitlement: Entitlement = "free";
  status: MeterStatus = {
    kind: "allowance",
    remaining: FREE_TIER.outputAllowance,
  };
  live = false;
  state: MeterState;
  /** This tab's key in the stored pre-charges. */
  private readonly tab = tabID();
  /** Usage this tab last claimed in storage, pre-charge included. */
  private storedUsage = 0;
  private storedLock = "null";
  /** What this tab last wrote (usage, lock, tamper events), so an unchanged flush writes nothing. */
  private written = "";
  /** The raw JSON this tab last wrote. Storage still holding it means no other tab wrote since. */
  private writtenRaw: string | null = null;
  constructor(
    readonly storage: Storage | null,
    readonly clock: () => ClockSample = systemClock,
  ) {
    const now = clock();
    const raw = this.read(METER_KEY);
    const loaded = parseMeter(raw, now);
    // A load counts every stored pre-charge as used: a tab that closed without flushing forfeits its own.
    // A still-live tab's pre-charge is counted too; that costs at most one pre-charge per page load.
    const claimed = Math.max(loaded.usedSeconds, ...Object.values(parseCharges(raw)));
    this.state = reconcile({ ...loaded, usedSeconds: claimed }, now);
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
    const ahead = Math.min(
      FREE_TIER.outputAllowance,
      this.state.usedSeconds + FREE_TIER.precharge,
    );
    if (
      (this.state.usedSeconds + 1 > this.storedUsage &&
        ahead > this.storedUsage) ||
      JSON.stringify(this.state.lock) !== this.storedLock
    )
      this.save(true);
    this.status = meterStatus(this.state, now);
  }
  /** Reconciles against the clocks now. Writes only when usage, the lock or tamper events changed. */
  reconcileNow() {
    const now = this.clock();
    const next = reconcile(this.state, now);
    const changed = meaningful(next) !== meaningful(this.state);
    this.state = next;
    if (changed) this.save(this.live);
    this.status = meterStatus(this.state, now);
  }
  /** Writes the exact usage, dropping any pre-charge (page hidden, output stopped). Skips if unchanged. */
  flush() {
    if (meaningful(this.state) === this.written) return;
    this.save(false);
    this.status = meterStatus(this.state, this.clock());
  }
  /** Picks up another tab's writes (the window storage event). Never loosens this tab's meter. */
  syncFromStorage() {
    const now = this.clock();
    if (this.entitlement !== "pending")
      this.entitlement = this.read(UNLOCK_KEY) === "1" ? "unlocked" : "free";
    const theirs = this.readStored(now);
    if (theirs) this.state = mergeMeter(reconcile(this.state, now), theirs);
    this.status = meterStatus(this.state, now);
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

  /** Debug edits overwrite storage instead of merging, so they can loosen the meter. */
  private edit(state: MeterState) {
    const now = this.clock();
    this.state = reconcile(state, now);
    this.save(this.live, false);
    this.status = meterStatus(this.state, now);
  }
  /**
   * Merges with what other tabs stored, then writes the exact usage plus, when asked, this tab's
   * pre-charge as its own entry, so a closed tab can't refund usage. Other tabs' entries are kept until
   * the exact usage passes them.
   */
  private save(ahead: boolean, merge = true) {
    if (merge) {
      const now = this.clock();
      const theirs = this.readStored(now);
      if (theirs) this.state = mergeMeter(reconcile(this.state, now), theirs);
    }
    const used = this.state.usedSeconds;
    const charges = merge ? parseCharges(this.read(METER_KEY)) : {};
    delete charges[this.tab];
    for (const [k, n] of Object.entries(charges))
      if (this.state.lock || n <= used) delete charges[k];
    const claimed = ahead
      ? Math.min(FREE_TIER.outputAllowance, used + FREE_TIER.precharge)
      : used;
    if (claimed > used) charges[this.tab] = claimed;
    this.storedUsage = claimed;
    this.storedLock = JSON.stringify(this.state.lock);
    this.written = meaningful(this.state) + (claimed > used ? "+" : "");
    this.writtenRaw = JSON.stringify({ ...this.state, [CHARGES_FIELD]: charges });
    try {
      this.storage?.setItem(METER_KEY, this.writtenRaw);
    } catch {
      // Quota or privacy mode: keep counting in memory.
    }
  }
  /** Another tab's stored meter, reconciled to this tab's clocks. Null if storage holds this tab's own write. */
  private readStored(now: ClockSample) {
    const raw = this.read(METER_KEY);
    if (!raw || raw === this.writtenRaw) return null;
    return reconcile(parseMeter(raw, now), now);
  }
  private read(key: string) {
    try {
      return this.storage?.getItem(key) ?? null;
    } catch {
      return null;
    }
  }
}
