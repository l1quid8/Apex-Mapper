// Timecode text for the desktop timeline: ticks (600 per second) shown as
// m:ss.cc, and the forgiving duration syntax the duration field accepts.
import { TICKS } from "./contracts";

/** Frames per second for the `90f` duration syntax. */
export const FPS = 30;
/** One frame in ticks. */
export const FRAME = TICKS / FPS;

/** `0:03.00`, `1:02.50`. Truncates, so a tick short of a second never shows `60`. */
export function formatTicks(ticks: number): string {
  const hundredths = Number.isFinite(ticks)
    ? Math.floor((Math.max(0, ticks) * 100) / TICKS)
    : 0;
  const minutes = Math.floor(hundredths / 6000),
    seconds = Math.floor(hundredths / 100) % 60,
    rest = hundredths % 100;
  return (
    minutes +
    ":" +
    String(seconds).padStart(2, "0") +
    "." +
    String(rest).padStart(2, "0")
  );
}

const decimal = String.raw`(\d+(?:\.\d*)?|\.\d+)`;
const secondsForm = new RegExp(`^${decimal}\\s*s?$`, "i");
const minutesForm = new RegExp(`^(\\d+):${decimal}$`);
const framesForm = /^(\d+)\s*f$/i;

/**
 * Ticks from `3`, `3.5`, `3s`, `1:02`, `1:02.5` or `90f` (30 fps). Null for
 * anything else, for negatives, and for durations that round to zero ticks.
 */
export function parseDuration(text: string): number | null {
  const t = text.trim();
  let seconds: number | null = null;
  let match: RegExpMatchArray | null;
  if ((match = t.match(secondsForm))) seconds = Number(match[1]);
  else if ((match = t.match(minutesForm))) {
    const s = Number(match[2]);
    if (s < 60) seconds = Number(match[1]) * 60 + s;
  } else if ((match = t.match(framesForm))) seconds = Number(match[1]) / FPS;
  if (seconds === null || !Number.isFinite(seconds)) return null;
  const ticks = Math.round(seconds * TICKS);
  return ticks > 0 ? ticks : null;
}
