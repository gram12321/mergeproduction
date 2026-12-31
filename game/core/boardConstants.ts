import type { ItemKind, SpawnerKind } from './boardTypes.ts';

export const BOARD_COLUMNS = 4;
export const BOARD_ROWS = 5;

export const SPAWNER_PRICES: Readonly<Record<SpawnerKind, number>> = Object.freeze({
  farm: 10,
  plantation: 30,
  mine: 100,
});

export const SIZE_UNIT_COUNTS = [1, 2, 4, 8, 16, 32] as const;
export const SIZE_VALUE_MULTIPLIERS = [1, 3, 10, 36, 136, 528] as const;
export const MAX_SIZE_LEVEL = SIZE_VALUE_MULTIPLIERS.length;

type ItemLine = 'farm' | 'plantation' | 'mine-metal' | 'mine-fuel' | 'currency' | 'gems';
type ItemDefinition = {
  level: number;
  line: ItemLine;
  names: readonly [string, string, string, string, string, string];
  baseValue: number;
};

export const ITEM_DEFINITIONS: Readonly<Record<ItemKind, ItemDefinition>> = Object.freeze({
  grain: { level: 1, line: 'farm', names: ['Grain', 'Grain Stack', 'Grain Bale', 'Grain Wagon', 'Grain Freight', 'Grain Train'], baseValue: 1 },
  flour: { level: 2, line: 'farm', names: ['Flour', 'Flour Sack', 'Flour Crate', 'Flour Cart', 'Flour Pallet', 'Flour Shipment'], baseValue: 3 },
  bread: { level: 3, line: 'farm', names: ['Bread', 'Bread Basket', 'Bread Crate', 'Bread Cart', 'Bread Rack', 'Bread Display'], baseValue: 8 },
  cake: { level: 4, line: 'farm', names: ['Cake', 'Cake Box', 'Cake Case', 'Cake Cart', 'Cake Stand', 'Cake Display'], baseValue: 18 },
  pastry: { level: 5, line: 'farm', names: ['Pastry', 'Pastry Box', 'Pastry Crate', 'Pastry Cart', 'Pastry Tray', 'Pastry Display'], baseValue: 31 },
  sweetbread: { level: 4, line: 'farm', names: ['Sweetbread', 'Sweetbread Basket', 'Sweetbread Crate', 'Sweetbread Cart', 'Sweetbread Tray', 'Sweetbread Display'], baseValue: 23 },

  sugarcane: { level: 1, line: 'plantation', names: ['Sugarcane', 'Cane Bundle', 'Cane Bale', 'Cane Wagon', 'Cane Load', 'Cane Train'], baseValue: 1 },
  sugar: { level: 2, line: 'plantation', names: ['Sugar', 'Sugar Bag', 'Sugar Sack', 'Sugar Crate', 'Sugar Pallet', 'Sugar Shipment'], baseValue: 3 },
  syrup: { level: 3, line: 'plantation', names: ['Syrup Jar', 'Syrup Pair', 'Syrup Case', 'Syrup Barrel', 'Syrup Vat', 'Syrup Tank'], baseValue: 8 },
  candy: { level: 4, line: 'plantation', names: ['Candy', 'Candy Bag', 'Candy Box', 'Candy Carton', 'Candy Tray', 'Candy Display'], baseValue: 19 },
  caramel: { level: 5, line: 'plantation', names: ['Caramel Piece', 'Caramel Bag', 'Caramel Box', 'Caramel Crate', 'Caramel Tray', 'Caramel Display'], baseValue: 42 },

  ironOre: { level: 1, line: 'mine-metal', names: ['Iron Ore', 'Ore Stack', 'Ore Cart', 'Ore Wagon', 'Ore Pallet', 'Ore Train'], baseValue: 1 },
  ironIngot: { level: 2, line: 'mine-metal', names: ['Iron Ingot', 'Ingot Pair', 'Ingot Crate', 'Ingot Pallet', 'Ingot Load', 'Ingot Shipment'], baseValue: 3 },
  steel: { level: 3, line: 'mine-metal', names: ['Steel Bar', 'Steel Bundle', 'Steel Crate', 'Steel Load', 'Steel Pallet', 'Steel Shipment'], baseValue: 7 },
  metalPart: { level: 4, line: 'mine-metal', names: ['Metal Part', 'Parts Box', 'Parts Crate', 'Parts Pallet', 'Parts Rack', 'Parts Shipment'], baseValue: 18 },
  machine: { level: 5, line: 'mine-metal', names: ['Machine', 'Machine Kit', 'Machine Crate', 'Machine Shipment', 'Machine Line', 'Machine Plant'], baseValue: 41 },

  coal: { level: 1, line: 'mine-fuel', names: ['Coal Lump', 'Coal Stack', 'Coal Sack', 'Coal Cart', 'Coal Wagon', 'Coal Train'], baseValue: 1 },
  coke: { level: 2, line: 'mine-fuel', names: ['Coke Lump', 'Coke Stack', 'Coke Sack', 'Coke Cart', 'Coke Wagon', 'Coke Train'], baseValue: 3 },
  fuelBriquette: { level: 3, line: 'mine-fuel', names: ['Fuel Briquette', 'Briquette Pack', 'Fuel Crate', 'Fuel Cart', 'Fuel Pallet', 'Fuel Shipment'], baseValue: 8 },
  industrialFuel: { level: 4, line: 'mine-fuel', names: ['Industrial Fuel', 'Fuel Drum', 'Fuel Shipment', 'Fuel Train', 'Fuel Tank', 'Fuel Depot'], baseValue: 19 },
  battery: { level: 5, line: 'mine-fuel', names: ['Battery', 'Battery Pack', 'Battery Crate', 'Power Bank', 'Battery Rack', 'Power Station'], baseValue: 42 },

  coin: { level: 1, line: 'currency', names: ['Coin', 'Coin Stack', 'Coin Purse', 'Coin Bag', 'Coin Chest', 'Coin Vault'], baseValue: 1 },
  diamond: { level: 1, line: 'gems', names: ['Diamond', 'Diamond Pair', 'Diamond Cluster', 'Diamond Crate', 'Diamond Chest', 'Diamond Vault'], baseValue: 8 },
});

