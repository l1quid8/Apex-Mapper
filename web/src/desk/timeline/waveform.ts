// Waveform data for the timeline audio card. The peaks are pure numbers so
// they can be unit tested and cached by file name; decoding a File and drawing
// the canvas stay in AudioRow.

/** Peaks per second of audio, capped so long tracks stay light to draw. */
const PEAKS_PER_SECOND = 160;
const MAX_PEAKS = 32768;
const MIN_PEAKS = 64;

/** How many peak bins to keep for a track of `durationSeconds`. */
export function waveformBins(durationSeconds: number): number {
  if (!Number.isFinite(durationSeconds) || durationSeconds <= 0)
    return MIN_PEAKS;
  return Math.min(
    MAX_PEAKS,
    Math.max(MIN_PEAKS, Math.round(durationSeconds * PEAKS_PER_SECOND)),
  );
}

/**
 * The loudest absolute sample in each of `bins` equal slices of the track,
 * across every channel, scaled so the loudest bin is 1 (a silent track stays
 * all zeros). Non-finite samples count as silence.
 */
export function computePeaks(
  channels: readonly Float32Array[],
  bins: number,
): number[] {
  const count = Math.max(0, Math.floor(bins)),
    peaks = new Array<number>(count).fill(0);
  if (!count || !channels.length) return peaks;
  const frames = channels.reduce((n, ch) => Math.max(n, ch.length), 0);
  if (!frames) return peaks;

  for (let bin = 0; bin < count; bin++) {
    const start = Math.floor((bin * frames) / count),
      end = Math.min(
        frames,
        Math.max(start + 1, Math.floor(((bin + 1) * frames) / count)),
      );
    let peak = 0;
    for (const channel of channels) {
      const stop = Math.min(end, channel.length);
      for (let i = start; i < stop; i++) {
        const v = Math.abs(channel[i]);
        if (Number.isFinite(v) && v > peak) peak = v;
      }
    }
    peaks[bin] = peak;
  }

  const loudest = Math.max(...peaks);
  if (loudest > 0) {
    for (let bin = 0; bin < count; bin++) peaks[bin] /= loudest;
  }
  return peaks;
}

/**
 * Max peak for each of `columns` evenly spaced columns of `peaks`. Drawing
 * maps one column to one CSS pixel, so a narrow card still shows every spike
 * in the bins it covers while a zoomed-in card repeats the bin under it.
 */
export function waveformColumns(
  peaks: readonly number[],
  columns: number,
): number[] {
  const count = Math.max(0, Math.floor(columns)),
    out = new Array<number>(count).fill(0);
  if (!count || !peaks.length) return out;
  for (let col = 0; col < count; col++) {
    const start = Math.floor((col * peaks.length) / count),
      end = Math.min(
        peaks.length,
        Math.max(start + 1, Math.floor(((col + 1) * peaks.length) / count)),
      );
    let peak = 0;
    for (let i = start; i < end; i++) {
      const v = peaks[i];
      if (Number.isFinite(v) && v > peak) peak = v;
    }
    out[col] = peak;
  }
  return out;
}

/**
 * Decoded peaks per audio file name, filled by `importAudio` in AudioRow.
 * Kept apart from the project file: like the decoded audio element itself,
 * a reopened project asks for the file again before it can draw or play it.
 */
export const waveforms = new Map<string, number[]>();

/**
 * Decodes an audio file into normalized peaks, or null when this browser
 * cannot decode it. An OfflineAudioContext needs no audio hardware or user
 * gesture, and lets the audio be read without starting playback.
 */
export async function decodeWaveform(file: Blob): Promise<number[] | null> {
  if (typeof OfflineAudioContext === "undefined") return null;
  try {
    const context = new OfflineAudioContext(1, 1, 44100),
      buffer = await context.decodeAudioData(await file.arrayBuffer()),
      channels = Array.from({ length: buffer.numberOfChannels }, (_, i) =>
        buffer.getChannelData(i),
      );
    return computePeaks(channels, waveformBins(buffer.duration));
  } catch {
    return null;
  }
}
