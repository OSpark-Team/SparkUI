/** Unit-disc coordinates keep the same motion on a small button and on a large preview. */
export class BurstDot {
  angle: number = Math.random() * Math.PI * 2;
  start: number = 0.26 + Math.random() * 0.26;
  end: number = 0.75 + Math.random() * 0.29;
  delay: number = Math.random() * 0.17;
  life: number = 0.45 + Math.random() * 0.38;
  drift: number = 0.24 + Math.random() * 0.72;
  radius: number = 0.009 + Math.pow(Math.random(), 2) * 0.017;
  phase: number = Math.random() * 2 * Math.PI;
}

export function burstDots(count: number): BurstDot[] {
  const dots: BurstDot[] = [];
  const limit = Math.max(0, Math.min(240, Math.round(count)));
  for (let i = 0; i < limit; i++) {
    dots.push(new BurstDot());
  }
  return dots;
}

// Both canvases draw the same trajectories. Only the canvas backing scale differs.
export function drawBurst(ctx: CanvasRenderingContext2D, dots: BurstDot[], time: number,
  color: string, spin: number, size: number, width: number, height: number): void {
  const cx = width / 2;
  const cy = height / 2;
  const radius = Math.min(cx, cy);
  ctx.clearRect(0, 0, width, height);
  if (radius <= 0 || time >= 1) {
    return;
  }
  ctx.save();
  ctx.beginPath();
  ctx.arc(cx, cy, radius, 0, Math.PI * 2);
  ctx.clip();
  ctx.fillStyle = color;
  for (const dot of dots) {
    const t = (time - dot.delay) / dot.life;
    if (t <= 0 || t >= 1) {
      continue;
    }
    const travel = 1 - Math.pow(1 - t, 2.2);
    const angle = dot.angle + spin * dot.drift * (t + travel) / 2;
    const distance = radius * (dot.start + (dot.end - dot.start) * travel);
    const x = cx + Math.cos(angle) * distance;
    const y = cy + Math.sin(angle) * distance;
    const fade = Math.min(1, t / 0.11) * Math.min(1, (1 - t) / 0.42);
    const shimmer = 0.73 + 0.24 * Math.sin(dot.phase + t * 11);
    const r = radius * dot.radius * Math.max(0, size) * (1 - 0.32 * t);
    if (r <= 0) {
      continue;
    }
    ctx.globalAlpha = fade * shimmer * 0.18;
    ctx.beginPath();
    ctx.arc(x, y, r * 2.1, 0, Math.PI * 2);
    ctx.fill();
    ctx.globalAlpha = fade * shimmer;
    ctx.beginPath();
    ctx.arc(x, y, r, 0, Math.PI * 2);
    ctx.fill();
  }
  ctx.restore();
}
