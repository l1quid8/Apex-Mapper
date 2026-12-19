import test from "node:test";
import assert from "node:assert/strict";
import {
  dockIds,
  dockLimits,
  LAYOUT_KEY,
  minPreview,
  panelIds,
  presetNames,
  type DockId,
  type Layout,
  type LayoutStore,
  type PanelId,
} from "../src/desk/contracts";
import {
  fit,
  initialStore,
  isModified,
  load,
  parse,
  presets,
  reduce,
  save,
} from "../src/desk/layout";

const deepFreeze = <T>(value: T): T => {
  if (value && typeof value === "object") {
    for (const child of Object.values(value)) deepFreeze(child);
    Object.freeze(value);
  }
  return value;
};

const fresh = () => deepFreeze(initialStore());

/** Every panel appears exactly once, each in a dock it is allowed in, and
 * every dock's `active` is one of its tabs (or null when empty). */
const assertWellFormed = (layout: Layout) => {
  const seen: PanelId[] = [];
  for (const dock of dockIds) {
    const state = layout.docks[dock];
    const { min, max } = dockLimits[dock];
    assert.ok(state.size >= min && state.size <= max, `${dock} size`);
    for (const panel of state.tabs) {
      assert.ok(panelIds.includes(panel), `${panel} known`);
      seen.push(panel);
    }
    if (state.tabs.length === 0) assert.equal(state.active, null);
    else assert.ok(state.active && state.tabs.includes(state.active));
  }
  assert.deepEqual([...seen].sort(), [...panelIds].sort());
  assert.ok(layout.docks.bottom.tabs.includes("timeline"));
};

/* ── Presets ─────────────────────────────────────────────────────────── */

test("presets: one per preset name, all well formed", () => {
  assert.deepEqual(Object.keys(presets).sort(), [...presetNames].sort());
  for (const name of presetNames) {
    assert.equal(presets[name].name, name);
    assertWellFormed(presets[name]);
  }
});

test("presets: Standard", () => {
  const { docks } = presets.Standard;
  assert.deepEqual(docks.left.tabs, ["media", "surfaces", "scenes"]);
  assert.equal(docks.left.active, "media");
  assert.deepEqual(docks.right.tabs, ["mixer", "tune", "crop", "fx"]);
  assert.equal(docks.right.active, "mixer");
  assert.deepEqual(docks.bottom.tabs, ["timeline"]);
  assert.equal(docks.bottom.active, "timeline");
  for (const dock of dockIds) {
    assert.equal(docks[dock].size, dockLimits[dock].initial);
    assert.equal(docks[dock].collapsed, false);
  }
});

test("presets: Edit is Standard with a tall bottom and collapsed left", () => {
  const { docks } = presets.Edit;
  assert.equal(docks.bottom.size, 420);
  assert.equal(docks.left.collapsed, true);
  assert.equal(docks.right.collapsed, false);
  assert.equal(docks.bottom.collapsed, false);
  for (const dock of dockIds) {
    assert.deepEqual(docks[dock].tabs, presets.Standard.docks[dock].tabs);
    assert.equal(docks[dock].active, presets.Standard.docks[dock].active);
  }
  assert.equal(docks.left.size, dockLimits.left.initial);
});

test("presets: Perform collapses both sides with a short bottom", () => {
  const { docks } = presets.Perform;
  assert.equal(docks.left.collapsed, true);
  assert.equal(docks.right.collapsed, true);
  assert.equal(docks.bottom.collapsed, false);
  assert.equal(docks.bottom.size, 160);
});

test("presets: Mapping", () => {
  const { docks } = presets.Mapping;
  assert.deepEqual(docks.left.tabs, ["surfaces", "media"]);
  assert.equal(docks.left.active, "surfaces");
  assert.deepEqual(docks.right.tabs, ["mixer", "tune", "crop", "fx", "scenes"]);
  assert.equal(docks.right.active, "mixer");
  assert.deepEqual(docks.bottom.tabs, ["timeline"]);
  assert.equal(docks.bottom.collapsed, true);
  assert.equal(docks.left.collapsed, false);
  assert.equal(docks.right.collapsed, false);
});

