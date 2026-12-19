// Top-left brand lockup as a pure jump-to-section launcher menu. Every row
// opens its own section of Settings (or Keyboard shortcuts) and closes behind
// you, keeping controls out of the menu itself.
import { useEffect, useId, useRef, useState, type KeyboardEvent } from "react";
import {
  ChevronDown,
  Keyboard,
  Palette,
  ShieldCheck,
  SlidersHorizontal,
  Smartphone,
} from "lucide-react";
import lockup from "../../../ios/ApexMapper/Resources/Assets.xcassets/ApexMapperHorizontal.imageset/ApexMapperHorizontal@2x.png";
import mark from "../../../ios/ApexMapper/Resources/Assets.xcassets/ApexMapperMark.imageset/ApexMapperMark@1x.png";
import { version } from "../../../desktop/package.json";
import type { Studio } from "../store";
import { meterLine } from "../PaywallSheet";
import { isMac } from "./shortcuts";
import type { SettingsSection } from "./SettingsDialog";
import type { RemoteState } from "./useRemote";
import "./brand-menu.css";

export type BrandMenuProps = {
  app: Studio;
  remote: RemoteState;
  onOpenSettings: (section: SettingsSection) => void;
  onOpenShortcuts: () => void;
};

export function BrandMenu({
  app,
  remote,
  onOpenSettings,
  onOpenShortcuts,
}: BrandMenuProps) {
  const [open, setOpen] = useState(false);
  const wrap = useRef<HTMLDivElement>(null);
  const trigger = useRef<HTMLButtonElement>(null);
  const menuRef = useRef<HTMLDivElement>(null);
  const menuId = useId();
  const shortcutKey = isMac() ? "⌘," : "Ctrl+,";

  useEffect(() => {
    if (!open) return;
    menuRef.current?.querySelector<HTMLElement>('[role="menuitem"]')?.focus();
    const down = (e: PointerEvent) => {
      if (!wrap.current?.contains(e.target as Node)) setOpen(false);
    };
    const key = (e: globalThis.KeyboardEvent) => {
      if (e.key !== "Escape") return;
      e.preventDefault();
      e.stopPropagation();
      setOpen(false);
      trigger.current?.focus();
    };
    document.addEventListener("pointerdown", down, true);
    window.addEventListener("keydown", key, true);
    return () => {
      document.removeEventListener("pointerdown", down, true);
      window.removeEventListener("keydown", key, true);
    };
  }, [open]);

  const onMenuKey = (e: KeyboardEvent<HTMLDivElement>) => {
    const items = Array.from(
      menuRef.current?.querySelectorAll<HTMLElement>('[role="menuitem"]') ?? [],
    );
    if (!items.length) return;
    const index = items.indexOf(document.activeElement as HTMLElement);
    const go = (i: number) => items[(i + items.length) % items.length]?.focus();
    switch (e.key) {
      case "ArrowDown":
        go(index + 1);
        break;
      case "ArrowUp":
        go(index - 1);
        break;
      case "Home":
        go(0);
        break;
      case "End":
        go(items.length - 1);
        break;
      case "Tab":
        setOpen(false);
        return;
      default:
        return;
    }
    e.preventDefault();
    e.stopPropagation();
  };

  const onTriggerKey = (e: KeyboardEvent<HTMLButtonElement>) => {
    if (e.key === "ArrowDown" && !open) {
      e.preventDefault();
      setOpen(true);
    }
  };

  const jump = (action: () => void) => {
    setOpen(false);
    // Return focus to the connected menu trigger before opening a modal so
    // closing the modal restores focus cleanly to the brand button.
    trigger.current?.focus();
    action();
  };

  const status = remote.status;
  const controlling = status?.devices.find((d) => d.controlling);
  const phonePill = !remote.available
    ? null
    : status?.pending
      ? "Pending"
      : controlling
        ? controlling.name
        : status?.enabled
          ? "On"
          : "Off";

  const licenseLabel =
    app.paywall.entitlement === "unlocked"
      ? "Apex Mapper Unlocked"
      : "Free tier · " + meterLine(app);

  return (
    <div className="dtMenuWrap dkBrandWrap" ref={wrap}>
      <button
        ref={trigger}
        type="button"
        className={"dkBrandTrigger" + (open ? " on" : "")}
        aria-label="Apex Mapper menu"
        aria-haspopup="menu"
        aria-expanded={open}
        aria-controls={open ? menuId : undefined}
        onClick={() => setOpen((v) => !v)}
        onKeyDown={onTriggerKey}
      >
        <picture className="dtBrand">
          <source media="(max-width: 1180px)" srcSet={mark} />
          <img src={lockup} alt="Apex Mapper" height="36" />
        </picture>
        <ChevronDown className="dkBrandChevron" aria-hidden="true" />
      </button>

      {open && (
        <div
          ref={menuRef}
          id={menuId}
          className="dtMenu dkBrandMenu"
          role="menu"
          aria-label="Apex Mapper"
          onKeyDown={onMenuKey}
        >
          <button
            type="button"
            role="menuitem"
            tabIndex={-1}
            onClick={() => jump(() => onOpenSettings("phones"))}
          >
            <Smartphone aria-hidden="true" />
            <span className="dkBrandItemLabel">Phones &amp; Remote</span>
            {phonePill && (
              <span
                className={"dkBrandPill" + (status?.enabled ? " live" : "")}
              >
                {phonePill}
              </span>
            )}
          </button>
          <button
            type="button"
            role="menuitem"
            tabIndex={-1}
            onClick={() => jump(() => onOpenSettings("appearance"))}
          >
            <Palette aria-hidden="true" />
            <span className="dkBrandItemLabel">Appearance &amp; Accent</span>
          </button>
          <button
            type="button"
            role="menuitem"
            tabIndex={-1}
            onClick={() => jump(() => onOpenSettings("general"))}
          >
            <SlidersHorizontal aria-hidden="true" />
            <span className="dkBrandItemLabel">General</span>
            <kbd className="dkBrandKbd">{shortcutKey}</kbd>
          </button>
          <button
            type="button"
            role="menuitem"
            tabIndex={-1}
            onClick={() => jump(onOpenShortcuts)}
          >
            <Keyboard aria-hidden="true" />
            <span className="dkBrandItemLabel">Keyboard shortcuts</span>
          </button>
          <hr />
          <button
            type="button"
            role="menuitem"
            tabIndex={-1}
            className="dkBrandLicense"
            onClick={() => jump(() => onOpenSettings("license"))}
          >
            <ShieldCheck aria-hidden="true" />
            <span className="dkBrandItemLabel">{licenseLabel}</span>
          </button>
          <div className="dkBrandVersion">Version {version}</div>
        </div>
      )}
    </div>
  );
}
