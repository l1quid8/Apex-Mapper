// Desktop-only media persistence.
//
// The browser build keeps imported videos and photos in memory for the session
// only. The desktop shell loads the same build with `?desktop`, which turns on
// an IndexedDB library so a reopened project still finds its files.
const DB_NAME = "apex-mapper-desktop";
const DB_VERSION = 1;
const STORE = "media";
/** Larger than any sane projection asset; keeps a stray drop out of the quota. */
export const MAX_FILE_BYTES = 2 * 1024 * 1024 * 1024;

export type MediaKind = "video" | "image";

export type MediaEntry = {
  /** File name, also the key the renderer looks media up by. */
  name: string;
  kind: MediaKind;
  type: string;
  size: number;
  /** Last save, ISO string, used to sort newest first. */
  savedAt: string;
  blob: Blob;
};

/** A stored row without its bytes; what the UI keeps in memory. */
export type MediaRecord = Omit<MediaEntry, "blob">;

/** Everything the store needs from a storage engine; swapped for a Map in tests. */
export interface MediaBackend {
  put(entry: MediaEntry): Promise<void>;
  all(): Promise<MediaEntry[]>;
  get(name: string): Promise<MediaEntry | undefined>;
  remove(name: string): Promise<void>;
  clear(): Promise<void>;
}

/** True when the page was opened by the desktop shell. */
export function desktopRequested(search: string): boolean {
  if (!search) return false;
  const flag = new URLSearchParams(search).get("desktop");
  if (flag === null) return false;
  return flag !== "0" && flag !== "false";
}

export function kindOf(blob: Blob, name: string): MediaKind {
  const ext = name.match(/\.([^.]+)$/)?.[1] ?? "";
  if (blob.type.startsWith("image/")) return "image";
  if (blob.type.startsWith("video/")) return "video";
  return /^(png|jpe?g|gif|webp|avif|heic|bmp)$/i.test(ext) ? "image" : "video";
}

/**
 * Normalizes one stored record. Returns null for anything the app could not
 * safely load, so a corrupt row never reaches the renderer.
 */
export function validateEntry(raw: unknown): MediaEntry | null {
  if (!raw || typeof raw !== "object") return null;
  const r = raw as Partial<MediaEntry>;
  if (typeof r.name !== "string") return null;
  const name = r.name.trim();
  if (!name || name.length > 255) return null;
  const blob = r.blob as Blob | undefined;
  if (!blob || typeof blob !== "object") return null;
  if (typeof blob.size !== "number" || !Number.isFinite(blob.size)) return null;
  if (blob.size < 0 || blob.size > MAX_FILE_BYTES) return null;
  if (typeof blob.slice !== "function") return null;
  const kind: MediaKind =
    r.kind === "image" || r.kind === "video" ? r.kind : kindOf(blob, name);
  const type = typeof r.type === "string" ? r.type : blob.type || "";
  const savedAt =
    typeof r.savedAt === "string" && !Number.isNaN(Date.parse(r.savedAt))
      ? r.savedAt
      : new Date(0).toISOString();
  return { name, kind, type, size: blob.size, savedAt, blob };
}

export function formatBytes(bytes: number): string {
  if (!Number.isFinite(bytes) || bytes < 0) return "—";
  if (bytes < 1024) return bytes + " B";
  const units = ["KB", "MB", "GB", "TB"];
  let value = bytes / 1024,
    i = 0;
  while (value >= 1024 && i < units.length - 1) {
    value /= 1024;
    i++;
  }
  return (value >= 10 ? Math.round(value) : value.toFixed(1)) + " " + units[i];
}

/** Short, human message for the failures a browser actually throws here. */
export function describeError(error: unknown): string {
  const e = error as { name?: string; message?: string } | null;
  const name = e?.name ?? "";
  if (name === "QuotaExceededError" || name === "NS_ERROR_DOM_QUOTA_REACHED")
    return "Not enough disk space for this file";
  if (name === "SecurityError" || name === "NotAllowedError")
    return "Storage is blocked for this window";
  if (name === "InvalidStateError" || name === "VersionError")
    return "Media library could not be opened";
  if (name === "AbortError") return "Saving was interrupted";
  const message = e?.message?.trim();
  return message ? message : "Media storage failed";
}