test("initialStore is Standard with nothing saved and is a fresh copy", () => {
  const store = initialStore();
  assert.equal(store.version, 1);
  assert.deepEqual(store.current, presets.Standard);
  assert.deepEqual(store.saved, []);
  store.current.docks.left.tabs.push("timeline");
  assert.deepEqual(initialStore().current, presets.Standard);
  assert.equal(presets.Standard.docks.left.tabs.length, 3);
});

/* ── resize / collapse ───────────────────────────────────────────────── */

test("resize sets and clamps to dockLimits", () => {
  const store = fresh();
  assert.equal(
    reduce(store, { type: "resize", dock: "left", size: 300 }).current.docks
      .left.size,
    300,
  );
  for (const dock of dockIds) {
    const { min, max } = dockLimits[dock];
    const big = reduce(store, { type: "resize", dock, size: 99999 });
    assert.equal(big.current.docks[dock].size, max);
    const small = reduce(store, { type: "resize", dock, size: -5 });
    assert.equal(small.current.docks[dock].size, min);
  }
  const nan = reduce(store, { type: "resize", dock: "left", size: NaN });
  assert.equal(nan, store);
});

test("resize returns the same object when the clamped size is unchanged", () => {
  const store = fresh();
  const same = reduce(store, {
    type: "resize",
    dock: "left",
    size: dockLimits.left.initial,
  });
  assert.equal(same, store);
  const atMax = reduce(store, { type: "resize", dock: "right", size: 9999 });
  assert.equal(
    reduce(atMax, { type: "resize", dock: "right", size: 10000 }),
    atMax,
  );
});

test("resize leaves other docks and the input untouched", () => {
  const store = fresh();
  const next = reduce(store, { type: "resize", dock: "bottom", size: 400 });
  assert.notEqual(next, store);
  assert.equal(next.current.docks.left, store.current.docks.left);
  assert.equal(store.current.docks.bottom.size, dockLimits.bottom.initial);
});

test("collapse toggles and is a no-op when already in that state", () => {
  const store = fresh();
  const closed = reduce(store, {
    type: "collapse",
    dock: "left",
    collapsed: true,
  });
  assert.equal(closed.current.docks.left.collapsed, true);
  assert.equal(
    reduce(closed, { type: "collapse", dock: "left", collapsed: true }),
    closed,
  );
  const open = reduce(closed, {
    type: "collapse",
    dock: "left",
    collapsed: false,
  });
  assert.equal(open.current.docks.left.collapsed, false);
});

/* ── activate ────────────────────────────────────────────────────────── */

test("activate switches the active tab of an open dock", () => {
  const next = reduce(fresh(), {
    type: "activate",
    dock: "left",
    panel: "scenes",
  });
  assert.equal(next.current.docks.left.active, "scenes");
  assert.equal(next.current.docks.left.collapsed, false);
});

test("activating the already-active tab of an open dock collapses it", () => {
  const next = reduce(fresh(), {
    type: "activate",
    dock: "left",
    panel: "media",
  });
  assert.equal(next.current.docks.left.collapsed, true);
  assert.equal(next.current.docks.left.active, "media");
});

test("activate on a collapsed dock un-collapses it", () => {
  const closed = reduce(fresh(), {
    type: "collapse",
    dock: "right",
    collapsed: true,
  });
  const same = reduce(closed, {
    type: "activate",
    dock: "right",
    panel: "mixer",
  });
  assert.equal(same.current.docks.right.collapsed, false);
  assert.equal(same.current.docks.right.active, "mixer");
  const other = reduce(closed, {
    type: "activate",
    dock: "right",
    panel: "fx",
  });
  assert.equal(other.current.docks.right.collapsed, false);
  assert.equal(other.current.docks.right.active, "fx");
});

test("activate ignores a panel that is not in that dock", () => {
  const store = fresh();
  assert.equal(
    reduce(store, { type: "activate", dock: "left", panel: "mixer" }),
    store,
  );
});

/* ── move ────────────────────────────────────────────────────────────── */

