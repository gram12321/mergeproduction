import { useEffect, useLayoutEffect, useMemo, useRef, useState } from 'react';
import { AccessibilityInfo, Animated, Image, Platform, Pressable, ScrollView, StyleSheet, Text, View } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';
import { StatusBar } from 'expo-status-bar';
import { BOARD_COLUMNS, BOARD_ROWS, ITEM_DEFINITIONS, SPAWNER_DEFINITIONS, performMove, spawnerOffers, type BoardEntity } from '../game/core';
import { PurchaseFireworks } from './PurchaseFireworks';
import { ItemArt } from './ItemArt';
import { createBoardGesture } from './boardGesture';
import { useBoardStore } from './boardStore';

type Drag = { item: BoardEntity; target: number | null; source: number };
const names: Record<BoardEntity['type'], string> = { grain: 'Grain', flour: 'Flour', bread: 'Bread', farm: 'Farm', plantation: 'Plantation', sugarcane: 'Sugarcane', mine: 'Mine', iron: 'Iron', coal: 'Coal', coin: 'Coin', purseOfCoins: 'Purse of coins', diamond: 'Diamond' };

function DropOutline({ outcome, reduced }: { outcome: 'move' | 'merge' | 'invalid'; reduced: boolean }) {
  const reveal = useRef(new Animated.Value(reduced ? 1 : 0)).current;
  useLayoutEffect(() => {
    if (reduced) { reveal.setValue(1); return; }
    const animation = Animated.timing(reveal, { toValue: 1, duration: 110, useNativeDriver: true });
    animation.start();
    return () => animation.stop();
  }, [reduced, reveal]);
  return (
    <Animated.View pointerEvents="none" style={[styles.outline, styles[outcome], {
      transform: [{ scale: reveal.interpolate({ inputRange: [0, 1], outputRange: [0.83, 1] }) }],
    }]}>
      {outcome !== 'move' && <Text style={styles.mark}>{outcome === 'merge' ? '+' : '×'}</Text>}
    </Animated.View>
  );
}

