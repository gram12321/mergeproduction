import test from 'node:test';
import assert from 'node:assert/strict';
import { createBoardGesture } from '../ui/boardGesture.ts';
import { useBoardStore } from '../ui/boardStore.ts';
import { BOARD_COLUMNS, BOARD_ROWS, ITEM_DEFINITIONS, SPAWNER_DEFINITIONS, createInitialBoard, spawnFromSpawner, rechargeSpawner, performMove, findMergeHints, sellItem, purchaseSpawner, spawnerOffers } from '../game/core/index.ts';
import { dragPoint } from '../ui/dragGeometry.ts';

test('admin coin additions accept positive safe integers and reject invalid or overflowing amounts', t => {
  const store = useBoardStore;
  t.after(() => store.setState(store.getInitialState()));
  store.setState({ balance: 12 });
  const addCoins = store.getState().addCoins;
  assert.equal(addCoins(30), true);
  assert.equal(store.getState().balance, 42);
  for (const amount of [0, -1, 1.5, Number.NaN, Number.MAX_SAFE_INTEGER]) assert.equal(addCoins(amount), false);
  assert.equal(store.getState().balance, 42);
});

test('admin can refill every spawner without changing other board state or balance', t => {
  const store = useBoardStore;
  t.after(() => store.setState(store.getInitialState()));
  const farm = { kind: 'spawner', type: 'farm', level: 1, charges: 0, nextRechargeAt: 5000 };
  const plantation = { kind: 'spawner', type: 'plantation', level: 1, charges: 2, nextRechargeAt: 6000 };
  const board = [farm, { kind: 'item', type: 'grain', level: 1 }, plantation];
  store.setState({ board, balance: 42 });
  store.getState().resetAllCharges();
  assert.deepEqual(store.getState().board, [
    { ...farm, charges: 8, nextRechargeAt: null },
    board[1],
    { ...plantation, charges: 5, nextRechargeAt: null },
  ]);
  assert.equal(store.getState().balance, 42);
});

test('each spawner becomes affordable at its price and occupies only an empty tile', () => {
  const board = createInitialBoard();
  for (const [type, price] of [['farm', 10], ['plantation', 30], ['mine', 100]]) {
    assert.equal(spawnerOffers(price - 1).find(o => o.type === type).affordable, false);
    assert.equal(purchaseSpawner(board, price - 1, type), null);
    const result = purchaseSpawner(board, price, type, () => 0);
    assert.equal(result.balance, 0);
    assert.equal(result.board[0], board[0]);
    assert.deepEqual(result.board[1], { kind: 'spawner', type, level: 1, charges: { farm: 8, plantation: 5, mine: 3 }[type], nextRechargeAt: null });
    assert.equal(board[1], null);
  }
});

test('purchases charge once and wait for the celebration before placement', t => {
  const store = useBoardStore;
  t.after(() => store.setState(store.getInitialState()));
  const board = createInitialBoard();
  store.setState({ balance: 140, board: board.map(() => board[0]) });
  const { buy, finishPurchase, activateSpawner } = store.getState();
  buy('mine');
  assert.equal(store.getState().balance, 140);
  assert.equal(store.getState().pending, null);
  store.setState({ board });
  buy('plantation');
  buy('mine');
  activateSpawner(0);
  assert.equal(store.getState().balance, 110);
  assert.equal(store.getState().board, board);
  finishPurchase();
  finishPurchase();
  const placed = store.getState().board;
  assert.deepEqual(placed.filter(Boolean).map(entity => entity.type), ['farm', 'plantation']);
  activateSpawner(placed.findIndex(entity => entity?.type === 'plantation'));
  assert.ok(store.getState().board.some(entity => entity?.type === 'sugarcane'));
});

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
const farm = { kind: 'spawner', type: 'farm', level: 1, charges: 8, nextRechargeAt: null };

test('level 1 plantation is defined to spawn level 1 sugarcane without merge progression', () => {
  assert.deepEqual(SPAWNER_DEFINITIONS.plantation, { level: 1, maxCharges: 5, rechargeIntervalMs: 60000, spawns: [{ item: 'sugarcane', weight: 1 }] });
  assert.deepEqual(ITEM_DEFINITIONS.sugarcane, { level: 1, value: 2 });
});

