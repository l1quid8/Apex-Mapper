// Static env reads so Vite folds this to `false` in production and the
// gated components are dropped from the bundle. See debugGate.ts.
export const DEBUG_CONTROLS: boolean =
  import.meta.env.DEV || import.meta.env.VITE_APEX_DEBUG === "1";
