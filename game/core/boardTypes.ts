export type ItemKind = 'grain' | 'flour' | 'bread';
export type SpawnerKind = 'farm';

export type Item = { kind: 'item'; type: ItemKind; level: number };
export type Spawner = { kind: 'spawner'; type: SpawnerKind; level: number };
export type BoardEntity = Item | Spawner;
export type Board = (BoardEntity | null)[];

export type MoveResult = {
  board: Board;
  outcome: 'move' | 'merge' | 'invalid';
  item: Item | null;
};
