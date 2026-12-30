import type { ItemKind, SpawnerKind } from './boardTypes.ts';

export const BOARD_COLUMNS = 4;
export const BOARD_ROWS = 5;

export const ITEM_DEFINITIONS: Readonly<Record<ItemKind, { level: number; mergesInto?: ItemKind }>> = Object.freeze({
  grain: { level: 1, mergesInto: 'flour' },
  flour: { level: 2, mergesInto: 'bread' },
  bread: { level: 3 },
});

export const SPAWNER_DEFINITIONS: Readonly<Record<SpawnerKind, { level: number; spawns: ItemKind }>> = Object.freeze({
  farm: { level: 1, spawns: 'grain' },
});
