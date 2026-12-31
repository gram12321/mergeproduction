export const BOARD_COLUMNS = 4;
export const BOARD_ROWS = 5;

export const SIZE_UNIT_COUNTS = [1, 2, 4, 8, 16, 32] as const;
export const SIZE_VALUE_MULTIPLIERS = [1, 3, 10, 36, 136, 528] as const;
export const MAX_SIZE_LEVEL = SIZE_VALUE_MULTIPLIERS.length;

