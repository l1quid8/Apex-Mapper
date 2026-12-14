import { clamp, fitted, outline, type Rect, type Warp } from "./geometry";

// Compute a camera for the editor only. Keep the native output aspect and
// source coordinates intact, even when most of the output is empty.
export function focusView(
  box: Rect,
  aspect: number,
  surfaces: Warp[],
  closeUp: boolean,
  coverage = 0.9,
): Rect {
  const full = fitted(box.w, box.h, aspect);
  full.x += box.x;
  full.y += box.y;
  if (!closeUp) return full;
  let left = 1,
    right = 0,
    top = 1,
    bottom = 0;
  for (const surface of surfaces) {
    if (!surface.isVisible) continue;
    for (const p of outline(surface)) {
      left = Math.min(left, clamp(p.x));
      right = Math.max(right, clamp(p.x));
      top = Math.min(top, clamp(p.y));
      bottom = Math.max(bottom, clamp(p.y));
    }
  }
  if (left >= right || top >= bottom) return full;
  const scale = clamp(
    coverage *
      Math.min(
        box.w / ((right - left) * full.w),
        box.h / ((bottom - top) * full.h),
      ),
    1,
    5,
  );
  if (scale === 1) return full;
  const w = full.w * scale,
    h = full.h * scale;
  return {
    w,
    h,
    x: box.x + (box.w - (left + right) * w) / 2,
    y: box.y + (box.h - (top + bottom) * h) / 2,
  };
}
