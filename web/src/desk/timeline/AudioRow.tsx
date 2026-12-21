// Audio row of the one-axis timeline and its header. Import, volume and
// remove are ported from the phone Audio pod in Show.tsx: the decoded
// HTMLAudioElement is registered in `tracks` (timeline.ts plays it from
// `tick`), only the track's metadata goes into the project, and the file
// itself is not kept, so a reopened project asks for it again.
import { useLayoutEffect, useRef, type RefObject } from "react";
import {
  AudioWaveform as FollowIcon,
  Music2,
  RotateCcw,
  Spline,
  X,
} from "lucide-react";
import { clamp } from "../../geometry";
import {
  metrics,
  rowLimits,
  ticksToPx,
  TICKS,
  type AudioRowProps,
  type TimeScale,
} from "../contracts";
import type { Studio } from "../../store";
import { total, tracks } from "../../timeline";
import { RowResizer } from "./RowResizer";
import {
  decodeWaveform,
  forgetWaveform,
  rememberWaveform,
  waveformFor,
  waveformRange,
} from "./waveform";
import {
  overlaySignature,
  visibleCurvePoints,
  type WaveOverlay,
} from "./waveOverlay";
import "./audio-row.css";

/** Same file filter as the phone picker. */
export const audioAccept = ".mp3,.wav,.aiff,.aif,.m4a,audio/*";
const audioExtensions = /\.(mp3|wav|aiff?|m4a)$/i;
export const isAudioFile = (file: File) =>
  file.type.startsWith("audio/") || audioExtensions.test(file.name);

/** Show.tsx `edit`: a timeline edit that pauses and keeps the playhead in range. */
function timelineEdit(app: Studio, label: string, fn: () => void) {
  app.edit(
    label,
    () => {
      app.isPlaying = false;
      fn();
      app.playheadTicks = Math.min(
        app.playheadTicks,
        total(app.doc.play.show.clips),
      );
    },
    true,
  );
}

/**
 * Decodes `file` with an HTMLAudioElement, registers it in `tracks` under its
 * file name and records it as the show's audio track (one undo step). Resolves
 * once the file has been accepted or rejected; every failure is a toast.
 */
export function importAudio(app: Studio, file: File): Promise<void> {
  if (!isAudioFile(file)) {
    app.toast("Unsupported audio file · " + file.name);
    return Promise.resolve();
  }
  return new Promise((resolve) => {
    const url = URL.createObjectURL(file),
      audio = new Audio(url),
      // Decode the waveform in parallel with reading the metadata. A file the
      // browser can play but not decode into samples simply gets no waveform.
      waveform = decodeWaveform(file);
    audio.onloadedmetadata = () => {
      if (!Number.isFinite(audio.duration)) {
        URL.revokeObjectURL(url);
        app.toast("Audio duration unavailable");
        return resolve();
      }
      tracks.get(file.name)?.pause();
      tracks.set(file.name, audio);
      const previous = app.doc.play.show.apexAudioTrack;
      if (
        previous &&
        (previous.fileName !== file.name ||
          Math.abs(previous.durationSeconds - audio.duration) > 0.001)
      )
        forgetWaveform(previous.fileName, previous.durationSeconds);
      timelineEdit(
        app,
        "Import audio",
        () =>
          (app.doc.play.show.apexAudioTrack = {
            fileName: file.name,
            displayName: file.name,
            durationSeconds: audio.duration,
            volume: 1,
          }),
      );
      app.toast("Added " + file.name);
      void waveform.then((peaks) => {
        if (peaks && app.doc.play.show.apexAudioTrack?.fileName === file.name) {
          rememberWaveform(file.name, audio.duration, peaks);
          app.refresh();
        }
        resolve();
      });
    };
    audio.onerror = () => {
      URL.revokeObjectURL(url);
      app.toast("Cannot decode audio in this browser");
      resolve();
    };
  });
}

