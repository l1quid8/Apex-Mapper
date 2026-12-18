const test = require("node:test");
const assert = require("node:assert/strict");
const fs = require("node:fs");
const os = require("node:os");
const path = require("node:path");
const { needsWebBuild } = require("../prepare-ui.cjs");

test("needsWebBuild detects missing, fresh and stale web bundles", (t) => {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), "apex-prepare-ui-"));
  t.after(() => fs.rmSync(dir, { recursive: true, force: true }));

  const srcDir = path.join(dir, "src");
  const nested = path.join(srcDir, "nested");
  const ignored = path.join(srcDir, "node_modules");
  const distFile = path.join(dir, "dist/index.html");
  fs.mkdirSync(nested, { recursive: true });
  fs.mkdirSync(ignored, { recursive: true });
  const sourceFile = path.join(nested, "AudioRow.tsx");
  fs.writeFileSync(sourceFile, "export const v = 1;\n");

  // Missing bundle must trigger a build.
  assert.equal(needsWebBuild(distFile, [srcDir]), true);

  // Bundle newer than every input does not need a rebuild.
  fs.mkdirSync(path.dirname(distFile), { recursive: true });
  fs.writeFileSync(distFile, "<html></html>");
  const t1 = new Date(Date.now() - 10_000);
  const t2 = new Date(Date.now() - 5_000);
  const t3 = new Date(Date.now() - 1_000);
  fs.utimesSync(sourceFile, t1, t1);
  fs.utimesSync(distFile, t2, t2);
  assert.equal(needsWebBuild(distFile, [srcDir]), false);

  // Changes inside ignored node_modules do not mark the bundle stale.
  const depFile = path.join(ignored, "dep.js");
  fs.writeFileSync(depFile, "");
  fs.utimesSync(depFile, t3, t3);
  assert.equal(needsWebBuild(distFile, [srcDir]), false);

  // Editing any tracked source file marks the bundle stale.
  fs.utimesSync(sourceFile, t3, t3);
  assert.equal(needsWebBuild(distFile, [srcDir]), true);
});
