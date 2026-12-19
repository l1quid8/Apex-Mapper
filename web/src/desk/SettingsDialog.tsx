// Unified desktop Settings modal (<dialog>). Houses app-wide General
// preferences (from the shared preferencesSchema), Appearance & Accent,
// durable Phones machine/device details, and License & About.
import {
  useEffect,
  useId,
  useRef,
  type KeyboardEvent,
  type MouseEvent,
  type SyntheticEvent,
} from "react";
import {
  Palette,
  ShieldCheck,
  SlidersHorizontal,
  Smartphone,
  Tablet,
  X,
  type LucideIcon,
} from "lucide-react";
import lockup from "../../../ios/ApexMapper/Resources/Assets.xcassets/ApexMapperHorizontal.imageset/ApexMapperHorizontal@2x.png";
import { version } from "../../../desktop/package.json";
import type { Studio } from "../store";
import { AccentPicker, AppearancePicker, FrameRatePicker } from "../Settings";
import { FreeTierBench, UnlockRows } from "../PaywallSheet";
import { preferenceToggles } from "../preferencesSchema";
import {
  addressLabel,
  deviceWord,
  errorWord,
  quality,
} from "./panels/remoteFormat";
import type { RemoteState } from "./useRemote";
import "./settings-dialog.css";

export type SettingsSection = "general" | "appearance" | "phones" | "license";

const sections: readonly {
  id: SettingsSection;
  label: string;
  icon: LucideIcon;
}[] = [
  { id: "general", label: "General", icon: SlidersHorizontal },
  { id: "appearance", label: "Appearance", icon: Palette },
  { id: "phones", label: "Phones", icon: Smartphone },
  { id: "license", label: "License & About", icon: ShieldCheck },
];

export type SettingsDialogProps = {
  app: Studio;
  remote: RemoteState;
  section: SettingsSection | null;
  onSection: (section: SettingsSection) => void;
  onClose: () => void;
  onOpenPhonesPopover?: () => void;
};

