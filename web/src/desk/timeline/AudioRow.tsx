// Audio row of the one-axis timeline and its header. Import, volume and
// remove are ported from the phone Audio pod in Show.tsx: the decoded
// HTMLAudioElement is registered in `tracks` (timeline.ts plays it from
// `tick`), only the track's metadata goes into the project, and the file
// itself is not kept, so a reopened project asks for it again.
import { useRef } from "react";
import { Music2, RotateCcw, X } from "lucide-react";
import { metrics, ticksToPx, TICKS, type AudioRowProps } from "../contracts";
import type { Studio } from "../../store";
import { total, tracks } from "../../timeline";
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
      audio = new Audio(url);
    audio.onloadedmetadata = () => {
      if (!Number.isFinite(audio.duration)) {
        URL.revokeObjectURL(url);
        app.toast("Audio duration unavailable");
        return resolve();
      }
      tracks.get(file.name)?.pause();
      tracks.set(file.name, audio);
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
      resolve();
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
    delete app.doc.play.show.apexAudioTrack;
  });
}

/** The track on the shared time axis: a bar from 0 to its duration. */
export function AudioRow({ app, scale }: AudioRowProps) {
  const track = app.doc.play.show.apexAudioTrack,
    showPx = ticksToPx(total(app.doc.play.show.clips), scale),
    audioPx = track ? ticksToPx(track.durationSeconds * TICKS, scale) : 0,
    missing = !!track && !tracks.has(track.fileName);
  return (
    <div
      className="dkAudioRow"
      role="group"
      aria-label="Audio track"
      style={{ height: metrics.audio, width: Math.max(showPx, audioPx) }}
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
            (missing ? " · Reimport to play" : "")
          }
        >
          <Music2 aria-hidden size={12} />
          <span>{track.displayName}</span>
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
    </div>
  );
}

/** Header cell (`metrics.header` wide): add, or name + volume + remove. */
export function AudioHeader({ app }: { app: Studio }) {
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
      style={{ width: metrics.header, height: metrics.audio }}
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