/** IndexedDB-backed engine. Opened lazily, closed on failure so it can retry. */
export function indexedDbBackend(): MediaBackend {
  let open: Promise<IDBDatabase> | null = null;
  const db = () => {
    open ??= new Promise<IDBDatabase>((resolve, reject) => {
      const request = indexedDB.open(DB_NAME, DB_VERSION);
      request.onupgradeneeded = () => {
        const handle = request.result;
        if (!handle.objectStoreNames.contains(STORE))
          handle.createObjectStore(STORE, { keyPath: "name" });
      };
      request.onsuccess = () => {
        const handle = request.result;
        // A closed handle can never be used again, so drop the cached promise
        // and let the next call open a fresh one instead of failing forever.
        const drop = () => {
          if (open) open = null;
        };
        handle.onversionchange = () => {
          handle.close();
          drop();
        };
        handle.onclose = drop;
        resolve(handle);
      };
      request.onerror = () => reject(request.error);
      request.onblocked = () => reject(new Error("Media library is in use"));
    }).catch((error) => {
      open = null;
      throw error;
    });
    return open;
  };
  const run = async <T>(
    mode: IDBTransactionMode,
    action: (store: IDBObjectStore) => IDBRequest<T>,
  ) =>
    new Promise<T>((resolve, reject) => {
      void db().then((handle) => {
        let transaction: IDBTransaction;
        try {
          transaction = handle.transaction(STORE, mode);
        } catch (error) {
          open = null;
          reject(error);
          return;
        }
        const request = action(transaction.objectStore(STORE));
        transaction.onabort = () => reject(transaction.error ?? request.error);
        transaction.onerror = () => reject(transaction.error ?? request.error);
        transaction.oncomplete = () => resolve(request.result);
      }, reject);
    });
  return {
    put: async (entry) => {
      await run("readwrite", (store) => store.put(entry));
    },
    all: () => run("readonly", (store) => store.getAll()),
    get: (name) => run("readonly", (store) => store.get(name)),
    remove: async (name) => {
      await run("readwrite", (store) => store.delete(name));
    },
    clear: async () => {
      await run("readwrite", (store) => store.clear());
    },
  };
}

/** In-memory engine with the same contract; used by tests and as a fallback. */
export function memoryBackend(): MediaBackend {
  const rows = new Map<string, MediaEntry>();
  return {
    put: async (entry) => {
      rows.set(entry.name, entry);
    },
    all: async () => [...rows.values()],
    get: async (name) => rows.get(name),
    remove: async (name) => {
      rows.delete(name);
    },
    clear: async () => {
      rows.clear();
    },
  };
}

export type MediaStore = ReturnType<typeof createMediaStore>;

/** Thin, validated wrapper so the UI never talks to IndexedDB directly. */
export function createMediaStore(backend: MediaBackend) {
  const save = async (name: string, blob: Blob, kind?: MediaKind) => {
    const entry = validateEntry({
      name,
      blob,
      kind: kind ?? kindOf(blob, name),
      type: blob.type,
      savedAt: new Date().toISOString(),
    });
    if (!entry)
      throw new Error(
        blob.size > MAX_FILE_BYTES
          ? "File is too large to keep (" +
              formatBytes(MAX_FILE_BYTES) +
              " limit)"
          : "This file cannot be saved",
      );
    await backend.put(entry);
    return entry;
  };
  const list = async () =>
    (await backend.all())
      .map(validateEntry)
      .filter((e): e is MediaEntry => !!e)
      .sort(
        (a, b) =>
          b.savedAt.localeCompare(a.savedAt) || a.name.localeCompare(b.name),
      );
  return {
    save,
    list,
    async load(name: string) {
      const raw = await backend.get(name);
      return raw === undefined ? undefined : (validateEntry(raw) ?? undefined);
    },
    remove: (name: string) => backend.remove(name),
    clear: () => backend.clear(),
  };
}
