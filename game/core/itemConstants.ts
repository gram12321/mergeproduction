import type { ItemKind } from './boardTypes.ts';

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

