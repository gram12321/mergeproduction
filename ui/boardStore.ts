import { create } from 'zustand';
import { createInitialBoard, performMove, purchaseSpawner, sellItem, spawnFromSpawner, type Board, type SpawnerKind } from '../game/core/index.ts';

type DropOffset = { x: number; y: number };
type Feedback = { from: number; to: number; outcome: 'move' | 'merge'; offset?: DropOffset };

type BoardState = {
  board: Board;
  balance: number;
  pending: ReturnType<typeof purchaseSpawner>;
  buy: (type: SpawnerKind) => void;
  finishPurchase: () => void;
  selected: number | null;
  message: string;
  notice: number;
  feedback: Feedback | null;
  select: (index: number) => void;
  move: (from: number, to: number, offset?: DropOffset) => void;
  activateSpawner: (index: number) => void;
  sellSelected: () => void;
};

export const useBoardStore = create<BoardState>((set, get) => ({
  board: createInitialBoard(),
  balance: 0,
  pending: null,
  buy: (type) => {
    const { pending, board, balance } = get();
    if (pending) return;
    const purchase = purchaseSpawner(board, balance, type);
    if (!purchase) return;
    set({ pending: purchase, balance: purchase.balance, selected: null, feedback: null });
  },
  finishPurchase: () => {
    const { pending, notice } = get();
    if (!pending) return;
    set({ board: pending.board, pending: null, selected: pending.index, notice: notice + 1,
      message: `New ${pending.type} placed! Double-tap it to produce an item.` });
  },
  selected: null,
  message: 'Move items to merge them, or double-tap the farm to produce grain.',
  notice: 0,
  feedback: null,
  select: (index) => {
    const { board, selected, notice, pending } = get();
    if (pending) return;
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
    const { board, notice, pending } = get();
    if (pending) return;
    const result = performMove(board, from, to);
    const message = result.outcome === 'merge'
      ? `Merged! Made ${result.item}.`
      : result.outcome === 'move'
        ? `Moved ${result.item?.type ?? 'item'}.`
        : 'That move is not available. Try an empty space or a matching item.';
    set({ board: result.board, selected: null, message, notice: notice + 1, feedback: result.outcome === 'invalid' ? null : { from, to, outcome: result.outcome, offset } });
  },
  activateSpawner: (index) => {
    const { board, notice, pending } = get();
    if (pending) return;
    const next = spawnFromSpawner(board, index);
    const added = next.find((entity, slot) => entity !== board[slot]);
    set({ board: next, selected: null, feedback: null, message: added ? `Produced ${added.type}.` : 'The counter is full. Merge items to make room.', notice: notice + 1 });
  },
  sellSelected: () => {
    const { board, selected, balance, notice } = get();
    if (selected === null) return;
    const sale = sellItem(board, selected);
    if (!sale) return;
    set({ board: sale.board, balance: balance + sale.value, selected: null, feedback: null, message: `Sold ${sale.item.type} for ${sale.value} coins.`, notice: notice + 1 });
  },
}));
