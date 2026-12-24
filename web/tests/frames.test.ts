import assert from "node:assert/strict";
import test from "node:test";
import { nextFrame, setOutputWindow } from "../src/frames";

function clock(timeOrigin: number) {
  const queue = new Map<number, (now: number) => void>();
  let id = 0;
  return {
    closed: false,
    performance: { timeOrigin },
    requestAnimationFrame(fn: (now: number) => void) {
      queue.set(++id, fn);
      return id;
    },
    cancelAnimationFrame: (key: number) => void queue.delete(key),
    fire(now: number) {
      const due = [...queue.values()];
      queue.clear();
      for (const fn of due) fn(now);
    },
    waiting: () => queue.size,
  };
}

function setup() {
  const editor = clock(performance.timeOrigin),
    output = clock(performance.timeOrigin + 5000);
  Object.assign(globalThis, {
    requestAnimationFrame: editor.requestAnimationFrame,
    cancelAnimationFrame: editor.cancelAnimationFrame,
  });
  setOutputWindow(output as unknown as Window);
  return { editor, output };
}

test("a live output drives frames while the editor is throttled", () => {
  const { editor, output } = setup();
  const seen: number[] = [];
  const loop = (now: number) => {
    seen.push(now);
    nextFrame(loop);
  };
  nextFrame(loop);
  output.fire(10);
  output.fire(26);
  assert.deepEqual(seen, [5010, 5026]);
  assert.equal(editor.waiting(), 1);
});

test("each frame runs once, whichever window is first", () => {
  const { editor, output } = setup();
  let runs = 0;
  nextFrame(() => runs++);
  editor.fire(16);
  output.fire(16);
  assert.equal(runs, 1);
});

test("the editor carries on when the output closes mid-frame", () => {
  const { editor, output } = setup();
  let runs = 0;
  nextFrame(() => runs++);
  output.closed = true;
  editor.fire(16);
  nextFrame(() => runs++);
  assert.equal(output.waiting(), 0);
  editor.fire(32);
  assert.equal(runs, 2);
});

test("cancel clears both windows", () => {
  const { editor, output } = setup();
  nextFrame(() => assert.fail("cancelled frame ran"))();
  assert.equal(editor.waiting() + output.waiting(), 0);
});
