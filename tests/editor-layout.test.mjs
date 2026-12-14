import assert from "node:assert/strict";
import { test } from "node:test";

// Layout construction needs text metrics, not a Pixi renderer or a real DOM.
globalThis.window = {
  innerWidth: 1200, innerHeight: 800,
  navigator: { userAgent: "hovenia-layout-test" },
  location: { hostname: "localhost", search: "" },
};
globalThis.document = {
  body: {},
  createElement: () => ({ getContext: () => ({ font: "", measureText: (s) => ({ width: s.length * 8 }) }) }),
};

const editor = await import("../js-out/app.comp.editor.mjs");

const tag = (name) => Symbol.for(`:${name}`);
const leaves = (xs) => xs.flatMap((x) => Array.isArray(x) ? leaves(x) : [x]);

function texts(node) {
  const result = node.name === tag("text") ? [node.props.get(tag("text"))] : [];
  for (const pair of node.children) {
    assert.equal(pair.length, 2, "Phlox children remain keyed pairs");
    result.push(...texts(pair[1]));
  }
  return result;
}

function normalizeOp(op) {
  if (op && typeof op === "object" && op.__enum) {
    return [op.tag, ...op.fields.map(normalizeOp)];
  }
  if (typeof op === "symbol") {
    return op.description?.replace(/^:/, "") ?? String(op);
  }
  if (Array.isArray(op)) return op.map(normalizeOp);
  if (op instanceof Map) {
    const out = {};
    for (const [k, v] of op.entries()) out[normalizeOp(k)] = normalizeOp(v);
    return out;
  }
  return op;
}

test("block, linear and winding layouts retain every token", () => {
  assert.equal(editor.pick_leaf_color("2", false), editor.pick_leaf_color("-2.5", false));
  assert.notEqual(editor.pick_leaf_color("2", false), editor.pick_leaf_color("word", false));
  const cases = [[], ["a", "b", "c"], [["a", "b"]], [["a"], "b", "c"],
    ["a", ["b", "c"], "d"], [["a"], ["b"], ["c"]],
    ["a", [["b"], ["c"]], [["d"], "e"]],
    [["a"], "b", [["c"], ["d"]]]];
  for (const xs of cases) {
    for (const layout of [
      () => editor.wrap_block_expr(xs, [], []),
      ...(editor.with_linear$q(xs) ? [() => editor.wrap_expr_with_linear(xs, [], [], true, false, 300)] : []),
      ...(editor.is_linear$q(xs) ? [() => editor.wrap_linear_expr(xs, [], [], false)] : []),
    ]) {
      const info = layout();
      assert.deepEqual(texts(info.tree).sort(), leaves(xs).sort());
      assert.ok(Number.isFinite(info.width));
      assert.ok(Number.isFinite(info["y-stack"]));
      assert.ok(["none", "some"].includes(info["winding-x"].tag));
    }
  }
  const block = editor.wrap_block_expr(["a", "b", "c"], [], []);
  const tokens = block.tree.children.at(-1)[1].children.map(([, node]) => node.props.get(tag("position")));
  assert.deepEqual(tokens, [[16, 0], [40, 0], [64, 0]]);
});

test("Pixi global coordinates and expression clicks use the current event contract", () => {
  assert.deepEqual(editor.event_position({ global: { x: 23, y: 42 } }), [23, 42]);
  const operations = [];
  editor.on_expr_click({ metaKey: false, ctrlKey: false }, ["a"], [1], (op) => operations.push(normalizeOp(op)));
  assert.deepEqual(operations, [["focus-or-pick", [1]]]);
});

