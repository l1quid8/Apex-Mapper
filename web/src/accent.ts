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

const contrast = (a: number, b: number) =>
  (Math.max(a, b) + 0.05) / (Math.min(a, b) + 0.05);

/**
 * Ink for text and icons on a solid fill of `hex`: the tinted dark ink when it
 * clears 4.5:1, else white when that does, else pure black. One of white or
 * black always clears 4.5:1. Mirrors AccentColor.inkHex on iOS.
 */
export function inkFor(hex: string) {
  const l = luminance(hex);
  if (contrast(l, luminance(darkInk)) >= 4.5) return darkInk;
  if (contrast(l, 1) >= 4.5) return "#FFFFFF";
  return "#000000";
}

/** True when the ink on `hex` is dark, so the accent itself is light. */
export function prefersDarkInk(hex: string) {
  return inkFor(hex) !== "#FFFFFF";
}

/** The darkest light-mode interface surface. Mirrors lightPanelHex on iOS. */
const lightPanel = "#E5E7EB";

/**
 * `hex` darkened until it clears `target` contrast on a light panel, so accent text,
 * outlines and icons still read in Light mode. Returns `hex` unchanged when it already
 * does. Mirrors AccentColor.onLight on iOS.
 */
export function accentOnLight(hex: string, target = 4.5) {
  const clean = normalizeHex(hex);
  if (!clean) return hex;
  const panel = luminance(lightPanel);
  const v = parseInt(clean.slice(1), 16);
  const rgb = [(v >> 16) & 255, (v >> 8) & 255, v & 255];
  let scale = 1;
  for (let i = 0; i < 64; i += 1) {
    const candidate =
      "#" +
      rgb
        .map((c) =>
          Math.min(255, Math.round(c * scale))
            .toString(16)
            .padStart(2, "0"),
        )
        .join("")
        .toUpperCase();
    if (contrast(luminance(candidate), panel) >= target) return candidate;
    scale *= 0.94;
  }
  return "#000000";
}

/** Points `--volt` and `--volt-ink` at the chosen accent, or back at Laser Volt for null. */
export function applyAccent(hex: string | null | undefined) {
  if (typeof document === "undefined") return;
  const root = document.documentElement.style;
  const clean = normalizeHex(hex);
  if (!clean) {
    root.removeProperty("--volt");
    root.removeProperty("--volt-ink");
    root.removeProperty("--volt-onlight");
    return;
  }
  root.setProperty("--volt", clean);
  root.setProperty("--volt-ink", inkFor(clean));
  // Text, outlines and icons on a light panel need a darker accent; fills keep the exact colour.
  root.setProperty("--volt-onlight", accentOnLight(clean));
}

/** Normalizes saved appearance to "light", "dark" or "system", defaulting to "dark". */
export function normalizeAppearance(
  value: unknown,
): "light" | "dark" | "system" {
  return value === "light" || value === "dark" || value === "system"
    ? value
    : "dark";
}

/** Light, Dark or System. Sets `data-theme`; System leaves it off so the media query decides. */
export function applyAppearance(value: unknown) {
  if (typeof document === "undefined") return;
  const clean = normalizeAppearance(value);
  const root = document.documentElement;
  if (clean === "system") root.removeAttribute("data-theme");
  else root.setAttribute("data-theme", clean);
}
