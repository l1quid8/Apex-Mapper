// Lab for the persistent remote hook, floating Phones popover, and Settings
// Phones section: /?desktop&lab=phones. Tests install a fake window.mapperRemote
// before load; ?closed=1 starts with the popover closed (useful for testing
// incoming approval banners).
import { useState } from "react";
import type { Studio } from "../../store";
import { PhonesPopover } from "../PhonesPopover";
import { SettingsDialog, type SettingsSection } from "../SettingsDialog";
import { useRemote } from "../useRemote";

export default function PhonesLab({ app }: { app: Studio }) {
  const q = new URLSearchParams(location.search);
  const [open, setOpen] = useState(q.get("closed") !== "1");
  const [settings, setSettings] = useState<SettingsSection | null>(null);
  const remote = useRemote();

  return (
    <div style={{ display: "flex", flexDirection: "column", flex: 1 }}>
      <header className="dtTop">
        <span className="dtGrow" />
        <PhonesPopover
          remote={remote}
          open={open}
          onOpenChange={setOpen}
          modalOpen={settings !== null}
          onOpenSettings={() => setSettings("phones")}
        />
      </header>
      <SettingsDialog
        app={app}
        remote={remote}
        section={settings}
        onSection={setSettings}
        onClose={() => setSettings(null)}
        onOpenPhonesPopover={() => setOpen(true)}
      />
    </div>
  );
}
