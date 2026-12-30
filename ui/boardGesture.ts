import { dragPoint, type BoardRect } from './dragGeometry.ts';

const DRAG_DISTANCE = 6;

export function createBoardGesture() {
  let press: { source: number; rect: BoardRect; x: number; y: number; dragging: boolean } | null = null;

  function move(x: number, y: number) {
    if (!press) return null;
    if (!press.dragging && Math.hypot(x - press.x, y - press.y) < DRAG_DISTANCE) return null;
    press.dragging = true;
    return dragPoint(press.rect, x, y);
  }

  return {
    begin(source: number, rect: BoardRect, x: number, y: number) {
      press = { source, rect, x, y, dragging: false };
    },
    move,
    end(x: number, y: number) {
      if (!press) return null;
      const { source } = press;
      const point = move(x, y);
      press = null;
      if (!point) return { kind: 'tap' as const, source };
      if (point.target === null || point.target === source) return null;
      return { kind: 'drop' as const, source, target: point.target, offset: point.offset };
    },
    cancel() { press = null; },
  };
}
