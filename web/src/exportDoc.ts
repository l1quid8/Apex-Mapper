export type SaveResult = { status: "saved" | "cancelled"; name?: string };
export type SaveFile = (name: string, text: string) => Promise<SaveResult>;

function anchorDownload(name: string, text: string) {
  const a = document.createElement("a");
  const url = URL.createObjectURL(
    new Blob([text], { type: "application/json" }),
  );
  a.href = url;
  a.download = name;
  a.click();
  setTimeout(() => URL.revokeObjectURL(url), 1000);
}

/** Export through the native save dialog when `save` exists (desktop),
 * otherwise a browser download whose completion we cannot observe. */
export async function exportDoc(
  name: string,
  text: string,
  toast: (message: string) => void,
  save?: SaveFile,
  fallback: (name: string, text: string) => void = anchorDownload,
) {
  if (!save) {
    fallback(name, text);
    toast("Download started · " + name);
    return;
  }
  try {
    const result = await save(name, text);
    toast(
      result.status === "saved"
        ? "Exported " + (result.name || name)
        : "Export cancelled",
    );
  } catch (error) {
    toast("Export failed · " + ((error as Error)?.message || "unknown error"));
  }
}
