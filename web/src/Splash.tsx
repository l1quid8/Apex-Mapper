import { useEffect, useRef, useState } from "react";
import logoURL from "./assets/splash-logo.png";
import {
  buildDuration,
  drawSplashLogo,
  fade,
  hold,
  logoSize,
} from "./splashArtwork";
export { wantsSplash } from "./splashArtwork";
import "./splash.css";

/**
 * The launch splash, as on iOS: the logo builds itself over `buildDuration`, stays up until
 * `hold` seconds have passed, then fades into the editor over `fade` seconds. With `animate`
 * false (Disable app animations) or Reduce Motion on, the finished logo shows at once and the
 * splash still holds, then disappears without a fade. It always finishes on timers, so it
 * cannot get stuck even if the logo image never loads.
 */
export function LaunchSplash({
  animate,
  onFinished,
}: {
  animate: boolean;
  onFinished: () => void;
}) {
  const canvas = useRef<HTMLCanvasElement>(null);
  const [fading, setFading] = useState(false);
  const finished = useRef(onFinished);
  finished.current = onFinished;

  useEffect(() => {
    const animates =
      animate && !matchMedia("(prefers-reduced-motion: reduce)").matches;
    const node = canvas.current!;
    const ratio = Math.max(1, devicePixelRatio || 1);
    node.width = Math.round(logoSize.width * ratio);
    node.height = Math.round(logoSize.height * ratio);
    const context = node.getContext("2d");
    const image = new Image();
    let ready = false,
      frame = 0,
      start: number | undefined;
    const draw = (time: number) =>
      ready &&
      context &&
      drawSplashLogo(context, node.width, node.height, time, image);
    const tick = (now: number) => {
      // Nothing is drawn until the build has a start time, so it never skips ahead.
      start ??= now;
      const time = (now - start) / 1000;
      draw(time);
      if (time < buildDuration) frame = requestAnimationFrame(tick);
    };
    image.onload = () => {
      ready = true;
      if (animates) frame = requestAnimationFrame(tick);
      else draw(Infinity);
    };
    image.src = logoURL;

    const timers = [
      setTimeout(() => {
        // A hidden tab pauses animation frames; show the finished logo either way.
        cancelAnimationFrame(frame);
        draw(Infinity);
        if (!animates) return finished.current();
        // Time the fade from when it starts, so a busy main thread can't cut it short.
        setFading(true);
        timers.push(setTimeout(() => finished.current(), fade * 1000));
      }, hold * 1000),
    ];
    return () => {
      cancelAnimationFrame(frame);
      timers.forEach(clearTimeout);
      image.onload = null;
    };
  }, [animate]);

  return (
    <div
      className={"launchSplash" + (fading ? " fading" : "")}
      role="img"
      aria-label="Apex Mapper"
      style={{ transitionDuration: fade + "s" }}
    >
      <canvas
        ref={canvas}
        style={{ width: logoSize.width, height: logoSize.height }}
      />
    </div>
  );
}
