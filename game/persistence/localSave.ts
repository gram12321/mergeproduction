import * as SQLite from 'expo-sqlite';
import { BOARD_COLUMNS, BOARD_ROWS, MAX_SIZE_LEVEL } from '../core/gameConstants.ts';
import { ITEM_DEFINITIONS } from '../core/itemConstants.ts';
import { SPAWNER_DEFINITIONS } from '../core/spawnerConstants.ts';
import type { Board, BoardEntity, ItemKind, SpawnerKind } from '../core/boardTypes.ts';
import { createInitialBoard } from '../core/board.ts';

const databaseName = 'mergeproduction.db';
const saveTable = 'game_save';

export type LocalSave = { board: Board; balance: number };

let database: Promise<SQLite.SQLiteDatabase> | undefined;
let writeQueue = Promise.resolve();

async function getDatabase() {
  database ??= SQLite.openDatabaseAsync(databaseName);
  try {
    const db = await database;
    await db.execAsync(`CREATE TABLE IF NOT EXISTS ${saveTable} (id INTEGER PRIMARY KEY CHECK (id = 1), balance REAL NOT NULL, board TEXT NOT NULL)`);
    return db;
  } catch (error) {
    database = undefined;
    throw error;
  }
}

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === 'object' && value !== null && !Array.isArray(value);
}

function isEntity(value: unknown): value is BoardEntity | null {
  if (value === null) return true;
  if (!isRecord(value) || !Number.isInteger(value.level)) return false;
  if (value.kind === 'item') {
    return typeof value.type === 'string' && value.type in ITEM_DEFINITIONS &&
      value.level === ITEM_DEFINITIONS[value.type as ItemKind].level &&
      Number.isInteger(value.sizeLevel) && (value.sizeLevel as number) >= 1 && (value.sizeLevel as number) <= MAX_SIZE_LEVEL;
  }
  if (value.kind === 'spawner') {
    return typeof value.type === 'string' && value.type in SPAWNER_DEFINITIONS &&
      value.level === SPAWNER_DEFINITIONS[value.type as SpawnerKind].level &&
      Number.isInteger(value.charges) && (value.charges as number) >= 0 &&
      (value.charges as number) <= SPAWNER_DEFINITIONS[value.type as SpawnerKind].maxCharges &&
      (value.nextRechargeAt === null || (typeof value.nextRechargeAt === 'number' && Number.isFinite(value.nextRechargeAt)));
  }
  return false;
}

function parseSave(balance: unknown, boardJson: string): LocalSave {
  const board: unknown = JSON.parse(boardJson);
  if (typeof balance !== 'number' || !Number.isFinite(balance) || balance < 0 || !Array.isArray(board) ||
    board.length !== BOARD_COLUMNS * BOARD_ROWS || !board.every(isEntity)) {
    throw new Error('The saved game is malformed or incompatible. Reset local game data to continue.');
  }
  return { balance, board };
}

export async function loadLocalSave(): Promise<LocalSave | null> {
  const db = await getDatabase();
  const row = await db.getFirstAsync<{ balance: number; board: string }>(`SELECT balance, board FROM ${saveTable} WHERE id = 1`);
  return row ? parseSave(row.balance, row.board) : null;
}

export async function resetLocalGameData(): Promise<LocalSave> {
  await writeQueue.catch(() => undefined);
  database = undefined;
  const db = await getDatabase();
  await db.runAsync(`DELETE FROM ${saveTable} WHERE id = 1`);
  const save = { board: createInitialBoard(), balance: 0 };
  await saveLocalState(save);
  return save;
}

export function saveLocalState(save: LocalSave): Promise<void> {
  const serializedBoard = JSON.stringify(save.board);
  const write = writeQueue.catch(() => undefined).then(async () => {
    const db = await getDatabase();
    await db.runAsync(`INSERT INTO ${saveTable} (id, balance, board) VALUES (1, ?, ?) ON CONFLICT(id) DO UPDATE SET balance = excluded.balance, board = excluded.board`, save.balance, serializedBoard);
  });
  writeQueue = write;
  return write;
}