test("search clicks preserve mixed paths and query input resets selection", async () => {
  const nav = await import("../js-out/app.comp.nav.mjs");
  const ops = [];
  let closed = 0;
  const component = nav.comp_search_entry(
    [tag("menu")],
    new Map([[tag("query"), "a"]]),
    [["app.demo", tag("defs"), "alpha"]],
    0,
    () => { closed++; },
  );
  const listEl = component.tree.fields[0].fields[0];
  const row = listEl.children[0].node.fields[0].fields[0];
  row.event.get(tag("click"))({}, (op) => ops.push(normalizeOp(op)));
  assert.equal(closed, 1);
  assert.deepEqual(ops, [
    ["def-path", ["app.demo", "defs", "alpha"]],
    ["states", ["menu"], { query: "" }],
  ]);

  const states = new Map([
    [tag("cursor"), [tag("menu")]],
    [tag("data"), new Map([[tag("query"), "a"], [tag("select-idx"), 2]])],
  ]);
  const tree = nav.comp_menu(states, new Map(), () => {});
  function findInput(value) {
    if (!value || typeof value !== "object") return null;
    if (value.name === tag("input")) return value;
    if (value.tree?.tag === "some") {
      const inner = findInput(value.tree.fields[0]?.fields?.[0]);
      if (inner) return inner;
    }
    if (Array.isArray(value.children)) {
      for (const child of value.children) {
        const found = findInput(child?.node?.fields?.[0]?.fields?.[0]);
        if (found) return found;
      }
    }
    return null;
  }
  const inputEl = findInput(tree);
  assert.ok(inputEl, "expected input element in comp-menu");
  inputEl.event.get(tag("input"))(new Map([[tag("value"), "alpha"]]), (op) => ops.push(normalizeOp(op)));
  assert.deepEqual(ops.at(-1), ["states", ["menu"], { query: "alpha", "select-idx": 0 }]);
});

test("cyclic dependency graph draws numeric curves and navigates with an unwrapped path", async () => {
  const graph = await import("../js-out/app.comp.deps-tree.mjs");
  const data = new Map([
    [["app.main", "a"], [["app.main", "b", tag("file")], ["external.lib", "x", tag("def")]]],
    [["app.main", "b"], [["app.main", "a", tag("file")]]],
  ]);
  const tree = graph.comp_deps_tree(data, "app.main/a", "app");
  assert.deepEqual(texts(tree).sort(), [".main/a", ".main/a", ".main/b", ".main/b"]);
  const curves = tree.children[0][1].props.get(tag("ops")).filter(([op]) => op === tag("bezier-to"));
  assert.equal(curves.length, 2);
  for (const [, curve] of curves) {
    for (const point of [curve.get(tag("p1")), curve.get(tag("p2")), curve.get(tag("to-p"))]) {
      assert.equal(point.length, 2);
      assert.ok(point.every(Number.isFinite));
    }
  }
  const clicks = [];
  function collect(node) {
    const on = node.props.get(tag("on"));
    const handlers = on?.tag === "some" ? on.fields[0] : on;
    if (handlers instanceof Map && handlers.has(tag("pointertap"))) {
      clicks.push(handlers.get(tag("pointertap")));
    }
    for (const [, child] of node.children) collect(child);
  }
  collect(tree);
  assert.equal(clicks.length, 2);
  const operations = [];
  clicks[0]({ metaKey: true }, (op, payload) => operations.push([normalizeOp(op), normalizeOp(payload)]));
  assert.deepEqual(operations, [
    ["router", "editor"],
    ["def-path", ["app.main", "defs", "b"]],
  ]);

  const detail = await import("../js-out/app.comp.deps-of.mjs");
  const detailOps = detail.comp_curves([[[1, 2], [3, 4], [5, 6], [7, 8]]]).props.get(tag("ops"));
  assert.deepEqual(normalizeOp(detailOps[1]), ["move-to", [1, 2]]);
  assert.deepEqual(normalizeOp(detailOps[2]), ["bezier-to", { p1: [3, 4], p2: [5, 6], "to-p": [7, 8] }]);
  clicks.length = 0;
  collect(detail.comp_deps_of(data, ["app.main", "a"], "app"));
  assert.equal(clicks.length, 2);
  operations.length = 0;
  clicks[0]({ metaKey: false, ctrlKey: true }, (op, payload) => operations.push([normalizeOp(op), normalizeOp(payload)]));
  assert.deepEqual(operations, [
    ["def-path", ["app.main", "defs", "b"]],
    ["router", "editor"],
  ]);
});

