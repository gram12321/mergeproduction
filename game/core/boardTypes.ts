export type ItemKind =
  | 'grain' | 'flour' | 'bread' | 'cake' | 'pastry' | 'sweetbread'
  | 'sugarcane' | 'sugar' | 'syrup' | 'candy' | 'caramel'
  | 'ironOre' | 'ironIngot' | 'steel' | 'metalPart' | 'machine'
  | 'coal' | 'coke' | 'fuelBriquette' | 'industrialFuel' | 'battery'
  | 'coin' | 'diamond';
export type SpawnerKind = 'farm' | 'plantation' | 'mine';
export type MergeMode = 'craft' | 'bundle';
export type SizeLevel = 1 | 2 | 3 | 4 | 5 | 6;

export type Item = { kind: 'item'; type: ItemKind; level: number; sizeLevel: SizeLevel };
export type Spawner = { kind: 'spawner'; type: SpawnerKind; level: number; charges: number; nextRechargeAt: number | null };
export type BoardEntity = Item | Spawner;
export type Board = (BoardEntity | null)[];

export type MergeHint = {
  outcome: 'merge' | 'multi-merge';
  item: Item;
  participants: number[];
};

export type MoveResult = {
  board: Board;
  outcome: 'move' | 'merge' | 'multi-merge' | 'invalid';
  item: Item | null;
  participants?: number[];
  bonusIndex?: number;
};