test("move refuses docks not in allowedDocks", () => {
  const store = fresh();
  assert.equal(
    reduce(store, { type: "move", panel: "timeline", to: "left" }),
    store,
  );
  assert.equal(
    reduce(store, { type: "move", panel: "timeline", to: "right" }),
    store,
  );
});

test("move appends to the target, removes from the source and fixes active", () => {
  const next = reduce(fresh(), { type: "move", panel: "media", to: "right" });
  const { left, right } = next.current.docks;
  assert.deepEqual(left.tabs, ["surfaces", "scenes"]);
  assert.equal(left.active, "surfaces");
  assert.deepEqual(right.tabs, ["mixer", "tune", "crop", "fx", "media"]);
  assert.equal(right.active, "media");
  assertWellFormed(next.current);
});

test("move keeps the source's active tab when another tab leaves", () => {
  const next = reduce(fresh(), { type: "move", panel: "scenes", to: "bottom" });
  assert.equal(next.current.docks.left.active, "media");
  assert.deepEqual(next.current.docks.bottom.tabs, ["timeline", "scenes"]);
  assert.equal(next.current.docks.bottom.active, "scenes");
});

test("move of the last-but-active tab picks its left neighbour", () => {
  let store = fresh();
  store = reduce(store, { type: "activate", dock: "left", panel: "scenes" });
  store = reduce(store, { type: "move", panel: "scenes", to: "right" });
  assert.equal(store.current.docks.left.active, "surfaces");
});

test("move inserts at index", () => {
  const next = reduce(fresh(), {
    type: "move",
    panel: "fx",
    to: "left",
    index: 1,
  });
  assert.deepEqual(next.current.docks.left.tabs, [
    "media",
    "fx",
    "surfaces",
    "scenes",
  ]);
  assert.deepEqual(next.current.docks.right.tabs, ["mixer", "tune", "crop"]);
  const clamped = reduce(fresh(), {
    type: "move",
    panel: "fx",
    to: "left",
    index: 99,
  });
  assert.equal(clamped.current.docks.left.tabs.at(-1), "fx");
  const negative = reduce(fresh(), {
    type: "move",
    panel: "fx",
    to: "left",
    index: -3,
  });
  assert.equal(negative.current.docks.left.tabs[0], "fx");
});

test("move un-collapses the target dock", () => {
  let store = fresh();
  store = reduce(store, { type: "collapse", dock: "bottom", collapsed: true });
  store = reduce(store, { type: "move", panel: "mixer", to: "bottom" });
  assert.equal(store.current.docks.bottom.collapsed, false);
  assert.equal(store.current.docks.bottom.active, "mixer");
});

test("moving the only tab out leaves the source empty with active null", () => {
  let store = fresh();
  for (const panel of ["mixer", "tune", "crop", "fx"] as const)
    store = reduce(store, { type: "move", panel, to: "left" });
  assert.deepEqual(store.current.docks.right.tabs, []);
  assert.equal(store.current.docks.right.active, null);
  assertWellFormed(store.current);
});

test("move within the same dock reorders", () => {
  const next = reduce(fresh(), {
    type: "move",
    panel: "media",
    to: "left",
    index: 2,
  });
  assert.deepEqual(next.current.docks.left.tabs, [
    "surfaces",
    "scenes",
    "media",
  ]);
  assertWellFormed(next.current);
});

test("move to where the panel already is returns the same object", () => {
  const store = fresh();
  assert.equal(
    reduce(store, { type: "move", panel: "media", to: "left", index: 0 }),
    store,
  );
  assert.equal(
    reduce(store, { type: "move", panel: "timeline", to: "bottom" }),
    store,
  );
});

/* ── apply / modified / reset ────────────────────────────────────────── */

test("apply loads a preset by name as a copy", () => {
  const store = fresh();
  const next = reduce(store, { type: "apply", name: "Mapping" });
  assert.deepEqual(next.current, presets.Mapping);
  assert.notEqual(next.current, presets.Mapping);
  assert.notEqual(next.current.docks.left, presets.Mapping.docks.left);
  assert.equal(isModified(next), false);
});

