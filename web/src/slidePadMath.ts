export const SLIDE_DEAD_ZONE = 0.06;
export const SLIDE_AXIS_SNAP = 0.12;

const clamp = (v: number, lo: number, hi: number) =>
  Math.min(hi, Math.max(lo, v));
const normZero = (v: number) => (v === 0 ? 0 : v);

/**
 * Converts a point inside a pad box (origin top-left, +y downward) into stored
 * Slide speeds `(speedX, speedY)` in `-1...1`.
 *
 * Sampling is `uv + time * (speed, speedY)` with top-left UV origin on both
 * Metal and WebGL (projected with `flip = -1`), so:
 * - puck right (+x) -> picture moves right -> `speedX = -puckX`
 * - puck up (+y visually, smaller DOM y) -> picture moves up -> `speedY = +puckY`
 */
export function slideSpeeds(
  x: number,
  y: number,
  width: number,
  height: number,
  inset = 0,
): { speedX: number; speedY: number } {
  if (
    !Number.isFinite(x) ||
    !Number.isFinite(y) ||
    !Number.isFinite(width) ||
    !Number.isFinite(height) ||
    !Number.isFinite(inset) ||
    inset < 0
  ) {
    return { speedX: 0, speedY: 0 };
  }
  const usableW = width - inset * 2;
  const usableH = height - inset * 2;
  if (usableW <= 0 || usableH <= 0) {
    return { speedX: 0, speedY: 0 };
  }

  let puckX = clamp(((x - inset) / usableW) * 2 - 1, -1, 1);
  let puckY = clamp(1 - ((y - inset) / usableH) * 2, -1, 1);

  if (Math.hypot(puckX, puckY) <= SLIDE_DEAD_ZONE) {
    return { speedX: 0, speedY: 0 };
  }

  const absX = Math.abs(puckX);
  const absY = Math.abs(puckY);
  if (absX < SLIDE_AXIS_SNAP && absX <= absY) {
    puckX = 0;
  } else if (absY < SLIDE_AXIS_SNAP && absY < absX) {
    puckY = 0;
  }

  return {
    speedX: normZero(-puckX),
    speedY: normZero(puckY),
  };
}

/**
 * Inverse mapping from stored speeds `(speedX, speedY)` to normalized `[0, 1]`
 * CSS percentages inside the inset plane (`left`, `top`).
 */
export function slidePuckPercent(
  speedX: number,
  speedY: number,
): { leftPct: number; topPct: number } {
  const sx = Number.isFinite(speedX) ? clamp(speedX, -1, 1) : 0;
  const sy = Number.isFinite(speedY) ? clamp(speedY, -1, 1) : 0;
  const puckX = -sx;
  const puckY = sy;
  return {
    leftPct: (puckX + 1) * 50,
    topPct: (1 - puckY) * 50,
  };
}

/**
 * Nudges stored speeds by visual-direction deltas (`visualDX > 0` = right, `visualDY > 0` = up).
 */
export function slideNudge(
  speedX: number,
  speedY: number,
  visualDX: number,
  visualDY: number,
): { speedX: number; speedY: number } {
  const curVX = Number.isFinite(speedX) ? clamp(-speedX, -1, 1) : 0;
  const curVY = Number.isFinite(speedY) ? clamp(speedY, -1, 1) : 0;
  const dx = Number.isFinite(visualDX) ? visualDX : 0;
  const dy = Number.isFinite(visualDY) ? visualDY : 0;
  const nextVX = clamp(curVX + dx, -1, 1);
  const nextVY = clamp(curVY + dy, -1, 1);
  return {
    speedX: normZero(-nextVX),
    speedY: normZero(nextVY),
  };
}

/**
 * Human-readable direction and speed label, matching `SlidePadMath.label` on iOS.
 */
export function slideLabel(speedX: number, speedY: number): string {
  const sx = Number.isFinite(speedX) ? clamp(speedX, -1, 1) : 0;
  const sy = Number.isFinite(speedY) ? clamp(speedY, -1, 1) : 0;
  const vx = -sx;
  const vy = sy;
  const pct = Math.round(Math.max(Math.abs(vx), Math.abs(vy)) * 100);
  if (pct <= 0) return "Stopped";

  const hasH = Math.abs(vx) >= 0.005;
  const hasV = Math.abs(vy) >= 0.005;
  if (hasV && hasH) {
    return `${vy > 0 ? "Up" : "Down"}-${vx > 0 ? "right" : "left"} ${pct}`;
  }
  if (hasV) return `${vy > 0 ? "Up" : "Down"} ${pct}`;
  if (hasH) return `${vx > 0 ? "Right" : "Left"} ${pct}`;
  return "Stopped";
}
