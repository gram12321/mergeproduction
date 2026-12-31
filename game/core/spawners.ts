import { ITEM_DEFINITIONS } from './itemConstants.ts';
import { SPAWNER_DEFINITIONS, SPAWNER_PRICES } from './spawnerConstants.ts';
import type { Board, Item, Spawner, SpawnerKind } from './boardTypes.ts';

function randomEmptyIndex(board: Board, random: () => number): number {
  const emptyIndices = board.flatMap((entity, index) => entity === null ? [index] : []);
  if (emptyIndices.length === 0) return -1;
  return emptyIndices[Math.floor(random() * emptyIndices.length)];
}

export function getSpawnerDefinition(type: SpawnerKind, level = 1) {
  const base = SPAWNER_DEFINITIONS[type];
  const tier = base.levels[level - 1];
  if (!tier) throw new RangeError(`Unknown ${type} spawner level: ${level}`);
  return { ...tier, spawns: base.spawns };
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