test("apply of an unknown name changes nothing", () => {
  const store = fresh();
  assert.equal(reduce(store, { type: "apply", name: "Nope" }), store);
});

test("apply of the current unmodified layout returns the same object", () => {
  const store = fresh();
  assert.equal(reduce(store, { type: "apply", name: "Standard" }), store);
});

test("editing keeps the name and isModified reports the difference", () => {
  const store = fresh();
  assert.equal(isModified(store), false);
  const edited = reduce(store, { type: "resize", dock: "left", size: 400 });
  assert.equal(edited.current.name, "Standard");
  assert.equal(isModified(edited), true);
  const back = reduce(edited, {
    type: "resize",
    dock: "left",
    size: dockLimits.left.initial,
  });
  assert.equal(isModified(back), false);
});

test("apply discards unsaved edits", () => {
  let store = fresh();
  store = reduce(store, { type: "move", panel: "media", to: "right" });
  store = reduce(store, { type: "apply", name: "Standard" });
  assert.deepEqual(store.current, presets.Standard);
});

test("reset restores the applied layout", () => {
  let store = fresh();
  store = reduce(store, { type: "apply", name: "Edit" });
  store = reduce(store, { type: "move", panel: "media", to: "right" });
  store = reduce(store, { type: "resize", dock: "bottom", size: 100 });
  assert.equal(isModified(store), true);
  store = reduce(store, { type: "reset" });
  assert.deepEqual(store.current, presets.Edit);
  assert.equal(isModified(store), false);
  assert.equal(reduce(store, { type: "reset" }), store);
});

/* ── save / rename / delete ──────────────────────────────────────────── */

test("save stores a copy of current under a trimmed name", () => {
  let store = fresh();
  store = reduce(store, { type: "resize", dock: "left", size: 333 });
  store = reduce(store, { type: "save", name: "  Mine  " });
  assert.equal(store.saved.length, 1);
  assert.equal(store.saved[0].name, "Mine");
  assert.equal(store.saved[0].docks.left.size, 333);
  assert.equal(store.current.name, "Mine");
  assert.notEqual(store.saved[0], store.current);
  assert.notEqual(store.saved[0].docks.left, store.current.docks.left);
  assert.equal(isModified(store), false);
  // Editing current does not touch the saved copy.
  const edited = reduce(store, { type: "resize", dock: "left", size: 210 });
  assert.equal(edited.saved[0].docks.left.size, 333);
  assert.equal(isModified(edited), true);
  assert.equal(edited.current.name, "Mine");
});

test("save rejects empty, too long and preset names", () => {
  const store = fresh();
  for (const name of ["", "   ", "x".repeat(33), ...presetNames, " Edit "])
    assert.equal(reduce(store, { type: "save", name }), store, name);
  const max = reduce(store, { type: "save", name: "y".repeat(32) });
  assert.equal(max.saved[0].name, "y".repeat(32));
});

test("save replaces a saved layout of the same name in place", () => {
  let store = fresh();
  store = reduce(store, { type: "save", name: "A" });
  store = reduce(store, { type: "save", name: "B" });
  store = reduce(store, { type: "resize", dock: "right", size: 500 });
  store = reduce(store, { type: "save", name: "A" });
  assert.deepEqual(
    store.saved.map((l) => l.name),
    ["A", "B"],
  );
  assert.equal(store.saved[0].docks.right.size, 500);
  assert.equal(store.saved[1].docks.right.size, dockLimits.right.initial);
  assert.equal(reduce(store, { type: "save", name: "A" }), store);
});

test("apply loads a saved layout", () => {
  let store = fresh();
  store = reduce(store, { type: "move", panel: "fx", to: "bottom" });
  store = reduce(store, { type: "save", name: "Mine" });
  store = reduce(store, { type: "apply", name: "Perform" });
  store = reduce(store, { type: "apply", name: "Mine" });
  assert.equal(store.current.name, "Mine");
  assert.deepEqual(store.current.docks.bottom.tabs, ["timeline", "fx"]);
  assert.notEqual(store.current, store.saved[0]);
  assert.equal(isModified(store), false);
});

