import { create } from 'zustand';
import { createInitialBoard, performMove, spawnFromSpawner, type Board } from '../game/core';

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
  activateSpawner: (index: number) => void;
  reset: () => void;
};

export const useBoardStore = create<BoardState>((set, get) => ({
  board: createInitialBoard(),
  selected: null,
  message: 'Move items to merge them, or double-tap the farm to produce grain.',
  notice: 0,
  feedback: null,
  select: (index) => {
    const { board, selected, notice } = get();
    if (selected === null) {
      if (board[index] === null) {
        set({ message: 'Choose an item first, or double-tap the farm to produce grain.', notice: notice + 1 });
      } else {
        set({ selected: index, feedback: null, message: `${board[index]?.type} selected. Choose a destination.`, notice: notice + 1 });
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
  activateSpawner: (index) => {
    const { board, notice } = get();
    const next = spawnFromSpawner(board, index);
    const added = next.some((entity, slot) => entity !== board[slot]);
    set({ board: next, selected: null, feedback: null, message: added ? 'Farm produced grain.' : 'The counter is full. Merge items to make room.', notice: notice + 1 });
  },
  reset: () => set((state) => ({ board: createInitialBoard(), selected: null, feedback: null, message: 'Board reset. Double-tap the farm to produce grain.', notice: state.notice + 1 })),
}));
