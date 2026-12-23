// Run after sandbox/build.sh. This exercises the browser bridge with no server.
import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import { loadSandbox } from "../web/wasm.mjs";

const bytes = await readFile(new URL("../web/blu.wasm", import.meta.url));
const module = await WebAssembly.compile(bytes);
assert.deepEqual(WebAssembly.Module.imports(module), []);
const source = await readFile(new URL("./cases/frames.luau", import.meta.url), "utf8");
const send = await loadSandbox(module);
try {
  const files = [{ name: "main.luau", source }];
  const analysis = send({ op: "analyze", files });
  assert.equal(analysis.ok, true, analysis.error);
  assert.ok(analysis.spans.length);
  const offset = Buffer.byteLength(source.slice(0, source.indexOf("x =")));
  assert.equal(send({ op: "hover", files, offset }).hover, "x: number");
  assert.ok(send({ op: "bytecode", files }).bytecode.length);
  assert.equal(send({ op: "run", files, gas: 1 }).out_of_gas, true);

  const report = send({ op: "run", files });
  assert.equal(report.ok, true, report.error);
  assert.equal(report.output, "Hello, 世界\n");
  assert.equal(report.result, "42");
  assert.equal(report.animated, true);

  const independent = await loadSandbox(bytes);
  assert.equal(independent({ op: "frame" }).ok, false);
  independent.close();

  for (const frame of [1, 2]) {
    const reply = send({ op: "frame", time: frame * 10, delta: 0.1 });
    assert.equal(reply.ok, true, reply.error);
    assert.deepEqual(reply.draw.at(-1).slice(0, 4), ["circle", frame, frame * 10, 10]);
  }
  assert.equal(send({ op: "stop" }).ok, true);
  assert.equal(send({ op: "frame" }).ok, false);
} finally {
  send.close();
}
assert.throws(() => send({ op: "api" }), /closed/);
console.log("blu WebAssembly smoke passed");
