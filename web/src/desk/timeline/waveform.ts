// Waveform data for the timeline audio card. The peaks are pure numbers so
// they can be unit tested, cached in memory and saved in localStorage; decoding
// a File and drawing the canvas stay in AudioRow.

/** Peaks per second of audio, capped so long tracks stay light to draw. */
const PEAKS_PER_SECOND = 160;
const MAX_PEAKS = 32768;
const MIN_PEAKS = 64;

/** localStorage key for persisted waveforms and how many tracks it keeps. */
const WAVEFORM_CACHE = "aperture.waveforms.v1";
const MAX_CACHED_TRACKS = 12;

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
 * Max peak for each of `count` columns starting at column `from` on a track
 * that is `columns` columns wide. A visible slice of a zoomed-in waveform uses
 * this so it draws only the columns on screen at the same positions as the
 * full-width drawing would, without allocating a canvas thousands of pixels
 * wide.
 */
export function waveformRange(
  peaks: readonly number[],
  columns: number,
  from: number,
  count: number,
): number[] {
  const total = Math.max(0, Math.floor(columns)),
    first = Math.max(0, Math.floor(from)),
    size = Math.max(0, Math.floor(count)),
    out = new Array<number>(size).fill(0);
  if (!total || !peaks.length) return out;
  for (let i = 0; i < size; i++) {
    const col = first + i;
    if (col >= total) break;
    const start = Math.floor((col * peaks.length) / total),
      end = Math.min(
        peaks.length,
        Math.max(start + 1, Math.floor(((col + 1) * peaks.length) / total)),
      );
    let peak = 0;
    for (let j = start; j < end; j++) {
      const v = peaks[j];
      if (Number.isFinite(v) && v > peak) peak = v;
    }
    out[i] = peak;
  }
  return out;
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
  const count = Math.max(0, Math.floor(columns));
  return waveformRange(peaks, count, 0, count);
}

/** Cache key for a file's waveform: its name and length identify the track. */
export function waveformKey(fileName: string, durationSeconds: number): string {
  return fileName + "\u0000" + durationSeconds.toFixed(3);
}

/**
 * Decoded peaks by cache key, filled by `rememberWaveform`. The canvas reads
 * these on every timeline render, so they stay in memory after one decode;
 * localStorage holds the compact copy that survives an app restart.
 */
export const waveforms = new Map<string, number[]>();

type CacheEntry = [key: string, encoded: string];
let cacheEntries: CacheEntry[] | null = null;

function storage(): Storage | null {
  try {
    return typeof localStorage === "undefined" ? null : localStorage;
  } catch {
    return null;
  }
}

function readCache(): CacheEntry[] {
  if (cacheEntries) return cacheEntries;
  cacheEntries = [];
  const raw = storage()?.getItem(WAVEFORM_CACHE);
  if (!raw) return cacheEntries;
  try {
    const saved = JSON.parse(raw) as { version?: unknown; entries?: unknown };
    if (saved.version !== 1 || !Array.isArray(saved.entries))
      return cacheEntries;
    cacheEntries = saved.entries
      .filter(
        (entry): entry is CacheEntry =>
          Array.isArray(entry) &&
          typeof entry[0] === "string" &&
          typeof entry[1] === "string",
      )
      .slice(0, MAX_CACHED_TRACKS);
  } catch {
    cacheEntries = [];
  }
  return cacheEntries;
}

function writeCache(entries: CacheEntry[]) {
  cacheEntries = entries;
  const store = storage();
  if (!store) return;
  // A full or locked store never breaks the timeline; try fewer tracks, then
  // give up and keep the in-memory copy for this session.
  for (const list of [
    entries,
    entries.slice(0, Math.ceil(entries.length / 2)),
    [],
  ]) {
    try {
      store.setItem(
        WAVEFORM_CACHE,
        JSON.stringify({ version: 1, entries: list }),
      );
      cacheEntries = list;
      return;
    } catch {
      // try the next, smaller list
    }
  }
}

/** Packs normalized peaks into one base64 byte per bin (1/255 precision). */
function encodePeaks(peaks: readonly number[]): string {
  const bytes = new Uint8Array(peaks.length);
  for (let i = 0; i < peaks.length; i++) {
    const v = peaks[i];
    bytes[i] = Math.max(
      0,
      Math.min(255, Math.round((Number.isFinite(v) ? v : 0) * 255)),
    );
  }
  let text = "";
  for (let i = 0; i < bytes.length; i += 0x8000)
    text += String.fromCharCode(...bytes.subarray(i, i + 0x8000));
  return btoa(text);
}

function decodePeaks(encoded: string): number[] | null {
  try {
    const packed = atob(encoded);
    if (packed.length < MIN_PEAKS || packed.length > MAX_PEAKS) return null;
    const peaks = new Array<number>(packed.length);
    for (let i = 0; i < packed.length; i++)
      peaks[i] = packed.charCodeAt(i) / 255;
    return peaks;
  } catch {
    return null;
  }
}

/**
 * The track's peaks, from the in-memory decode or the saved copy. Works even
 * when the audio file itself is missing, so a reopened project still draws
 * the song's shape before the file is reimported to play it.
 */
export function waveformFor(
  fileName: string,
  durationSeconds: number,
): number[] | undefined {
  if (!Number.isFinite(durationSeconds) || durationSeconds < 0)
    return undefined;
  const key = waveformKey(fileName, durationSeconds),
    remembered = waveforms.get(key);
  if (remembered) return remembered;
  const entries = readCache(),
    encoded = entries.find(([k]) => k === key)?.[1];
  if (!encoded) return undefined;
  const peaks = decodePeaks(encoded);
  if (!peaks) {
    writeCache(entries.filter(([k]) => k !== key));
    return undefined;
  }
  waveforms.set(key, peaks);
  return peaks;
}

/** Keeps decoded peaks in memory and saves a compact copy across restarts. */
export function rememberWaveform(
  fileName: string,
  durationSeconds: number,
  peaks: readonly number[],
) {
  if (!peaks.length || !Number.isFinite(durationSeconds)) return;
  const key = waveformKey(fileName, durationSeconds),
    copy = Array.from(peaks);
  waveforms.set(key, copy);
  const entries = readCache().filter(([k]) => k !== key);
  entries.unshift([key, encodePeaks(copy)]);
  writeCache(entries.slice(0, MAX_CACHED_TRACKS));
}

/** Drops a track's peaks from memory and from the saved cache. */
export function forgetWaveform(fileName: string, durationSeconds: number) {
  if (!Number.isFinite(durationSeconds)) return;
  const key = waveformKey(fileName, durationSeconds);
  waveforms.delete(key);
  const entries = readCache(),
    kept = entries.filter(([k]) => k !== key);
  if (kept.length !== entries.length) writeCache(kept);
}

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
