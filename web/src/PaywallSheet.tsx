import { useEffect, useReducer, useRef, type KeyboardEvent } from "react";
import { Check, LockOpen } from "lucide-react";
import { FREE_TIER, type MeterStatus } from "./paywall";
import type { Props } from "./controls";
import type { Studio } from "./store";
import { DEBUG_CONTROLS } from "./debugFlag";
import "./paywall.css";

// Free tier UI for every study variant. Copy matches the iOS sheet (docs/paywall.md).

/** Re-renders once a second so the countdown and lock time stay current. */
function useSecond() {
  const [, tick] = useReducer((n: number) => n + 1, 0);
  useEffect(() => {
    const id = setInterval(tick, 1000);
    return () => clearInterval(id);
  }, []);
}
export const minutes = (seconds: number) => {
  const s = Math.max(0, Math.ceil(seconds));
  return Math.floor(s / 60) + ":" + String(s % 60).padStart(2, "0");
};
const until = (status: MeterStatus) =>
  status.kind === "locked"
    ? new Date(status.until * 1000).toLocaleTimeString([], {
        hour: "numeric",
        minute: "2-digit",
      })
    : "";
// Shape count when the over-cap notice opened, so undo can't change the copy under it.
const noticed = new WeakMap<Studio, number>();
function openOverCap(app: Studio) {
  noticed.set(app, app.warps.length);
  app.paywallReason = "overCapProject";
  app.refresh();
}
/** Call after replacing the project. A free project over the cap explains the watermark once. */
export function noticeOverCap(app: Studio) {
  if (app.isProjectOverCap) openOverCap(app);
}
export function openPaywall(app: Studio) {
  app.paywallReason = "manual";
  app.refresh();
}
export function restore(app: Studio) {
  app.toast("Nothing to restore · this prototype has no store");
}
/** Status line for Settings and the Workbench. */
export function meterLine(app: Studio) {
  const s = app.paywall.status;
  return s.kind === "locked"
    ? "Watermark until " + until(s)
    : "Free projection left: " + minutes(s.remaining);
}
function message(app: Studio) {
  const cap = FREE_TIER.shapeCap;
  switch (app.paywallReason) {
    case "shapeCap":
      return `Free projects hold up to ${cap} shapes. Unlock to add as many as your wall needs.`;
    case "overCapProject":
      return `This project has ${noticed.get(app) ?? app.warps.length} shapes. Free projects with more than ${cap} shapes show the Apex Mapper mark on the projector.`;
    case "outputLocked":
      return `Your ${FREE_TIER.outputAllowance / 60} free minutes of projection are used. The Apex Mapper mark stays on the projector until ${until(app.paywall.status)}.`;
    default:
      return "One purchase, yours for good.";
  }
}
function Banner({ app }: Props) {
  const p = app.paywall,
    s = p.status;
  if (p.entitlement !== "free" || app.black) return null;
  const [text, reason] =
    s.kind === "locked"
      ? ["Watermark on until " + until(s) + " · Unlock", "outputLocked"]
      : app.isProjectOverCap
        ? [
            `Watermark on: more than ${FREE_TIER.shapeCap} shapes · Unlock`,
            "overCapProject",
          ]
        : p.live && s.remaining < 60
          ? [minutes(s.remaining) + " of free projection left", "manual"]
          : [];
  if (!text) return null;
  return (
    <button
      className="glass paywallBanner"
      onClick={() => {
        if (reason === "overCapProject") return openOverCap(app);
        app.paywallReason = reason as typeof app.paywallReason;
        app.refresh();
      }}
    >
      {text}
    </button>
  );
}
export function Paywall({ app }: Props) {
  useSecond();
  const reason = app.paywallReason;
  // Close once the unlock arrives, or once undo leaves the project within the cap.
  useEffect(() => {
    if (
      reason &&
      (app.paywall.entitlement === "unlocked" ||
        (reason === "overCapProject" && !app.isProjectOverCap))
    ) {
      app.paywallReason = null;
      app.refresh();
    }
  });
  const close = () => {
    app.paywallReason = null;
    app.refresh();
  };
  return (
    <>
      <Banner app={app} />
      {reason && <Sheet app={app} close={close} />}
    </>
  );
}
/** Modal: takes focus, keeps Tab inside and gives focus back on close. main.tsx blocks shortcuts. */
function Sheet({ app, close }: Props & { close: () => void }) {
  const sheet = useRef<HTMLElement>(null),
    buy = useRef<HTMLButtonElement>(null);
  useEffect(() => {
    const prior = document.activeElement as HTMLElement | null;
    buy.current?.focus();
    return () => {
      if (prior?.isConnected && prior !== document.body) prior.focus();
    };
  }, []);
  const trap = (e: KeyboardEvent) => {
    if (e.key !== "Tab") return;
    const list = sheet.current!.querySelectorAll<HTMLElement>("button");
    const first = list[0],
      last = list[list.length - 1];
    if (e.shiftKey && document.activeElement === first) {
      e.preventDefault();
      last.focus();
    } else if (!e.shiftKey && document.activeElement === last) {
      e.preventDefault();
      first.focus();
    }
  };
  return (
    <div className="paywallScrim" onClick={close}>
      <section
        ref={sheet}
        className="glass paywallSheet"
        role="dialog"
        aria-modal="true"
        aria-labelledby="paywallTitle"
        onClick={(e) => e.stopPropagation()}
        onKeyDown={trap}
      >
        <LockOpen />
        <h3 id="paywallTitle">Unlock Apex Mapper</h3>
        <p>{message(app)}</p>
        <ul>
          {[
            "Unlimited shapes in every project",
            "No watermark and no time limit",
            "One-time purchase, no subscription",
            "Shared with your family",
          ].map((k) => (
            <li key={k}>
              <Check />
              {k}
            </li>
          ))}
        </ul>
        <small>Prototype · no payment</small>
        <button
          ref={buy}
          className="paywallBuy"
          onClick={() => {
            app.paywall.setPretendUnlocked(true);
            close();
          }}
        >
          Unlock
        </button>
        <button onClick={() => restore(app)}>Restore Purchase</button>
        <button onClick={close}>Not Now</button>
      </section>
    </div>
  );
}
/** Workbench group: pretend switch, meter debug buttons and the live status. */
export function FreeTierBench({ app }: Props) {
  if (!DEBUG_CONTROLS) return null;
  return <FreeTierBenchControls app={app} />;
}
function FreeTierBenchControls({ app }: Props) {
  useSecond();
  const p = app.paywall;
  const run = (f: () => void) => {
    f();
    app.refresh();
  };
  return (
    <section className="freeTier">
      <strong>
        <LockOpen />
        Free tier
      </strong>
      <label className="row">
        <span>Pretend unlocked</span>
        <input
          type="checkbox"
          checked={p.entitlement === "unlocked"}
          onChange={(e) => run(() => p.setPretendUnlocked(e.target.checked))}
        />
      </label>
      <output>
        {p.entitlement === "unlocked"
          ? "Unlocked"
          : meterLine(app) + (p.live ? " · live" : "")}
        {app.watermarkActive ? " · watermark on" : ""}
      </output>
      <div className="row">
        <button onClick={() => run(() => p.debugReset())}>Reset meter</button>
        <button
          onClick={() =>
            run(() => p.debugSetUsed(FREE_TIER.outputAllowance - 10))
          }
        >
          Set usage to 9:50
        </button>
        <button onClick={() => run(() => p.debugExpireLock())}>End lock</button>
      </div>
    </section>
  );
}
/** Project vault rows. */
export function UnlockRows({ app }: Props) {
  useSecond();
  if (app.paywall.entitlement === "unlocked")
    return (
      <p className="unlockRow on">
        <Check />
        Apex Mapper Unlocked
      </p>
    );
  return (
    <>
      <h4>Free tier</h4>
      <small className="unlockStatus">{meterLine(app)}</small>
      <div className="row">
        <button onClick={() => openPaywall(app)}>Unlock Apex Mapper</button>
        <button onClick={() => restore(app)}>Restore Purchase</button>
      </div>
    </>
  );
}
