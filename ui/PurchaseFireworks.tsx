import { useEffect, useLayoutEffect, useRef } from 'react';
import { AccessibilityInfo, Animated, Easing, StyleSheet, Text, View } from 'react-native';

const bursts = [
  { left: '23%', top: '27%', color: '#FF9368' },
  { left: '76%', top: '29%', color: '#A8E5C7' },
  { left: '50%', top: '74%', color: '#FFD36B' },
] as const;
const sparks = Array.from({ length: 12 }, (_, index) => {
  const angle = index * Math.PI / 6;
  const radius = index % 2 ? 31 : 48;
  return { left: 50 + radius * Math.cos(angle), top: 50 + radius * Math.sin(angle), angle };
});

export function PurchaseFireworks({ label, onComplete }: { label: string; onComplete: () => void }) {
  const complete = useRef(onComplete);
  const progress = useRef(new Animated.Value(0)).current;
  useLayoutEffect(() => { complete.current = onComplete; }, [onComplete]);

  useEffect(() => {
    let active = true;
    let staticOnly = false;
    let animation: Animated.CompositeAnimation | undefined;
    const finish = () => {
      if (!active) return;
      active = false;
      complete.current();
    };
    // Keep the label visible even if the motion preference never resolves.
    progress.setValue(0);
    let timer = setTimeout(finish, 1100);
    const subscription = AccessibilityInfo.addEventListener('reduceMotionChanged', (enabled) => {
      if (!active || !enabled) return;
      staticOnly = true;
      animation?.stop();
      progress.setValue(0);
    });
    AccessibilityInfo.isReduceMotionEnabled().then((reduced) => {
      if (!active || reduced || staticOnly) return;
      animation = Animated.timing(progress, {
        toValue: 1, duration: 1100, easing: Easing.linear, useNativeDriver: true,
      });
      animation.start(({ finished }) => { if (finished) finish(); });
      clearTimeout(timer);
      timer = setTimeout(finish, 1500);
    }).catch(() => {});
    AccessibilityInfo.announceForAccessibility(label);
    return () => {
      active = false;
      clearTimeout(timer);
      subscription.remove();
      animation?.stop();
    };
  }, [label, progress]);

  return (
    <View pointerEvents="none" accessible accessibilityLabel={label} style={styles.overlay}>
      {bursts.map(({ left, top, color }, index) => {
        const start = index * 0.2;
        const opacity = progress.interpolate({
          inputRange: [start, start + 0.06, start + 0.32, start + 0.6],
          outputRange: [0, 1, 1, 0], extrapolate: 'clamp',
        });
        const scale = progress.interpolate({
          inputRange: [start, start + 0.24, start + 0.6], outputRange: [0.1, 0.85, 1.15], extrapolate: 'clamp',
        });
        return (
          <Animated.View key={color} style={[styles.burst, { left, top, opacity, transform: [{ scale }] }]}>
            {sparks.map(({ left: x, top: y, angle }, i) => (
              <View key={i} style={[styles.spark, {
                left: x, top: y, backgroundColor: i % 2 ? '#FFF8DC' : color, transform: [{ rotate: `${angle}rad` }],
              }]} />
            ))}
          </Animated.View>
        );
      })}
      <View style={styles.banner}><Text style={styles.label}>{label}</Text></View>
    </View>
  );
}

const styles = StyleSheet.create({
  overlay: {
    ...StyleSheet.absoluteFill, zIndex: 3, overflow: 'hidden', alignItems: 'center', justifyContent: 'center',
    backgroundColor: 'rgba(36, 63, 52, 0.48)',
  },
  burst: { position: 'absolute', width: 100, height: 100, marginLeft: -50, marginTop: -50 },
  spark: { position: 'absolute', width: 12, height: 5, marginLeft: -6, marginTop: -2.5, borderRadius: 3 },
  banner: {
    maxWidth: '90%', paddingHorizontal: 18, paddingVertical: 11, backgroundColor: '#FFF8DC',
    borderRadius: 14, borderColor: '#B35135', borderWidth: 2,
  },
  label: { color: '#243F34', fontSize: 18, fontWeight: '800', textAlign: 'center' },
});
