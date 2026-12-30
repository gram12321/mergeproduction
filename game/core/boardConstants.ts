import type { Item } from './boardTypes.ts';

export const BOARD_COLUMNS = 4;
export const BOARD_ROWS = 5;

export const NEXT_ITEM: Readonly<Partial<Record<Item, Item>>> = Object.freeze({
  grain: 'flour',
  flour: 'bread',
});
