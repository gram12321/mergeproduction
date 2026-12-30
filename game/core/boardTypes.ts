export type ItemKind = 'grain' | 'flour' | 'bread' | 'cake' | 'sugarcane' | 'iron' | 'coal' | 'coin' | 'purseOfCoins' | 'diamond';
export type SpawnerKind = 'farm' | 'plantation' | 'mine';

export type Item = { kind: 'item'; type: ItemKind; level: number };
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
