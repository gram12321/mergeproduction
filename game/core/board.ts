import { BOARD_COLUMNS, BOARD_ROWS, ITEM_DEFINITIONS, SPAWNER_DEFINITIONS } from './boardConstants.ts';
import type { Board, BoardEntity, Item, MoveResult, Spawner } from './boardTypes.ts';

export function createInitialBoard(): Board {
  const board: Board = Array(BOARD_COLUMNS * BOARD_ROWS).fill(null);
  board[0] = { kind: 'spawner', type: 'farm', level: SPAWNER_DEFINITIONS.farm.level };
  return board;
}

export function isItem(entity: BoardEntity): entity is Item {
  return entity.kind === 'item';
}

export function spawnFromSpawner(board: Board, index: number): Board {
  const nextBoard = board.slice();
  const spawner = board[index];
  const emptyIndex = nextBoard.indexOf(null);
  if (spawner?.kind === 'spawner' && emptyIndex !== -1) {
    const definition = SPAWNER_DEFINITIONS[spawner.type];
    nextBoard[emptyIndex] = { kind: 'item', type: definition.spawns, level: ITEM_DEFINITIONS[definition.spawns].level };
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
    return { board: nextBoard, outcome: 'move', item: isItem(source) ? source : null };
  }
  if (!isItem(source) || !isItem(target) || source.type !== target.type) return invalid();
  const mergedType = ITEM_DEFINITIONS[source.type].mergesInto;
  if (mergedType === undefined) return invalid();
  const merged: Item = { kind: 'item', type: mergedType, level: ITEM_DEFINITIONS[mergedType].level };
  nextBoard[from] = null;
  nextBoard[to] = merged;
  return { board: nextBoard, outcome: 'merge', item: merged };
}
