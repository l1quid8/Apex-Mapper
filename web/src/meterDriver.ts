// Feeds the free-tier meter from the render loop. Rules: docs/paywall.md, "What counts as projecting".
import type { Studio } from "./store";
import { METER_KEY, UNLOCK_KEY } from "./paywall";

const last = new WeakMap<Studio, number>();
const bound = new WeakSet<Studio>();

/** Hidden or closing pages stop counting and write the exact usage. Visible pages reconcile. */
function bind(app: Studio) {
  bound.add(app);
  if (typeof window === "undefined") return;
  const stop = () => {
    if (app.paywall.live) app.paywall.setOutputLive(false);
    app.paywall.flush();
  };
  document.addEventListener("visibilitychange", () => {
    if (document.visibilityState === "hidden") stop();
    else reconcile(app, true);
  });
  window.addEventListener("pagehide", stop);
  // Locks end with no output too, so keep the status current about once a second.
  window.setInterval(() => {
    if (!app.paywall.live) reconcile(app, false);
  }, 1000);
  bindPaywallSync(app);
}

/** Reconciles and refreshes the UI when the status kind changes (or always, when asked). */
function reconcile(app: Studio, always: boolean) {
  const kind = app.paywall.status.kind;
  app.paywall.reconcileNow();
  if (always || app.paywall.status.kind !== kind) app.refresh();
}

/** Other tabs share the meter and the unlock: pick up their writes. Returns the unbind function. */
export function bindPaywallSync(app: Studio, target: Window = window) {
  const listener = (e: StorageEvent) => {
    if (e.key !== null && e.key !== METER_KEY && e.key !== UNLOCK_KEY) return;
    app.paywall.syncFromStorage();
    app.refresh();
  };
  target.addEventListener("storage", listener);
  return () => target.removeEventListener("storage", listener);
}

/** Call once per painted frame. outputShowsContent: content reached the projector canvas this frame. */
export function driveMeter(
  app: Studio,
  nowMs: number,
  outputShowsContent: boolean,
) {
  if (!bound.has(app)) bind(app);
  const previous = last.get(app),
    wasLive = app.paywall.live;
  last.set(app, nowMs);
  if (outputShowsContent !== wasLive)
    app.paywall.setOutputLive(outputShowsContent);
  // Only time between two live frames counts, so a pause or a hidden tab adds nothing.
  const seconds =
    wasLive && outputShowsContent && previous !== undefined
      ? Math.min(2, Math.max(0, (nowMs - previous) / 1000))
      : 0;
  const kind = app.paywall.status.kind;
  app.paywall.tick(seconds);
  if (app.paywall.status.kind !== kind) app.refresh();
}
