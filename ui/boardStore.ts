import { create } from 'zustand';
import { createInitialBoard, performMove, spawnGrain, type Board } from '../game/core';

type DropOffset = { x: number; y: number };
type Feedback = { from: number; to: number; outcome: 'move' | 'merge'; offset?: DropOffset };

type BoardState = {
  board: Board;
  selected: number | null;
  message: string;
  notice: number;
  feedback: Feedback | null;
  select: (index: number) => void;
  move: (from: number, to: number, offset?: DropOffset) => void;
  spawn: () => void;
  reset: () => void;
};

export const useBoardStore = create<BoardState>((set, get) => ({
  board: createInitialBoard(),
  selected: null,
  message: 'Choose an item or add grain to the counter.',
  notice: 0,
  feedback: null,
  select: (index) => {
    const { board, selected, notice } = get();
    if (selected === null) {
      if (board[index] === null) {
        set({ message: 'Choose an item first, or add grain.', notice: notice + 1 });
      } else {
        set({ selected: index, feedback: null, message: `${board[index]} selected. Choose a destination.`, notice: notice + 1 });
      }
    } else if (selected === index) {
      set({ selected: null, message: 'Selection cleared.', notice: notice + 1 });
    } else {
      get().move(selected, index);
    }
  },
  move: (from, to, offset) => {
    const { board, notice } = get();
    const result = performMove(board, from, to);
    const message = result.outcome === 'merge'
      ? `Merged! Made ${result.item}.`
      : result.outcome === 'move'
        ? `Moved ${result.item}.`
        : 'That move is not available. Try an empty space or a matching item.';
    set({ board: result.board, selected: null, message, notice: notice + 1, feedback: result.outcome === 'invalid' ? null : { from, to, outcome: result.outcome, offset } });
  },
  spawn: () => {
    const { board, notice } = get();
    const next = spawnGrain(board);
    const added = next.some((item, index) => item !== board[index]);
    const full = next.every((item) => item !== null);
    set({ board: next, selected: null, feedback: null, message: added ? `Added grain to the first empty space.${full ? ' The counter is full; merge items to make room.' : ''}` : 'The board is full. Merge items to make room.', notice: notice + 1 });
  },
  reset: () => set((state) => ({ board: createInitialBoard(), selected: null, feedback: null, message: 'Board reset. Choose an item or add grain.', notice: state.notice + 1 })),
}));
