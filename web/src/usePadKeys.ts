import { useEffect, useRef } from "react";
import type { Props } from "./controls";

export function usePadKeys(app: Props["app"]) {
  const keyTimer = useRef<number | undefined>(undefined);
  const finishKeys = () => {
    if (keyTimer.current === undefined) return;
    clearTimeout(keyTimer.current);
    keyTimer.current = undefined;
    app.end();
  };
  useEffect(() => {
    // Close a keyboard burst before another control starts its pointer group.
    window.addEventListener("pointerdown", finishKeys, true);
    return () => {
      window.removeEventListener("pointerdown", finishKeys, true);
      finishKeys();
    };
  }, [app]);
  function beginKeys() {
    app.begin();
    clearTimeout(keyTimer.current);
    keyTimer.current = window.setTimeout(finishKeys, 500);
  }
  return { beginKeys, finishKeys };
}
