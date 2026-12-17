const test = require("node:test");
const assert = require("node:assert/strict");
const { Sessions, Inbox, command } = require("../remote/protocol.cjs");

function clock() {
  let now = 1000;
  return { now: () => now, tick: (ms) => (now += ms) };
}

test("a code is short lived, single use and needs approval", () => {
  const time = clock(),
    sessions = new Sessions({ now: time.now, ttl: 1000 });
  const issued = sessions.pair();
  assert.match(issued.code, /^[a-z0-9]{3}-[a-z0-9]{3}$/);
  assert.notEqual(issued.token, issued.code);
  const waiting = sessions.redeem(issued.token);
  assert.equal(sessions.live(), false);
  assert.equal(sessions.redeem(issued.token), null, "a second redeem fails");
  assert.equal(sessions.get(waiting.id), null, "not connected before approval");
  assert.equal(sessions.approve(waiting.id, " Tyler's iPhone ").label, "Tyler's iPhone");
  assert.equal(sessions.list().length, 1);
});

test("expired codes are refused and a new code replaces the old one", () => {
  const time = clock(),
    sessions = new Sessions({ now: time.now, ttl: 500 });
  const first = sessions.pair();
  time.tick(600);
  assert.equal(sessions.redeem(first.token), null);
  const second = sessions.pair();
  assert.equal(sessions.redeem(first.token), null);
  assert.ok(sessions.redeem(second.token));
});

test("revoked devices are gone and the device list is capped", () => {
  const sessions = new Sessions({ limit: 2 });
  const devices = [];
  for (let i = 0; i < 3; i++) {
    const waiting = sessions.redeem(sessions.pair().token);
    devices.push(sessions.approve(waiting.id, "Phone " + i));
  }
  assert.equal(devices[2], null, "the third phone waits for a free slot");
  assert.equal(sessions.revoke(devices[0].id), true);
  assert.equal(sessions.get(devices[0].id), null);
  const waiting = sessions.redeem(sessions.pair().token);
  assert.ok(sessions.approve(waiting.id, "Phone 3"));
});

test("a gesture keeps the newest position and never applies twice", () => {
  const inbox = new Inbox();
  assert.equal(inbox.gesture("g1", 1, false), "accept");
  assert.equal(inbox.gesture("g1", 3, false), "accept");
  assert.equal(inbox.gesture("g1", 2, false), "stale", "out of order is dropped");
  assert.equal(inbox.gesture("g1", 4, true), "accept");
  assert.equal(inbox.gesture("g1", 5, true), "replay", "a replayed end is ignored");
  assert.equal(inbox.gesture("g2", 1, true), "accept", "the next gesture starts over");
});

test("actions are acknowledged once so a retry cannot fire twice", () => {
  const inbox = new Inbox();
  assert.equal(inbox.action("a1"), null);
  inbox.ack("a1", 7);
  assert.equal(inbox.action("a1"), 7);
  for (let i = 0; i < 300; i++) inbox.ack("x" + i, i);
  assert.equal(inbox.acked.size, 256);
});

test("messages are checked before they reach the store", () => {
  assert.deepEqual(command('{"t":"hello","token":"abc"}'), { t: "hello", token: "abc" });
  assert.equal(command("nope"), null);
  assert.equal(command('{"t":"action","aid":"a","kind":"undo"}').kind, "undo");
  const corner = command({
    t: "gesture",
    gid: "g",
    seq: 1,
    kind: "corner",
    warpID: "w",
    index: 2,
    x: 0.5,
    y: 1.4,
    ending: true,
  });
  assert.equal(corner.ending, true);
  assert.equal(corner.index, 2);
  assert.equal(
    command({ t: "gesture", gid: "g", seq: 1, kind: "corner", warpID: "w", index: 9, x: 0, y: 0 }),
    null,
  );
  assert.equal(command({ t: "gesture", gid: "g", seq: 1.5, kind: "nudge", warpID: "w", index: 0, dx: 1, dy: 1 }), null);
  assert.equal(command({ t: "action", aid: "a", kind: "slot-opacity", index: 0, value: 2 }), null);
  assert.equal(command({ t: "action", aid: "a", kind: "transport", how: "rewind" }), null);
  assert.equal(command({ t: "action", aid: "a", kind: "recall-scene", id: "" }), null);
  assert.equal(command("x".repeat(5000)), null);
});

test("one phone drives, the rest watch, and the desk decides a transfer", () => {
  const sessions = new Sessions();
  const first = sessions.approve(sessions.redeem(sessions.pair().token).id, "First");
  const second = sessions.approve(sessions.redeem(sessions.pair().token).id, "Second");
  assert.equal(sessions.controls(first.id), true, "the first phone to pair drives");
  assert.equal(sessions.controls(second.id), false, "a second phone only watches");
  assert.equal(sessions.claim(second.id), true);
  assert.equal(sessions.summary().claiming, second.id, "the desk sees who is asking");
  assert.equal(sessions.claim("nobody"), false);
  assert.equal(sessions.transfer(second.id), true);
  assert.equal(sessions.controls(second.id), true);
  assert.equal(sessions.controls(first.id), false);
  assert.equal(sessions.summary().claiming, null, "a transfer clears the request");
  assert.equal(sessions.denyClaim(), false, "nothing left to deny");
});

test("a denied request leaves the driver alone", () => {
  const sessions = new Sessions();
  const first = sessions.approve(sessions.redeem(sessions.pair().token).id, "First");
  const second = sessions.approve(sessions.redeem(sessions.pair().token).id, "Second");
  sessions.claim(second.id);
  assert.equal(sessions.denyClaim(), true);
  assert.equal(sessions.controls(first.id), true);
  assert.equal(sessions.controls(second.id), false);
});

test("revoking the driver hands control back to the desk, not to a watcher", () => {
  const sessions = new Sessions();
  const first = sessions.approve(sessions.redeem(sessions.pair().token).id, "First");
  sessions.approve(sessions.redeem(sessions.pair().token).id, "Second");
  sessions.claim(first.id);
  assert.equal(sessions.revoke(first.id), true);
  assert.equal(sessions.controller, null);
  assert.equal(sessions.summary().claiming, null, "a revoked asker stops asking");
});
