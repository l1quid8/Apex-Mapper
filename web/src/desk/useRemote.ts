// Persistent remote-control state for the desktop shell. Mounted once at the
// Desktop root so pairing codes, countdowns, and pending approvals survive tab
// switches, workspace changes, and closing/reopening the Phones popover.
import { useCallback, useEffect, useRef, useState } from "react";
import {
  readStatus,
  remoteBridge,
  type RemoteAction,
  type RemoteStatus,
} from "./panels/remoteBridge";

export type RemoteState = {
  /** False in a plain browser tab where the Electron preload bridge is absent. */
  available: boolean;
  status: RemoteStatus | null;
  now: number;
  note: string;
  setNote: (note: string) => void;
  run: (action: RemoteAction, id?: string) => Promise<void>;
};

export function useRemote(): RemoteState {
  const bridge = remoteBridge();
  const [status, setStatus] = useState<RemoteStatus | null>(null);
  const [now, setNow] = useState(() => Date.now());
  const [note, setNote] = useState("");
  const busy = useRef(false);

  useEffect(() => {
    if (!bridge) return;
    let live = true;
    const apply = (raw: unknown) => {
      const next = readStatus(raw);
      if (live && next) setStatus(next);
    };
    bridge.status().then(apply, () => apply(undefined));
    const stop = bridge.onStatus(apply);
    return () => {
      live = false;
      stop();
    };
  }, [bridge]);

  const pairing = status?.pairing;
  const hasPairing = !!pairing;
  const pairingExpiresAt = pairing?.expiresAt;
  const pairingCode = pairing?.code;
  useEffect(() => {
    if (!hasPairing) return;
    setNow(Date.now());
    const timer = setInterval(() => setNow(Date.now()), 1000);
    return () => clearInterval(timer);
  }, [hasPairing, pairingExpiresAt, pairingCode]);

  const run = useCallback(
    async (action: RemoteAction, id?: string) => {
      if (!bridge || busy.current) return;
      busy.current = true;
      setNote("");
      try {
        const next = readStatus(await bridge.manage(action, id));
        if (next) setStatus(next);
      } catch (error) {
        setNote(error instanceof Error ? error.message : String(error));
      } finally {
        busy.current = false;
      }
    },
    [bridge],
  );

  return {
    available: !!bridge,
    status,
    now,
    note,
    setNote,
    run,
  };
}
