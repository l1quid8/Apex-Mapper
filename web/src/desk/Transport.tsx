// The desktop's one transport: restart, play/pause, loop and the
// `current / total` timecode for the show timeline.
import { Pause, Play, Repeat2, SkipBack } from "lucide-react";
import type { Studio } from "../store";
import { total } from "../timeline";
import type { TransportProps } from "./contracts";
import { formatTicks } from "./timecode";
import "./transport.css";

/**
 * Starts the show preview. From the end (or past it) it rewinds to 0 first,
 * so Play after the show finished plays it again. No-op on an empty timeline.
 */
export function playFrom(app: Studio) {
  const end = total(app.doc.play.show.clips);
  if (!end) return;
  if (app.playheadTicks >= end) app.playheadTicks = 0;
  app.isTimelinePreviewActive = true;
  app.isPlaying = true;
  app.follow();
  app.refresh();
}

export function Transport({ app }: TransportProps) {
  const end = total(app.doc.play.show.clips),
    playing = app.isPlaying && end > 0,
    now = Math.min(Math.max(0, app.playheadTicks), end);
  return (
    <div className="dkTransport" role="group" aria-label="Transport">
      <button
        type="button"
        title="Restart"
        aria-label="Restart"
        disabled={!end}
        onClick={() => {
          app.isTimelinePreviewActive = true;
          app.playheadTicks = 0;
          app.follow();
          app.refresh();
        }}
      >
        <SkipBack aria-hidden />
      </button>
      <button
        type="button"
        className="dkTransportPlay"
        title={playing ? "Pause" : "Play"}
        aria-label={playing ? "Pause" : "Play"}
        disabled={!end}
        onClick={() => {
          if (playing) {
            app.isPlaying = false;
            app.refresh();
          } else playFrom(app);
        }}
      >
        {playing ? <Pause aria-hidden /> : <Play aria-hidden />}
      </button>
      <button
        type="button"
        title="Loop"
        aria-label="Loop"
        aria-pressed={app.isLooping}
        className={app.isLooping ? "on" : ""}
        onClick={() => {
          app.isLooping = !app.isLooping;
          app.refresh();
        }}
      >
        <Repeat2 aria-hidden />
      </button>
      <code className="dkTimecode" role="timer" aria-label="Playhead">
        {formatTicks(now)} / {formatTicks(end)}
      </code>
    </div>
  );
}