export type CraftRecipe = { ingredients: readonly ItemKind[]; result: ItemKind };

export const CRAFT_RECIPES: readonly CraftRecipe[] = Object.freeze([
  { ingredients: ['grain', 'grain'], result: 'flour' },
  { ingredients: ['flour', 'flour'], result: 'bread' },
  { ingredients: ['flour', 'sugar', 'syrup'], result: 'cake' },
  { ingredients: ['cake', 'syrup'], result: 'pastry' },
  { ingredients: ['bread', 'sugar', 'syrup'], result: 'sweetbread' },

  { ingredients: ['sugarcane', 'sugarcane'], result: 'sugar' },
  { ingredients: ['sugar', 'sugar'], result: 'syrup' },
  { ingredients: ['syrup', 'syrup'], result: 'candy' },
  { ingredients: ['candy', 'candy'], result: 'caramel' },

  { ingredients: ['ironOre', 'ironOre'], result: 'ironIngot' },
  { ingredients: ['ironIngot', 'coal'], result: 'steel' },
  { ingredients: ['steel', 'steel'], result: 'metalPart' },
  { ingredients: ['metalPart', 'metalPart'], result: 'machine' },

  { ingredients: ['coal', 'coal'], result: 'coke' },
  { ingredients: ['coke', 'coke'], result: 'fuelBriquette' },
  { ingredients: ['fuelBriquette', 'fuelBriquette'], result: 'industrialFuel' },
  { ingredients: ['industrialFuel', 'industrialFuel'], result: 'battery' },
]);

export const BONUS_SPAWN_CHANCE_BY_LINE: Readonly<Record<ItemLine, number>> = Object.freeze({
  farm: 0.005,
  plantation: 0.0075,
  'mine-metal': 0.015,
  'mine-fuel': 0.015,
  currency: 0.02,
  gems: 0.025,
});
export const BONUS_SPAWN_CHANCE_PER_TIER = 0.005;
export const BONUS_SPAWN_CHANCE_PER_SIZE = 0.005;
export const BONUS_ITEM_DEFINITIONS = Object.freeze([
  { item: 'coin' as const, sizeLevel: 1 as const, weight: 32 },
  { item: 'coin' as const, sizeLevel: 2 as const, weight: 16 },
  { item: 'coin' as const, sizeLevel: 3 as const, weight: 8 },
  { item: 'coin' as const, sizeLevel: 4 as const, weight: 4 },
  { item: 'coin' as const, sizeLevel: 5 as const, weight: 2 },
  { item: 'coin' as const, sizeLevel: 6 as const, weight: 1 },
  { item: 'diamond' as const, sizeLevel: 1 as const, weight: 4 },
  { item: 'diamond' as const, sizeLevel: 2 as const, weight: 2 },
  { item: 'diamond' as const, sizeLevel: 3 as const, weight: 1 },
  { item: 'diamond' as const, sizeLevel: 4 as const, weight: 0.5 },
  { item: 'diamond' as const, sizeLevel: 5 as const, weight: 0.25 },
  { item: 'diamond' as const, sizeLevel: 6 as const, weight: 0.125 },
]);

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
