import { BOARD_COLUMNS, BOARD_ROWS } from '../game/core/index.ts';

export type BoardRect = { x: number; y: number; width: number };

export function dragPoint(rect: BoardRect, pageX: number, pageY: number) {
  const size = rect.width / BOARD_COLUMNS;
  const x = pageX - rect.x;
  const y = pageY - rect.y;
  const col = Math.floor(x / size);
  const row = Math.floor(y / size);
  const inside = col >= 0 && col < BOARD_COLUMNS && row >= 0 && row < BOARD_ROWS;
  // Raise the sprite above the fingertip, but keep the actual touch as the drop point.
  const position = { x: x - size * 0.5, y: y - size * 0.82 };
  return {
    target: inside ? row * BOARD_COLUMNS + col : null,
    position,
    offset: { x: position.x - col * size, y: position.y - row * size },
  };
}
