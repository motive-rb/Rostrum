// SPDX-FileCopyrightText: 2026 setdef
// SPDX-License-Identifier: MIT-0

// Stands in for a browser's canvases, which Node hasn't got: each canvas keeps
// the calls to its context and what is set on it, in CALLS, as [canvas, name,
// ...values], with a canvas by its number and a path by its rectangles. draw
// draws a Canvas reel with asobi's player, loaded after this file, on canvas 0.
const CALLS = [];
let made = 0;

class Path2D {
  steps = [];
  rect(...box) { this.steps.push(box); }
}

const plain = (value) => value instanceof OffscreenCanvas ? { canvas: value.number } : value instanceof Path2D ? value.steps : value;

// A font's lines are as far from its baseline as its size is large, and its letters
// have ink as far as they are wide, half to each side.
const context = (canvas) => new Proxy({
  canvas,
  measureText(text) {
    const [, size] = /([\d.]+)px/.exec(this.font);
    return {
      width: 10 * text.length, fontBoundingBoxAscent: 0.93 * size, fontBoundingBoxDescent: 0.24 * size,
      actualBoundingBoxLeft: 5 * text.length, actualBoundingBoxRight: 5 * text.length, actualBoundingBoxAscent: 0.7 * size, actualBoundingBoxDescent: 0,
    };
  },
  getImageData: () => ({ data: [0, 0, 0, 1] }),
}, {
  get: (kept, name) => name in kept ? kept[name] : (...values) => { CALLS.push([canvas.number, name, ...values.map(plain)]); },
  set: (kept, name, value) => { kept[name] = value; CALLS.push([canvas.number, name, value]); return true; },
});

class OffscreenCanvas {
  constructor(width, height) { Object.assign(this, { number: made++, width, height }); this.context = context(this); }
  getContext() { return this.context; }
}

const draw = (reel, width, height) => {
  AsobiPaint.prepare(reel).draw(new OffscreenCanvas(width, height).getContext(), width, height);
  return CALLS;
};

Object.assign(globalThis, { Path2D, OffscreenCanvas, draw });
