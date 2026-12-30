import type { ItemKind, SpawnerKind } from './boardTypes.ts';

export const BOARD_COLUMNS = 4;
export const BOARD_ROWS = 5;

export const SPAWNER_PRICES: Readonly<Record<SpawnerKind, number>> = Object.freeze({
  farm: 10,
  plantation: 30,
  mine: 100,
});

export const ITEM_DEFINITIONS: Readonly<Record<ItemKind, { level: number; value: number; mergesInto?: ItemKind; bonusitemsspawn?: number }>> = Object.freeze({
  //Farm chain
  grain: { level: 1, value: 1, mergesInto: 'flour' },
  flour: { level: 2, value: 3, mergesInto: 'bread', bonusitemsspawn: 1 },
  bread: { level: 3, value: 8, bonusitemsspawn: 1.5 },
  cake: { level: 4, value: 15, bonusitemsspawn: 2 },

  //Plantation chain
  sugarcane: { level: 1, value: 2 },

  //Mine chain
  iron: { level: 1, value: 3 },
  coal: { level: 1, value: 3 },

  //Bonus chain
  coin: { level: 1, value: 1, mergesInto: 'purseOfCoins' },
  purseOfCoins: { level: 1, value: 3, mergesInto: 'diamond' },
  diamond: { level: 3, value: 8 },
});

export const BONUS_ITEM_BASE_CHANCE = 0.01;
export const BONUS_ITEM_DEFINITIONS = Object.freeze([
  { item: 'coin' as const, weight: 4 },
  { item: 'purseOfCoins' as const, weight: 1 },
  { item: 'diamond' as const, weight: 0.1 },
]);

export const SPAWNER_DEFINITIONS: Readonly<Record<SpawnerKind, { level: number; maxCharges: number; rechargeIntervalMs: number; spawns: readonly { item: ItemKind; weight: number }[] }>> = Object.freeze({
  farm: { level: 1, maxCharges: 8, rechargeIntervalMs: 30_000, spawns: [{ item: 'grain', weight: 1 }] },
  plantation: { level: 1, maxCharges: 5, rechargeIntervalMs: 60_000, spawns: [{ item: 'sugarcane', weight: 1 }] },
  mine: { level: 1, maxCharges: 3, rechargeIntervalMs: 120_000, spawns: [{ item: 'iron', weight: 50 }, { item: 'coal', weight: 49 }, { item: 'diamond', weight: 1 }] },
});