test('level 1 mine is defined to spawn level 1 iron or coal', () => {
  assert.deepEqual(SPAWNER_DEFINITIONS.mine, { level: 1, maxCharges: 3, rechargeIntervalMs: 120000, spawns: [{ item: 'iron', weight: 50 }, { item: 'coal', weight: 49 }, { item: 'diamond', weight: 1 }] });
  assert.deepEqual(ITEM_DEFINITIONS.iron, { level: 1, value: 3 });
  assert.deepEqual(ITEM_DEFINITIONS.coal, { level: 1, value: 3 });
  assert.deepEqual(ITEM_DEFINITIONS.diamond, { level: 3, value: 8 });
});

test('mine spawning selects weighted outcomes and a random empty cell', () => {
  const mine = { kind: 'spawner', type: 'mine', level: 1, charges: 3, nextRechargeAt: null };
  const board = [mine, null, bread, null];
  const ironSpawn = spawnFromSpawner(board, 0, (() => { const rolls = [0.99, 0.499]; return () => rolls.shift(); })(), 1000);
    const coalSpawn = spawnFromSpawner(board, 0, (() => { const rolls = [0, 0.5]; return () => rolls.shift(); })(), 1000);
    const depletedMine = { ...mine, charges: 2, nextRechargeAt: 121000 };
    assert.deepEqual(ironSpawn, [depletedMine, null, bread, { kind: 'item', type: 'iron', level: 1 }]);
    assert.deepEqual(coalSpawn, [depletedMine, { kind: 'item', type: 'coal', level: 1 }, bread, null]);
  assert.deepEqual(board, [mine, null, bread, null]);
});

test('spawners regain one charge per interval on a continuous, capped schedule', () => {
  const depleted = { ...farm, charges: 0, nextRechargeAt: 30000 };
  assert.deepEqual(rechargeSpawner(depleted, 29999), depleted);
  assert.deepEqual(rechargeSpawner(depleted, 30000), { ...farm, charges: 1, nextRechargeAt: 60000 });
  assert.deepEqual(rechargeSpawner(depleted, 240000), farm);
});

