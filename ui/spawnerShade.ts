import { rechargeSpawner, SPAWNER_DEFINITIONS, type Spawner } from '../game/core/index.ts';

export type SpawnerShade = {
  charges: number;
  progress: number;
  charging: boolean;
};

export function getSpawnerShade(spawner: Spawner, now: number): SpawnerShade {
  const refreshed = rechargeSpawner(spawner, now);
  if (refreshed.nextRechargeAt === null) {
    return { charges: refreshed.charges, progress: 0, charging: false };
  }

  const interval = SPAWNER_DEFINITIONS[refreshed.type].rechargeIntervalMs;
  const progress = Math.max(0, Math.min(1, 1 - (refreshed.nextRechargeAt - now) / interval));
  return { charges: refreshed.charges, progress, charging: true };
}