test("rename renames a saved layout and follows it in current", () => {
  let store = fresh();
  store = reduce(store, { type: "save", name: "A" });
  store = reduce(store, { type: "rename", from: "A", to: "  Bee " });
  assert.deepEqual(
    store.saved.map((l) => l.name),
    ["Bee"],
  );
  assert.equal(store.current.name, "Bee");
  assert.equal(isModified(store), false);
});

test("rename refuses presets, preset targets, bad names and collisions", () => {
  let store = fresh();
  store = reduce(store, { type: "save", name: "A" });
  store = reduce(store, { type: "save", name: "B" });
  for (const [from, to] of [
    ["Standard", "X"],
    ["A", "Edit"],
    ["A", ""],
    ["A", "z".repeat(33)],
    ["A", "B"],
    ["Missing", "C"],
    ["A", "A"],
  ])
    assert.equal(
      reduce(store, { type: "rename", from, to }),
      store,
      `${from}→${to}`,
    );
});

test("delete removes a saved layout but never a preset", () => {
  let store = fresh();
  store = reduce(store, { type: "save", name: "A" });
  store = reduce(store, { type: "apply", name: "Standard" });
  for (const name of presetNames)
    assert.equal(reduce(store, { type: "delete", name }), store);
  assert.equal(reduce(store, { type: "delete", name: "Nope" }), store);
  const next = reduce(store, { type: "delete", name: "A" });
  assert.deepEqual(next.saved, []);
  assert.deepEqual(next.current, store.current);
});

test("deleting the applied saved layout leaves current as is, then modified", () => {
  let store = fresh();
  store = reduce(store, { type: "save", name: "A" });
  store = reduce(store, { type: "delete", name: "A" });
  assert.equal(store.current.name, "A");
  assertWellFormed(store.current);
  assert.equal(isModified(store), true);
  // Reset with nothing to return to goes to Standard.
  store = reduce(store, { type: "reset" });
  assert.deepEqual(store.current, presets.Standard);
});

test("reduce never mutates its input", () => {
  const store = fresh();
  const actions = [
    { type: "resize", dock: "left", size: 400 },
    { type: "collapse", dock: "right", collapsed: true },
    { type: "activate", dock: "left", panel: "media" },
    { type: "move", panel: "media", to: "bottom", index: 0 },
    { type: "apply", name: "Mapping" },
    { type: "save", name: "Mine" },
    { type: "reset" },
  ] as const;
  for (const action of actions) reduce(store, action); // throws if it mutates
  let saved = reduce(store, { type: "save", name: "Mine" });
  saved = deepFreeze(saved);
  reduce(saved, { type: "rename", from: "Mine", to: "Yours" });
  reduce(saved, { type: "delete", name: "Mine" });
  reduce(saved, { type: "resize", dock: "left", size: 210 });
});

/* ── parse ───────────────────────────────────────────────────────────── */

const raw = (store: unknown) => JSON.stringify(store);
const withCurrent = (mutate: (layout: Layout) => void): string => {
  const store = initialStore();
  mutate(store.current);
  return raw(store);
};

test("parse round-trips a valid store", () => {
  let store = fresh();
  store = reduce(store, { type: "move", panel: "fx", to: "left", index: 2 });
  store = reduce(store, { type: "save", name: "Mine" });
  store = reduce(store, { type: "resize", dock: "bottom", size: 500 });
  assert.deepEqual(parse(raw(store)), store);
});

test("parse returns Standard for junk and never throws", () => {
  const junk = [
    null,
    "",
    "not json",
    "{",
    "null",
    "42",
    '"text"',
    "[]",
    "{}",
    raw({ version: 2, current: presets.Standard, saved: [] }),
    raw({ version: 1, saved: [] }),
    raw({ version: 1, current: null, saved: [] }),
    raw({ version: 1, current: { name: "x" }, saved: [] }),
    raw({ version: 1, current: { name: "x", docks: [] }, saved: [] }),
    raw({ version: 1, current: { name: "x", docks: 5 }, saved: [] }),
  ];
  for (const input of junk) {
    const store = parse(input);
    assert.deepEqual(store, initialStore(), String(input));
  }
});

