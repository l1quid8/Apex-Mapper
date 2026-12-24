// Top-bar Phones trigger, floating pairing popover, and incoming approval
// banner. Consumes the persistent RemoteState owned by Desktop so live pairing
// codes, countdowns, and approvals survive dock/tab/workspace changes.
import { useEffect, useId, useRef, type FocusEvent } from "react";
import QRCode from "qrcode";
import { RefreshCw, Settings2, Smartphone, Tablet, X } from "lucide-react";
import {
  countdown,
  deviceWord,
  errorWord,
  quality,
} from "./panels/remoteFormat";
import { isWindows } from "./shortcuts";
import type { RemoteState } from "./useRemote";
import "./panels-a.css";
import "./phones-popover.css";

const QR_SIZE = 228;

export type PhonesPopoverProps = {
  remote: RemoteState;
  open: boolean;
  onOpenChange: (open: boolean) => void;
  /** True when a higher-priority modal (paywall/settings) owns Escape. */
  modalOpen?: boolean;
  onOpenSettings?: () => void;
};

export function PhonesPopover({
  remote,
  open,
  onOpenChange,
  modalOpen = false,
  onOpenSettings,
}: PhonesPopoverProps) {
  const wrap = useRef<HTMLDivElement>(null);
  const trigger = useRef<HTMLButtonElement>(null);
  const canvas = useRef<HTMLCanvasElement>(null);
  const dialogID = useId();

  const status = remote.status;
  const pairing = status?.pairing;
  const pending = status?.pending;
  const devices = status?.devices ?? [];
  const controlling = devices.find((d) => d.controlling);
  const transferring = devices.some((d) => d.id === pending?.id);

  function close(refocus: "always" | "if-lost") {
    onOpenChange(false);
    if (refocus === "always") trigger.current?.focus();
    else
      requestAnimationFrame(() => {
        const active = document.activeElement;
        if (!active || active === document.body) trigger.current?.focus();
      });
  }

  useEffect(() => {
    if (!open) return;
    function down(e: PointerEvent) {
      if (!wrap.current?.contains(e.target as Node)) close("if-lost");
    }
    function key(e: KeyboardEvent) {
      if (e.key !== "Escape" || modalOpen || e.defaultPrevented) return;
      e.preventDefault();
      e.stopPropagation();
      close("always");
    }
    document.addEventListener("pointerdown", down, true);
    document.addEventListener("keydown", key, true);
    return () => {
      document.removeEventListener("pointerdown", down, true);
      document.removeEventListener("keydown", key, true);
    };
  }, [open, modalOpen]);

  // Draw QR whenever the popover opens with an active pairing payload or the
  // payload itself changes.
  useEffect(() => {
    const node = canvas.current;
    if (!open || !node || !pairing?.qr) return;
    QRCode.toCanvas(node, pairing.qr, {
      width: QR_SIZE,
      margin: 4,
      color: { dark: "#101418", light: "#ffffff" },
    }).catch(() => remote.setNote("The QR code could not be drawn."));
  }, [open, pairing?.qr, remote.setNote]);

  function onBlur(e: FocusEvent) {
    const next = e.relatedTarget as Node | null;
    if (open && next && !wrap.current?.contains(next)) onOpenChange(false);
  }

  const triggerText = pending
    ? "Approve phone"
    : controlling
      ? controlling.name
      : status?.enabled
        ? "Phones on"
        : null;

  const triggerLabel = pending
    ? `Phones — ${pending.name} waiting for approval`
    : controlling
      ? `Phones — ${controlling.name} controlling`
      : status?.enabled
        ? "Phones — On"
        : "Phones";

  return (
    <div className="dkPhonesWrap" ref={wrap} onBlur={onBlur}>
      <button
        ref={trigger}
        type="button"
        className={
          "dtIcon dtPhones dkPhonesTrigger" +
          (open ? " on" : "") +
          (pending ? " pending" : "")
        }
        aria-label={triggerLabel}
        title={triggerLabel}
        aria-haspopup="dialog"
        aria-expanded={open}
        aria-controls={open ? dialogID : undefined}
        onClick={() => (open ? close("always") : onOpenChange(true))}
      >
        <Smartphone aria-hidden="true" />
        {remote.available && (
          <i
            className={
              "dkPhonesTriggerDot" +
              (pending ? " pending" : status?.enabled ? " live" : "")
            }
            aria-hidden="true"
          />
        )}
        {triggerText && (
          <span className="dkPhonesTriggerLabel">{triggerText}</span>
        )}
      </button>

      {!open && pending && remote.available && (
        <div
          className="dkPhonesBanner dkPhones"
          role="region"
          aria-label="Incoming pairing request"
        >
          <div className="dkPhonesBannerCopy">
            <b>
              {pending.name}{" "}
              {transferring ? "requests control" : "wants to pair"}
            </b>
            <span>
              {transferring
                ? "The current controller will become view only."
                : controlling
                  ? "Can watch until you give it control."
                  : "Approval lets this phone edit the project."}
            </span>
          </div>
          <div className="dkPhonesRow">
            <button
              type="button"
              onClick={() => remote.run("deny", pending.id)}
            >
              Deny
            </button>
            <button
              type="button"
              className="on"
              onClick={() => remote.run("approve", pending.id)}
            >
              {transferring
                ? "Transfer control"
                : controlling
                  ? "Approve view only"
                  : "Approve control"}
            </button>
          </div>
        </div>
      )}

      {open && (
        <div
          id={dialogID}
          className="dkPhonesPopover dkPhones"
          role="dialog"
          aria-label="Phones"
        >
          {!remote.available ? (
            <div className="dkPhonesBody">
              <div className="dkPhonesHead">
                <h2 className="dkPhonesTitle">Phones</h2>
                <button
                  type="button"
                  className="dtIcon"
                  aria-label="Close phones"
                  onClick={() => close("always")}
                >
                  <X />
                </button>
              </div>
              <p className="dkPhonesHelp">
                Remote pairing needs the desktop app. This browser tab has no
                host bridge.
              </p>
            </div>
          ) : (
            <div className="dkPhonesBody">
              <div className="dkPhonesHead">
                <h2 className="dkPhonesTitle">Phones</h2>
                <span className="dtChip">
                  <i className={status?.enabled ? "live" : ""} />
                  {status?.enabled ? "On" : "Off"}
                </span>
                <button
                  type="button"
                  className="dkPhonesToggle"
                  aria-pressed={!!status?.enabled}
                  onClick={() =>
                    remote.run(status?.enabled ? "disable" : "enable")
                  }
                >
                  {status?.enabled ? "Turn off" : "Turn on"}
                </button>
              </div>

              {status?.error && (
                <p className="dkPhonesError" role="alert">
                  {errorWord(status.error)}
                </p>
              )}
              {remote.note && (
                <p className="dkPhonesError" role="alert">
                  {remote.note}
                </p>
              )}

              {!status?.enabled ? (
                <p className="dkPhonesHelp">
                  Turn Phones on to let your iPhone drive this project over the
                  local network. Only approved devices receive project controls.
                  Pairing stays on this display.
                </p>
              ) : (
                <>
                  {pending ? (
                    <div
                      className="dkPhonesAsk"
                      role="group"
                      aria-label="Pairing request"
                    >
                      <b>
                        {pending.name}{" "}
                        {transferring ? "requests control" : "wants to pair"}
                      </b>
                      <p>
                        {transferring
                          ? "The current controller will become view only."
                          : controlling
                            ? "The new phone can watch. Give it control from the paired devices list."
                            : "Approval lets this phone edit the desktop project."}
                      </p>
                      <div className="dkPhonesRow">
                        <button
                          type="button"
                          onClick={() => remote.run("deny", pending.id)}
                        >
                          Deny
                        </button>
                        <button
                          type="button"
                          className="on"
                          onClick={() => remote.run("approve", pending.id)}
                        >
                          {transferring
                            ? "Transfer control"
                            : controlling
                              ? "Approve view only"
                              : "Approve control"}
                        </button>
                      </div>
                    </div>
                  ) : null}

                  {pairing ? (
                    <div className="dkPhonesPair">
                      <p>
                        Scan with Apex Mapper on the iPhone, or type the code
                        into Enter Pairing Code.
                      </p>
                      <canvas
                        ref={canvas}
                        className="dkPhonesQr"
                        width={QR_SIZE}
                        height={QR_SIZE}
                        role="img"
                        aria-label="Pairing QR code"
                      />
                      <code className="dkPhonesCode">{pairing.code}</code>
                      <p className="dkPhonesCount">
                        Single use ·{" "}
                        <span role="timer" aria-live="off">
                          {countdown(pairing.expiresAt, remote.now)}
                        </span>
                      </p>
                      {isWindows() && (
                        <p>
                          Phone can't connect? Allow Apex Mapper in Windows
                          Security → Firewall → Allow an app.
                        </p>
                      )}
                      <div className="dkPhonesRow">
                        <button
                          type="button"
                          onClick={() => remote.run("cancel")}
                        >
                          Cancel
                        </button>
                        <button
                          type="button"
                          className="on"
                          onClick={() => remote.run("pair")}
                        >
                          <RefreshCw /> New code
                        </button>
                      </div>
                    </div>
                  ) : (
                    <button
                      type="button"
                      className="dkPhonesWide on"
                      onClick={() => remote.run("pair")}
                    >
                      <Smartphone /> Pair a phone
                    </button>
                  )}

                  <div className="dkPhonesList">
                    <p className="dkPhonesCount">
                      {devices.length} paired · {controlling ? 1 : 0}{" "}
                      controlling
                    </p>
                    {devices.length === 0 && (
                      <p className="dkPhonesHelp">No phone is paired yet.</p>
                    )}
                    <ul>
                      {devices.map((device) => {
                        const Tabletish = device.name
                          .toLowerCase()
                          .includes("ipad");
                        const Icon = Tabletish ? Tablet : Smartphone;
                        return (
                          <li key={device.id} className="dkPhonesDevice">
                            <Icon aria-hidden="true" />
                            <span className="dkPhonesDeviceName">
                              <b>{device.name}</b>
                              <small
                                className={device.controlling ? "live" : ""}
                              >
                                {deviceWord(device)} · {quality(device.ping)}
                              </small>
                            </span>
                            {device.online && !device.controlling && (
                              <button
                                type="button"
                                onClick={() =>
                                  remote.run("transfer", device.id)
                                }
                              >
                                Give control
                              </button>
                            )}
                            <button
                              type="button"
                              className="warn"
                              aria-label={"Revoke " + device.name}
                              onClick={() => remote.run("revoke", device.id)}
                            >
                              <X />
                            </button>
                          </li>
                        );
                      })}
                    </ul>
                  </div>
                </>
              )}

              {onOpenSettings && (
                <footer className="dkPhonesFoot">
                  <button
                    type="button"
                    className="dkPhonesSettingsBtn"
                    onClick={() => {
                      onOpenChange(false);
                      onOpenSettings();
                    }}
                  >
                    <Settings2 aria-hidden="true" />
                    Machine details &amp; settings…
                  </button>
                </footer>
              )}
            </div>
          )}
        </div>
      )}
    </div>
  );
}
