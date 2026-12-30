export type Item = 'grain' | 'flour' | 'bread';

export type Board = (Item | null)[];

export type MoveResult = {
  board: Board;
  outcome: 'move' | 'merge' | 'invalid';
  item: Item | null;
};