test("parse drops unknown panel ids", () => {
  const store = parse(
    withCurrent((l) => {
      (l.docks.left.tabs as string[]).push("bogus", "__proto__");
      (l.docks.right as { active: string }).active = "bogus";
    }),
  );
  assertWellFormed(store.current);
  assert.deepEqual(
    store.current.docks.left.tabs,
    presets.Standard.docks.left.tabs,
  );
  assert.equal(store.current.docks.right.active, "mixer");
});

test("parse removes duplicates, first wins", () => {
  const store = parse(
    withCurrent((l) => {
      l.docks.right.tabs.unshift("media");
      l.docks.left.tabs.push("surfaces");
    }),
  );
  assertWellFormed(store.current);
  // Docks are read left, right, bottom; the first sighting keeps the panel.
  assert.deepEqual(store.current.docks.left.tabs, [
    "media",
    "surfaces",
    "scenes",
  ]);
  assert.deepEqual(store.current.docks.right.tabs, [
    "mixer",
    "tune",
    "crop",
    "fx",
  ]);
  assert.equal(store.current.docks.left.active, "media");
});

test("parse appends missing panels to their Standard dock", () => {
  const store = parse(
    withCurrent((l) => {
      l.docks.left.tabs = ["scenes"];
      l.docks.left.active = "scenes";
      l.docks.bottom.tabs = [];
      l.docks.bottom.active = null;
    }),
  );
  assertWellFormed(store.current);
  assert.deepEqual(store.current.docks.left.tabs, [
    "scenes",
    "media",
    "surfaces",
  ]);
  assert.equal(store.current.docks.left.active, "scenes");
  assert.deepEqual(store.current.docks.bottom.tabs, ["timeline"]);
  assert.equal(store.current.docks.bottom.active, "timeline");
});

test("parse strips retired project and phones panels from saved layouts", () => {
  const legacy = JSON.stringify({
    version: 1,
    current: {
      name: "Standard",
      docks: {
        left: {
          size: 288,
          collapsed: false,
          tabs: ["media", "surfaces", "scenes", "project", "phones"],
          active: "phones",
        },
        right: {
          size: 320,
          collapsed: false,
          tabs: ["mixer", "tune", "crop", "fx"],
          active: "mixer",
        },
        bottom: {
          size: 280,
          collapsed: false,
          tabs: ["timeline"],
          active: "timeline",
        },
      },
    },
    saved: [],
  });
  const store = parse(legacy);
  assertWellFormed(store.current);
  assert.deepEqual(store.current.docks.left.tabs, [
    "media",
    "surfaces",
    "scenes",
  ]);
  assert.equal(store.current.docks.left.active, "media");
});

test("parse moves a panel out of a dock it is not allowed in", () => {
  const store = parse(
    withCurrent((l) => {
      l.docks.bottom.tabs = [];
      l.docks.bottom.active = null;
      l.docks.left.tabs.push("timeline");
    }),
  );
  assertWellFormed(store.current);
  assert.ok(!store.current.docks.left.tabs.includes("timeline"));
});

test("parse clamps sizes and repairs bad fields", () => {
  const store = parse(
    withCurrent((l) => {
      l.docks.left.size = 5;
      l.docks.right.size = 1e9;
      (l.docks.bottom as { size: unknown }).size = "big";
      (l.docks.left as { collapsed: unknown }).collapsed = "yes";
      (l.docks.right as { tabs: unknown }).tabs = "mixer";
      (l as { name: unknown }).name = 7;
    }),
  );
  assertWellFormed(store.current);
  assert.equal(store.current.docks.left.size, dockLimits.left.min);
  assert.equal(store.current.docks.right.size, dockLimits.right.max);
  assert.equal(store.current.docks.bottom.size, dockLimits.bottom.initial);
  assert.equal(store.current.docks.left.collapsed, false);
  assert.deepEqual(store.current.docks.right.tabs, [
    "mixer",
    "tune",
    "crop",
    "fx",
  ]);
  assert.equal(store.current.name, "Standard");
});