export function BakeryBoard() {
  const { board, balance, selected, message, notice, feedback, select, activateSpawner, sellSelected, pending, buy, finishPurchase } = useBoardStore();
  const [shopOpen, setShopOpen] = useState(false);
  const offers = spawnerOffers(balance);
  const affordable = offers.find(offer => offer.affordable);
  const [reducedMotion, setReducedMotion] = useState(true);
  const [drag, setDrag] = useState<Drag | null>(null);
  const [width, setWidth] = useState(0);
  const pulse = useRef(new Animated.Value(1)).current;
  const progress = useRef(new Animated.Value(1)).current;
  const gesture = useMemo(createBoardGesture, []);
  const position = useRef(new Animated.ValueXY()).current;
  const hover = useRef<number | null | undefined>(undefined);
  const [holding, setHolding] = useState(false);
  const cancel = () => {
    gesture.cancel();
    setHolding(false);
    setDrag(null);
  };

  useEffect(() => {
    let mounted = true;
    AccessibilityInfo.isReduceMotionEnabled().then((enabled) => { if (mounted) setReducedMotion(enabled); }).catch(() => {});
    const subscription = AccessibilityInfo.addEventListener('reduceMotionChanged', setReducedMotion);
    return () => { mounted = false; subscription.remove(); };
  }, []);
  useEffect(() => { if (notice) AccessibilityInfo.announceForAccessibility(message); }, [message, notice]);
  useLayoutEffect(() => {
    pulse.stopAnimation();
    progress.stopAnimation();
    pulse.setValue(1);
    progress.setValue(1);
    if (feedback && !reducedMotion) {
      progress.setValue(0);
      const duration = feedback.outcome === 'merge' ? 320 : feedback.offset ? 120 : 200;
      Animated.timing(progress, { toValue: 1, duration, useNativeDriver: true }).start();
      if (feedback.outcome === 'merge') {
        pulse.setValue(0.74);
        Animated.sequence([
          Animated.timing(pulse, { toValue: 1.12, duration: 130, useNativeDriver: true }),
          Animated.timing(pulse, { toValue: 1, duration: 180, useNativeDriver: true }),
        ]).start();
      }
    }
    return () => { pulse.stopAnimation(); progress.stopAnimation(); };
  }, [feedback, reducedMotion, pulse, progress]);

  const cellSize = width / BOARD_COLUMNS;
  const full = board.every((item) => item !== null);
  const selectedEntity = selected === null ? null : board[selected];
  const selectedName = selectedEntity ? names[selectedEntity.type] : 'Nothing selected';
  const selectedClass = selectedEntity?.kind === 'spawner' ? 'Spawner' : selectedEntity ? 'Merge item' : 'Select an item on the board';
  const selectedMergeTarget = selectedEntity?.kind === 'item' ? ITEM_DEFINITIONS[selectedEntity.type].mergesInto : undefined;
  const selectedUse = selectedEntity?.kind === 'spawner'
    ? `Double-tap to produce ${SPAWNER_DEFINITIONS[selectedEntity.type].spawns.map(({ item }) => names[item]).join(' or ')}.`
    : selectedEntity
      ? selectedMergeTarget ? `Merge with another ${selectedName} to make ${names[selectedMergeTarget]}.` : 'No merge upgrade is defined for this item yet.'
      : 'Tap an occupied space to see its class and use.';
  const lastTap = useRef<{ index: number; time: number } | null>(null);
  const moveX = feedback?.offset?.x ?? (feedback ? ((feedback.from % BOARD_COLUMNS) - (feedback.to % BOARD_COLUMNS)) * cellSize : 0);
  const moveY = feedback?.offset?.y ?? (feedback ? (Math.floor(feedback.from / BOARD_COLUMNS) - Math.floor(feedback.to / BOARD_COLUMNS)) * cellSize : 0);
  const landing = feedback?.outcome === 'merge' ? { transform: [{ scale: pulse }] } : {
    transform: [
      { translateX: progress.interpolate({ inputRange: [0, 1], outputRange: [moveX, 0] }) },
      { translateY: progress.interpolate({ inputRange: [0, 1], outputRange: [moveY, 0] }) },
    ],
  };
  return (
    <SafeAreaView style={styles.safe}>
      <StatusBar style="dark" />
      <ScrollView scrollEnabled={!holding} contentContainerStyle={styles.content}>
        <View style={styles.page}>
          <View style={styles.header}><Text style={styles.brand}>MERGEPRODUCTION</Text><Text style={styles.headerDetail}>THE LITTLE BAKERY</Text></View>
          <Text accessibilityRole="header" style={styles.title}>A little room{ '\n' }to <Text style={styles.titleAccent}>make more.</Text></Text>
          <Text style={styles.intro}>A cozy counter for your next good idea.</Text>
          <View style={styles.boardHeading}>
            <Text accessibilityRole="header" style={styles.sectionTitle}>Your counter</Text>
            {affordable && !pending ? (
              <Pressable accessibilityRole="button" accessibilityLabel={`Spawner shop, ${balance} coins`}
                accessibilityState={{ expanded: shopOpen }} disabled={holding}
                onPress={() => setShopOpen(!shopOpen)} style={styles.shopButton}>
                <Image accessible={false} source={require('./art/purse-of-coins.png')} style={styles.shopIcon} />
                <Text style={styles.shopLabel}>{shopOpen ? 'Close' : '+ Spawner'}</Text>
              </Pressable>
            ) : <Text style={styles.boardCaption}>{BOARD_COLUMNS} × {BOARD_ROWS} spaces</Text>}
          </View>
          {shopOpen && affordable && !pending && (
            <View style={styles.shop}>
              <Text style={styles.balance}>{balance} coins · {full ? 'Clear a tile to buy' : 'Choose a spawner'}</Text>
              {offers.map(({ type, price, affordable: canPay }) => (
                <Pressable key={type} accessibilityRole="button" disabled={!canPay || full || holding}
                  accessibilityLabel={`Buy ${names[type]} for ${price} coins`}
                  onPress={() => { setShopOpen(false); buy(type); }}
                  style={({ pressed }) => [styles.offer, (!canPay || full) && styles.sellDisabled, pressed && styles.pressed]}>
                  <View style={styles.shopIcon}><ItemArt entity={{ kind: 'spawner', type, level: SPAWNER_DEFINITIONS[type].level }} /></View>
                  <Text style={styles.balance}>{names[type]}</Text>
                  <Text style={styles.price}>{canPay && !full ? 'Buy · ' : ''}{price} coins</Text>
                </Pressable>
              ))}
            </View>
          )}
          <View style={styles.boardFrame}>
          <View pointerEvents={pending ? 'none' : 'auto'} accessibilityElementsHidden={!!pending}
            importantForAccessibility={pending ? 'no-hide-descendants' : 'auto'}
            onLayout={({ nativeEvent }) => { cancel(); setWidth(nativeEvent.layout.width); }} style={styles.board}>
            {board.map((item, index) => {
              const isSelected = selected === index;
              const dark = (Math.floor(index / BOARD_COLUMNS) + index % BOARD_COLUMNS) % 2 === 1;
              const outcome = drag?.target === index && drag.source !== index
                ? performMove(board, drag.source, index).outcome : null;
              return <View key={index}
                style={[styles.cell, { width: `${100 / BOARD_COLUMNS}%`, zIndex: feedback?.to === index ? 1 : 0 }, item && styles.draggable]}
                onStartShouldSetResponderCapture={() => !!item && width > 0}
                onResponderGrant={({ nativeEvent: e }) => {
                  if (e.touches.length > 1) return cancel();
                  // Derive the board origin from the pressed cell, without waiting for a window measurement.
                  gesture.begin(index, {
                    x: e.pageX - e.locationX - (index % BOARD_COLUMNS) * cellSize,
                    y: e.pageY - e.locationY - Math.floor(index / BOARD_COLUMNS) * cellSize,
                    width,
                  }, e.pageX, e.pageY);
                  hover.current = undefined;
                  setHolding(true);
                }}
                onResponderStart={({ nativeEvent: e }) => { if (e.touches.length > 1) cancel(); }}
                onResponderMove={({ nativeEvent: e }) => {
                  if (!item || e.touches.length > 1) return cancel();
                  const point = gesture.move(e.pageX, e.pageY);
                  if (!point) return;
                  position.setValue(point.position);
                  if (hover.current !== point.target) {
                    hover.current = point.target;
                    setDrag({ source: index, item, target: point.target });
                  }
                }}
                onResponderRelease={({ nativeEvent: e }) => {
                  const action = gesture.end(e.pageX, e.pageY);
                  setHolding(false);
                  setDrag(null);
                  if (action?.kind === 'tap') {
                    const entity = board[action.source];
                    const now = Date.now();
                    if (entity?.kind === 'spawner' && lastTap.current?.index === action.source && now - lastTap.current.time < 350) {
                      lastTap.current = null;
                      activateSpawner(action.source);
                    } else {
                      lastTap.current = { index: action.source, time: now };
                      select(action.source);
                    }
                  }
                  if (action?.kind === 'drop') useBoardStore.getState().move(action.source, action.target, action.offset);
                }}
                onResponderTerminationRequest={() => false}
                onResponderTerminate={cancel}>
                <Pressable accessibilityRole="button" accessibilityLabel={`Row ${Math.floor(index / BOARD_COLUMNS) + 1}, column ${index % BOARD_COLUMNS + 1}, ${item ? `${names[item.type]} level ${item.level}` : 'empty'}`} accessibilityState={{ selected: isSelected }} accessibilityHint={isSelected ? 'Tap to clear selection.' : 'Tap to select or place an item.'}
                  onPress={({ nativeEvent }) => {
                    // Pointer releases on occupied tiles are already handled by the responder.
                    if (item && Platform.OS === 'web' && 'detail' in nativeEvent && nativeEvent.detail) return;
                    select(index);
                  }} style={styles.tile}>
                <View pointerEvents="none" style={[styles.tile, dark && styles.darkTile]}>
                  {item && drag?.source !== index ? (
                    <Animated.View style={[styles.itemWrap, feedback?.to === index && landing]}>
                      <ItemArt entity={item} />
                    </Animated.View>
                  ) : null}
                  {feedback?.to === index && feedback.outcome === 'merge' && !reducedMotion ? <View pointerEvents="none" accessible={false} style={styles.burst}>
                    {[[-1, -1], [1, -1], [-1, 1], [1, 1]].map(([x, y], particle) => <Animated.View key={particle} style={[styles.crumb, { opacity: progress.interpolate({ inputRange: [0, 0.6, 1], outputRange: [1, 1, 0] }), transform: [{ translateX: progress.interpolate({ inputRange: [0, 1], outputRange: [0, x * 25] }) }, { translateY: progress.interpolate({ inputRange: [0, 1], outputRange: [0, y * 25] }) }] }]} />)}
                  </View> : null}
                  {isSelected && !drag && <View style={[styles.outline, styles.selected]} />}
                  {outcome && <DropOutline outcome={outcome} reduced={reducedMotion} />}
                </View>
                </Pressable>
              </View>;
            })}
            {drag && cellSize > 0 && (
              <Animated.View pointerEvents="none" style={[styles.dragPreview, {
                width: cellSize, height: cellSize, transform: position.getTranslateTransform(),
              }]}>
                <ItemArt entity={drag.item} />
              </Animated.View>
            )}
          </View>
          {pending && <PurchaseFireworks label={`${names[pending.type]} purchased!`} onComplete={finishPurchase} />}
          </View>
          <View accessibilityLiveRegion="polite" style={styles.itemInfo}>
            <View style={styles.itemInfoHeading}>
              <Text style={styles.itemInfoName}>{selectedName}{selectedEntity ? ` (Lv. ${selectedEntity.level})` : ''}</Text>
              <Text style={styles.itemInfoClass}>{selectedClass}</Text>
            </View>
            <Text style={styles.itemInfoUse}>{selectedUse}</Text>
            <View style={styles.saleRow}>
              <Text accessibilityLabel={`Balance: ${balance} coins`} style={styles.balance}>Balance: {balance} ◉</Text>
              <Pressable accessibilityRole="button" accessibilityLabel={selectedEntity?.kind === 'item' ? `Sell ${selectedName} for ${ITEM_DEFINITIONS[selectedEntity.type].value} coins` : 'Sell unavailable'} accessibilityState={{ disabled: selectedEntity?.kind !== 'item' }} disabled={selectedEntity?.kind !== 'item'} onPress={sellSelected} style={({ pressed }) => [styles.sellButton, selectedEntity?.kind !== 'item' && styles.sellDisabled, pressed && selectedEntity?.kind === 'item' && styles.pressed]}>
                <Image accessible={false} source={require('./art/sell-icon.png')} resizeMode="contain" style={styles.sellIcon} />
              </Pressable>
            </View>
          </View>
          {full ? <Text style={styles.fullExplanation}>Counter full. Merge matching items to make room.</Text> : null}
        </View>
      </ScrollView>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  safe: { flex: 1, backgroundColor: '#F9F4E9' }, content: { flexGrow: 1, paddingHorizontal: 20, paddingTop: 16, paddingBottom: 36 }, page: { width: '100%', maxWidth: 440, alignSelf: 'center' },
  header: { flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center', gap: 8 }, brand: { color: '#315244', fontSize: 11, letterSpacing: 1.1, fontWeight: '800', flexShrink: 1 }, headerDetail: { color: '#805A43', fontSize: 10, fontWeight: '700', letterSpacing: 0.8 },
  title: { color: '#243F34', fontSize: 38, lineHeight: 42, fontWeight: '800', letterSpacing: -1, marginTop: 25 }, titleAccent: { color: '#B35135' }, intro: { color: '#5D6A59', fontSize: 15, lineHeight: 22, marginTop: 8 },
  boardHeading: { marginTop: 25, marginBottom: 9, flexDirection: 'row', alignItems: 'baseline', justifyContent: 'space-between' }, sectionTitle: { color: '#294638', fontSize: 19, fontWeight: '800' }, boardCaption: { color: '#6A6C59', fontSize: 12, fontWeight: '600' },
  shopButton: { flexDirection: 'row', alignItems: 'center', gap: 5, backgroundColor: '#315244', borderRadius: 24, paddingHorizontal: 12, minHeight: 46 },
  shopLabel: { fontWeight: '800', color: '#FFF8DC' },
  shopIcon: { width: 34, height: 34 },
  shop: { backgroundColor: '#FFF5DF', borderRadius: 14, padding: 12, gap: 6, marginBottom: 10 },
  offer: { flexDirection: 'row', alignItems: 'center', gap: 8, minHeight: 48, paddingHorizontal: 8, backgroundColor: '#F3E2C7', borderRadius: 10 },
  price: { marginLeft: 'auto', color: '#66462D', fontWeight: '700', flexShrink: 1 },
  boardFrame: { backgroundColor: '#AD7953', padding: 3, paddingBottom: 6, borderRadius: 4 },
  board: { flexDirection: 'row', flexWrap: 'wrap' },
  itemInfo: { marginTop: 10, paddingHorizontal: 14, paddingVertical: 11, backgroundColor: '#DDE8E5', borderColor: '#9BB8AA', borderWidth: 1, borderRadius: 12 },
  itemInfoHeading: { flexDirection: 'row', alignItems: 'baseline', justifyContent: 'space-between', gap: 8, flexWrap: 'wrap' },
  itemInfoName: { color: '#294638', fontSize: 15, fontWeight: '800' },
  itemInfoClass: { color: '#53685B', fontSize: 12, fontWeight: '700' },
  itemInfoUse: { color: '#3F5146', fontSize: 13, lineHeight: 18, marginTop: 4 },
  saleRow: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', gap: 12, marginTop: 9 },
  balance: { color: '#294638', fontSize: 14, fontWeight: '800' },
  sellButton: { width: 44, height: 44, alignItems: 'center', justifyContent: 'center' },
  sellDisabled: { opacity: 0.45 },
  sellIcon: { width: 42, height: 42 },
  cell: { aspectRatio: 1 },
  draggable: { cursor: 'pointer', ...Platform.select({ web: { touchAction: 'none' }, default: {} }) },
  tile: { flex: 1, backgroundColor: '#E4D2C2' },
  darkTile: { backgroundColor: '#D2BAAA' },
  itemWrap: { flex: 1 },
  outline: { position: 'absolute', top: 2, bottom: 2, left: 2, right: 2, borderWidth: 3, borderRadius: 9 },
  selected: { borderColor: '#285941' },
  move: { borderColor: '#FFF8DC', borderStyle: 'dashed' },
  merge: { borderColor: '#367746' },
  invalid: { borderColor: '#963C2B' },
  mark: { position: 'absolute', bottom: 0, right: 0, width: 22, lineHeight: 22, textAlign: 'center', borderRadius: 6, backgroundColor: '#FFF8DC', color: '#442D21', fontSize: 20, fontWeight: '900' },
  burst: { position: 'absolute', top: 0, bottom: 0, left: 0, right: 0, alignItems: 'center', justifyContent: 'center' }, crumb: { position: 'absolute', width: 7, height: 7, borderRadius: 4, backgroundColor: '#B35135' }, disabledButton: { backgroundColor: '#66786A' }, fullExplanation: { color: '#674831', fontSize: 14, lineHeight: 20, marginTop: 10, fontWeight: '600' },
  dragPreview: { position: 'absolute', left: 0, top: 0, zIndex: 2 },
  message: { color: '#375441', fontSize: 14, lineHeight: 20, fontWeight: '700', marginTop: 12, minHeight: 40 }, actions: { flexDirection: 'row', gap: 10, marginTop: 10 }, primaryButton: { backgroundColor: '#315D46', borderRadius: 13, minHeight: 54, flex: 1, paddingHorizontal: 18, flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center' }, primaryText: { color: '#FFFFFF', fontSize: 16, fontWeight: '800' }, primaryPlus: { color: '#FFFFFF', fontSize: 25, fontWeight: '400' }, resetButton: { borderColor: '#9C785C', borderWidth: 1, borderRadius: 13, minHeight: 54, paddingHorizontal: 22, justifyContent: 'center' }, resetText: { color: '#674831', fontSize: 15, fontWeight: '700' }, pressed: { opacity: 0.72 },
  instructions: { borderTopWidth: 1, borderTopColor: '#DFD0B8', marginTop: 25, paddingTop: 18 }, instructionsTitle: { color: '#294638', fontSize: 17, fontWeight: '800' }, instructionsText: { color: '#5D5C4D', fontSize: 14, lineHeight: 21, marginTop: 7 },
});
