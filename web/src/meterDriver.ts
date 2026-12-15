// Feeds the free-tier meter from the render loop. Rules: docs/paywall.md, "What counts as projecting".
import type { Studio } from "./store";

const last = new WeakMap<Studio, number>();
const bound = new WeakSet<Studio>();

/** Hidden or closing pages stop counting and write the exact usage. */
function bind(app: Studio) {
  bound.add(app);
  if (typeof window === "undefined") return;
  const stop = () => {
    if (app.paywall.live) app.paywall.setOutputLive(false);
    app.paywall.flush();
  };
  document.addEventListener("visibilitychange", () => {
    if (document.visibilityState === "hidden") stop();
  });
  window.addEventListener("pagehide", stop);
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
  app.paywall.tick(seconds);
}
