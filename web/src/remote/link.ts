// Renderer side of the desk half of the remote: the main process asks for a
// command to be applied and gets the resulting revision back. The socket the
// phone talks to lives in the main process, so the editor is not reachable
// from the network directly.
import { applyRemote, type RemoteCommand } from "./bridge";
import { remoteState } from "./state";
import type { Studio } from "../store";

type Bridge = {
  start(): Promise<unknown>;
  stop(): Promise<unknown>;
  pair(): Promise<unknown>;
  approve(id: string, label: string): Promise<boolean>;
  approveCode(code: string): Promise<boolean>;
  revoke(id: string): Promise<boolean>;
  push(state: unknown): void;
  summary(): Promise<unknown>;
  onApply(fn: (cmd: RemoteCommand) => number): () => void;
  onChange(fn: (summary: unknown) => void): () => void;
};

function bridge(): Bridge | null {
  return (window as unknown as { mapperRemote?: Bridge }).mapperRemote ?? null;
}

/**
 * Publishes the studio to the host: state on every change, and commands back
 * in. Returns a teardown for the effect that owns it.
 */
export function linkRemote(app: Studio): () => void {
  const api = bridge();
  if (!api) return () => {};
  const offApply = api.onApply((cmd) => applyRemote(app, cmd));
  let queued = 0;
  const flush = () => {
    queued = 0;
    api.push(remoteState(app));
  };
  // The host pushes to the phone at most every 80 ms, so batching here only
  // saves work; the phone still sees its own move as soon as it is applied.
  const offState = app.subscribe(() => {
    if (!queued) queued = window.setTimeout(flush, 40);
  });
  api.push(remoteState(app));
  return () => {
    clearTimeout(queued);
    offState();
    offApply();
  };
}

export { bridge };
