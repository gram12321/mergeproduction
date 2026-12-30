import { useState } from 'react';
import { Platform, Pressable, StyleSheet, Text, TextInput, View } from 'react-native';
import { router } from 'expo-router';
import { useBoardStore } from '../ui/boardStore';

function isLoopbackHost(hostname: string) {
  return hostname === 'localhost' || hostname === '127.0.0.1' || hostname === '[::1]' || hostname === '::1';
}

export default function AdminScreen() {
  const balance = useBoardStore((state) => state.balance);
  const addCoins = useBoardStore((state) => state.addCoins);
  const resetAllCharges = useBoardStore((state) => state.resetAllCharges);
  const persistenceError = useBoardStore((state) => state.persistenceError);
  const [amount, setAmount] = useState('');
  const [message, setMessage] = useState('');
  const available = Platform.OS === 'web' && typeof window !== 'undefined' && isLoopbackHost(window.location.hostname);

  if (!available) {
    return <View style={styles.container}><Text style={styles.title}>Admin dashboard unavailable</Text><Text>Open this page from the local development server.</Text></View>;
  }

  const submit = () => {
    const parsed = Number(amount);
    if (!/^\d+$/.test(amount.trim()) || !addCoins(parsed)) {
      setMessage('Enter a positive whole number that fits the balance limit.');
      return;
    }
    setMessage(`Added ${parsed} coins.`);
    setAmount('');
  };

  return (
    <View style={styles.container}>
      <Text style={styles.title}>Local admin</Text>
      <Pressable accessibilityRole="link" onPress={() => router.replace('/')} style={styles.button}><Text style={styles.buttonText}>Back to game</Text></Pressable>
      <Text accessibilityLiveRegion="polite">Current balance: {balance} coins</Text>
      <TextInput accessibilityLabel="Coins to add" keyboardType="number-pad" value={amount} onChangeText={setAmount} placeholder="Amount" style={styles.input} />
      <Pressable accessibilityRole="button" onPress={submit} style={styles.button}><Text style={styles.buttonText}>Add coins</Text></Pressable>
      <Pressable accessibilityRole="button" onPress={() => { resetAllCharges(); setMessage('All spawner charges reset.'); }} style={styles.button}><Text style={styles.buttonText}>Reset all charges</Text></Pressable>
      <Text accessibilityLiveRegion="polite">{persistenceError ?? message}</Text>
    </View>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, justifyContent: 'center', alignItems: 'center', gap: 16, padding: 24, backgroundColor: '#fff8ec' },
  title: { fontSize: 28, fontWeight: '700' },
  input: { width: '100%', maxWidth: 320, borderWidth: 1, borderColor: '#76512e', borderRadius: 8, padding: 12 },
  button: { minHeight: 48, justifyContent: 'center', borderRadius: 8, paddingHorizontal: 20, backgroundColor: '#714522' },
  buttonText: { color: 'white', fontWeight: '700' },
});
