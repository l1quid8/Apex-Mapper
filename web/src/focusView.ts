import {
  clamp,
  fitted,
  outline,
  vertices,
  type Rect,
  type Warp,
} from "./geometry";

// Compute a camera for the editor only. Keep the native output aspect and
// source coordinates intact, even when most of the output is empty.
export function focusView(
  box: Rect,
  aspect: number,
  surfaces: Warp[],
  closeUp: boolean,
  coverage = 0.9,
  bounds: "output" | "pins" = "output",
): Rect {
  const full = fitted(box.w, box.h, aspect);
  full.x += box.x;
  full.y += box.y;
  if (!closeUp) return full;
  // A mapping pin can sit beyond the projection, even on a rounded face.
  const pins = bounds === "pins";
  let left = Infinity,
    right = -Infinity,
    top = Infinity,
    bottom = -Infinity;
  for (const surface of surfaces) {
    if (!surface.isVisible) continue;
    const points = outline(surface);
    if (pins) points.push(...vertices(surface));
    for (const p of points) {
      const x = pins ? p.x : clamp(p.x),
        y = pins ? p.y : clamp(p.y);
      left = Math.min(left, x);
      right = Math.max(right, x);
      top = Math.min(top, y);
      bottom = Math.max(bottom, y);
    }
  }
  if (left >= right || top >= bottom) return full;
  const scale = clamp(
    coverage *
      Math.min(
        box.w / ((right - left) * full.w),
        box.h / ((bottom - top) * full.h),
      ),
    pins ? 0 : 1,
    5,
  );
  if (!pins && scale === 1) return full;
  const w = full.w * scale,
    h = full.h * scale;
  return {
    w,
    h,
    x: box.x + (box.w - (left + right) * w) / 2,
    y: box.y + (box.h - (top + bottom) * h) / 2,
  };
}
