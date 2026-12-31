import test from 'node:test';
import assert from 'node:assert/strict';
import { createInitialBoard, purchaseSpawner, rechargeSpawner, spawnFromSpawner, SPAWNER_DEFINITIONS } from '../game/core/index.ts';

const farm = { kind: 'spawner', type: 'farm', level: 1, charges: 8, nextRechargeAt: null };

test('spawners start full with distinct capacities and recharge intervals', () => {
  assert.deepEqual(
    Object.fromEntries(Object.entries(SPAWNER_DEFINITIONS).map(([type, definition]) => [type, [definition.maxCharges, definition.rechargeIntervalMs]])),
    { farm: [8, 30_000], plantation: [5, 60_000], mine: [3, 120_000] },
  );
  assert.deepEqual(createInitialBoard()[0], farm);
  assert.equal(purchaseSpawner(createInitialBoard(), 30, 'plantation', () => 0).board[1].charges, 5);
});

test('first successful spawn starts recharge and later spawns keep its cadence', () => {
  const first = spawnFromSpawner([farm, null, null], 0, () => 0, 1000);
  assert.deepEqual(first[0], { ...farm, charges: 7, nextRechargeAt: 31_000 });
  const second = spawnFromSpawner([first[0], null, null], 0, () => 0, 10_000);
  assert.deepEqual(second[0], { ...farm, charges: 6, nextRechargeAt: 31_000 });
});

test('recharge adds one charge per elapsed interval and caps at capacity', () => {
  const depleted = { ...farm, charges: 0, nextRechargeAt: 30_000 };
  assert.deepEqual(rechargeSpawner(depleted, 29_999), depleted);
  assert.deepEqual(rechargeSpawner(depleted, 30_000), { ...farm, charges: 1, nextRechargeAt: 60_000 });
  assert.deepEqual(rechargeSpawner(depleted, 240_000), farm);
});

test('a full board or a depleted spawner does not consume charge or spawn an item', () => {
  const partial = { ...farm, charges: 0, nextRechargeAt: 30_000 };
  assert.deepEqual(spawnFromSpawner([partial, null], 0, () => 0, 29_999), [partial, null]);
  const full = [{ ...farm, charges: 3, nextRechargeAt: 30_000 }, { kind: 'item', type: 'grain', level: 1, sizeLevel: 1 }];
  assert.deepEqual(spawnFromSpawner(full, 0, () => 0, 10_000), full);
});

test('identical spawners merge into the next level and preserve destination state', async () => {
  const { performMove, getSpawnerDefinition } = await import('../game/core/index.ts');
  const source = { kind: 'spawner', type: 'farm', level: 1, charges: 8, nextRechargeAt: null };
  const target = { ...source, charges: 3, nextRechargeAt: 45_000 };
  const result = performMove([source, target], 0, 1);
  assert.equal(result.outcome, 'merge');
  assert.deepEqual(result.board, [null, { ...target, level: 2 }]);
  assert.equal(getSpawnerDefinition('farm', 2).maxCharges, 9);
});

test('different or max-level spawners cannot merge', async () => {
  const { performMove, SPAWNER_DEFINITIONS } = await import('../game/core/index.ts');
  const farm = { kind: 'spawner', type: 'farm', level: 1, charges: 8, nextRechargeAt: null };
  const plantation = { kind: 'spawner', type: 'plantation', level: 1, charges: 5, nextRechargeAt: null };
  assert.equal(performMove([farm, plantation], 0, 1).outcome, 'invalid');
  const maxLevel = { ...farm, level: 5, charges: SPAWNER_DEFINITIONS.farm.levels[4].maxCharges };
  assert.equal(performMove([maxLevel, maxLevel], 0, 1).outcome, 'invalid');
});
