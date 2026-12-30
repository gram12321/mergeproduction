export type ItemKind = 'grain' | 'flour' | 'bread' | 'sugarcane' | 'iron' | 'coal' | 'coin' | 'purseOfCoins' | 'diamond';
export type SpawnerKind = 'farm' | 'plantation' | 'mine';

export type Item = { kind: 'item'; type: ItemKind; level: number };
export type Spawner = { kind: 'spawner'; type: SpawnerKind; level: number };
export type BoardEntity = Item | Spawner;
export type Board = (BoardEntity | null)[];

export type MoveResult = {
  board: Board;
  outcome: 'move' | 'merge' | 'invalid';
  item: Item | null;
};
