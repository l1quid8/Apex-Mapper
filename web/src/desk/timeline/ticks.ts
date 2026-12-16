// Pure tick maths for the timeline ruler: where labelled ticks go, how they
// read, and how the keyboard steps the playhead.
import { TICKS, type TimeScale } from "../contracts";

/** Seconds between labelled ticks, smallest first. */
export const steps = [0.1, 0.5, 1, 2, 5, 10, 30, 60, 300] as const;
/** Labels never sit closer than this, in CSS px. */
export const minLabelGap = 64;
/** Minor ticks drawn between two labelled ticks. */
export const minorTicks = 4;
/** One frame at the ruler's keyboard resolution (30 fps). */
export const frameTicks = 20;

/** Seconds between labelled ticks so labels are at least 64px apart. */
export function majorStep(scale: TimeScale): number {
  for (const step of steps)
    if (step * scale.pxPerSecond >= minLabelGap) return step;
  return steps[steps.length - 1];
}

/** `0:05`, `1:30`, or `0:00.5` when the step is under a second. */
export function label(seconds: number, step: number): string {
  const tenths = Math.round(Math.max(0, seconds) * 10);
  const whole = step < 1 ? Math.floor(tenths / 10) : Math.round(tenths / 10);
  const text =
    Math.floor(whole / 60) + ":" + String(whole % 60).padStart(2, "0");
  return step < 1 ? text + "." + (tenths % 10) : text;
}

const two = (n: number) => String(Math.floor(n)).padStart(2, "0");
/** `mm:ss.cc` — the playhead position read out to assistive technology. */
export function timecode(ticks: number): string {
  const t = Math.max(0, Math.round(ticks));
  return (
    two(t / (TICKS * 60)) +
    ":" +
    two((t / TICKS) % 60) +
    "." +
    two(((t % TICKS) * 100) / TICKS)
  );
}

/** New playhead for a key on the ruler, or null when the key is not ours. */
export function stepKey(
  key: string,
  shift: boolean,
  ticks: number,
  endTicks: number,
): number | null {
  const by = shift ? TICKS : frameTicks;
  const end = Math.max(0, endTicks);
  const clampTo = (t: number) => Math.min(end, Math.max(0, Math.round(t)));
  switch (key) {
    case "ArrowLeft":
      return clampTo(ticks - by);
    case "ArrowRight":
      return clampTo(ticks + by);
    case "Home":
      return 0;
    case "End":
      return end;
    default:
      return null;
  }
}
