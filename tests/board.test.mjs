import test from 'node:test';
import assert from 'node:assert/strict';
import { createBoardGesture } from '../ui/boardGesture.ts';
import { dragPoint } from '../ui/dragGeometry.ts';
import { BOARD_COLUMNS, BOARD_ROWS, ITEM_DEFINITIONS, SPAWNER_DEFINITIONS, createInitialBoard, spawnFromSpawner, performMove } from '../game/core/index.ts';

test('a fast drag keeps the pressed tile and uses release coordinates for the target and offset', () => {
  const rect = { x: 15, y: 120, width: 320 };
  const gesture = createBoardGesture();
  gesture.begin(0, rect, 55, 160);
  assert.deepEqual(gesture.move(295, 480), dragPoint(rect, 295, 480));
  assert.deepEqual(gesture.end(110, 205), {
    kind: 'drop', source: 0, target: 5, offset: dragPoint(rect, 110, 205).offset,
  });
});

test('five pixels of movement is a tap but six starts a drag', () => {
  const rect = { x: 15, y: 120, width: 320 };
  const gesture = createBoardGesture();
  gesture.begin(1, rect, 169, 160);
  assert.equal(gesture.move(174, 160), null);
  assert.deepEqual(gesture.end(174, 160), { kind: 'tap', source: 1 });

  gesture.begin(1, rect, 169, 160);
  const point = dragPoint(rect, 175, 160);
  assert.deepEqual(gesture.move(175, 160), point);
  assert.deepEqual(gesture.end(175, 160), { kind: 'drop', source: 1, target: 2, offset: point.offset });
});

test('cancelling a drag ignores subsequent movement and release until a new press', () => {
  const rect = { x: 15, y: 120, width: 320 };
  const gesture = createBoardGesture();
  gesture.begin(0, rect, 55, 160);
  gesture.move(135, 160);
  gesture.cancel();
  assert.equal(gesture.move(215, 160), null);
  assert.equal(gesture.end(215, 160), null);

  gesture.begin(1, rect, 135, 160);
  assert.deepEqual(gesture.end(135, 160), { kind: 'tap', source: 1 });
});

test('lifted art settles from its last drawn position while the finger picks the tile', () => {
  const rect = { x: 15, y: 120, width: 320 };
  const { target, position, offset } = dragPoint(rect, 110, 205);
  assert.equal(target, 5);
  assert.ok(position.y + 40 < 80); // Sprite center is still in the row above.
  assert.equal(80 + offset.x, position.x);
  assert.equal(80 + offset.y, position.y);
});

test('drag hit testing excludes the outer edges even when the sprite overlaps the board', () => {
  const rect = { x: 15, y: 120, width: 320 };
  assert.equal(dragPoint(rect, 334, 519).target, 19);
  assert.equal(dragPoint(rect, 335, 519).target, null);
  assert.equal(dragPoint(rect, 334, 520).target, null);
  assert.equal(dragPoint({ ...rect, width: 0 }, 15, 120).target, null);
});

const grain = { kind: 'item', type: 'grain', level: 1 };
const flour = { kind: 'item', type: 'flour', level: 2 };
const bread = { kind: 'item', type: 'bread', level: 3 };
const farm = { kind: 'spawner', type: 'farm', level: 1 };

test('level 1 plantation is defined to spawn level 1 sugarcane without merge progression', () => {
  assert.deepEqual(SPAWNER_DEFINITIONS.plantation, { level: 1, spawns: 'sugarcane' });
  assert.deepEqual(ITEM_DEFINITIONS.sugarcane, { level: 1 });
});

test('level 1 mine is defined to spawn level 1 iron without merge progression', () => {
  assert.deepEqual(SPAWNER_DEFINITIONS.mine, { level: 1, spawns: 'iron' });
  assert.deepEqual(ITEM_DEFINITIONS.iron, { level: 1 });
});

test('initial board has only a level 1 farm and empty remaining cells', () => {
  const board = createInitialBoard();
  assert.equal(BOARD_COLUMNS, 4);
  assert.equal(BOARD_ROWS, 5);
  assert.equal(board.length, 20);
  assert.deepEqual(board[0], farm);
  assert.ok(board.slice(1).every((item) => item === null));
  assert.ok(board.slice(3).every((item) => item === null));
});

test('farm spawning fills first empty cell and does not mutate input or spawn on a full board', () => {
  const board = [farm, bread, null, grain];
  assert.deepEqual(spawnFromSpawner(board, 0), [farm, bread, grain, grain]);
  assert.deepEqual(board, [farm, bread, null, grain]);
  const full = [farm, bread];
  assert.deepEqual(spawnFromSpawner(full, 0), full);
  assert.notStrictEqual(spawnFromSpawner(full, 0), full);
});

test('moving to an empty cell preserves the input and returns the moved item', () => {
  const board = [grain, null, bread];
  const result = performMove(board, 0, 1);
  assert.deepEqual(result, { board: [null, grain, bread], outcome: 'move', item: grain });
  assert.deepEqual(board, [grain, null, bread]);
  assert.notStrictEqual(result.board, board);
});

test('identical grain and flour merge into the next tier at the destination', () => {
  for (const [source, merged] of [[grain, flour], [flour, bread]]) {
    const board = [{ ...source }, { ...source }];
    assert.deepEqual(performMove(board, 0, 1), { board: [null, merged], outcome: 'merge', item: merged });
    assert.deepEqual(board, [{ ...source }, { ...source }]);
  }
});

test('invalid moves leave the board unchanged and report no item', () => {
  const board = [grain, flour, bread, bread, null];
  for (const [from, to] of [[0, 1], [2, 3], [4, 0], [0, 0], [-1, 0], [0, 5], [0.5, 1], [0, NaN], [Infinity, 0]]) {
    const result = performMove(board, from, to);
    assert.deepEqual(result, { board, outcome: 'invalid', item: null });
    assert.deepEqual(board, [grain, flour, bread, bread, null]);
  }
});
