import { test } from "node:test";
import assert from "node:assert/strict";
import {
  accentPresets,
  inkFor,
  normalizeHex,
  prefersDarkInk,
} from "../src/accent";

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
  assert.deepEqual(accentPresets, [
    "#D8FF3E",
    "#22D3EE",
    "#5A4DE0",
    "#FF3355",
    "#FF9F1C",
    "#3DDC84",
    "#FF5CC8",
    "#F5F5F7",
  ]);
  for (const h of accentPresets) assert.equal(normalizeHex(h), h);
});

test("ink clears 4.5:1 on midtones too", () => {
  assert.equal(inkFor("#D8FF3E"), "#111609");
  assert.equal(inkFor("#5A4DE0"), "#FFFFFF");
  assert.equal(inkFor("#7A7A7A"), "#000000");
  const lum = (h: string) => {
    const lin = (c: number) =>
      c <= 0.03928 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4;
    const v = parseInt(h.slice(1), 16);
    return (
      0.2126 * lin(((v >> 16) & 255) / 255) +
      0.7152 * lin(((v >> 8) & 255) / 255) +
      0.0722 * lin((v & 255) / 255)
    );
  };
  for (let v = 0; v <= 255; v += 3) {
    const h = "#" + v.toString(16).padStart(2, "0").repeat(3).toUpperCase();
    const a = lum(h),
      b = lum(inkFor(h));
    assert.ok((Math.max(a, b) + 0.05) / (Math.min(a, b) + 0.05) >= 4.5, h);
  }
});
