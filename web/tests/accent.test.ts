import { test } from "node:test";
import assert from "node:assert/strict";
import { accentPresets, normalizeHex, prefersDarkInk } from "../src/accent";

test("normalizeHex accepts six hex digits only", () => {
  assert.equal(normalizeHex("d8ff3e"), "#D8FF3E");
  assert.equal(normalizeHex(" #22d3ee "), "#22D3EE");
  assert.equal(normalizeHex("#12345"), null);
  assert.equal(normalizeHex(42), null);
});

test("ink follows contrast like iOS", () => {
  assert.equal(prefersDarkInk("#D8FF3E"), true);
  assert.equal(prefersDarkInk("#F5F5F7"), true);
  assert.equal(prefersDarkInk("#5A4DE0"), false);
  assert.equal(prefersDarkInk("#000080"), false);
});

test("presets match iOS and are valid", () => {
  assert.deepEqual(accentPresets, ["#D8FF3E", "#22D3EE", "#5A4DE0", "#FF3355", "#FF9F1C", "#3DDC84", "#FF5CC8", "#F5F5F7"]);
  for (const h of accentPresets) assert.equal(normalizeHex(h), h);
});
