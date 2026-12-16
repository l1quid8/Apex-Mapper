/** The person's accent colour. Mirrors ApexCore's AccentColor on iOS. */
export const accentPresets = [
  "#D8FF3E",
  "#22D3EE",
  "#5A4DE0",
  "#FF3355",
  "#FF9F1C",
  "#3DDC84",
  "#FF5CC8",
  "#F5F5F7",
];
export const defaultAccent = "#D8FF3E";
const darkInk = "#111609";

/** `#RRGGBB` in upper case, or null when not six hex digits. */
export function normalizeHex(hex: unknown): string | null {
  if (typeof hex !== "string") return null;
  const d = hex.trim().replace(/^#/, "");
  return /^[0-9a-f]{6}$/i.test(d) ? "#" + d.toUpperCase() : null;
}

/** WCAG relative luminance. */
function luminance(hex: string) {
  const v = parseInt(hex.slice(1), 16);
  const lin = (c: number) =>
    c <= 0.03928 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4;
  return (
    0.2126 * lin(((v >> 16) & 255) / 255) +
    0.7152 * lin(((v >> 8) & 255) / 255) +
    0.0722 * lin((v & 255) / 255)
  );
}

/** True when dark ink out-contrasts white on a solid fill of `hex`. */
export function prefersDarkInk(hex: string) {
  const l = luminance(hex);
  return (l + 0.05) / (0.0072 + 0.05) >= 1.05 / (l + 0.05);
}

/** Points `--volt` and `--volt-ink` at the chosen accent, or back at Laser Volt for null. */
export function applyAccent(hex: string | null | undefined) {
  if (typeof document === "undefined") return;
  const root = document.documentElement.style;
  const clean = normalizeHex(hex);
  if (!clean) {
    root.removeProperty("--volt");
    root.removeProperty("--volt-ink");
    return;
  }
  root.setProperty("--volt", clean);
  root.setProperty("--volt-ink", prefersDarkInk(clean) ? darkInk : "#FFFFFF");
}
