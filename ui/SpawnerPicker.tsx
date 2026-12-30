import { Pressable, StyleSheet, Text, View } from 'react-native';
import { SPAWNER_DEFINITIONS, spawnerOffers, type SpawnerKind } from '../game/core';
import { ItemArt } from './ItemArt';

type SpawnerPickerProps = {
  balance: number;
  full: boolean;
  holding: boolean;
  onBuy: (type: SpawnerKind) => void;
};

const names: Record<SpawnerKind, string> = { farm: 'Farm', plantation: 'Plantation', mine: 'Mine' };

export function SpawnerPicker({ balance, full, holding, onBuy }: SpawnerPickerProps) {
  return (
    <View style={styles.row}>
      {spawnerOffers(balance).map(({ type, price, affordable }) => {
        const reason = full ? 'Board full' : holding ? 'Release item' : !affordable ? 'Not enough coins' : '';
        const disabled = Boolean(reason);
        return (
          <Pressable
            key={type}
            accessibilityRole="button"
            accessibilityLabel={`Buy ${names[type]} for ${price} coins${reason ? `. ${reason}` : ''}`}
            accessibilityState={{ disabled }}
            disabled={disabled}
            onPress={() => onBuy(type)}
            style={({ pressed }) => [styles.offer, disabled && styles.unavailable, pressed && styles.pressed]}
          >
            <View style={styles.art}>
              <ItemArt entity={{ kind: 'spawner', type, level: SPAWNER_DEFINITIONS[type].level, charges: SPAWNER_DEFINITIONS[type].maxCharges, nextRechargeAt: null }} />
            </View>
            <Text style={styles.name}>{names[type]}</Text>
            <Text style={styles.price}>{price} coins</Text>
            <Text style={disabled ? styles.reason : styles.buy}>{reason || 'Buy'}</Text>
          </Pressable>
        );
      })}
    </View>
  );
}

const styles = StyleSheet.create({
  row: { marginBottom: 10, flexDirection: 'row', gap: 6, padding: 6, borderRadius: 14, backgroundColor: '#FFF5DF' },
  offer: { flex: 1, minWidth: 0, alignItems: 'center', paddingVertical: 6, paddingHorizontal: 3, gap: 2, borderRadius: 10, backgroundColor: '#F3E2C7' },
  unavailable: { backgroundColor: '#E4D2C2' },
  pressed: { opacity: 0.72 },
  art: { width: 40, height: 40 },
  name: { color: '#294638', fontSize: 13, fontWeight: '800', textAlign: 'center' },
  price: { color: '#66462D', fontSize: 12, fontWeight: '700', textAlign: 'center' },
  buy: { color: '#FFF8DC', backgroundColor: '#315244', borderRadius: 10, paddingHorizontal: 12, paddingVertical: 2, fontSize: 12, fontWeight: '800' },
  reason: { color: '#674831', fontSize: 12, fontWeight: '700', textAlign: 'center' },
});
