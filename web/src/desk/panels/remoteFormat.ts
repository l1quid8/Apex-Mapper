// Pure formatting helpers for the Phones panel: how long a pairing code has
// left, how a fingerprint and a round-trip time read to a person. No React
// and no CSS so the node tests can import them directly.

/** Seconds left on a pairing code; 0 once it has expired. */
export function secondsLeft(expiresAt: number, now: number): number {
  if (!Number.isFinite(expiresAt) || !Number.isFinite(now)) return 0;
  return Math.max(0, Math.ceil((expiresAt - now) / 1000));
}

/** Countdown as m:ss, or "Expired" at zero. */
export function countdown(expiresAt: number, now: number): string {
  const left = secondsLeft(expiresAt, now);
  if (!left) return "Expired";
  return Math.floor(left / 60) + ":" + String(left % 60).padStart(2, "0");
}

/** Six-digit code as typed, or "" when it is not six digits yet. */
export function cleanCode(raw: string): string {
  return raw.replace(/\D/g, "").slice(0, 6);
}

/** First and last four hex characters of a fingerprint, for eyeballing. */
export function shortFingerprint(fingerprint: string): string {
  const hex = fingerprint.trim().toLowerCase();
  if (!hex) return "No fingerprint";
  if (hex.length <= 12) return hex;
  return hex.slice(0, 4) + " " + hex.slice(-4);
}

/** A host:port address, or "No address" before the server is up. */
export function addressLabel(address: string): string {
  const clean = address.trim();
  return clean || "No address";
}

/** Round-trip time as a short, plain phrase. */
export function quality(ping: number | undefined): string {
  if (ping === undefined || !Number.isFinite(ping) || ping < 0) return "—";
  return Math.round(ping) + " ms";
}

/** Sentence for one paired device's role. */
export function deviceWord(device: {
  online: boolean;
  controlling: boolean;
}): string {
  if (!device.online) return "Offline";
  return device.controlling ? "Controlling" : "View only";
}

/** Human sentence for a bridge error code. */
export function errorWord(error: string | undefined): string {
  switch (error) {
    case "revoked":
      return "A phone's access was revoked. Pair it again to reconnect.";
    case "denied":
      return "The phone declined or the request timed out.";
    case "expired":
      return "That pairing code expired. Make a new one.";
    case "invalid":
      return "That code or fingerprint did not match.";
    case "busy":
      return "Another phone already has control. Transfer it first.";
    default:
      return error ? String(error) : "";
  }
}
