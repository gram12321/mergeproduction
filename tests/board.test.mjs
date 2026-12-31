import test from 'node:test';
import assert from 'node:assert/strict';
import { createBoardGesture } from '../ui/boardGesture.ts';
import { useBoardStore } from '../ui/boardStore.ts';
import { BOARD_COLUMNS, BOARD_ROWS, BONUS_ITEM_DEFINITIONS, CRAFT_RECIPES, ITEM_DEFINITIONS, SIZE_UNIT_COUNTS, SIZE_VALUE_MULTIPLIERS, SPAWNER_DEFINITIONS, createInitialBoard, spawnFromSpawner, rechargeSpawner, performMove, findMergeHints, sellItem, purchaseSpawner, spawnerOffers, getItemValue, getRecipeProfit, getBonusSpawnChance } from '../game/core/index.ts';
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
  const board = [farm, { kind: 'item', type: 'grain', level: 1, sizeLevel: 1 }, plantation];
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
  assert.ok(store.getState().board.some(entity => entity?.kind === 'item' && ITEM_DEFINITIONS[entity.type].line === 'plantation'));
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

const grain = { kind: 'item', type: 'grain', level: 1, sizeLevel: 1 };
const flour = { kind: 'item', type: 'flour', level: 2, sizeLevel: 1 };
const bread = { kind: 'item', type: 'bread', level: 3, sizeLevel: 1 };
const farm = { kind: 'spawner', type: 'farm', level: 1, charges: 8, nextRechargeAt: null };

test('level 1 plantation spawns level 1 sugarcane with shared size valuation', () => {
  assert.deepEqual(SPAWNER_DEFINITIONS.plantation, { level: 1, maxCharges: 5, rechargeIntervalMs: 60000, spawns: [{ item: 'sugarcane', weight: 1 }] });
  assert.equal(ITEM_DEFINITIONS.sugarcane.level, 1);
  assert.equal(ITEM_DEFINITIONS.sugarcane.baseValue, 1);
});

test('level 1 mine spawns iron ore, coal, or bundleable diamond', () => {
  assert.deepEqual(SPAWNER_DEFINITIONS.mine, { level: 1, maxCharges: 3, rechargeIntervalMs: 120000, spawns: [{ item: 'ironOre', weight: 50 }, { item: 'coal', weight: 49 }, { item: 'diamond', weight: 1 }] });
  assert.equal(ITEM_DEFINITIONS.ironOre.level, 1);
  assert.equal(ITEM_DEFINITIONS.coal.level, 1);
  assert.equal(ITEM_DEFINITIONS.diamond.baseValue, 8);
  assert.deepEqual(ITEM_DEFINITIONS.diamond.names, ['Diamond', 'Diamond Pair', 'Diamond Cluster', 'Diamond Crate', 'Diamond Chest', 'Diamond Vault']);
  assert.equal(getItemValue({ type: 'diamond', sizeLevel: 6 }), 4224);
});

test('spawners weight tier and size lower than size-1 tier-1 within the selected item line', () => {
  const farm = { kind: 'spawner', type: 'farm', level: 1, charges: 8, nextRechargeAt: null };
  const board = [farm, null];
  const smallest = spawnFromSpawner(board, 0, (() => { const rolls = [0, 0, 0]; return () => rolls.shift(); })(), 1000);
  const largest = spawnFromSpawner(board, 0, (() => { const rolls = [0, 0, 0.999999]; return () => rolls.shift(); })(), 1000);
  assert.deepEqual(smallest[1], { kind: 'item', type: 'grain', level: 1, sizeLevel: 1 });
  assert.deepEqual(largest[1], { kind: 'item', type: 'sweetbread', level: 4, sizeLevel: 6 });
});

