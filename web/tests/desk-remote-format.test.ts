import test from "node:test";
import assert from "node:assert/strict";
import {
  addressLabel,
  cleanCode,
  countdown,
  deviceWord,
  errorWord,
  quality,
  secondsLeft,
  shortFingerprint,
} from "../src/desk/panels/remoteFormat";

const now = 1_700_000_000_000;

test("secondsLeft counts down and stops at zero", () => {
  assert.equal(secondsLeft(now + 120_000, now), 120);
  assert.equal(secondsLeft(now + 1_500, now), 2);
  assert.equal(secondsLeft(now, now), 0);
  assert.equal(secondsLeft(now - 5_000, now), 0);
  assert.equal(secondsLeft(Number.NaN, now), 0);
});

test("countdown reads m:ss and says Expired at zero", () => {
  assert.equal(countdown(now + 125_000, now), "2:05");
  assert.equal(countdown(now + 9_000, now), "0:09");
  assert.equal(countdown(now, now), "Expired");
});

test("cleanCode keeps at most six digits", () => {
  assert.equal(cleanCode("12 34-5678"), "123456");
  assert.equal(cleanCode("abc"), "");
  assert.equal(cleanCode("987654"), "987654");
});

test("shortFingerprint shows the ends of a long hex string", () => {
  const hex = "0123456789abcdef0123456789abcdef";
  assert.equal(shortFingerprint(hex), "0123 cdef");
  assert.equal(shortFingerprint(hex.toUpperCase()), "0123 cdef");
  assert.equal(shortFingerprint("abc"), "abc");
  assert.equal(shortFingerprint("  "), "No fingerprint");
});

test("addressLabel falls back when the server has no address yet", () => {
  assert.equal(addressLabel("192.168.1.20:47800"), "192.168.1.20:47800");
  assert.equal(addressLabel("  "), "No address");
});

test("quality rounds a ping and rejects nonsense", () => {
  assert.equal(quality(24.4), "24 ms");
  assert.equal(quality(0), "0 ms");
  assert.equal(quality(undefined), "—");
  assert.equal(quality(-1), "—");
  assert.equal(quality(Number.POSITIVE_INFINITY), "—");
});

test("deviceWord names the role, offline first", () => {
  assert.equal(deviceWord({ online: false, controlling: true }), "Offline");
  assert.equal(deviceWord({ online: true, controlling: true }), "Controlling");
  assert.equal(deviceWord({ online: true, controlling: false }), "View only");
});

test("errorWord explains every bridge error and passes others through", () => {
  assert.match(errorWord("expired"), /expired/);
  assert.match(errorWord("busy"), /control/);
  assert.equal(errorWord("socket closed"), "socket closed");
  assert.equal(errorWord(undefined), "");
});
