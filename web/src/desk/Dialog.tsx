// Non-blocking replacements for alert() and confirm(). A native window
// dialog stops the projector loop and does not exist in Electron, so requests
// queue here and the first mounted <DialogHost> shows them one at a time in a
// modal <dialog>. With no host mounted a request becomes a toast and an ask
// resolves false, so nothing destructive happens unconfirmed.
import {
  useEffect,
  useId,
  useRef,
  type KeyboardEvent,
  type MouseEvent,
  type SyntheticEvent,
} from "react";
import type { Studio } from "../store";
import "./dialog.css";

export type NoticeOptions = { title: string; body: string };
export type AskOptions = NoticeOptions & {
  /** Label of the button that says yes, for example "Delete files". */
  confirm: string;
  /** Destructive: the confirm button is red and Cancel takes first focus. */
  danger?: boolean;
};
type Request = AskOptions & {
  kind: "notice" | "ask";
  app: Studio;
  settle: (ok: boolean) => void;
};

const queue: Request[] = [];
/** Mounted hosts in mount order; only the first one renders. */
const hosts: object[] = [];

function request(
  app: Studio,
  kind: Request["kind"],
  options: AskOptions,
): Promise<boolean> {
  if (!hosts.length) {
    app.toast(options.title + " · " + options.body);
    return Promise.resolve(false);
  }
  return new Promise((resolve) => {
    const entry: Request = {
      ...options,
      kind,
      app,
      settle: (ok) => {
        const i = queue.indexOf(entry);
        if (i < 0) return;
        queue.splice(i, 1);
        resolve(ok);
        app.refresh();
      },
    };
    queue.push(entry);
    app.refresh();
  });
}

/** Tell the person something; resolves when they dismiss it. */
export function notice(app: Studio, options: NoticeOptions): Promise<void> {
  return request(app, "notice", { ...options, confirm: "OK" }).then(() => {});
}

/** Ask before acting; resolves true only when the confirm button is chosen. */
export function ask(app: Studio, options: AskOptions): Promise<boolean> {
  return request(app, "ask", options);
}

export function DialogHost({ app }: { app: Studio }) {
  const token = useRef({}),
    box = useRef<HTMLDialogElement>(null),
    yes = useRef<HTMLButtonElement>(null),
    no = useRef<HTMLButtonElement>(null),
    id = useId();
  useEffect(() => {
    const me = token.current;
    hosts.push(me);
    if (queue.length) app.refresh();
    return () => {
      hosts.splice(hosts.indexOf(me), 1);
      if (hosts.length) {
        if (queue.length) app.refresh();
        return;
      }
      // Wait a tick: a host that remounts straight away keeps the queue.
      setTimeout(() => {
        if (!hosts.length) for (const r of [...queue]) r.settle(false);
      });
    };
  }, [app]);
  const current = hosts[0] === token.current ? queue[0] : undefined;
  const open = !!current;
  useEffect(() => {
    if (!open) return;
    const prior = document.activeElement as HTMLElement | null;
    return () => {
      if (prior?.isConnected && prior !== document.body) prior.focus();
    };
  }, [open]);
  useEffect(() => {
    const dialog = box.current;
    if (!dialog || !current) return;
    if (!dialog.open) dialog.showModal();
    (current.kind === "ask" && current.danger ? no : yes).current?.focus();
  }, [current]);
  if (!current) return null;
  const cancel = (e: SyntheticEvent) => {
    e.preventDefault();
    current.settle(false);
  };
  const keep = (e: KeyboardEvent) => {
    // App shortcuts (Escape closes panels, Space plays) must not see these.
    e.stopPropagation();
    if (e.key !== "Tab") return;
    const list = box.current!.querySelectorAll<HTMLElement>("button");
    const first = list[0],
      last = list[list.length - 1];
    if (e.shiftKey && document.activeElement === first) {
      e.preventDefault();
      last.focus();
    } else if (!e.shiftKey && document.activeElement === last) {
      e.preventDefault();
      first.focus();
    }
  };
  return (
    <dialog
      ref={box}
      className="dkDialog"
      role="alertdialog"
      aria-labelledby={id + "title"}
      aria-describedby={id + "body"}
      onCancel={cancel}
      // Closed by the browser without a cancel event (repeated Escape).
      onClose={() => current.settle(false)}
      onClick={(e: MouseEvent) => e.target === e.currentTarget && cancel(e)}
      onKeyDown={keep}
    >
      <div className="dkDialogBody">
        <h2 id={id + "title"}>{current.title}</h2>
        <p id={id + "body"}>{current.body}</p>
        <footer>
          {current.kind === "ask" && (
            <button ref={no} onClick={() => current.settle(false)}>
              Cancel
            </button>
          )}
          <button
            ref={yes}
            className={current.danger ? "danger" : "on"}
            onClick={() => current.settle(true)}
          >
            {current.confirm}
          </button>
        </footer>
      </div>
    </dialog>
  );
}
