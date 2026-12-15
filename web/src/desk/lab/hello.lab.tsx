// Smallest possible lab: proves the bench mounts and reaches the store.
import type { Studio } from "../../store";
export default function Hello({ app }: { app: Studio }) {
  return <p data-testid="lab-hello">Lab ready · {app.doc.name}</p>;
}
