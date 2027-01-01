import { BONUS_ITEM_DEFINITIONS, BONUS_SPAWN_CHANCE_BY_LINE, BONUS_SPAWN_CHANCE_PER_SIZE, BONUS_SPAWN_CHANCE_PER_TIER, CRAFT_RECIPES, ITEM_DEFINITIONS } from './itemConstants.ts';
import { BOARD_COLUMNS, BOARD_ROWS, MAX_SIZE_LEVEL, SIZE_VALUE_MULTIPLIERS } from './gameConstants.ts';
import { MAX_SPAWNER_LEVEL, SPAWNER_DEFINITIONS } from './spawnerConstants.ts';
import type { Board, BoardEntity, Item, MergeHint, MergeMode, MoveResult, SizeLevel, Spawner } from './boardTypes.ts';
import { getSpawnerDefinition, rechargeSpawner } from './spawners.ts';

export function createInitialBoard(): Board {
  const board: Board = Array(BOARD_COLUMNS * BOARD_ROWS).fill(null);
  board[0] = { kind: 'spawner', type: 'farm', level: SPAWNER_DEFINITIONS.farm.level, charges: SPAWNER_DEFINITIONS.farm.maxCharges, nextRechargeAt: null };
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

export function getItemName(item: Pick<Item, 'type' | 'sizeLevel'>): string {
  return ITEM_DEFINITIONS[item.type].names[item.sizeLevel - 1] ?? ITEM_DEFINITIONS[item.type].names[0];
}

export function getItemValue(item: Pick<Item, 'type' | 'sizeLevel'>): number {
  const baseValue = ITEM_DEFINITIONS[item.type].baseValue;
  return baseValue * SIZE_VALUE_MULTIPLIERS[item.sizeLevel - 1];
}

export function getRecipeProfit(recipe: (typeof CRAFT_RECIPES)[number], sizeLevel: SizeLevel): number {
  const outputValue = getItemValue({ type: recipe.result, sizeLevel });
  const inputValue = recipe.ingredients.reduce((total, ingredient) =>
    total + getItemValue({ type: ingredient, sizeLevel }), 0);
  return outputValue - inputValue;
}

export function getBonusSpawnChance(item: Pick<Item, 'type' | 'sizeLevel'>): number {
  const definition = ITEM_DEFINITIONS[item.type];
  return BONUS_SPAWN_CHANCE_BY_LINE[definition.line]
    + (definition.level - 1) * BONUS_SPAWN_CHANCE_PER_TIER
    + (item.sizeLevel - 1) * BONUS_SPAWN_CHANCE_PER_SIZE;
}

export function sellItem(board: Board, index: number): { board: Board; value: number; item: Item } | null {
  const item = board[index];
  if (!item || !isItem(item)) return null;
  const nextBoard = board.slice();
  nextBoard[index] = null;
  return { board: nextBoard, value: getItemValue(item), item };
}

function adjacentIndices(index: number, boardLength: number): number[] {
  const candidates = [index - BOARD_COLUMNS, index + BOARD_COLUMNS,
    index % BOARD_COLUMNS > 0 ? index - 1 : -1,
    index % BOARD_COLUMNS < BOARD_COLUMNS - 1 ? index + 1 : -1];
  return candidates.filter(candidate => candidate >= 0 && candidate < boardLength);
}

function matchRecipe(board: Board, from: number, to: number, source: Item, target: Item) {
  for (const recipe of CRAFT_RECIPES) {
    if (ITEM_DEFINITIONS[recipe.result].level <= Math.max(source.level, target.level)) continue;
    if (source.sizeLevel !== target.sizeLevel) continue;
    const ingredients = [...recipe.ingredients];
    const sourceIndex = ingredients.indexOf(source.type);
    if (sourceIndex === -1) continue;
    ingredients.splice(sourceIndex, 1);
    const targetIndex = ingredients.indexOf(target.type);
    if (targetIndex === -1) continue;
    ingredients.splice(targetIndex, 1);
    const participants = [from, to];
    const used = new Set(participants);
    let complete = true;
    for (const needed of ingredients) {
      const neighbor = adjacentIndices(to, board.length).find(index => {
        const candidate = board[index];
        return !used.has(index) && candidate?.kind === 'item' && candidate.type === needed && candidate.sizeLevel === source.sizeLevel;
      });
      if (neighbor === undefined) {
        complete = false;
        break;
      }
      used.add(neighbor);
      participants.push(neighbor);
    }
    if (complete) return { recipe, participants };
  }
  return null;
}

export function performMove(board: Board, from: number, to: number, random: () => number = Math.random, mode: MergeMode = 'craft'): MoveResult {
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
  if (source == null) return invalid();
  if (target === null) {
    nextBoard[from] = null;
    nextBoard[to] = source;
    return { board: nextBoard, outcome: 'move', item: isItem(source) ? source : null };
  }
  if (source.kind === 'spawner' || target.kind === 'spawner') {
    if (source.kind !== 'spawner' || target.kind !== 'spawner' || source.type !== target.type || source.level !== target.level || source.level >= MAX_SPAWNER_LEVEL) return invalid();
    const definition = getSpawnerDefinition(source.type, source.level + 1);
    const charges = Math.min(source.charges + target.charges, definition.maxCharges);
    const deadlines = [source.nextRechargeAt, target.nextRechargeAt].filter((deadline): deadline is number => deadline !== null);
    nextBoard[from] = null;
    nextBoard[to] = {
      ...target,
      level: source.level + 1,
      charges,
      nextRechargeAt: charges >= definition.maxCharges || deadlines.length === 0 ? null : Math.min(...deadlines),
    };
    return { board: nextBoard, outcome: 'merge', item: null, participants: [from, to] };
  }
  if (!isItem(source) || !isItem(target) || source.sizeLevel !== target.sizeLevel) return invalid();

  let merged: Item;
  let participants: number[];
  let outcome: MoveResult['outcome'] = 'merge';
  const craft = mode === 'craft' ? matchRecipe(board, from, to, source, target) : null;
  if (mode === 'bundle') {
    if (source.type !== target.type || source.sizeLevel >= MAX_SIZE_LEVEL) return invalid();
    merged = { kind: 'item', type: source.type, level: source.level, sizeLevel: (source.sizeLevel + 1) as SizeLevel };
    participants = [from, to];
  } else if (craft) {
    merged = { kind: 'item', type: craft.recipe.result, level: ITEM_DEFINITIONS[craft.recipe.result].level, sizeLevel: source.sizeLevel };
    participants = craft.participants;
    outcome = participants.length > 2 ? 'multi-merge' : 'merge';
  } else {
    return invalid();
  }

  for (const index of participants) nextBoard[index] = null;
  nextBoard[to] = merged;
  const bonusChance = getBonusSpawnChance(merged);
  if (random() < bonusChance) {
    const totalWeight = BONUS_ITEM_DEFINITIONS.reduce((total, entry) => total + entry.weight, 0);
    let threshold = random() * totalWeight;
    const selected = BONUS_ITEM_DEFINITIONS.find((entry) => {
      threshold -= entry.weight;
      return threshold < 0;
    }) ?? BONUS_ITEM_DEFINITIONS[BONUS_ITEM_DEFINITIONS.length - 1];
    const emptyIndex = randomEmptyIndex(nextBoard, random);
    if (emptyIndex !== -1) {
      nextBoard[emptyIndex] = { kind: 'item', type: selected.item, level: ITEM_DEFINITIONS[selected.item].level, sizeLevel: selected.sizeLevel };
      return { board: nextBoard, outcome, item: merged, participants, bonusIndex: emptyIndex };
    }
  }
  return { board: nextBoard, outcome, item: merged, participants };
}


export function findMergeHints(board: Board, mode: MergeMode = 'craft'): MergeHint[] {
  const hints: MergeHint[] = [];
  const seen = new Set<string>();
  for (let from = 0; from < board.length; from++) {
    for (let to = 0; to < board.length; to++) {
      if (from === to) continue;
      const result = performMove(board, from, to, Math.random, mode);
      if ((result.outcome !== 'merge' && result.outcome !== 'multi-merge') || !result.item) continue;
      const participants = result.participants ?? [from, to];
      const key = result.outcome === 'merge'
        ? 'merge:' + Math.min(from, to) + ':' + Math.max(from, to)
        : 'multi:' + to + ':' + participants.slice().sort((a, b) => a - b).join(':');
      if (seen.has(key)) continue;
      seen.add(key);
      hints.push({ outcome: result.outcome, item: result.item, participants });
    }
  }
  return hints;
}