test("parse forces active to a tab in the dock or null when empty", () => {
  const store = parse(
    withCurrent((l) => {
      l.docks.left.active = "timeline";
      l.docks.right.tabs = [];
      l.docks.right.active = "mixer";
      l.docks.left.tabs.push("mixer", "tune", "crop", "fx");
    }),
  );
  assertWellFormed(store.current);
  assert.equal(store.current.docks.left.active, "media");
  assert.equal(store.current.docks.right.active, null);
});

test("parse repairs saved layouts and drops unusable ones", () => {
  const good = { ...initialStore().current, name: "Good" };
  const dup = { ...initialStore().current, name: "Good" };
  const broken = structuredClone(good);
  broken.name = "Broken";
  broken.docks.left.tabs = ["media", "media"];
  const store = parse(
    raw({
      version: 1,
      current: presets.Standard,
      saved: [
        good,
        dup,
        broken,
        { ...good, name: "Standard" },
        { ...good, name: "  " },
        { ...good, name: "q".repeat(40) },
        "junk",
        null,
        { name: "NoDocks" },
      ],
    }),
  );
  assert.deepEqual(
    store.saved.map((l) => l.name),
    ["Good", "Broken"],
  );
  for (const layout of store.saved) assertWellFormed(layout);
  const notArray = parse(
    raw({ version: 1, current: presets.Edit, saved: "x" }),
  );
  assert.deepEqual(notArray.saved, []);
  assert.deepEqual(notArray.current, presets.Edit);
});

test("parse result keeps every panel reachable after a mess", () => {
  const store = parse(
    raw({
      version: 1,
      current: {
        name: "Junk",
        docks: {
          left: { size: -1, collapsed: true, tabs: ["fx", "fx", 3], active: 9 },
          right: { size: null, collapsed: false, tabs: [], active: "fx" },
          bottom: {
            size: 99999,
            collapsed: false,
            tabs: ["mixer", "timeline", "mixer"],
            active: "timeline",
          },
        },
      },
      saved: [],
    }),
  );
  assertWellFormed(store.current);
  assert.equal(store.current.name, "Junk");
  assert.equal(store.current.docks.bottom.active, "timeline");
});

/* ── load / save ─────────────────────────────────────────────────────── */

const withStorage = (storage: unknown, run: () => void) => {
  const g = globalThis as { localStorage?: unknown };
  const had = Object.prototype.hasOwnProperty.call(g, "localStorage");
  const before = g.localStorage;
  Object.defineProperty(g, "localStorage", {
    value: storage,
    configurable: true,
    writable: true,
  });
  try {
    run();
  } finally {
    if (had)
      Object.defineProperty(g, "localStorage", {
        value: before,
        configurable: true,
        writable: true,
      });
    else delete g.localStorage;
  }
};

test("save and load round-trip through localStorage under LAYOUT_KEY", () => {
  const map = new Map<string, string>();
  const storage = {
    getItem: (k: string) => map.get(k) ?? null,
    setItem: (k: string, v: string) => void map.set(k, v),
  };
  withStorage(storage, () => {
    assert.deepEqual(load(), initialStore());
    let store = fresh();
    store = reduce(store, { type: "apply", name: "Perform" });
    store = reduce(store, { type: "save", name: "Show night" });
    save(store);
    assert.ok(map.has(LAYOUT_KEY));
    assert.deepEqual(load(), store);
    map.set(LAYOUT_KEY, "{garbage");
    assert.deepEqual(load(), initialStore());
  });
});

test("load and save swallow storage errors", () => {
  const throwing = {
    getItem: () => {
      throw new Error("denied");
    },
    setItem: () => {
      throw new Error("quota");
    },
  };
  withStorage(throwing, () => {
    assert.deepEqual(load(), initialStore());
    save(initialStore());
  });
  withStorage(undefined, () => {
    assert.deepEqual(load(), initialStore());
    save(initialStore());
  });
});

/* ── fit ─────────────────────────────────────────────────────────────── */

