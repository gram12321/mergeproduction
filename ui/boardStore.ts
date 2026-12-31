import { create } from 'zustand';
import type { LocalSave } from '../game/persistence/localSave.ts';

function saveLocalState(save: LocalSave) {
  return import('../game/persistence/localSave.ts').then(module => module.saveLocalState(save));
}
import { createInitialBoard, getItemName, getItemValue, performMove, purchaseSpawner, sellItem, spawnFromSpawner, SPAWNER_DEFINITIONS, type Board, type MergeMode, type SpawnerKind } from '../game/core/index.ts';

type DropOffset = { x: number; y: number };
type Feedback = {
  from: number;
  to: number;
  outcome: 'move' | 'merge' | 'multi-merge';
  offset?: DropOffset;
  inputs?: { index: number; entity: NonNullable<Board[number]> }[];
};

type BoardSound = ReturnType<typeof performMove>['outcome'] | 'spawn' | 'bonus-spawn' | 'fireworks';

type BoardState = {
  sounds: readonly BoardSound[];
  board: Board;
  balance: number;
  persistenceError: string | null;
  restore: (save: LocalSave | null) => void;
  pending: ReturnType<typeof purchaseSpawner>;
  buy: (type: SpawnerKind) => void;
  finishPurchase: () => void;
  selected: number | null;
  message: string;
  notice: number;
  feedback: Feedback | null;
  mergeMode: MergeMode;
  setMergeMode: (mode: MergeMode) => void;
  select: (index: number) => void;
  move: (from: number, to: number, offset?: DropOffset) => void;
  activateSpawner: (index: number) => void;
  sellSelected: () => void;
  addCoins: (amount: number) => boolean;
  resetAllCharges: () => void;
};

