// Bench for the app dialogs: two hosts mounted at once (as Settings and Show
// are on the phone) must still show each request exactly once.
import { useEffect, useState } from "react";
import type { Studio } from "../../store";
import { ask, DialogHost, notice } from "../Dialog";

export default function DialogsLab({ app }: { app: Studio }) {
  const [hosts, setHosts] = useState(true),
    [result, setResult] = useState(""),
    [keys, setKeys] = useState(0);
  useEffect(() => {
    const count = () => setKeys((n) => n + 1);
    window.addEventListener("keydown", count);
    (window as unknown as { dialogLabHosts: typeof setHosts }).dialogLabHosts =
      setHosts;
    return () => window.removeEventListener("keydown", count);
  }, []);
  const remove = {
    title: "Clear saved media?",
    body: "Delete 3 saved files from this device? Projects keep their file names and will show as missing.",
    confirm: "Delete files",
    danger: true,
  };
  return (
    <section
      data-testid="lab-dialogs"
      style={{ padding: 16, display: "grid", gap: 8 }}
    >
      <label>
        <input
          type="checkbox"
          checked={hosts}
          onChange={(e) => setHosts(e.target.checked)}
        />{" "}
        Mount hosts
      </label>
      <div className="row">
        <button
          onClick={async () => {
            await notice(app, {
              title: "About scenes",
              body: "Scenes remember visual slots. Surfaces are shared across all scenes.",
            });
            setResult("notice closed");
          }}
        >
          Show notice
        </button>
        <button
          onClick={async () => setResult("delete " + (await ask(app, remove)))}
        >
          Ask to delete
        </button>
        <button
          onClick={async () =>
            setResult(
              "replace " +
                (await ask(app, {
                  title: "Replace this project with Starter Cube?",
                  body: "You can undo this.",
                  confirm: "Replace",
                })),
            )
          }
        >
          Ask to replace
        </button>
        <button
          onClick={async () => {
            const options = { body: "Queued request.", confirm: "Yes" };
            const first = ask(app, { ...options, title: "First?" });
            const second = ask(app, { ...options, title: "Second?" });
            setResult("first " + (await first) + " · second " + (await second));
          }}
        >
          Ask twice
        </button>
        <button
          onClick={async () =>
            setResult(
              "later " +
                (await ask(app, {
                  title: "Still there?",
                  body: "The host may go away while this is open.",
                  confirm: "Yes",
                })),
            )
          }
        >
          Ask later
        </button>
      </div>
      <output aria-label="Result">{result}</output>
      <output aria-label="Keys outside">{keys}</output>
      <output aria-label="Toast">{app.status}</output>
      {hosts && <DialogHost app={app} />}
      {hosts && <DialogHost app={app} />}
    </section>
  );
}
