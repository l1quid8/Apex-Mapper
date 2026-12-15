import { debugControlsEnabled } from "./debugGate";

export const DEBUG_CONTROLS = debugControlsEnabled({
  DEV: import.meta.env.DEV,
  VITE_APEX_DEBUG: import.meta.env.VITE_APEX_DEBUG,
});