export function setVolume(app: Studio, volume: number) {
  const track = app.doc.play.show.apexAudioTrack;
  // Not `timelineEdit`: that pauses, and the level is set by ear while playing.
  if (track) app.edit("Volume", () => (track.volume = volume), true);
}

export function removeAudio(app: Studio) {
  timelineEdit(app, "Remove audio", () => {
    const track = app.doc.play.show.apexAudioTrack;
    if (track) forgetWaveform(track.fileName, track.durationSeconds);
    delete app.doc.play.show.apexAudioTrack;
  });
}

/** Extra width painted past each edge of the viewport while scrolling. */
const WAVE_OVERSCAN = 256;
/** Keeps the backing store under every browser's maximum canvas dimension. */
const MAX_BACKING = 16384;

/** Nearest ancestor that scrolls horizontally, or null for the window. */
function scrollParent(el: HTMLElement | null): HTMLElement | null {
  for (let p = el?.parentElement; p; p = p.parentElement) {
    const overflow = getComputedStyle(p).overflowX;
    if (overflow === "auto" || overflow === "scroll" || overflow === "overlay")
      return p;
  }
  return null;
}

type PaintView = {
  /** Left edge of the painted slice, in px from the card's left edge. */
  start: number;
  /** Width of the painted slice, in px. */
  span: number;
  /** Full card width and height in CSS px. */
  width: number;
  height: number;
};

/**
 * Paints a canvas across the full width of the audio card, but only over the
 * columns near the visible viewport: at full zoom a long track is tens of
 * thousands of pixels wide, and a canvas that wide goes blank in Chromium (and
 * wastes memory). The canvas is moved and repainted as the timeline scrolls,
 * while geometry stays mapped to the card's full width. Repaints only when
 * `deps` change (the peaks/curve, card size, theme) or the viewport scrolls,
 * never on the playhead's per-frame refresh.
 */