export function SettingsDialog({
  app,
  remote,
  section,
  onSection,
  onClose,
  onOpenPhonesPopover,
}: SettingsDialogProps) {
  const open = section !== null;
  const dialogRef = useRef<HTMLDialogElement>(null);
  const railRef = useRef<HTMLDivElement>(null);
  const uid = useId();

  // If the paywall opens from License & About, yield the top layer to it.
  useEffect(() => {
    if (open && app.paywallReason) onClose();
  }, [open, app.paywallReason, onClose]);

  useEffect(() => {
    if (!open) return;
    const prior = document.activeElement as HTMLElement | null;
    const dialog = dialogRef.current;
    if (dialog && !dialog.open) dialog.showModal();
    railRef.current
      ?.querySelector<HTMLElement>(`[role="tab"][aria-selected="true"]`)
      ?.focus();
    return () => {
      if (dialog?.open) dialog.close();
      if (!app.paywallReason && prior?.isConnected && prior !== document.body) {
        prior.focus();
      }
    };
  }, [open]);

  if (!section) return null;

  const active = sections.find((s) => s.id === section) ?? sections[0];
  const tabId = (id: SettingsSection) => `${uid}-tab-${id}`;
  const panelId = `${uid}-panel`;

  const onCancel = (e: SyntheticEvent) => {
    e.preventDefault();
    onClose();
  };

  const onBackdropClick = (e: MouseEvent<HTMLDialogElement>) => {
    if (e.target === e.currentTarget) onClose();
  };

  const onKeyDown = (e: KeyboardEvent<HTMLDialogElement>) => {
    e.stopPropagation();
  };

  const onRailKeyDown = (
    e: KeyboardEvent<HTMLButtonElement>,
    id: SettingsSection,
  ) => {
    const index = sections.findIndex((s) => s.id === id);
    let next: SettingsSection | null = null;
    switch (e.key) {
      case "ArrowDown":
      case "ArrowRight":
        next = sections[(index + 1) % sections.length].id;
        break;
      case "ArrowUp":
      case "ArrowLeft":
        next = sections[(index - 1 + sections.length) % sections.length].id;
        break;
      case "Home":
        next = sections[0].id;
        break;
      case "End":
        next = sections[sections.length - 1].id;
        break;
      default:
        return;
    }
    e.preventDefault();
    onSection(next);
    requestAnimationFrame(() =>
      railRef.current
        ?.querySelector<HTMLElement>(`[role="tab"][data-section="${next}"]`)
        ?.focus(),
    );
  };

  const p = app.preferences;
  const status = remote.status;
  const devices = status?.devices ?? [];
  const controlling = devices.find((d) => d.controlling);

  return (
    <dialog
      ref={dialogRef}
      className="dkSettingsDialog"
      aria-label="Settings"
      onCancel={onCancel}
      onClose={() => {
        if (open) onClose();
      }}
      onClick={onBackdropClick}
      onKeyDown={onKeyDown}
    >
      <div className="dkSettingsShell">
        <nav className="dkSettingsRail" aria-label="Settings">
          <div className="dkSettingsRailTitle">Settings</div>
          <div
            ref={railRef}
            className="dkSettingsTabs"
            role="tablist"
            aria-label="Settings sections"
            aria-orientation="vertical"
          >
            {sections.map(({ id, label, icon: Icon }) => {
              const selected = id === active.id;
              return (
                <button
                  key={id}
                  type="button"
                  role="tab"
                  id={tabId(id)}
                  data-section={id}
                  aria-selected={selected}
                  aria-controls={panelId}
                  tabIndex={selected ? 0 : -1}
                  className={"dkSettingsTab" + (selected ? " on" : "")}
                  onClick={() => onSection(id)}
                  onKeyDown={(e) => onRailKeyDown(e, id)}
                >
                  <Icon aria-hidden="true" />
                  <span>{label}</span>
                  {id === "phones" && remote.available && (
                    <span
                      className={
                        "dkSettingsDot" + (status?.enabled ? " live" : "")
                      }
                      aria-hidden="true"
                    />
                  )}
                </button>
              );
            })}
          </div>
        </nav>

        <div className="dkSettingsMain">
          <header className="dkSettingsHead">
            <h2>{active.label}</h2>
            <button
              type="button"
              className="dtIcon"
              aria-label="Close settings"
              onClick={onClose}
            >
              <X />
            </button>
          </header>

          <div
            id={panelId}
            className="dkSettingsBody"
            role="tabpanel"
            aria-labelledby={tabId(active.id)}
          >
            {active.id === "general" && (
              <div className="dkSettingsSection">
                <div className="dtField wide">
                  <span>Target frame rate</span>
                  <FrameRatePicker app={app} segmented />
                </div>
                <div className="dtChecks dkSettingsChecks">
                  {preferenceToggles.map(({ key, label }) => (
                    <label key={key}>
                      <input
                        type="checkbox"
                        checked={p[key]}
                        onChange={() => {
                          p[key] = !p[key];
                          app.savePrefs();
                        }}
                      />
                      {label}
                    </label>
                  ))}
                </div>
              </div>
            )}

            {active.id === "appearance" && (
              <div className="dkSettingsSection">
                <div className="dtField wide">
                  <span>Appearance</span>
                  <AppearancePicker app={app} />
                </div>
                <div className="dtField wide">
                  <span>Accent color</span>
                  <AccentPicker app={app} />
                </div>
              </div>
            )}

            {active.id === "phones" && (
              <div className="dkSettingsSection dkPhones">
                {!remote.available ? (
                  <p className="dkPhonesHelp">
                    Remote pairing needs the desktop app. This browser tab has
                    no host bridge.
                  </p>
                ) : (
                  <>
                    <div className="dkPhonesHead">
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
                      {onOpenPhonesPopover && (
                        <button
                          type="button"
                          className="on"
                          onClick={() => {
                            onClose();
                            onOpenPhonesPopover();
                          }}
                        >
                          <Smartphone />
                          Open pairing popover
                        </button>
                      )}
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

                    {status && (
                      <div className="dkPhonesSelf">
                        <span>This machine</span>
                        <b>{status.name || "Unnamed editor"}</b>
                        {status.enabled && (
                          <code>{addressLabel(status.address)}</code>
                        )}
                        {status.fingerprint && (
                          <span className="dkPhonesFingerprint">
                            Fingerprint <code>{status.fingerprint}</code>
                          </span>
                        )}
                      </div>
                    )}

                    <div className="dkPhonesList">
                      <p className="dkPhonesCount">
                        {devices.length} paired · {controlling ? 1 : 0}{" "}
                        controlling
                      </p>
                      {devices.length === 0 ? (
                        <p className="dkPhonesHelp">
                          No phone is paired yet. Use the Phones button in the
                          top bar to pair an iPhone next to the canvas.
                        </p>
                      ) : (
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
                                    {deviceWord(device)} ·{" "}
                                    {quality(device.ping)}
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
                                  onClick={() =>
                                    remote.run("revoke", device.id)
                                  }
                                >
                                  <X />
                                </button>
                              </li>
                            );
                          })}
                        </ul>
                      )}
                    </div>

                    <p className="dkPhonesHelp">
                      The desktop keeps the project, undo and projector. A
                      dropped phone never quietly moves your edit back to this
                      machine.
                    </p>
                  </>
                )}
              </div>
            )}

            {active.id === "license" && (
              <div className="dkSettingsSection">
                <div className="dtFreeTier">
                  <UnlockRows app={app} />
                  <FreeTierBench app={app} />
                </div>
                <footer className="dtBrandFooter">
                  <img src={lockup} alt="Apex Mapper" height="40" />
                  <code>Version {version}</code>
                </footer>
              </div>
            )}
          </div>
        </div>
      </div>
    </dialog>
  );
}
