import type { ItemKind, SpawnerKind } from './boardTypes.ts';

export const SPAWNER_PRICES: Readonly<Record<SpawnerKind, number>> = Object.freeze({
  farm: 10,
  plantation: 30,
  mine: 100,
});

export const SPAWNER_TIER_NAMES: Readonly<Record<SpawnerKind, readonly string[]>> = Object.freeze({
  farm: ['Farm', 'Homestead', 'Estate', 'Manor', 'Agricultural Estate'],
  plantation: ['Plantation', 'Sugar Estate', 'Sugar Mill', 'Refinery', 'Sugarworks'],
  mine: ['Mine', 'Quarry', 'Deep Mine', 'Mining Complex', 'Industrial Mine'],
});

const BASE_SPAWNERS: Readonly<Record<SpawnerKind, { maxCharges: number; rechargeIntervalMs: number; spawns: readonly { item: ItemKind; weight: number }[] }>> = Object.freeze({
  farm: { maxCharges: 8, rechargeIntervalMs: 30_000, spawns: [{ item: 'grain', weight: 1 }] },
  plantation: { maxCharges: 5, rechargeIntervalMs: 60_000, spawns: [{ item: 'sugarcane', weight: 1 }] },
  mine: { maxCharges: 3, rechargeIntervalMs: 120_000, spawns: [{ item: 'ironOre', weight: 50 }, { item: 'coal', weight: 49 }, { item: 'diamond', weight: 1 }] },
});

export const MAX_SPAWNER_LEVEL = 5;
type SpawnerTier = { level: number; name: string; maxCharges: number; rechargeIntervalMs: number };
type SpawnerDefinition = { level: number; maxCharges: number; rechargeIntervalMs: number; spawns: readonly { item: ItemKind; weight: number }[]; levels: readonly SpawnerTier[] };

function createSpawnerDefinition(type: SpawnerKind): SpawnerDefinition {
  const base = BASE_SPAWNERS[type];
  return Object.freeze({
    ...base,
    level: 1,
    levels: Object.freeze(Array.from({ length: MAX_SPAWNER_LEVEL }, (_, index) => ({
      level: index + 1,
      name: SPAWNER_TIER_NAMES[type][index],
      maxCharges: base.maxCharges + index,
      rechargeIntervalMs: Math.round(base.rechargeIntervalMs * (1 - 0.1 * index)),
    }))),
  });
}

export const SPAWNER_DEFINITIONS: Readonly<Record<SpawnerKind, SpawnerDefinition>> = Object.freeze({
  farm: createSpawnerDefinition('farm'),
  plantation: createSpawnerDefinition('plantation'),
  mine: createSpawnerDefinition('mine'),
});
