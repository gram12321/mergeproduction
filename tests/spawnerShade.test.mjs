import test from 'node:test';
import assert from 'node:assert/strict';
import { getSpawnerShade } from '../ui/spawnerShade.ts';

const farm = { kind: 'spawner', type: 'farm', level: 1, charges: 0, nextRechargeAt: 30_000 };

test('full or unscheduled spawners are not charging', () => {
  assert.deepEqual(getSpawnerShade({ ...farm, charges: 8, nextRechargeAt: null }, 10_000), { charges: 8, progress: 0, charging: false });
  assert.deepEqual(getSpawnerShade({ ...farm, charges: 0, nextRechargeAt: null }, 10_000), { charges: 0, progress: 0, charging: false });
  assert.deepEqual(getSpawnerShade({ ...farm, charges: 9 }, 10_000), { charges: 8, progress: 0, charging: false });
});

test('empty and partially charged spawners report progress without mutating input', () => {
  assert.deepEqual(getSpawnerShade(farm, 0), { charges: 0, progress: 0, charging: true });
  const partial = { ...farm, charges: 3 };
  assert.deepEqual(getSpawnerShade(partial, 15_000), { charges: 3, progress: 0.5, charging: true });
  assert.deepEqual(partial, { ...farm, charges: 3 });
  assert.deepEqual(getSpawnerShade(farm, -10_000), { charges: 0, progress: 0, charging: true });
});

test('elapsed intervals refresh charge count and reset next-charge progress at boundaries', () => {
  assert.deepEqual(getSpawnerShade(farm, 29_999), { charges: 0, progress: 1 - 1 / 30_000, charging: true });
  assert.deepEqual(getSpawnerShade(farm, 30_000), { charges: 1, progress: 0, charging: true });
  assert.deepEqual(getSpawnerShade(farm, 75_000), { charges: 2, progress: 0.5, charging: true });
  assert.deepEqual(getSpawnerShade(farm, 240_000), { charges: 8, progress: 0, charging: false });
  assert.deepEqual(getSpawnerShade(farm, 999_999), { charges: 8, progress: 0, charging: false });
});

test('uses the spawner type recharge interval', () => {
  const mine = { ...farm, type: 'mine', nextRechargeAt: 120_000 };
  assert.deepEqual(getSpawnerShade(mine, 60_000), { charges: 0, progress: 0.5, charging: true });
  assert.deepEqual(getSpawnerShade(mine, 120_000), { charges: 1, progress: 0, charging: true });
});
