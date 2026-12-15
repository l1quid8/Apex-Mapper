// Development-only bench for desktop workspace modules. Open
// /?desktop&lab=<name> to mount web/src/desk/lab/<name>.lab.tsx on its own,
// so a module can be built and browser-tested before it is wired into the
// workspace. Nothing here reaches a production build.
import { useReducer, type ComponentType } from "react";
import type { Studio } from "../store";
import "../desktop.css";

type LabModule = { default: ComponentType<{ app: Studio }> };
const labs: Record<string, LabModule> = import.meta.env.DEV
  ? import.meta.glob<LabModule>("./lab/*.lab.tsx", { eager: true })
  : {};

export function Lab({ app, name }: { app: Studio; name: string }) {
  const [, bump] = useReducer((n: number) => n + 1, 0);
  app.refresh = bump;
  (window as unknown as { labApp: Studio }).labApp = app;
  const Bench = labs["./lab/" + name + ".lab.tsx"]?.default;
  return (
    <main className="dtRoot dtLab" data-lab={name}>
      {Bench ? <Bench app={app} /> : <p role="alert">No lab named {name}</p>}
    </main>
  );
}
