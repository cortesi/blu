import assert from "node:assert/strict";
import test from "node:test";
import { drawCanvas } from "../web/canvas.mjs";

function surface(width, height, devicePixelRatio) {
  const bounds = { width, height };
  const calls = [];
  const ctx = {
    fillRect(...rect) { calls.push(["fillRect", ...rect, this.fillStyle]); },
    fill() { calls.push(["fill", this.fillStyle]); },
    stroke() { calls.push(["stroke", this.strokeStyle, this.lineWidth]); },
    fillText(...text) { calls.push(["fillText", ...text, this.fillStyle, this.font, this.textBaseline]); },
  };
  const methods = [
    "save", "restore", "clearRect", "setTransform", "beginPath", "rect",
    "clip", "moveTo", "lineTo", "arc", "closePath",
  ];
  for (const method of methods) {
    ctx[method] = (...args) => calls.push([method, ...args]);
  }
  const canvas = {
    ownerDocument: { defaultView: { devicePixelRatio } },
    getBoundingClientRect: () => bounds,
    getContext: () => ctx,
  };
  return { canvas, bounds, calls };
}

test("redrawing fits and clips a fresh 4:3 stage at the current pixel ratio", () => {
  const { canvas, bounds, calls } = surface(600, 360, 2);
  drawCanvas(canvas, [["clear", "#11223380"]]);
  assert.deepEqual([canvas.width, canvas.height], [1200, 720]);
  assert.deepEqual(calls, [
    ["clearRect", 0, 0, 1200, 720], ["save"],
    ["setTransform", 2, 0, 0, 2, 120, 0],
    ["beginPath"], ["rect", 0, 0, 480, 360], ["clip"],
    ["fillRect", 0, 0, 480, 360, "#0c0e14"],
    ["fillRect", 0, 0, 480, 360, "#11223380"], ["restore"],
  ]);
  calls.length = 0;
  bounds.width = 0;
  drawCanvas(canvas, []);
  assert.equal(calls.length, 0);
  bounds.width = 320.1;
  canvas.ownerDocument.defaultView.devicePixelRatio = 1.5;
  drawCanvas(canvas, []);
  assert.deepEqual([canvas.width, canvas.height], [480, 540]);
  assert.deepEqual(calls[2], ["setTransform", 1, 0, 0, 1, 0, 90]);
  assert.deepEqual(calls.at(-2), ["fillRect", 0, 0, 480, 360, "#0c0e14"]);
});

test("host commands retain their order, colors, dimensions and text origins", () => {
  const { canvas, calls } = surface(480, 360, 1);
  const ink = "#feab30";
  const fill = "#2881ff80";
  drawCanvas(canvas, [
    ["rect", 5, 6, -7, 8, fill],
    ["line", 1, 2, 3, 4, ink, 1.5],
    ["circle", 40, 60, -8, fill],
    ["ring", 50, 70, 9, ink, 3],
    ["polyline", [0, 10, 20, 30], ink, 2],
    ["polygon", [0, 0, 0, 5, 10, 10], fill],
    ["text", 4, 8, "a\r\nb", ink, 10],
  ]);
  assert.deepEqual(calls.slice(7), [
    ["fillRect", 5, 6, -7, 8, fill],
    ["beginPath"], ["moveTo", 1, 2], ["lineTo", 3, 4], ["stroke", ink, 1.5],
    ["beginPath"], ["arc", 40, 60, 8, 0, 2 * Math.PI], ["fill", fill],
    ["beginPath"], ["arc", 50, 70, 9, 0, 2 * Math.PI], ["stroke", ink, 3],
    ["beginPath"], ["moveTo", 0, 10], ["lineTo", 20, 30], ["stroke", ink, 2],
    ["beginPath"], ["moveTo", 0, 0], ["lineTo", 0, 5], ["lineTo", 10, 10],
    ["closePath"], ["fill", fill],
    ["fillText", "a", 4, 8, ink, "10px system-ui, sans-serif", "top"],
    ["fillText", "b", 4, 20, ink, "10px system-ui, sans-serif", "top"],
    ["restore"],
  ]);
});
