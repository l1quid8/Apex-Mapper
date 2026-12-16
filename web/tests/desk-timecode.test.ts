import { test } from "node:test";
import assert from "node:assert/strict";
import { formatTicks, parseDuration } from "../src/desk/timecode";
import { TICKS } from "../src/desk/contracts";

test("formatTicks shows minutes, seconds and hundredths", () => {
  assert.equal(formatTicks(0), "0:00.00");
  assert.equal(formatTicks(3 * TICKS), "0:03.00");
  assert.equal(formatTicks(62.5 * TICKS), "1:02.50");
  assert.equal(formatTicks(59.99 * TICKS), "0:59.99");
  assert.equal(formatTicks(61 * 60 * TICKS), "61:00.00");
  // A tick short of a second never rounds up to "60".
  assert.equal(formatTicks(60 * TICKS - 1), "0:59.99");
  assert.equal(formatTicks(-5), "0:00.00");
  assert.equal(formatTicks(Number.NaN), "0:00.00");
});

test("parseDuration reads seconds, minutes and frames as ticks", () => {
  assert.equal(parseDuration("3"), 3 * TICKS);
  assert.equal(parseDuration("3.5"), 3.5 * TICKS);
  assert.equal(parseDuration("3s"), 3 * TICKS);
  assert.equal(parseDuration(" 3.5 s "), 3.5 * TICKS);
  assert.equal(parseDuration("1:02"), 62 * TICKS);
  assert.equal(parseDuration("1:02.5"), 62.5 * TICKS);
  assert.equal(parseDuration("90f"), 3 * TICKS);
  assert.equal(parseDuration("1f"), TICKS / 30);
  assert.equal(parseDuration(".5"), 0.5 * TICKS);
  assert.equal(parseDuration("0:00.01"), 6);
});

test("parseDuration rejects junk, negatives and zero", () => {
  for (const text of [
    "",
    " ",
    "abc",
    "3x",
    "-3",
    "-1:00",
    "0",
    "0s",
    "0:00",
    "0f",
    "1:60",
    "1:2:3",
    "1.5f",
    "3..5",
    "Infinity",
    "1e3",
    "0.0001",
  ])
    assert.equal(parseDuration(text), null, JSON.stringify(text));
});
