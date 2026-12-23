// Exercise the same examples, bridge and WebAssembly binary as the browser.
// Run with node sandbox/engine/test.mjs after sandbox/build.sh.
import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import { examples } from "../web/examples.mjs";
import { loadSandbox } from "../web/wasm.mjs";

const send = await loadSandbox(await readFile(new URL("../web/blu.wasm", import.meta.url)));
const animations = new Set(["welcome", "fireworks", "torus", "spirograph", "mandelbrot", "gas-budget"]);

function checkProfile(report, files) {
  assert.ok(report.memory > 0 && report.gas > 0);
  const lastLine = new Map(files.map(f => [f.name, f.source.split("\n").length]));
  for (const { file, line, gas } of report.lines) {
    assert.ok(line > 0 && line <= lastLine.get(file), `Unknown location ${file}:${line}`);
    assert.ok(gas >= 0);
  }
  assert.equal(report.other_gas, 0);
  assert.equal(report.lines.reduce((total, line) => total + line.gas, 0), report.gas);
}

function checkLongProfile() {
  const source = "local n = 0\n" + "n += 1\n".repeat(16384) + "return n";
  const r = send({ op: "run", files: [{ name: "main.luau", source }] });
  assert.ok(r.ok, r.error);
  assert.equal(r.result, "16384");
  assert.equal(r.lines.length, 16384);
  assert.equal(r.lines.at(-1).gas, 1);
  assert.equal(r.other_gas, 2);
  assert.equal(r.lines.reduce((n, l) => n + l.gas, r.other_gas), r.gas);
}

function checkFrames(slug, gas, files) {
  const frame = (n, budget = gas) => send({ op: "frame", time: n / 60, delta: 1 / 60, gas: budget });
  for (const n of [1, 2]) {
    const report = frame(n);
    assert.ok(report.ok, report.error);
    assert.ok(report.animated && report.draw.length);
    checkProfile(report, files);
  }
  if (slug === "gas-budget") {
    const interrupted = frame(3, 1000);
    assert.ok(!interrupted.ok && interrupted.out_of_gas && interrupted.animated);
    checkProfile(interrupted, files);
    const next = frame(4);
    assert.ok(next.ok, next.error);
    assert.ok(next.draw.some(d => d[0] === "text" && d[3].startsWith("budget 2,")));
  }
  assert.ok(send({ op: "stop" }).ok);
  assert.equal(send({ op: "frame" }).ok, false);
}

function checkExample({ slug, expect, files, entry, gas }) {
  const project = { files, entry, gas };
  for (const { name: file } of files) {
    const analysis = send({ op: "analyze", ...project, file });
    assert.ok(analysis.ok, analysis.error);
    assert.ok(analysis.spans.length);
    if (expect === "CheckErrors") {
      assert.ok(analysis.diagnostics.some(d => d.file === file && d.message.includes("orgin")));
    } else {
      assert.deepEqual(analysis.diagnostics, []);
    }
    const compiled = send({ op: "bytecode", ...project, file, optimization: 2 });
    assert.ok(compiled.ok && compiled.bytecode.length, compiled.error);
  }
  if (expect === "CheckErrors") return;

  const report = send({ op: "run", ...project });
  checkProfile(report, files);
  if (expect === "RuntimeError") {
    assert.equal(report.ok, false);
    if (slug === "runaway-loop") assert.ok(report.out_of_gas);
    if (slug === "memory-limit") assert.match(report.error, /memory limit/i);
    return;
  }
  assert.equal(expect, "Runs");
  assert.ok(report.ok, report.error);
  assert.equal(report.animated, animations.has(slug));
  if (report.animated) checkFrames(slug, gas, files);
  if (slug === "modules") assert.ok(report.draw.some(d => d[0] === "polygon"));
  if (slug === "json") assert.equal(report.result, "8.25");
  if (slug === "determinism") assert.deepEqual(send({ op: "run", ...project }), report);
}

try {
  assert.ok(examples.length);
  checkLongProfile();
  for (const example of examples) {
    try {
      checkExample(example);
    } catch (cause) {
      throw new Error(`Failed playground example "${example.slug}"`, { cause });
    }
  }
  console.log(`Passed ${examples.length} playground examples in WebAssembly`);
} finally {
  send.close();
}
