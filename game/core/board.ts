import { BOARD_COLUMNS, BOARD_ROWS, NEXT_ITEM } from './boardConstants.ts';
import type { Board, MoveResult } from './boardTypes.ts';

export function createInitialBoard(): Board {
  const board: Board = Array(BOARD_COLUMNS * BOARD_ROWS).fill(null);
  board[0] = 'grain';
  board[1] = 'grain';
  return board;
}

export function spawnGrain(board: Board): Board {
  const nextBoard = board.slice();
  const emptyIndex = nextBoard.indexOf(null);
  if (emptyIndex !== -1) {
    nextBoard[emptyIndex] = 'grain';
  }
  return nextBoard;
}

export function performMove(board: Board, from: number, to: number): MoveResult {
  const nextBoard = board.slice();
  const invalid = (): MoveResult => ({ board: nextBoard, outcome: 'invalid', item: null });

  if (
    !Number.isInteger(from) || !Number.isInteger(to) ||
    from < 0 || from >= board.length || to < 0 || to >= board.length ||
    from === to
  ) {
    return invalid();
  }

  const source = board[from];
  const target = board[to];
  if (source == null) {
    return invalid();
  }
  if (target === null) {
    nextBoard[from] = null;
    nextBoard[to] = source;
    return { board: nextBoard, outcome: 'move', item: source };
  }
  const merged = source === target ? NEXT_ITEM[source] : undefined;
  if (merged === undefined) {
    return invalid();
  }
  nextBoard[from] = null;
  nextBoard[to] = merged;
  return { board: nextBoard, outcome: 'merge', item: merged };
}
