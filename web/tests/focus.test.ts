import { test } from "node:test";
import assert from "node:assert/strict";
import { focusView } from "../src/focusView";
import { preset } from "../src/document";
import { outline, project, fitted } from "../src/geometry";

const box = { x: 17, y: 56, w: 393, h: 336 },
  aspect = 16 / 9;
test("Focus fits visible surfaces inside the editor without changing the output", () => {
  const doc = preset();
  const original = structuredClone(doc);
  const surfaces = doc.mapping.warpViews;
  const fit = focusView(box, aspect, surfaces, true);
  const full = focusView(box, aspect, surfaces, false);
  assert.ok(fit.w > full.w * 2);
  assert.equal(fit.w / fit.h, aspect);
  for (const surface of surfaces)
    for (const p of outline(surface)) {
      const q = project(p, fit);
      assert.ok(q.x > box.x && q.x < box.x + box.w);
      assert.ok(q.y > box.y && q.y < box.y + box.h);
    }
  const r = fitted(box.w, box.h, aspect);
  assert.deepEqual(full, { ...r, x: r.x + box.x, y: r.y + box.y });
  assert.deepEqual(doc, original);
});
test("Empty, hidden and off-screen surfaces fall back to the full projector frame", () => {
  const surfaces = preset().mapping.warpViews;
  const full = focusView(box, aspect, surfaces, false);
  assert.deepEqual(focusView(box, aspect, [], true), full);
  for (const s of surfaces) s.isVisible = false;
  assert.deepEqual(focusView(box, aspect, surfaces, true), full);
  surfaces[0].isVisible = true;
  surfaces[0].points.forEach((p) => (p.x += 1));
  assert.deepEqual(focusView(box, aspect, surfaces, true), full);
});

test("Map can fit pins wider than the output without changing the Play camera", () => {
  const surfaces = preset(2).mapping.warpViews;
  const surface = surfaces[0];
  surface.cornerRadius = 0.18;
  surface.points[0].x = -0.7;
  surface.points[1].x = 1.5;
  const fit = focusView(box, aspect, surfaces, true, 1, "pins");
  const full = focusView(box, aspect, surfaces, false);
  assert.ok(fit.w < full.w);
  assert.deepEqual(focusView(box, aspect, surfaces, true), full);
  for (const p of surface.points) {
    const q = project(p, fit);
    assert.ok(q.x >= box.x - 1e-6 && q.x <= box.x + box.w + 1e-6);
    assert.ok(q.y >= box.y - 1e-6 && q.y <= box.y + box.h + 1e-6);
  }
});