function useVisibleCanvas(
  canvasRef: RefObject<HTMLCanvasElement | null>,
  paint: (context: CanvasRenderingContext2D, view: PaintView) => void,
  deps: readonly unknown[],
) {
  useLayoutEffect(() => {
    const canvas = canvasRef.current,
      host = canvas?.parentElement;
    if (!canvas || !host) return;

    let disposed = false;
    let last = {
      start: -1,
      span: -1,
      contentWidth: -1,
      contentHeight: -1,
      dpr: -1,
    };

    const draw = () => {
      const contentWidth = Math.max(0, host.clientWidth),
        contentHeight = Math.max(0, host.clientHeight);
      if (!contentWidth || !contentHeight) {
        last.span = -1;
        canvas.style.visibility = "hidden";
        return;
      }
      const box = host.getBoundingClientRect(),
        contentLeft = box.left + host.clientLeft,
        scroller = scrollParent(host),
        viewLeft = scroller
          ? scroller.getBoundingClientRect().left + scroller.clientLeft
          : 0,
        viewRight = scroller
          ? viewLeft + scroller.clientWidth
          : window.innerWidth;
      const visibleLeft = Math.max(0, Math.floor(viewLeft - contentLeft)),
        visibleRight = Math.min(
          contentWidth,
          Math.ceil(viewRight - contentLeft),
        );
      if (visibleRight <= visibleLeft) {
        last.span = -1;
        canvas.style.visibility = "hidden";
        return;
      }
      const start = Math.max(0, visibleLeft - WAVE_OVERSCAN),
        end = Math.min(contentWidth, visibleRight + WAVE_OVERSCAN),
        span = end - start;
      if (span <= 0) {
        last.span = -1;
        canvas.style.visibility = "hidden";
        return;
      }
      const dpr = window.devicePixelRatio || 1;
      if (
        start === last.start &&
        span === last.span &&
        contentWidth === last.contentWidth &&
        contentHeight === last.contentHeight &&
        dpr === last.dpr
      )
        return;
      last = { start, span, contentWidth, contentHeight, dpr };

      canvas.style.visibility = "";
      canvas.style.left = start + "px";
      canvas.style.width = span + "px";

      const scale = Math.min(dpr, MAX_BACKING / span),
        backingWidth = Math.max(1, Math.round(span * scale)),
        backingHeight = Math.max(1, Math.round(contentHeight * scale));
      if (canvas.width !== backingWidth) canvas.width = backingWidth;
      if (canvas.height !== backingHeight) canvas.height = backingHeight;
      const context = canvas.getContext("2d");
      if (!context) return;
      context.setTransform(scale, 0, 0, scale, 0, 0);
      context.clearRect(0, 0, span, contentHeight);
      paint(context, {
        start,
        span,
        width: contentWidth,
        height: contentHeight,
      });
    };

    draw();
    // Parent `useViewport` updates `scrollLeft` in its own layout effect, which
    // runs after child layout effects. Re-check in a microtask before paint so
    // zooming never flashes a stale slice.
    queueMicrotask(() => {
      if (!disposed) draw();
    });
    const scroller = scrollParent(host);
    scroller?.addEventListener("scroll", draw, { passive: true });
    window.addEventListener("resize", draw);
    const observer =
      typeof ResizeObserver === "undefined" ? null : new ResizeObserver(draw);
    observer?.observe(host);
    if (scroller) observer?.observe(scroller);
    return () => {
      disposed = true;
      scroller?.removeEventListener("scroll", draw);
      window.removeEventListener("resize", draw);
      observer?.disconnect();
    };
    // `deps` is supplied per caller and always the same length for that caller.
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, deps);
}

/**
 * Draws the track's peaks with one column per CSS pixel, so the spikes stay
 * aligned with the shared timeline axis as the zoom changes.
 */
function AudioWaveform({
  peaks,
  width,
  height,
  appearance,
}: {
  peaks: readonly number[];
  width: number;
  /** Redraws when the row is dragged taller or shorter. */
  height: number;
  /** Redraws in the new theme's cyan when Light/Dark changes. */
  appearance: string;
}) {
  const ref = useRef<HTMLCanvasElement>(null);
  useVisibleCanvas(
    ref,
    (context, view) => {
      const totalColumns = Math.max(1, Math.floor(view.width)),
        columns = Math.min(totalColumns - view.start, Math.ceil(view.span)),
        values = waveformRange(peaks, totalColumns, view.start, columns),
        mid = view.height / 2,
        maxAmp = Math.max(1, mid - 1);
      context.fillStyle =
        getComputedStyle(ref.current!).color || "currentColor";
      for (let col = 0; col < columns; col++) {
        // Keep a thin baseline in silent gaps so the track reads as present.
        const amp = Math.max(0.5, values[col] * maxAmp);
        context.fillRect(col, mid - amp, 1, amp * 2);
      }
    },
    [peaks, width, height, appearance],
  );
  return (
    <canvas
      ref={ref}
      className="dkAudioWave"
      data-testid="audio-waveform"
      aria-hidden
    />
  );
}

/**
 * Draws the selected parameter or effect curve over the waveform, on the same
 * time axis as the rows below it and clipped to the visible slice like the
 * waveform. Distinct in colour from the waveform so both stay readable.
 */
function AudioCurveOverlay({
  overlay,
  scale,
  width,
  height,
  appearance,
  accent,
}: {
  overlay: WaveOverlay;
  scale: TimeScale;
  width: number;
  height: number;
  appearance: string;
  /** Repaints the curve when the accent colour changes live. */
  accent: string | null;
}) {
  const ref = useRef<HTMLCanvasElement>(null),
    signature = overlaySignature(overlay);
  useVisibleCanvas(
    ref,
    (context, view) => {
      const color = getComputedStyle(ref.current!).color || "currentColor";
      context.strokeStyle = color;
      context.fillStyle = color;
      context.lineWidth = 2;
      context.lineJoin = "round";
      context.lineCap = "round";
      const pad = clamp(view.height * 0.12, 2, 6),
        from = view.start,
        to = view.start + view.span;
      for (const entry of overlay.entries) {
        const points = visibleCurvePoints(
          entry.lane,
          ticksToPx(entry.startTicks, scale),
          ticksToPx(entry.durationTicks, scale),
          from,
          to,
          view.height,
          pad,
        );
        if (!points.length) continue;
        context.beginPath();
        if (points.length === 1) {
          context.arc(points[0].x, points[0].y, 1.5, 0, Math.PI * 2);
          context.fill();
          continue;
        }
        context.moveTo(points[0].x, points[0].y);
        for (let i = 1; i < points.length; i++)
          context.lineTo(points[i].x, points[i].y);
        context.stroke();
      }
    },
    [signature, scale.pxPerSecond, width, height, appearance, accent],
  );
  return (
    <canvas
      ref={ref}
      className="dkAudioOverlay"
      data-testid="audio-curve-overlay"
      data-overlay-label={overlay.label}
      aria-hidden
    />
  );
}

/** The track on the shared time axis: a bar from 0 to its duration. */
export function AudioRow({
  app,
  scale,
  height = metrics.audio,
  onResize,
  overlay,
}: AudioRowProps) {
  const track = app.doc.play.show.apexAudioTrack,
    showPx = ticksToPx(total(app.doc.play.show.clips), scale),
    audioPx = track ? ticksToPx(track.durationSeconds * TICKS, scale) : 0,
    missing = !!track && !tracks.has(track.fileName),
    peaks = track
      ? waveformFor(track.fileName, track.durationSeconds)
      : undefined;
  const shown = overlay && overlay.entries.length ? overlay : undefined;
  return (
    <div
      className="dkAudioRow"
      role="group"
      aria-label="Audio track"
      style={{ height, width: Math.max(showPx, audioPx) }}
    >
      {track && (
        <div
          className={"dkAudioBar" + (missing ? " dkAudioBarMissing" : "")}
          data-testid="audio-bar"
          style={{ width: audioPx }}
          title={
            track.displayName +
            " · " +
            track.durationSeconds.toFixed(2) +
            "s" +
            (shown ? " · Curve: " + shown.label : "") +
            (missing
              ? peaks
                ? " · Reimport to play"
                : " · Reimport to play and show the waveform"
              : "")
          }
        >
          {peaks && (
            <AudioWaveform
              peaks={peaks}
              width={audioPx}
              height={height}
              appearance={app.preferences.appearance}
            />
          )}
          {shown && (
            <AudioCurveOverlay
              overlay={shown}
              scale={scale}
              width={audioPx}
              height={height}
              appearance={app.preferences.appearance}
              accent={app.preferences.accentHex}
            />
          )}
          <div className="dkAudioLabel">
            <Music2 aria-hidden size={12} />
            <span>{track.displayName}</span>
            {shown && (
              <em
                className="dkAudioOverlayTag"
                data-testid="audio-overlay-label"
                title={"Curve on waveform: " + shown.label}
              >
                {shown.label}
              </em>
            )}
            {missing && !peaks && (
              <em className="dkAudioHint">Reimport to show waveform</em>
            )}
          </div>
        </div>
      )}
      {track && audioPx > showPx && (
        <i
          className="dkAudioOverrun"
          data-testid="audio-overrun"
          aria-hidden
          style={{ left: showPx, width: audioPx - showPx }}
        />
      )}
      {onResize && (
        <RowResizer
          height={height}
          min={rowLimits.audio.min}
          max={rowLimits.audio.max}
          initial={rowLimits.audio.initial}
          label="Resize audio track"
          onResize={onResize}
        />
      )}
    </div>
  );
}

/** Header cell (`metrics.header` wide): add, or name + overlay + follow + volume + remove. */
export function AudioHeader({
  app,
  height = metrics.audio,
  overlay,
  follow,
}: {
  app: Studio;
  height?: number;
  /** Curve-on-waveform toggle; omitted where the header is shown on its own. */
  overlay?: {
    on: boolean;
    disabled?: boolean;
    /** Name of the curve drawn (or selected), for the tooltip. */
    label?: string;
    onToggle: () => void;
  };
  /** Traces the selected curve from the song; omitted with no curve rows. */
  follow?: {
    disabled: boolean;
    /** Tooltip: what a click does, or why it cannot. */
    title: string;
    onFollow: () => void;
  };
}) {
  const input = useRef<HTMLInputElement>(null),
    add = useRef<HTMLButtonElement>(null),
    track = app.doc.play.show.apexAudioTrack,
    missing = !!track && !tracks.has(track.fileName);
  const pick = () => input.current?.click();
  const grab = () => {
    app.begin();
    const release = () => {
      app.end();
      window.removeEventListener("pointerup", release, true);
      window.removeEventListener("pointercancel", release, true);
    };
    window.addEventListener("pointerup", release, true);
    window.addEventListener("pointercancel", release, true);
  };
  return (
    <div
      className="dkAudioHeader"
      role="group"
      aria-label="Audio header"
      style={{ width: metrics.header, height }}
    >
      <input
        ref={input}
        type="file"
        accept={audioAccept}
        hidden
        tabIndex={-1}
        onChange={(e) => {
          const f = e.target.files?.[0];
          e.target.value = "";
          if (f) void importAudio(app, f);
        }}
      />
      {!track ? (
        <button ref={add} className="dkAudioAdd" onClick={pick}>
          <Music2 aria-hidden />
          Add audio
        </button>
      ) : (
        <>
          {missing ? (
            <button
              className="dkAudioReimport"
              aria-label="Reimport audio"
              title={track.displayName + " · Reimport to play"}
              onClick={pick}
            >
              <RotateCcw aria-hidden />
              <span>{track.displayName}</span>
            </button>
          ) : (
            <span
              className="dkAudioName"
              title={
                track.displayName +
                " · " +
                track.durationSeconds.toFixed(2) +
                "s"
              }
            >
              {track.displayName}
            </span>
          )}
          {overlay && (
            <button
              type="button"
              className="dkAudioOverlayBtn"
              aria-label="Curve on waveform"
              aria-pressed={overlay.on}
              disabled={overlay.disabled}
              title={
                overlay.disabled
                  ? "Animate a parameter or effect to show its curve on the waveform"
                  : overlay.on && overlay.label
                    ? "Curve on waveform: " + overlay.label
                    : overlay.label
                      ? "Show the " + overlay.label + " curve on the waveform"
                      : "Show the selected curve on the waveform"
              }
              onClick={overlay.onToggle}
            >
              <Spline aria-hidden />
            </button>
          )}
          {follow && (
            <button
              type="button"
              className="dkAudioFollowBtn"
              aria-label="Follow song"
              disabled={follow.disabled}
              title={follow.title}
              onClick={follow.onFollow}
            >
              <FollowIcon aria-hidden />
            </button>
          )}
          <input
            type="range"
            aria-label="Audio volume"
            min="0"
            max="1"
            step=".01"
            value={track.volume}
            aria-valuetext={Math.round(track.volume * 100) + "%"}
            onPointerDown={grab}
            onChange={(e) => setVolume(app, +e.target.value)}
          />
          <button
            className="dkAudioRemove"
            aria-label="Remove audio"
            title="Remove audio"
            onClick={() => {
              removeAudio(app);
              // The Add button replaces this one; keep keyboard focus here.
              requestAnimationFrame(() => add.current?.focus());
            }}
          >
            <X aria-hidden />
          </button>
        </>
      )}
    </div>
  );
}
