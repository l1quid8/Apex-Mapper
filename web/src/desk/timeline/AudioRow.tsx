// Audio row of the one-axis timeline and its header. Import, volume and
// remove are ported from the phone Audio pod in Show.tsx: the decoded
// HTMLAudioElement is registered in `tracks` (timeline.ts plays it from
// `tick`), only the track's metadata goes into the project, and the file
// itself is not kept, so a reopened project asks for it again.
import { useEffect, useRef } from "react";
import { Music2, RotateCcw, X } from "lucide-react";
import {
  metrics,
  rowLimits,
  ticksToPx,
  TICKS,
  type AudioRowProps,
} from "../contracts";
import type { Studio } from "../../store";
import { total, tracks } from "../../timeline";
import { RowResizer } from "./RowResizer";
import {
  decodeWaveform,
  forgetWaveform,
  rememberWaveform,
  waveformColumns,
  waveformFor,
} from "./waveform";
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

/**
 * Draws the track's peaks across the full width of the audio card with one
 * column per CSS pixel, so the spikes stay aligned with the shared timeline
 * axis as the zoom changes. Redraws only when the peaks or card width change,
 * never on the playhead's per-frame refresh.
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
  useEffect(() => {
    void appearance;
    void height;
    const canvas = ref.current;
    if (!canvas) return;
    const cssWidth = Math.max(1, canvas.clientWidth || width),
      cssHeight = Math.max(1, canvas.clientHeight || metrics.audio - 8),
      dpr = window.devicePixelRatio || 1;
    canvas.width = Math.max(1, Math.round(cssWidth * dpr));
    canvas.height = Math.max(1, Math.round(cssHeight * dpr));
    const context = canvas.getContext("2d");
    if (!context) return;
    context.setTransform(dpr, 0, 0, dpr, 0, 0);
    context.clearRect(0, 0, cssWidth, cssHeight);
    const columns = Math.max(1, Math.floor(cssWidth)),
      values = waveformColumns(peaks, columns),
      mid = cssHeight / 2,
      maxAmp = Math.max(1, mid - 1);
    context.fillStyle = getComputedStyle(canvas).color || "currentColor";
    for (let col = 0; col < columns; col++) {
      // Keep a thin baseline in silent gaps so the track reads as present.
      const amp = Math.max(0.5, values[col] * maxAmp);
      context.fillRect(col, mid - amp, 1, amp * 2);
    }
  }, [peaks, width, height, appearance]);
  return (
    <canvas
      ref={ref}
      className="dkAudioWave"
      data-testid="audio-waveform"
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
}: AudioRowProps) {
  const track = app.doc.play.show.apexAudioTrack,
    showPx = ticksToPx(total(app.doc.play.show.clips), scale),
    audioPx = track ? ticksToPx(track.durationSeconds * TICKS, scale) : 0,
    missing = !!track && !tracks.has(track.fileName),
    peaks = track
      ? waveformFor(track.fileName, track.durationSeconds)
      : undefined;
  return (
    <div
      className="dkAudioRow"
      role="group"
      aria-label="Audio track"
      style={{ height, width: Math.max(showPx, audioPx) }}
    >
      {track && (
        <div
          className={"dkAudioBar" + (missing ? " missing" : "")}
          data-testid="audio-bar"
          style={{ width: audioPx }}
          title={
            track.displayName +
            " · " +
            track.durationSeconds.toFixed(2) +
            "s" +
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
          <div className="dkAudioLabel">
            <Music2 aria-hidden size={12} />
            <span>{track.displayName}</span>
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

/** Header cell (`metrics.header` wide): add, or name + volume + remove. */
export function AudioHeader({
  app,
  height = metrics.audio,
}: {
  app: Studio;
  height?: number;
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
