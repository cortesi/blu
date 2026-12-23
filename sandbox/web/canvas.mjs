const WIDTH = 480;
const HEIGHT = 360;

// CSS sets the available size. Keep the stage in logical coordinates so
// points, fonts and strokes all scale together, including on HiDPI screens.
export function drawCanvas(canvas, draw = []) {
  const bounds = canvas.getBoundingClientRect();
  if (!bounds.width || !bounds.height) return;
  const ratio =
    canvas.ownerDocument?.defaultView?.devicePixelRatio || globalThis.devicePixelRatio || 1;
  const width = Math.max(1, Math.round(bounds.width * ratio));
  const height = Math.max(1, Math.round(bounds.height * ratio));
  if (canvas.width !== width) canvas.width = width;
  if (canvas.height !== height) canvas.height = height;

  const scale = Math.min(width / WIDTH, height / HEIGHT);
  const left = Math.round((width - WIDTH * scale) / 2);
  const top = Math.round((height - HEIGHT * scale) / 2);
  const ctx = canvas.getContext("2d");
  ctx.clearRect(0, 0, width, height);
  ctx.save();
  try {
    ctx.setTransform(scale, 0, 0, scale, left, top);
    ctx.beginPath();
    ctx.rect(0, 0, WIDTH, HEIGHT);
    ctx.clip();
    ctx.lineJoin = "round";
    ctx.textAlign = "left";
    ctx.textBaseline = "top";
    // Each snapshot starts on a fresh opaque background. The host drops
    // earlier commands on clear, which can itself be translucent.
    ctx.fillStyle = "#0c0e14";
    ctx.fillRect(0, 0, WIDTH, HEIGHT);
    for (const command of draw) paint(ctx, command);
  } finally {
    ctx.restore();
  }
}

function stroke(ctx, color, width) {
  ctx.strokeStyle = color;
  ctx.lineWidth = width;
  ctx.stroke();
}

function paint(ctx, command) {
  switch (command[0]) {
    case "clear":
      ctx.fillStyle = command[1];
      ctx.fillRect(0, 0, WIDTH, HEIGHT);
      break;
    case "rect": {
      const [, x, y, w, h, color] = command;
      ctx.fillStyle = color;
      ctx.fillRect(x, y, w, h);
      break;
    }
    case "line": {
      const [, x1, y1, x2, y2, color, width] = command;
      ctx.beginPath();
      ctx.moveTo(x1, y1);
      ctx.lineTo(x2, y2);
      stroke(ctx, color, width);
      break;
    }
    case "circle":
    case "ring": {
      const [op, x, y, radius, color, width] = command;
      ctx.beginPath();
      ctx.arc(x, y, Math.abs(radius), 0, Math.PI * 2);
      if (op === "ring") stroke(ctx, color, width);
      else {
        ctx.fillStyle = color;
        ctx.fill();
      }
      break;
    }
    case "polygon":
    case "polyline": {
      const [op, points, color, width] = command;
      ctx.beginPath();
      ctx.moveTo(points[0], points[1]);
      for (let i = 2; i < points.length; i += 2) ctx.lineTo(points[i], points[i + 1]);
      if (op === "polyline") stroke(ctx, color, width);
      else {
        ctx.closePath();
        ctx.fillStyle = color;
        ctx.fill();
      }
      break;
    }
    case "text": {
      const [, x, y, text, color, size] = command;
      ctx.fillStyle = color;
      ctx.font = `${size}px system-ui, sans-serif`;
      let top = y;
      for (const line of text.split(/\r?\n/)) {
        if (top >= HEIGHT) break;
        if (line && top + size * 1.2 > 0) ctx.fillText(line, x, top);
        top += size * 1.2;
      }
      break;
    }
  }
}
