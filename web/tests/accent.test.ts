import { test } from "node:test";
import assert from "node:assert/strict";
import {
  accentOnLight,
  accentPresets,
  applyAccent,
  applyAppearance,
  inkFor,
  normalizeAppearance,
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

test("accentOnLight darkens until it clears 4.5:1 on a light panel", () => {
  const lin = (c: number) =>
    c <= 0.03928 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4;
  const lum = (h: string) => {
    const v = parseInt(h.slice(1), 16);
    return (
      0.2126 * lin(((v >> 16) & 255) / 255) +
      0.7152 * lin(((v >> 8) & 255) / 255) +
      0.0722 * lin((v & 255) / 255)
    );
  };
  const panel = lum("#E5E7EB");
  const ratio = (h: string) => {
    const a = lum(h),
      b = panel;
    return (Math.max(a, b) + 0.05) / (Math.min(a, b) + 0.05);
  };
  for (const h of accentPresets) {
    const out = accentOnLight(h);
    assert.match(out, /^#[0-9A-F]{6}$/);
    assert.ok(ratio(out) >= 4.5, h + " -> " + out);
  }
  assert.ok(ratio(accentOnLight("#7A7A7A")) >= 4.5);
  // Already-dark colours come through untouched.
  assert.equal(accentOnLight("#5A4DE0"), "#5A4DE0");
  assert.equal(accentOnLight("nope"), "nope");
});

test("appearance writes data-theme and System leaves it off", () => {
  const attrs = new Map<string, string>();
  const style = {
    setProperty: (k: string, v: string) => attrs.set(k, v),
    removeProperty: (k: string) => attrs.delete(k),
  };
  (globalThis as unknown as { document: unknown }).document = {
    documentElement: {
      style,
      setAttribute: (k: string, v: string) => attrs.set(k, v),
      removeAttribute: (k: string) => attrs.delete(k),
    },
  };

  applyAppearance("light");
  assert.equal(attrs.get("data-theme"), "light");
  applyAppearance("dark");
  assert.equal(attrs.get("data-theme"), "dark");
  applyAppearance("system");
  assert.equal(attrs.has("data-theme"), false);
  assert.equal(normalizeAppearance("rubbish"), "dark");
  applyAppearance("rubbish");
  assert.equal(attrs.get("data-theme"), "dark");

  applyAccent("#D8FF3E");
  assert.equal(attrs.get("--volt"), "#D8FF3E");
  assert.equal(attrs.get("--volt-ink"), "#111609");
  assert.ok(attrs.get("--volt-onlight"));
  applyAccent(null);
  assert.equal(attrs.has("--volt"), false);
  assert.equal(attrs.has("--volt-onlight"), false);

  delete (globalThis as unknown as { document?: unknown }).document;
});
