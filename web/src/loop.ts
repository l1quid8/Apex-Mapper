import { useEffect, type RefObject } from "react";
import type { Studio } from "./store";
import type { Renderer } from "./render";
import { sourceTime, tick } from "./timeline";
import { nextFrame } from "./frames";

/**
 * The single render loop. The phone shell and the desktop workspace each mount
 * it once with their own stage and projector canvases so ticking, video sync
 * and painting stay identical in both.
 */
export function useStudioLoop(
  app: Studio,
  renderer: Renderer,
  stage: RefObject<HTMLCanvasElement | null>,
  screen: RefObject<HTMLCanvasElement | null>,
  onFps: (fps: number) => void,
  onFail: (message: string) => void,
) {
  useEffect(() => {
    let cancel = () => {},
      then = performance.now(),
      elapsed = 0,
      frames = 0,
      start = then;
    const loop = (now: number) => {
      const dt = now - then;
      if (dt >= 1000 / app.preferences.targetFPS - 1) {
        then = now;
        if (!document.hidden && stage.current) {
          elapsed += dt / 1000;
          tick(app, dt / 1000);
          const doc = app.current(),
            time = sourceTime(app, elapsed);
          for (const [name, v] of app.media) {
            if (!(v instanceof HTMLVideoElement)) continue;
            const active = doc.play.slots.find(
              (s) => s.input.name === name && s.isVisible,
            );
            const playing =
              !app.interrupted &&
              !!active &&
              (app.mode !== "Stage" || app.mapPad || !!renderer.previewSink) &&
              (!app.isTimelinePreviewActive || app.isPlaying);
            if (document.hidden || !playing || active?.apexAdjust.speed === 0) {
              if (!v.paused) v.pause();
            } else if (active) {
              const speed = active.apexAdjust.speed * 2;
              if (speed > 0) {
                v.playbackRate = Math.max(0.0625, speed);
                if (v.paused && v.readyState >= 2 && !v.dataset.blocked)
                  v.play().catch(async (error) => {
                    if (
                      app.desktop &&
                      !v.muted &&
                      error.name === "NotAllowedError"
                    ) {
                      v.muted = true;
                      if (
                        await v.play().then(
                          () => true,
                          () => false,
                        )
                      )
                        return;
                    }
                    v.dataset.blocked = "true";
                    app.toast("Click the canvas to resume video");
                  });
              } else if (v.duration && Number.isFinite(v.duration)) {
                v.pause();
                const next = app.isTimelinePreviewActive
                  ? time * speed
                  : v.currentTime + (speed * dt) / 1000;
                if (!v.seeking)
                  v.currentTime =
                    ((next % v.duration) + v.duration) % v.duration;
              }
            }

            v.muted = app.preferences.muteImportedVideos;
            if (
              active &&
              app.isTimelinePreviewActive &&
              v.duration &&
              !v.seeking
            ) {
              const target =
                (((time * active.apexAdjust.speed * 2) % v.duration) +
                  v.duration) %
                v.duration;
              if (Math.abs(v.currentTime - target) > 0.15)
                v.currentTime = target;
            }
          }
          try {
            renderer.paint(app, doc, time, stage.current, screen.current);
          } catch (e) {
            console.error(e);
            onFail(String(e));
            return;
          }
          frames++;
          if (now - start > 1000) {
            onFps(Math.round((frames * 1000) / (now - start)));
            frames = 0;
            start = now;
          }
        }
      }
      cancel = nextFrame(loop);
    };
    cancel = nextFrame(loop);
    function visible() {
      if (document.hidden) {
        app.interrupt();
        for (const v of app.media.values())
          if (v instanceof HTMLVideoElement) v.pause();
      }
      then = performance.now();
    }
    const save = () => {
      if (!app.recoveryCleared) app.flush();
    };
    window.addEventListener("pagehide", save);
    document.addEventListener("visibilitychange", visible);
    return () => {
      cancel();
      window.removeEventListener("pagehide", save);
      document.removeEventListener("visibilitychange", visible);
    };
  }, []);
}