test("call-tree sectors render cycles and omit external dependencies", async () => {
  const { build_call_tree, comp_sector } = await import("../js-out/app.comp.call-tree.mjs");
  const a = ["app.main", "a"];
  const b = ["app.main", "b"];
  const graph = new Map([
    [a, [["app.main", "b", tag("def")], ["external.lib", "x", tag("def")]]],
    [b, [["app.main", "a", tag("def")]]],
  ]);
  const tree = build_call_tree(graph, a, new Set());
  assert.deepEqual(texts(comp_sector(tree, 40, 0, 2 * Math.PI, 0)).sort(), ["a", "a", "b"]);
});

test("default container selects a nominal Snapshot Struct cleanly", async () => {
  const { comp_container } = await import("../js-out/app.container.mjs");
  const { updater } = await import("../js-out/app.updater.mjs");
  const schema = await import("../js-out/app.schema.mjs");
  const entry = schema.empty_code_entry("", ["def", "demo", "1"]);
  const file = schema.empty_file_entry(entry, new Map([["demo", entry]]));
  const store = {
    ...schema.store,
    files: new Map([["app.demo", file]]),
    editor: {
      ...schema.store.editor,
      stack: [["app.demo", tag("defs"), "demo"]],
      pointer: 0,
      focus: [],
    },
  };
  assert.deepEqual(texts(comp_container(store)), ["def", "demo", "1"]);
  const changed = updater(store, schema.replace_node_op([2], "2"));
  assert.deepEqual(texts(comp_container(changed)), ["def", "demo", "2"]);
  assert.deepEqual(texts(comp_container(schema.store)), ["No code selected"]);
});

test("save acknowledges only submitted files and HTTP failure leaves newer edits dirty", async () => {
  const { on_save } = await import("../js-out/app.comp.command.mjs");
  const { updater } = await import("../js-out/app.updater.mjs");
  const schema = await import("../js-out/app.schema.mjs");
  const persistence = await import("../js-out/app.persistence.mjs");
  const files = (label) => {
    const entry = schema.empty_code_entry("kept", ["def", "demo", `|${label}`]);
    const ns = schema.empty_code_entry("namespace", ["ns", "app.demo"]);
    return new Map([["app.demo", schema.empty_file_entry(ns, new Map([["demo", entry]]))]]);
  };
  const baseline = files("old"), submitted = files("submitted"), newer = files("newer");
  let current = { ...schema.store, files: newer, "saved-files": baseline };
  const operations = [];
  const dispatch = (op) => { operations.push(normalizeOp(op)); current = updater(current, op); };
  let finish;
  const requests = [];
  const previousFetch = globalThis.fetch;
  globalThis.fetch = (url, options) => {
    requests.push({ url, options });
    return new Promise((resolve) => { finish = resolve; });
  };
  try {
    on_save(submitted, baseline, dispatch);
    assert.ok(requests[0].url.endsWith("/compact-inc"));
    assert.equal(requests[0].options.method, "PUT");
    assert.equal(typeof requests[0].options.body, "string");
    const parsed = persistence.parse_patch_text(requests[0].options.body);
    assert.equal(parsed.tag, "ok");
    const filePatch = parsed.fields[0].changed.get("app.demo");
    assert.deepEqual(filePatch["changed-defs"].get("demo").code, ["def", "demo", "|submitted"]);
    finish({ ok: true, status: 200 });
    await new Promise(setImmediate);
    assert.strictEqual(current.files, newer);
    assert.strictEqual(current["saved-files"], submitted);
    assert.deepEqual(operations.map(([t]) => t), ["files-synced", "ok"]);

    on_save(newer, submitted, dispatch);
    finish({ ok: false, status: 503 });
    await new Promise(setImmediate);
    assert.strictEqual(current["saved-files"], submitted);
    assert.equal(operations.at(-1)[0], "warn");
    assert.match(operations.at(-1)[1], /503/);
  } finally {
    globalThis.fetch = previousFetch;
  }
});
