// Narrow access to the preload bridge that the desktop host injects. The
// interface is declared locally on purpose: web/src/remote.ts owns the global
// window.mapperRemote declaration, and a second global declaration would have
// to match it exactly. Casting here never conflicts and still type-checks the
// calls this panel makes.

export type RemoteDevice = {
  id: string;
  name: string;
  online: boolean;
  controlling: boolean;
  ping?: number;
};

export type RemoteStatus = {
  enabled: boolean;
  name: string;
  address: string;
  fingerprint: string;
  pairing?: { qr: string; code: string; expiresAt: number };
  pending?: { id: string; name: string };
  devices: RemoteDevice[];
  error?: string;
};

export type RemoteAction =
  | "enable"
  | "disable"
  | "pair"
  | "cancel"
  | "approve"
  | "deny"
  | "transfer"
  | "revoke";

type Bridge = {
  status(): Promise<RemoteStatus>;
  manage(action: RemoteAction, id?: string): Promise<RemoteStatus>;
  onStatus(callback: (status: RemoteStatus) => void): () => void;
};

/** The bridge, or undefined in a browser tab with no desktop host. */
export function remoteBridge(): Bridge | undefined {
  const bridge = (window as unknown as { mapperRemote?: Partial<Bridge> })
    .mapperRemote;
  if (
    !bridge ||
    typeof bridge.status !== "function" ||
    typeof bridge.manage !== "function" ||
    typeof bridge.onStatus !== "function"
  )
    return undefined;
  return bridge as Bridge;
}

/** Reads a status the bridge may have sent with fields missing or wrong. */
export function readStatus(raw: unknown): RemoteStatus | null {
  if (!raw || typeof raw !== "object") return null;
  const data = raw as Partial<RemoteStatus>;
  const text = (value: unknown) => (typeof value === "string" ? value : "");
  const devices = Array.isArray(data.devices)
    ? data.devices
        .filter((device) => !!device && typeof device.id === "string")
        .map((device) => ({
          id: device.id,
          name: text(device.name) || "Unknown phone",
          online: device.online === true,
          controlling: device.controlling === true,
          ping:
            typeof device.ping === "number" && Number.isFinite(device.ping)
              ? device.ping
              : undefined,
        }))
    : [];
  const pairing = data.pairing;
  const pending = data.pending;
  return {
    enabled: data.enabled === true,
    name: text(data.name),
    address: text(data.address),
    fingerprint: text(data.fingerprint),
    pairing:
      pairing && typeof pairing.qr === "string" && pairing.qr
        ? {
            qr: pairing.qr,
            code: text(pairing.code),
            expiresAt:
              typeof pairing.expiresAt === "number" ? pairing.expiresAt : 0,
          }
        : undefined,
    pending:
      pending && typeof pending.id === "string"
        ? { id: pending.id, name: text(pending.name) || "A phone" }
        : undefined,
    devices,
    error: text(data.error) || undefined,
  };
}