test('mine spawning selects weighted lines and then a weighted tier-size item within that line', () => {
  const mine = { kind: 'spawner', type: 'mine', level: 1, charges: 3, nextRechargeAt: null };
  const board = [mine, null, bread, null];
  const ironSpawn = spawnFromSpawner(board, 0, (() => { const rolls = [0.99, 0.499, 0]; return () => rolls.shift(); })(), 1000);
    const coalSpawn = spawnFromSpawner(board, 0, (() => { const rolls = [0, 0.5, 0]; return () => rolls.shift(); })(), 1000);
    const depletedMine = { ...mine, charges: 2, nextRechargeAt: 121000 };
    assert.deepEqual(ironSpawn, [depletedMine, null, bread, { kind: 'item', type: 'ironOre', level: 1, sizeLevel: 1 }]);
    assert.deepEqual(coalSpawn, [depletedMine, { kind: 'item', type: 'coal', level: 1, sizeLevel: 1 }, bread, null]);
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
  assert.deepEqual(spawnFromSpawner(board, 0, (() => { const rolls = [0.99, 0, 0]; return () => rolls.shift(); })(), 0), [{ ...farm, charges: 7, nextRechargeAt: 30000 }, bread, null, grain, grain]);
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
    assert.deepEqual(performMove(board, 0, 1, () => 0.9), { board: [null, merged], outcome: 'merge', item: merged, participants: [0, 1] });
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

test('merge feedback preserves only the participants used by a three-way recipe', t => {
  const previous = useBoardStore.getState();
  t.mock.method(Math, 'random', () => 0.9);
  const syrup = { kind: 'item', type: 'syrup', level: 3, sizeLevel: 1 };
  const sugar = { kind: 'item', type: 'sugar', level: 2, sizeLevel: 1 };
  try {
    useBoardStore.setState({ board: [null, flour, null, null, syrup, sugar, syrup], pending: null });
    previous.move(1, 5, { x: 2, y: -10 });
    assert.deepEqual(useBoardStore.getState().sounds, ['multi-merge']);
    assert.deepEqual(useBoardStore.getState().feedback.inputs, [
      { index: 1, entity: flour }, { index: 5, entity: sugar }, { index: 4, entity: syrup },
    ]);
  } finally {
    useBoardStore.setState(previous);
  }
});

test('flour, sugar, and syrup craft cake as a three-way recipe', () => {
  const sugar = { kind: 'item', type: 'sugar', level: 2, sizeLevel: 1 };
  const syrup = { kind: 'item', type: 'syrup', level: 3, sizeLevel: 1 };
  const board = [null, flour, null, null, syrup, sugar, null];
  const result = performMove(board, 1, 5, () => 0.9);
  assert.equal(result.outcome, 'multi-merge');
  assert.deepEqual(result.participants, [1, 5, 4]);
  assert.deepEqual(result.board, [null, null, null, null, null, { kind: 'item', type: 'cake', level: 4, sizeLevel: 1 }, null]);
  assert.deepEqual(board[1], flour);
  assert.equal(performMove([null, flour, null, null, null, sugar, null], 1, 5).outcome, 'invalid');
});

test('recipe hints include standard pairs and valid cross-line three-way recipes only', () => {
  const sugar = { kind: 'item', type: 'sugar', level: 2, sizeLevel: 1 };
  const syrup = { kind: 'item', type: 'syrup', level: 3, sizeLevel: 1 };
  const hints = findMergeHints([null, flour, flour, flour, syrup, sugar, null]);
  assert.ok(hints.some(hint => hint.outcome === 'merge' && hint.item.type === 'bread'));
  assert.ok(hints.some(hint => hint.outcome === 'multi-merge' && hint.item.type === 'cake' && hint.participants.length === 3));
  assert.equal(findMergeHints([null, flour, null, null, null, sugar, null]).some(hint => hint.outcome === 'multi-merge'), false);
});

test('successful merges use base and merged-item bonus chance modifiers', () => {
  const board = [grain, grain];
  const bonusBoard = [grain, grain, null, null];
  const flourBonus = performMove(bonusBoard, 0, 1, (() => { const rolls = [0.009, 0, 0.99]; return () => rolls.shift(); })());
  assert.equal(flourBonus.bonusIndex, 3);
  assert.equal(performMove(bonusBoard, 0, 1, () => 0).bonusIndex, 0);
  assert.equal(performMove(bonusBoard, 0, 1, () => 0.9).bonusIndex, undefined);
  assert.deepEqual(flourBonus.board, [
    null, flour, null, { kind: 'item', type: 'coin', level: 1, sizeLevel: 1 },
  ]);
  const flourMiss = performMove(board, 0, 1, () => 0.02);
  assert.deepEqual(flourMiss.board, [null, flour]);

  const breadBoard = [flour, flour];
  const breadBonus = performMove(breadBoard, 0, 1, (() => { const rolls = [0.014, 0.8, 0]; return () => rolls.shift(); })());
  assert.deepEqual(breadBonus.board, [
    { kind: 'item', type: 'coin', level: 1, sizeLevel: 4 }, bread,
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

test('selling an item removes it and returns its configured value for its exact size', () => {
  const board = createInitialBoard();
  board[1] = grain;
  board[2] = flour;
  board[3] = { kind: 'item', type: 'grain', level: 1, sizeLevel: 2 };
  assert.equal(sellItem(board, 1).value, 1);
  assert.equal(sellItem(board, 2).value, 3);
  assert.equal(sellItem(board, 3).value, 3);
  assert.equal(sellItem(board, 0), null);
  assert.equal(sellItem(board, 4), null);
});

test('all recipes have positive calculated profit that grows with item size', () => {
  assert.equal(CRAFT_RECIPES.length, 17);
  for (const recipe of CRAFT_RECIPES) {
    const profits = [1, 2, 3, 4, 5, 6].map(sizeLevel => getRecipeProfit(recipe, sizeLevel));
    const expectedProfits = [1, 2, 3, 4, 5, 6].map(sizeLevel =>
      getItemValue({ type: recipe.result, sizeLevel })
      - recipe.ingredients.reduce((sum, type) => sum + getItemValue({ type, sizeLevel }), 0));
    assert.deepEqual(profits, expectedProfits, `${recipe.result} profit must equal output value minus all inputs`);
    assert.ok(profits.every(profit => profit > 0), `${recipe.result} must be worth more than its ingredients at every size`);
    assert.ok(profits.every((profit, index) => index === 0 || profit > profits[index - 1]), `${recipe.result} profit should grow with size`);
  }
  const profitFor = result => CRAFT_RECIPES.find(recipe => recipe.result === result);
  assert.deepEqual([1, 2, 3, 4, 5, 6].map(size => getRecipeProfit(profitFor('flour'), size)), [1, 3, 10, 36, 136, 528]);
  assert.deepEqual([1, 2, 3, 4, 5, 6].map(size => getRecipeProfit(profitFor('bread'), size)), [2, 6, 20, 72, 272, 1056]);
  assert.deepEqual([1, 2, 3, 4, 5, 6].map(size => getRecipeProfit(profitFor('cake'), size)), [4, 12, 40, 144, 544, 2112]);
  assert.deepEqual([1, 2, 3, 4, 5, 6].map(size => getRecipeProfit(profitFor('pastry'), size)), [5, 15, 50, 180, 680, 2640]);
  assert.deepEqual([1, 2, 3, 4, 5, 6].map(size => getRecipeProfit(profitFor('steel'), size)), [3, 9, 30, 108, 408, 1584]);
  assert.deepEqual([1, 2, 3, 4, 5, 6].map(size => getRecipeProfit(profitFor('sweetbread'), size)), [4, 12, 40, 144, 544, 2112]);
  assert.deepEqual([1, 2, 3, 4, 5, 6].map(size => getRecipeProfit(profitFor('battery'), size)), [4, 12, 40, 144, 544, 2112]);
});

test('recipe hints switch between craft-first and explicit bundle modes', () => {
  const craftHints = findMergeHints([grain, grain]);
  const bundleHints = findMergeHints([grain, grain], 'bundle');
  assert.equal(craftHints.length, 1);
  assert.equal(craftHints[0].item.type, 'flour');
  assert.equal(bundleHints.length, 1);
  assert.equal(bundleHints[0].item.type, 'grain');
  assert.equal(bundleHints[0].item.sizeLevel, 2);
});

test('all lines use the shared six-size value multipliers', () => {
  assert.deepEqual(SIZE_UNIT_COUNTS, [1, 2, 4, 8, 16, 32]);
  assert.deepEqual(SIZE_VALUE_MULTIPLIERS, [1, 3, 10, 36, 136, 528]);
  for (const [type, definition] of Object.entries(ITEM_DEFINITIONS)) {
    assert.equal(definition.names.length, 6, `${type} must define every size label`);
    assert.deepEqual(
      [1, 2, 3, 4, 5, 6].map(sizeLevel => getItemValue({ type, sizeLevel })),
      SIZE_VALUE_MULTIPLIERS.map(multiplier => definition.baseValue * multiplier),
    );
  }
  assert.equal('purseOfCoins' in ITEM_DEFINITIONS, false);
});

test('every configured recipe is craftable at small and max bundle sizes', () => {
  for (const recipe of CRAFT_RECIPES) {
    for (const sizeLevel of [1, 6]) {
      const board = Array(BOARD_COLUMNS * BOARD_ROWS).fill(null);
      const from = 5;
      const to = 6;
      const adjacent = [2, 10, 7];
      const ingredient = type => ({ kind: 'item', type, level: ITEM_DEFINITIONS[type].level, sizeLevel });
      board[from] = ingredient(recipe.ingredients[0]);
      board[to] = ingredient(recipe.ingredients[1]);
      recipe.ingredients.slice(2).forEach((type, index) => { board[adjacent[index]] = ingredient(type); });

      const result = performMove(board, from, to, () => 0.9);
      assert.equal(result.item?.type, recipe.result, `${recipe.result} should resolve at size ${sizeLevel}`);
      assert.equal(result.item?.sizeLevel, sizeLevel);
      assert.equal(result.outcome, recipe.ingredients.length > 2 ? 'multi-merge' : 'merge');
    }
  }
});

test('bundle merge profit grows with craft tier and size level', () => {
  for (const [type, definition] of Object.entries(ITEM_DEFINITIONS)) {
    const profits = SIZE_VALUE_MULTIPLIERS.slice(1).map((multiplier, index) =>
      definition.baseValue * (multiplier - 2 * SIZE_VALUE_MULTIPLIERS[index]));
    assert.ok(profits.every(profit => profit > 0), `${type} bundling must be profitable at every size`);
    assert.ok(profits.every((profit, index) => index === 0 || profit > profits[index - 1]), `${type} bundle profit should grow with size`);
  }
  const mergeProfits = (type, sizeLevel) => {
    const definition = ITEM_DEFINITIONS[type];
    return definition.baseValue * (SIZE_VALUE_MULTIPLIERS[sizeLevel] - 2 * SIZE_VALUE_MULTIPLIERS[sizeLevel - 1]);
  };
  assert.deepEqual([1, 2, 3, 4, 5].map(size => mergeProfits('grain', size)), [1, 4, 16, 64, 256]);
  assert.deepEqual([1, 2, 3, 4, 5].map(size => mergeProfits('flour', size)), [3, 12, 48, 192, 768]);
  assert.deepEqual([1, 2, 3, 4, 5].map(size => mergeProfits('bread', size)), [8, 32, 128, 512, 2048]);
});

test('explicit bundle mode compresses same-tier items and default mode crafts first', () => {
  const bundled = performMove([grain, grain], 0, 1, () => 0.9, 'bundle');
  assert.deepEqual(bundled.board, [null, { kind: 'item', type: 'grain', level: 1, sizeLevel: 2 }]);
  assert.equal(getItemValue(bundled.item), 3);

  const crafted = performMove([grain, grain], 0, 1, () => 0.9);
  assert.deepEqual(crafted.board, [null, flour]);
  assert.equal(performMove([
    { kind: 'item', type: 'grain', level: 1, sizeLevel: 6 },
    { kind: 'item', type: 'grain', level: 1, sizeLevel: 6 },
  ], 0, 1, () => 0.9, 'bundle').outcome, 'invalid');
});

test('bonus item definitions cover all coin and diamond sizes with decreasing weights', () => {
  for (const item of ['coin', 'diamond']) {
    const definitions = BONUS_ITEM_DEFINITIONS.filter(definition => definition.item === item);
    assert.deepEqual(definitions.map(definition => definition.sizeLevel), [1, 2, 3, 4, 5, 6]);
    assert.ok(definitions.every((definition, index) => index === 0 || definition.weight < definitions[index - 1].weight));
  }
  const totalWeight = item => BONUS_ITEM_DEFINITIONS.filter(definition => definition.item === item)
    .reduce((total, definition) => total + definition.weight, 0);
  assert.ok(totalWeight('diamond') < totalWeight('coin'));
});

test('bonus chance increases by line, craft tier, and size', () => {
  assert.equal(getBonusSpawnChance({ type: 'grain', sizeLevel: 1 }), 0.005);
  assert.equal(getBonusSpawnChance({ type: 'caramel', sizeLevel: 1 }), 0.0275);
  assert.equal(getBonusSpawnChance({ type: 'ironOre', sizeLevel: 1 }), 0.015);
  assert.equal(getBonusSpawnChance({ type: 'steel', sizeLevel: 1 }), 0.025);
  assert.equal(getBonusSpawnChance({ type: 'coin', sizeLevel: 1 }), 0.02);
  assert.equal(getBonusSpawnChance({ type: 'coin', sizeLevel: 2 }), 0.025);
  assert.equal(getBonusSpawnChance({ type: 'diamond', sizeLevel: 6 }), 0.05);
});
