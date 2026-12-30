import { BONUS_ITEM_BASE_CHANCE, BONUS_ITEM_DEFINITIONS, BOARD_COLUMNS, BOARD_ROWS, ITEM_DEFINITIONS, SPAWNER_DEFINITIONS, SPAWNER_PRICES } from './boardConstants.ts';
import type { Board, BoardEntity, Item, MoveResult, Spawner, SpawnerKind } from './boardTypes.ts';

export function spawnerOffers(balance: number) {
  return (Object.keys(SPAWNER_PRICES) as SpawnerKind[]).map(type => ({
    type, price: SPAWNER_PRICES[type], affordable: balance >= SPAWNER_PRICES[type],
  }));
}

export function purchaseSpawner(board: Board, balance: number, type: SpawnerKind, random = Math.random) {
  const offer = spawnerOffers(balance).find(entry => entry.type === type);
  if (!offer?.affordable) return null;
  const index = randomEmptyIndex(board, random);
  if (index === -1) return null;
  const next = board.slice();
  next[index] = { kind: 'spawner', type, level: SPAWNER_DEFINITIONS[type].level };
  return { board: next, balance: balance - offer.price, type, index };
}

export function createInitialBoard(): Board {
  const board: Board = Array(BOARD_COLUMNS * BOARD_ROWS).fill(null);
  board[0] = { kind: 'spawner', type: 'farm', level: SPAWNER_DEFINITIONS.farm.level };
  return board;
}

export function isItem(entity: BoardEntity): entity is Item {
  return entity.kind === 'item';
}

function randomEmptyIndex(board: Board, random: () => number): number {
  const emptyIndices = board.flatMap((entity, index) => entity === null ? [index] : []);
  if (emptyIndices.length === 0) return -1;
  return emptyIndices[Math.floor(random() * emptyIndices.length)];
}

export function spawnFromSpawner(board: Board, index: number, random: () => number = Math.random): Board {
  const nextBoard = board.slice();
  const spawner = board[index];
  const emptyIndex = randomEmptyIndex(nextBoard, random);
  if (spawner?.kind === 'spawner' && emptyIndex !== -1) {
    const definition = SPAWNER_DEFINITIONS[spawner.type];
    const roll = random();
    const totalWeight = definition.spawns.reduce((total, outcome) => total + outcome.weight, 0);
    let threshold = roll * totalWeight;
    const selected = definition.spawns.find((outcome) => {
      threshold -= outcome.weight;
      return threshold < 0;
    }) ?? definition.spawns[definition.spawns.length - 1];
    nextBoard[emptyIndex] = { kind: 'item', type: selected.item, level: ITEM_DEFINITIONS[selected.item].level };
  }
  return nextBoard;
}

export function sellItem(board: Board, index: number): { board: Board; value: number; item: Item } | null {
  const item = board[index];
  if (!item || !isItem(item)) return null;
  const nextBoard = board.slice();
  nextBoard[index] = null;
  return { board: nextBoard, value: ITEM_DEFINITIONS[item.type].value, item };
}

export function performMove(board: Board, from: number, to: number, random: () => number = Math.random): MoveResult {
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
  const bonusChance = BONUS_ITEM_BASE_CHANCE * (1 + (ITEM_DEFINITIONS[mergedType].bonusitemsspawn ?? 0));
  if (random() < bonusChance) {
    const totalWeight = BONUS_ITEM_DEFINITIONS.reduce((total, outcome) => total + outcome.weight, 0);
    let threshold = random() * totalWeight;
    const selected = BONUS_ITEM_DEFINITIONS.find((outcome) => {
      threshold -= outcome.weight;
      return threshold < 0;
    }) ?? BONUS_ITEM_DEFINITIONS[BONUS_ITEM_DEFINITIONS.length - 1];
    const emptyIndex = randomEmptyIndex(nextBoard, random);
    if (emptyIndex !== -1) {
      nextBoard[emptyIndex] = { kind: 'item', type: selected.item, level: ITEM_DEFINITIONS[selected.item].level };
    }
  }
  return { board: nextBoard, outcome: 'merge', item: merged };
}