const layoutWith = (
  sizes: Partial<Record<DockId, number>>,
  collapsed: Partial<Record<DockId, boolean>> = {},
): Layout => {
  const layout = initialStore().current;
  for (const dock of dockIds) {
    if (sizes[dock] !== undefined) layout.docks[dock].size = sizes[dock];
    if (collapsed[dock]) layout.docks[dock].collapsed = true;
  }
  return layout;
};

test("fit returns requested sizes when the window is roomy", () => {
  assert.deepEqual(fit(presets.Standard, 1920, 1080), {
    left: dockLimits.left.initial,
    right: dockLimits.right.initial,
    bottom: dockLimits.bottom.initial,
  });
});

test("fit gives 0 for collapsed or empty docks", () => {
  assert.deepEqual(fit(presets.Perform, 1920, 1080), {
    left: 0,
    right: 0,
    bottom: 160,
  });
  assert.equal(fit(presets.Mapping, 1920, 1080).bottom, 0);
  let store = fresh();
  for (const panel of ["mixer", "tune", "crop", "fx"] as const)
    store = reduce(store, { type: "move", panel, to: "left" });
  assert.equal(fit(store.current, 1920, 1080).right, 0);
});

test("fit at 1024x640 with both sides at max keeps minPreview", () => {
  const layout = layoutWith({
    left: dockLimits.left.max,
    right: dockLimits.right.max,
    bottom: dockLimits.bottom.max,
  });
  const sizes = fit(layout, 1024, 640);
  assert.ok(1024 - sizes.left - sizes.right >= minPreview.width);
  assert.ok(640 - sizes.bottom >= minPreview.height);
  // Right gives way first, down to its minimum; left takes what is left.
  assert.equal(sizes.right, dockLimits.right.min);
  assert.equal(sizes.left, 1024 - minPreview.width - dockLimits.right.min);
  assert.equal(sizes.bottom, 640 - minPreview.height);
});

test("fit shrinks right before left", () => {
  const sizes = fit(layoutWith({ left: 300, right: 400 }), 1000, 900);
  assert.equal(sizes.left, 300);
  assert.equal(sizes.right, 1000 - minPreview.width - 300);
});

test("fit collapses right, then left, when minimums do not fit", () => {
  // Both minimums (460) do not fit beside the preview, left (288) does.
  const one = fit(layoutWith({}), minPreview.width + 400, 900);
  assert.equal(one.right, 0);
  assert.equal(one.left, dockLimits.left.initial);
  // Room for a squeezed left only.
  const squeezed = fit(layoutWith({}), minPreview.width + 230, 900);
  assert.deepEqual([squeezed.left, squeezed.right], [230, 0]);
  // Not even the left minimum fits.
  const none = fit(layoutWith({}), minPreview.width + 150, 900);
  assert.deepEqual([none.left, none.right], [0, 0]);
  // Right alone shrinks to its minimum, then goes.
  const rightOnly = layoutWith({}, { left: true });
  assert.equal(fit(rightOnly, minPreview.width + 270, 900).right, 270);
  assert.equal(fit(rightOnly, minPreview.width + 250, 900).right, 0);
});

test("fit shrinks bottom only down to its minimum", () => {
  const layout = layoutWith({ bottom: 600 });
  assert.equal(fit(layout, 1920, 1000).bottom, 600);
  assert.equal(fit(layout, 1920, 700).bottom, 700 - minPreview.height);
  assert.equal(fit(layout, 1920, 200).bottom, dockLimits.bottom.min);
});

test("fit clamps out-of-range sizes and tolerates tiny or bad windows", () => {
  const layout = layoutWith({ left: 5000, right: 1 });
  const sizes = fit(layout, 4000, 2000);
  assert.equal(sizes.left, dockLimits.left.max);
  assert.equal(sizes.right, dockLimits.right.min);
  for (const [w, h] of [
    [0, 0],
    [-10, -10],
    [NaN, NaN],
  ]) {
    const s = fit(presets.Standard, w, h);
    for (const dock of dockIds)
      assert.ok(Number.isFinite(s[dock]) && s[dock] >= 0);
    assert.equal(s.left, 0);
    assert.equal(s.right, 0);
  }
});
