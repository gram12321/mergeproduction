import { useEffect, useState } from 'react';
import { ActivityIndicator, Pressable, StyleSheet, Text, View } from 'react-native';
import { Stack } from 'expo-router';
import { PaperProvider } from 'react-native-paper';
import { SafeAreaProvider } from 'react-native-safe-area-context';
import { loadLocalSave, resetLocalGameData } from '../game/persistence/localSave.ts';
import { useBoardStore } from '../ui/boardStore.ts';

const styles = StyleSheet.create({
  error: { textAlign: 'center', marginBottom: 16 },
  resetButton: { minHeight: 48, justifyContent: 'center', paddingHorizontal: 20, borderRadius: 8, backgroundColor: '#714522' },
  resetButtonText: { color: '#fff', fontWeight: '700' },
});

export default function RootLayout() {
  const [ready, setReady] = useState(false);
  const [loadError, setLoadError] = useState(false);

  useEffect(() => {
    loadLocalSave()
      .then(save => {
        useBoardStore.getState().restore(save);
        setReady(true);
      })
      .catch(() => setLoadError(true));
  }, []);

  const resetGameData = async () => {
    try {
      const save = await resetLocalGameData();
      useBoardStore.getState().restore(save);
      setLoadError(false);
      setReady(true);
    } catch {
      setLoadError(true);
    }
  };

  return (
    <SafeAreaProvider>
      <PaperProvider>
        {ready ? <Stack screenOptions={{ headerShown: false }} /> : (
          <View style={{ flex: 1, alignItems: 'center', justifyContent: 'center', padding: 24 }}>
            {loadError ? (
              <>
                <Text style={styles.error}>Could not load game data. Reset game data to start a new game.</Text>
                <Pressable accessibilityRole="button" onPress={resetGameData} style={styles.resetButton}>
                  <Text style={styles.resetButtonText}>Reset game data</Text>
                </Pressable>
              </>
            ) : <ActivityIndicator accessibilityLabel="Loading saved game" />}
          </View>
        )}
      </PaperProvider>
    </SafeAreaProvider>
  );
}
