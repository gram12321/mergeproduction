import { BONUS_ITEM_DEFINITIONS, BONUS_SPAWN_CHANCE_BY_LINE, BONUS_SPAWN_CHANCE_PER_SIZE, BONUS_SPAWN_CHANCE_PER_TIER, BOARD_COLUMNS, BOARD_ROWS, CRAFT_RECIPES, ITEM_DEFINITIONS, MAX_SIZE_LEVEL, MAX_SPAWNER_LEVEL, SIZE_VALUE_MULTIPLIERS, SPAWNER_DEFINITIONS, SPAWNER_PRICES } from './boardConstants.ts';
import type { Board, BoardEntity, Item, MergeHint, MergeMode, MoveResult, SizeLevel, Spawner, SpawnerKind } from './boardTypes.ts';

export function getSpawnerDefinition(type: SpawnerKind, level = 1) {
  const base = SPAWNER_DEFINITIONS[type];
  const tier = base.levels[level - 1];
  if (!tier) throw new RangeError(`Unknown ${type} spawner level: ${level}`);
  return { ...base, ...tier, spawns: base.spawns };
}

export function getSpawnerName(spawner: Pick<Spawner, 'type' | 'level'>): string {
  return getSpawnerDefinition(spawner.type, spawner.level).name;
}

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
  next[index] = { kind: 'spawner', type, level: SPAWNER_DEFINITIONS[type].level, charges: SPAWNER_DEFINITIONS[type].maxCharges, nextRechargeAt: null };
  return { board: next, balance: balance - offer.price, type, index };
}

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

export function rechargeSpawner(spawner: Spawner, now: number): Spawner {
  const definition = getSpawnerDefinition(spawner.type, spawner.level);
  const charges = Math.min(spawner.charges, definition.maxCharges);
  if (charges >= definition.maxCharges || spawner.nextRechargeAt === null) return { ...spawner, charges, nextRechargeAt: null };
  const elapsedIntervals = Math.floor((now - spawner.nextRechargeAt) / definition.rechargeIntervalMs) + 1;
  if (elapsedIntervals <= 0) return { ...spawner, charges };
  const recharged = Math.min(definition.maxCharges, charges + elapsedIntervals);
  return {
    ...spawner,
    charges: recharged,
    nextRechargeAt: recharged === definition.maxCharges
      ? null
      : spawner.nextRechargeAt + elapsedIntervals * definition.rechargeIntervalMs,
  };
}

function selectSpawnerItem(lineItem: Item['type'], spawnerLevel: number, random: () => number): { item: Item['type']; sizeLevel: Item['sizeLevel'] } {
  const line = ITEM_DEFINITIONS[lineItem].line;
  const outcomes = (Object.keys(ITEM_DEFINITIONS) as Item['type'][]).flatMap(item =>
    ITEM_DEFINITIONS[item].line === line
      ? ITEM_DEFINITIONS[item].names.map((_, sizeIndex) => ({
        item,
        sizeLevel: (sizeIndex + 1) as Item['sizeLevel'],
        weight: 0.5 ** (ITEM_DEFINITIONS[item].level - 1 + sizeIndex) * 1.25 ** ((spawnerLevel - 1) * (ITEM_DEFINITIONS[item].level - 1 + sizeIndex)),
      }))
      : [],
  );
  const totalWeight = outcomes.reduce((total, outcome) => total + outcome.weight, 0);
  let threshold = random() * totalWeight;
  return outcomes.find(outcome => {
    threshold -= outcome.weight;
    return threshold < 0;
  }) ?? outcomes[outcomes.length - 1];
}

export function spawnFromSpawner(board: Board, index: number, random: () => number = Math.random, now = Date.now()): Board {
  const nextBoard = board.slice();
  const source = board[index];
  if (source?.kind !== 'spawner') return nextBoard;
  const spawner = rechargeSpawner(source, now);
  nextBoard[index] = spawner;
  const emptyIndex = spawner.charges > 0 ? randomEmptyIndex(nextBoard, random) : -1;
  if (emptyIndex !== -1) {
    const definition = SPAWNER_DEFINITIONS[spawner.type];
    const roll = random();
    const totalWeight = definition.spawns.reduce((total, outcome) => total + outcome.weight, 0);
    let threshold = roll * totalWeight;
    const selectedLine = definition.spawns.find((outcome) => {
      threshold -= outcome.weight;
      return threshold < 0;
    }) ?? definition.spawns[definition.spawns.length - 1];
    const selected = selectSpawnerItem(selectedLine.item, spawner.level, random);
    nextBoard[emptyIndex] = { kind: 'item', type: selected.item, level: ITEM_DEFINITIONS[selected.item].level, sizeLevel: selected.sizeLevel };
    const remaining = spawner.charges - 1;
    nextBoard[index] = {
      ...spawner,
      charges: remaining,
      nextRechargeAt: remaining === definition.maxCharges ? null : spawner.nextRechargeAt ?? now + definition.rechargeIntervalMs,
    };
  }
  return nextBoard;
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
    nextBoard[from] = null;
    nextBoard[to] = { ...target, level: source.level + 1, charges: Math.min(target.charges, definition.maxCharges) };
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
