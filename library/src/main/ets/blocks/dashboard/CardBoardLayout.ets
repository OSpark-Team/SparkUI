export interface CardBoardSize {
  full: boolean;
  /** Height relative to cardHeight. */
  heightScale: number;
}

export interface CardBoardItem {
  /** Stable, unique, non-empty key. */
  id: string;
  title: ResourceStr;
  full?: boolean;
  heightScale?: number;
}

export interface CardSlot {
  x: number;
  y: number;
  width: number;
  height: number;
}

export function boardSlots(items: CardBoardItem[], width: number, height: number, gap: number): CardSlot[] {
  const slots: CardSlot[] = [];
  const half = Math.max(0, (width - gap) / 2);
  let rowHeight = 0;
  let right = false;
  let y = 0;
  for (const item of items) {
    if (item.full && right) {
      y += rowHeight + gap;
      rowHeight = 0;
      right = false;
    }
    const h = Math.max(48, height * (item.heightScale ?? 1));
    rowHeight = Math.max(rowHeight, h);
    slots.push({ x: right ? half + gap : 0, y: y, width: item.full ? width : half, height: h });
    right = !item.full && !right;
    if (!right) {
      y += rowHeight + gap;
      rowHeight = 0;
    }
  }
  return slots;
}

// Hit-test the original layout so a moving placeholder cannot trigger another swap.
export function boardTarget(slots: CardSlot[], x: number, y: number, fullFrom: number = -1): number {
  for (let i = 0; i < slots.length; i++) {
    const slot = slots[i];
    if (y < slot.y || y >= slot.y + slot.height) {
      continue;
    }
    // A full-width card moves past the entire row, including its centre gutter.
    if (fullFrom >= 0) {
      return i > fullFrom && i + 1 < slots.length && slots[i + 1].y === slot.y ? i + 1 : i;
    }
    if (x >= slot.x && x < slot.x + slot.width) {
      return i;
    }
  }
  return -1;
}

export function boardMove(items: CardBoardItem[], from: number, to: number): CardBoardItem[] {
  const next = items.slice();
  next.splice(to, 0, next.splice(from, 1)[0]);
  return next;
}

export function boardVisibleHeight(top: number, height: number): number {
  return Math.max(0, Math.min(height, height + top));
}

export function boardDismiss(dx: number, velocity: number, width: number): boolean {
  return Math.abs(dx) >= width * 0.45 || (Math.abs(dx) > 16 && Math.abs(velocity) > 850 && dx * velocity > 0);
}

// Require a clear advantage over the current preset to avoid chatter at a midpoint.
export function boardSnap(presets: CardBoardSize[], current: number, width: number, height: number,
  half: number, full: number, base: number): number {
  let best = current;
  let distance = Infinity;
  for (let i = 0; i < presets.length; i++) {
    const size = presets[i];
    const dx = width - (size.full ? full : half);
    const dy = height - Math.max(48, base * size.heightScale);
    const score = Math.sqrt(dx * dx + dy * dy) - (i === current ? 16 : 0);
    if (score < distance) {
      distance = score;
      best = i;
    }
  }
  return best;
}

// Pull into a detent near each preset, then allow the edge to move freely again.
export function boardMagnet(value: number, target: number): number {
  const delta = value - target;
  return target + delta * Math.min(1, Math.abs(delta) / 48);
}

export interface BoardEdges {
  x: number;
  y: number;
}

// Lock the touched edges for the entire gesture, including after a row reflows.
export function boardEdges(x: number, y: number, width: number, height: number): BoardEdges {
  const hit = Math.min(18, width / 4, height / 4);
  return {
    x: x <= hit ? -1 : x >= width - hit ? 1 : 0,
    y: y <= hit ? -1 : y >= height - hit ? 1 : 0
  };
}
