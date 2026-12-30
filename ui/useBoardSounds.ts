import { createAudioPlayer } from 'expo-audio';
import { useEffect } from 'react';
import { useBoardStore } from './boardStore';

export function useBoardSounds() {
  useEffect(() => {
    const players = {
      move: createAudioPlayer(require('../assets/sounds/move.wav')),
      merge: createAudioPlayer(require('../assets/sounds/merge.wav')),
      'multi-merge': createAudioPlayer(require('../assets/sounds/multi-merge.wav')),
      invalid: createAudioPlayer(require('../assets/sounds/invalid.wav')),
      spawn: createAudioPlayer(require('../assets/sounds/spawn.wav')),
      'bonus-spawn': createAudioPlayer(require('../assets/sounds/bonus-spawn.wav')),
      fireworks: createAudioPlayer(require('../assets/sounds/fireworks.wav')),
    };
    const unsubscribe = useBoardStore.subscribe(({ sounds }, previous) => {
      if (sounds === previous.sounds) return;
      for (const sound of sounds) {
        const player = players[sound];
        try {
          void player.seekTo(0).catch(() => {});
          player.play();
        } catch {
          // Audio must never interrupt the board action or its save.
        }
      }
    });
    return () => {
      unsubscribe();
      Object.values(players).forEach(player => player.remove());
    };
  }, []);
}
