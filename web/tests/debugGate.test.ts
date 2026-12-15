import test from "node:test";
import assert from "node:assert/strict";
import { debugControlsEnabled } from "../src/debugGate";

test("debug controls are gated off in production", () => {
  assert.equal(debugControlsEnabled({ DEV: false }), false);
  assert.equal(debugControlsEnabled({}), false);
  assert.equal(
    debugControlsEnabled({ DEV: false, VITE_APEX_DEBUG: "0" }),
    false,
  );
});

test("debug controls turn on in dev or with VITE_APEX_DEBUG=1", () => {
  assert.equal(debugControlsEnabled({ DEV: true }), true);
  assert.equal(
    debugControlsEnabled({ DEV: false, VITE_APEX_DEBUG: "1" }),
    true,
  );
});
