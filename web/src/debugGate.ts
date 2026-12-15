// Developer controls (pretend unlock, meter reset, ...) are for dev and test
// builds only. Production builds leave VITE_APEX_DEBUG unset, so they are off.
// Pure so node tests can import it (import.meta.env only exists under Vite).
export function debugControlsEnabled(env: {
  DEV?: boolean;
  VITE_APEX_DEBUG?: string;
}): boolean {
  return env.DEV === true || env.VITE_APEX_DEBUG === "1";
}