export const useBoardStore = create<BoardState>((set, get) => ({
  sounds: [],
  board: createInitialBoard(),
  balance: 0,
  persistenceError: null,
  restore: (save) => {
    if (save) set({ board: save.board, balance: save.balance });
  },
  pending: null,
  buy: (type) => {
    const { pending, board, balance } = get();
    if (pending) return;
    const purchase = purchaseSpawner(board, balance, type);
    if (!purchase) return;
    set({ pending: purchase, balance: purchase.balance, selected: null, feedback: null, sounds: ['fireworks'] });
  },
  finishPurchase: () => {
    const { pending, notice } = get();
    if (!pending) return;
    set({ board: pending.board, pending: null, selected: pending.index, notice: notice + 1,
      message: `New ${pending.type} placed! Double-tap it to produce an item.` });
    void saveLocalState({ board: pending.board, balance: get().balance }).catch(() => set({ persistenceError: 'Could not save your game locally.' }));
  },
  selected: null,
  message: 'Move items to merge them, or double-tap the farm to produce grain.',
  notice: 0,
  feedback: null,
  mergeMode: 'craft',
  setMergeMode: (mode) => {
    const nextMode = get().mergeMode === mode ? 'craft' : mode;
    const selected = get().selected;
    const entity = selected === null ? null : get().board[selected];
    if (entity?.kind !== 'item') return;
    set({ mergeMode: nextMode, message: nextMode === 'bundle'
      ? `Bundle mode: choose another ${getItemName(entity)}.`
      : 'Craft mode: matching ingredients make their recipe result.' });
  },
  select: (index) => {
    const { board, selected, notice, pending } = get();
    if (pending) return;
    if (selected === null) {
      if (board[index] === null) {
        set({ message: 'Choose an item first, or double-tap the farm to produce grain.', notice: notice + 1 });
      } else {
        set({ selected: index, feedback: null, mergeMode: 'craft', message: `${board[index]?.kind === 'item' ? getItemName(board[index]) : board[index]?.type} selected. Choose a destination.`, notice: notice + 1 });
      }
    } else if (selected === index) {
      set({ selected: null, mergeMode: 'craft', message: 'Selection cleared.', notice: notice + 1 });
    } else {
      get().move(selected, index);
    }
  },
  move: (from, to, offset) => {
    const { board, notice, pending, mergeMode } = get();
    if (pending) return;
    const result = performMove(board, from, to, Math.random, mergeMode);
    const message = result.outcome === 'multi-merge'
      ? `Three-way craft! Made ${result.item ? getItemName(result.item) : 'item'}.`
      : result.outcome === 'merge'
        ? mergeMode === 'bundle'
          ? `Bundled into ${result.item ? getItemName(result.item) : 'item'} (worth ${result.item ? getItemValue(result.item) : 0} coins).`
          : `Crafted ${result.item ? getItemName(result.item) : 'item'}.`
        : result.outcome === 'move'
          ? `Moved ${result.item ? getItemName(result.item) : 'item'}.`
          : 'That action is not available. Try a matching recipe or bundle.';
    const inputs = result.outcome === 'merge' || result.outcome === 'multi-merge'
      ? (result.participants ?? [from, to]).map(index => ({ index, entity: board[index]! }))
      : undefined;
    set({ board: result.board, selected: null, mergeMode: 'craft',
      message, notice: notice + 1,
      sounds: result.bonusIndex === undefined ? [result.outcome] : [result.outcome, 'bonus-spawn'],
      feedback: result.outcome === 'invalid' ? null : { from, to, outcome: result.outcome, offset, inputs } });
    if (result.outcome !== 'invalid') void saveLocalState({ board: result.board, balance: get().balance }).catch(() => set({ persistenceError: 'Could not save your game locally.' }));
  },
  activateSpawner: (index) => {
    const { board, notice, pending } = get();
    if (pending) return;
    const next = spawnFromSpawner(board, index);
        const added = next.find((entity, slot) => entity !== board[slot] && slot !== index);
        const spawner = next[index];
        const message = added
          ? `Produced ${added.kind === 'item' ? getItemName(added) : added.type}. ${spawner?.kind === 'spawner' ? `${spawner.charges} charges remaining.` : ''}`
          : spawner?.kind === 'spawner' && spawner.charges === 0
            ? 'This spawner is recharging. Wait for a charge to return.'
            : 'The counter is full. Merge items to make room.';
        set({ board: next, selected: null, feedback: null, message, notice: notice + 1, sounds: [added ? 'spawn' : 'invalid'] });
        if (next.some((entity, slot) => entity !== board[slot])) void saveLocalState({ board: next, balance: get().balance }).catch(() => set({ persistenceError: 'Could not save your game locally.' }));
  },
  sellSelected: () => {
    const { board, selected, balance, notice } = get();
    if (selected === null) return;
    const sale = sellItem(board, selected);
    if (!sale) return;
    set({ board: sale.board, balance: balance + sale.value, selected: null, feedback: null, message: `Sold ${getItemName(sale.item)} for ${sale.value} coins.`, notice: notice + 1 });
    void saveLocalState({ board: sale.board, balance: balance + sale.value }).catch(() => set({ persistenceError: 'Could not save your game locally.' }));
  },
  resetAllCharges: () => {
    const { board, balance } = get();
    const nextBoard = board.map(entity => entity?.kind === 'spawner'
      ? { ...entity, charges: SPAWNER_DEFINITIONS[entity.type].maxCharges, nextRechargeAt: null }
      : entity);
    set({ board: nextBoard, persistenceError: null });
    void saveLocalState({ board: nextBoard, balance })
      .catch(() => set({ persistenceError: 'Could not save your game locally.' }));
  },
  addCoins: (amount) => {
    const balance = get().balance;
    if (!Number.isSafeInteger(amount) || amount <= 0 || !Number.isSafeInteger(balance + amount)) return false;
    const nextBalance = balance + amount;
    set({ balance: nextBalance, persistenceError: null });
    void saveLocalState({ board: get().board, balance: nextBalance })
      .catch(() => set({ persistenceError: 'Could not save your game locally.' }));
    return true;
  },
}));