test('successful spawns preserve the first recharge deadline; full boards do not spend charges', () => {
  const charged = { ...farm, charges: 4, nextRechargeAt: 30000 };
  const board = [charged, null, null];
  const next = spawnFromSpawner(board, 0, () => 0, 10000);
  assert.equal(next[0].charges, 3);
  assert.equal(next[0].nextRechargeAt, 30000);
  const full = [charged, bread];
  assert.deepEqual(spawnFromSpawner(full, 0, () => 0, 40000), [{ ...farm, charges: 5, nextRechargeAt: 60000 }, bread]);
    const empty = { ...farm, charges: 0, nextRechargeAt: 30000 };
    assert.deepEqual(spawnFromSpawner([empty, null], 0, () => 0, 29999), [empty, null]);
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

test('farm spawning selects a random empty cell without mutating input or spawning on a full board', () => {
  const board = [farm, bread, null, grain, null];
  assert.deepEqual(spawnFromSpawner(board, 0, (() => { const rolls = [0.99]; return () => rolls.shift(); })(), 0), [{ ...farm, charges: 7, nextRechargeAt: 30000 }, bread, null, grain, grain]);
  assert.deepEqual(board, [farm, bread, null, grain, null]);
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
    assert.deepEqual(performMove(board, 0, 1, () => 0.9), { board: [null, merged], outcome: 'merge', item: merged });
    assert.deepEqual(board, [{ ...source }, { ...source }]);
  }
});

test('board sounds follow committed actions including repeated invalid moves and bonus placement', t => {
  const previous = useBoardStore.getState();
  const events = [];
  const unsubscribe = useBoardStore.subscribe((next, old) => {
    if (next.sounds !== old.sounds) events.push(next.sounds);
  });
  try {
    t.mock.method(Math, 'random', () => 0);
    useBoardStore.setState({ board: [grain, grain, null], selected: null, pending: null });
    previous.select(0);
    previous.select(2);
    previous.move(0, 1);
    previous.move(0, 1);
    previous.move(2, 1);
    assert.deepEqual(events, [['move'], ['invalid'], ['invalid'], ['merge', 'bonus-spawn']]);
  } finally {
    unsubscribe();
    useBoardStore.setState(previous);
  }
});

test('merge feedback preserves the original ingredients and excludes unused matches', () => {
  const previous = useBoardStore.getState();
  const cane = { kind: 'item', type: 'sugarcane', level: 1 };
  try {
    useBoardStore.setState({ board: [grain, grain, grain], pending: null });
    previous.move(2, 0);
    assert.deepEqual(useBoardStore.getState().feedback.inputs, [
      { index: 2, entity: grain }, { index: 0, entity: grain },
    ]);
    useBoardStore.setState({ board: [flour, flour, flour, cane] });
    previous.move(3, 1, { x: 2, y: -10 });
    assert.deepEqual(useBoardStore.getState().sounds, ['multi-merge']);
    assert.deepEqual(useBoardStore.getState().feedback.inputs, [
      { index: 3, entity: cane }, { index: 1, entity: flour }, { index: 0, entity: flour },
    ]);
  } finally {
    useBoardStore.setState(previous);
  }
});

test('sugarcane completes a cake recipe with two adjacent flours and reports participants', () => {
  const sugarcane = { kind: 'item', type: 'sugarcane', level: 1 };
  const board = [flour, flour, sugarcane, null];
  const result = performMove(board, 2, 1);
  assert.equal(result.outcome, 'multi-merge');
  assert.deepEqual(result.participants, [2, 1, 0]);
  assert.deepEqual(result.board, [null, { kind: 'item', type: 'cake', level: 4 }, null, null]);
  assert.deepEqual(board, [flour, flour, sugarcane, null]);
  assert.equal(performMove([flour, null, sugarcane, flour], 2, 3).outcome, 'invalid');
});

test('merge hints include only currently valid pair and three-way participants', () => {
  const board = [flour, flour, { kind: 'item', type: 'sugarcane', level: 1 }, null];
  const hints = findMergeHints(board);
  assert.ok(hints.some(hint => hint.outcome === 'merge' && hint.item.type === 'bread' && hint.participants.includes(0) && hint.participants.includes(1)));
  assert.ok(hints.some(hint => hint.outcome === 'multi-merge' && hint.item.type === 'cake' && hint.participants.length === 3));
  assert.equal(findMergeHints([flour, null, { kind: 'item', type: 'sugarcane', level: 1 }, flour]).some(hint => hint.outcome === 'multi-merge'), false);
});

test('successful merges use base and merged-item bonus chance modifiers', () => {
  const board = [grain, grain];
  const bonusBoard = [grain, grain, null, null];
  const flourBonus = performMove(bonusBoard, 0, 1, (() => { const rolls = [0.019, 0, 0.99]; return () => rolls.shift(); })());
  assert.equal(flourBonus.bonusIndex, 3);
  assert.equal(performMove(bonusBoard, 0, 1, () => 0).bonusIndex, 0);
  assert.equal(performMove(bonusBoard, 0, 1, () => 0.9).bonusIndex, undefined);
  assert.deepEqual(flourBonus.board, [
    null, flour, null, { kind: 'item', type: 'coin', level: 1 },
  ]);
  const flourMiss = performMove(board, 0, 1, () => 0.02);
  assert.deepEqual(flourMiss.board, [null, flour]);

  const breadBoard = [flour, flour];
  const breadBonus = performMove(breadBoard, 0, 1, (() => { const rolls = [0.024, 0.8, 0]; return () => rolls.shift(); })());
  assert.deepEqual(breadBonus.board, [
    { kind: 'item', type: 'purseOfCoins', level: 1 }, bread,
  ]);
});

test('invalid moves leave the board unchanged and report no item', () => {
  const board = [grain, flour, bread, bread, null];
  for (const [from, to] of [[0, 1], [2, 3], [4, 0], [0, 0], [-1, 0], [0, 5], [0.5, 1], [0, NaN], [Infinity, 0]]) {
    const result = performMove(board, from, to);
    assert.deepEqual(result, { board, outcome: 'invalid', item: null });
    assert.deepEqual(board, [grain, flour, bread, bread, null]);
  }
});

test('selling an item removes it and returns its configured value without mutating the board', () => {
  const board = createInitialBoard();
  board[1] = { kind: 'item', type: 'grain', level: 1 };
  board[2] = { kind: 'item', type: 'flour', level: 2 };
  const sale = sellItem(board, 1);
  assert.equal(sale.value, 1);
  assert.deepEqual(sale.item, board[1]);
  assert.equal(sale.board[1], null);
  assert.deepEqual(board[1], { kind: 'item', type: 'grain', level: 1 });
  assert.equal(sellItem(board, 2).value, 3);
  assert.equal(sellItem(board, 0), null);
  assert.equal(sellItem(board, 3), null);
});

test('all configured items have the requested sale value', () => {
  assert.deepEqual(Object.fromEntries(Object.entries(ITEM_DEFINITIONS).map(([item, definition]) => [item, definition.value])), {
    grain: 1, flour: 3, bread: 8, cake: 15, sugarcane: 2, iron: 3, coal: 3, coin: 1, purseOfCoins: 3, diamond: 8,
  });
});
