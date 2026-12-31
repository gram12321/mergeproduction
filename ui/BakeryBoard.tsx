import { useEffect, useLayoutEffect, useMemo, useRef, useState } from 'react';
import { AccessibilityInfo, Animated, Image, Platform, Pressable, ScrollView, StyleSheet, Text, View } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';
import { StatusBar } from 'expo-status-bar';
import { router } from 'expo-router';
import { BOARD_COLUMNS, CRAFT_RECIPES, ITEM_DEFINITIONS, MAX_SIZE_LEVEL, SIZE_UNIT_COUNTS, SPAWNER_DEFINITIONS, getSpawnerDefinition, MAX_SPAWNER_LEVEL, findMergeHints, getBonusSpawnChance, getItemName, getItemValue, getRecipeProfit, performMove, rechargeSpawner, type BoardEntity, type ItemKind, type SizeLevel, type SpawnerKind } from '../game/core';
import { SpawnerPicker } from './SpawnerPicker';
import { PurchaseFireworks } from './PurchaseFireworks';
import { ItemArt } from './ItemArt';
import { createBoardGesture } from './boardGesture';
import { useBoardStore } from './boardStore';
import { useBoardSounds } from './useBoardSounds';
import { getSpawnerShade } from './spawnerShade';

type Drag = { item: BoardEntity; target: number | null; source: number };
const spawnerNames: Record<SpawnerKind, string> = { farm: 'Farm', plantation: 'Plantation', mine: 'Mine' };
const itemName = (type: ItemKind, sizeLevel: SizeLevel = 1) => getItemName({ type, sizeLevel });
const typeName = (type: ItemKind | SpawnerKind) => type in ITEM_DEFINITIONS
  ? itemName(type as ItemKind)
  : spawnerNames[type as SpawnerKind];
const entityName = (entity: BoardEntity) => entity.kind === 'item' ? getItemName(entity) : spawnerNames[entity.type];

function SpawnerShade({ progress, size, empty }: { progress: number; size: number; empty: boolean }) {
  const segments = 48;
  const radius = size * 0.72;
  const halfWidth = radius * Math.tan(Math.PI / segments) + 0.5;
  return (
    <View pointerEvents="none" accessible={false} style={styles.spawnerShade}>
      {Array.from({ length: segments }, (_, index) => index / segments >= progress && (
        <View key={index} style={[StyleSheet.absoluteFill, { transform: [{ rotate: `${180 + index * 360 / segments}deg` }] }]}>
          <View style={{ position: 'absolute', left: size / 2 - halfWidth, top: size / 2, width: 0, height: 0,
            borderLeftWidth: halfWidth, borderRightWidth: halfWidth, borderBottomWidth: radius,
            borderLeftColor: 'transparent', borderRightColor: 'transparent', borderBottomColor: empty ? 'rgba(24, 34, 29, 0.72)' : 'rgba(24, 34, 29, 0.36)' }} />
        </View>
      ))}
    </View>
  );
}

function DropOutline({ outcome, reduced, showMark = true }: { outcome: 'move' | 'merge' | 'multi-merge' | 'invalid'; reduced: boolean; showMark?: boolean }) {
  const reveal = useRef(new Animated.Value(reduced ? 1 : 0)).current;
  useLayoutEffect(() => {
    if (reduced) { reveal.setValue(1); return; }
    const animation = Animated.timing(reveal, { toValue: 1, duration: 110, useNativeDriver: true });
    animation.start();
    return () => animation.stop();
  }, [reduced, reveal]);
  return (
    <Animated.View pointerEvents="none" style={[styles.outline, styles[outcome === 'multi-merge' ? 'participant' : outcome], {
      transform: [{ scale: reveal.interpolate({ inputRange: [0, 1], outputRange: [0.83, 1] }) }],
    }]}>
      {showMark && outcome !== 'move' && <Text style={styles.mark}>{outcome === 'merge' ? '+' : '×'}</Text>}
    </Animated.View>
  );
}

export function BakeryBoard() {
  useBoardSounds();
  const { board, balance, selected, mergeMode, setMergeMode, message, notice, feedback, select, activateSpawner, sellSelected, pending, buy, finishPurchase } = useBoardStore();
  const [shopOpen, setShopOpen] = useState(false);
  const [reducedMotion, setReducedMotion] = useState(true);
  const [drag, setDrag] = useState<Drag | null>(null);
  const [width, setWidth] = useState(0);
  const [clockNow, setClockNow] = useState(Date.now());
  useEffect(() => {
    setClockNow(Date.now());
    if (!board.some(entity => entity?.kind === 'spawner' && entity.charges < SPAWNER_DEFINITIONS[entity.type].maxCharges)) return;
    const timer = setInterval(() => setClockNow(Date.now()), 1000);
    return () => clearInterval(timer);
  }, [board]);
  const gather = useRef(new Animated.Value(1)).current;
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
    const merging = feedback?.inputs && !reducedMotion;
    gather.setValue(merging ? 0 : 1);
    pulse.setValue(merging ? 0.74 : 1);
    progress.setValue(feedback && !reducedMotion ? 0 : 1);
    if (!feedback || reducedMotion) return;

    const animation = merging ? Animated.sequence([
      Animated.timing(gather, { toValue: 1, duration: 380, useNativeDriver: true }),
      Animated.parallel([
        Animated.timing(progress, { toValue: 1, duration: 420, useNativeDriver: true }),
        Animated.sequence([
          Animated.timing(pulse, { toValue: 1.12, duration: 130, useNativeDriver: true }),
          Animated.timing(pulse, { toValue: 1, duration: 180, useNativeDriver: true }),
        ]),
      ]),
    ]) : Animated.timing(progress, { toValue: 1, duration: feedback.offset ? 120 : 200, useNativeDriver: true });
    animation.start();
    return () => animation.stop();
  }, [feedback, reducedMotion, gather, pulse, progress]);
  const reveal = gather.interpolate({ inputRange: [0, 0.94, 1], outputRange: [0, 0, 1] });

  const cellSize = width / BOARD_COLUMNS;
  const full = board.every((item) => item !== null);
  const selectedEntity = selected === null ? null : board[selected];
  const selectedName = selectedEntity ? entityName(selectedEntity) : 'Nothing selected';
  const selectedClass = selectedEntity?.kind === 'spawner' ? 'Spawner' : selectedEntity ? 'Merge item' : 'Select an item on the board';
  const selectedSpawner = selectedEntity?.kind === 'spawner' ? rechargeSpawner(selectedEntity, clockNow) : null;
  const rechargeSeconds = selectedSpawner?.nextRechargeAt === null || selectedSpawner?.nextRechargeAt === undefined
    ? 0
    : Math.max(0, Math.ceil((selectedSpawner.nextRechargeAt - clockNow) / 1000));
  const selectedUse = selectedEntity?.kind === 'spawner'
    ? `${selectedSpawner?.charges === 0 ? 'Empty' : 'Charges'}: ${selectedSpawner?.charges ?? 0}/${getSpawnerDefinition(selectedEntity.type, selectedEntity.level).maxCharges}.${rechargeSeconds ? ` Next charge in ${rechargeSeconds}s.` : ''} Double-tap to produce ${SPAWNER_DEFINITIONS[selectedEntity.type].spawns.map(({ item }) => itemName(item)).join(' or ')}. ${selectedEntity.level < MAX_SPAWNER_LEVEL ? `Drag onto an identical ${selectedName} to merge into ${getSpawnerDefinition(selectedEntity.type, selectedEntity.level + 1).name}.` : 'Maximum spawner level.'}`
    : selectedEntity?.kind === 'item'
      ? `Craft tier ${selectedEntity.level}, size ${selectedEntity.sizeLevel} (${SIZE_UNIT_COUNTS[selectedEntity.sizeLevel - 1]} units). Sale value: ${getItemValue(selectedEntity)} coins. Bonus item chance: ${(getBonusSpawnChance(selectedEntity) * 100).toFixed(2)}%.${mergeMode === 'bundle' ? ` Bundle mode: choose another ${selectedName}.` : ' Use a matching recipe, or choose bundle mode to compress two identical items.'}`
      : 'Tap an occupied space to see its class and use.';
  const readyMerges = useMemo(() => findMergeHints(board, mergeMode), [board, mergeMode]);
  const readyParticipants = new Set(readyMerges.flatMap(hint => hint.participants));
  const selectedItem = selectedEntity?.kind === 'item' ? selectedEntity : null;
  const selectedRecipes = selectedItem ? CRAFT_RECIPES.filter(recipe => recipe.ingredients.includes(selectedItem.type)) : [];
  const lastTap = useRef<{ index: number; time: number } | null>(null);
  const moveX = feedback?.offset?.x ?? (feedback ? ((feedback.from % BOARD_COLUMNS) - (feedback.to % BOARD_COLUMNS)) * cellSize : 0);
  const moveY = feedback?.offset?.y ?? (feedback ? (Math.floor(feedback.from / BOARD_COLUMNS) - Math.floor(feedback.to / BOARD_COLUMNS)) * cellSize : 0);
  const landing = feedback?.outcome !== 'move' && feedback ? { transform: [{ scale: pulse }] } : {
    transform: [
      { translateX: progress.interpolate({ inputRange: [0, 1], outputRange: [moveX, 0] }) },
      { translateY: progress.interpolate({ inputRange: [0, 1], outputRange: [moveY, 0] }) },
    ],
  };
  return (
    <SafeAreaView style={styles.safe}>
      <StatusBar style="light" />
      <Image accessible={false} pointerEvents="none" source={require('./art/painted-counter.png')} style={styles.counter} />
      <ScrollView scrollEnabled={!holding} contentContainerStyle={styles.content}>
        <View style={styles.page}>
          <View style={styles.header}>
            <View pointerEvents="none" style={styles.window}>
              <Image accessible={false} resizeMode="stretch"
                source={require('./art/bakery-window.png')} style={styles.windowImage} />
            </View>
            <View accessible accessibilityRole="header" accessibilityLabel="Merge Production" style={styles.logo}>
              <Image accessible={false} source={require('./art/catalog/farm/grain-s1.png')} style={styles.wheat} />
              <Image accessible={false} source={require('./art/catalog/farm/bread-s1.png')} style={styles.loaf} />
            </View>
            <View accessible accessibilityLabel={`Balance: ${balance} coins`} style={styles.wallet}>
              <Image accessible={false} source={require('./art/catalog/currency/coin-s1.png')} style={styles.coin} />
              <Text adjustsFontSizeToFit numberOfLines={1} style={styles.amount}>{balance.toLocaleString()}</Text>
            </View>
            {Platform.OS === 'web' && typeof window !== 'undefined' && ['localhost', '127.0.0.1', '[::1]', '::1'].includes(window.location.hostname) && (
              <Pressable accessibilityRole="link" accessibilityLabel="Open admin dashboard" onPress={() => router.push('/admin')} style={styles.adminButton}>
                <Text style={styles.adminButtonText}>Admin</Text>
              </Pressable>
            )}
            <Pressable accessibilityRole="button" accessibilityLabel="Spawner shop"
              accessibilityState={{ expanded: shopOpen, disabled: holding || !!pending }} disabled={holding || !!pending}
              onPress={() => setShopOpen(open => !open)}
              style={({ pressed }) => [styles.shopButton, shopOpen && styles.shopOpen, pressed && styles.pressed]}>
              <Image accessible={false} source={require('./art/purse-of-coins.png')} style={styles.shopIcon} />
              <View style={styles.badge}><Text allowFontScaling={false} style={styles.sign}>{shopOpen ? '×' : '+'}</Text></View>
            </Pressable>
          </View>
          {shopOpen && !pending && (
            <SpawnerPicker balance={balance} full={full} holding={holding}
              onBuy={type => { setShopOpen(false); buy(type); }} />
          )}
          <View style={styles.boardFrame}>
          <View pointerEvents={pending ? 'none' : 'auto'} accessibilityElementsHidden={!!pending}
            importantForAccessibility={pending ? 'no-hide-descendants' : 'auto'}
            onLayout={({ nativeEvent }) => { cancel(); setWidth(nativeEvent.layout.width); }} style={styles.board}>
            {board.map((item, index) => {
              const isSelected = selected === index;
              const spawner = item?.kind === 'spawner' ? { ...getSpawnerShade(item, clockNow), type: item.type } : null;
              const dark = (Math.floor(index / BOARD_COLUMNS) + index % BOARD_COLUMNS) % 2 === 1;
              const preview = drag?.target !== null && drag?.target !== undefined && drag.source !== drag.target
                ? performMove(board, drag.source, drag.target, Math.random, mergeMode) : null;
              const outcome = drag?.target === index ? preview?.outcome : null;
              const participant = preview?.outcome === 'multi-merge' && preview.participants?.includes(index);
              const readyParticipant = !drag && readyParticipants.has(index);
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
                <Pressable accessibilityRole="button" accessibilityLabel={`Row ${Math.floor(index / BOARD_COLUMNS) + 1}, column ${index % BOARD_COLUMNS + 1}, ${item ? `${entityName(item)}, craft tier ${item.level}${item.kind === 'item' ? `, size ${item.sizeLevel}` : ''}` : 'empty'}`} accessibilityState={{ selected: isSelected }} accessibilityHint={isSelected ? 'Tap to clear selection.' : 'Tap to select or place an item.'}
                  onPress={({ nativeEvent }) => {
                    // Pointer releases on occupied tiles are already handled by the responder.
                    if (item && Platform.OS === 'web' && 'detail' in nativeEvent && nativeEvent.detail) return;
                    select(index);
                  }} style={styles.tile}>
                <View pointerEvents="none" style={[styles.tile, dark && styles.darkTile]}>
                  {item && drag?.source !== index ? (
                    <Animated.View style={[styles.itemWrap, feedback?.to === index && landing,
                      feedback?.inputs?.some(input => input.index === index) && { opacity: reveal }]}>
                      <ItemArt entity={item} />
                    </Animated.View>
                  ) : null}
                  {spawner && spawner.charges === 0 && spawner.charging && drag?.source !== index && cellSize > 0 && <SpawnerShade progress={spawner.progress} size={cellSize} empty />}

                  {feedback?.to === index && feedback.outcome === 'merge' && !reducedMotion ? <Animated.View pointerEvents="none" accessible={false} style={[styles.burst, { opacity: reveal }]}>
                    {[[-1, -1], [1, -1], [-1, 1], [1, 1]].map(([x, y], particle) => <Animated.View key={particle} style={[styles.crumb, { opacity: progress.interpolate({ inputRange: [0, 0.6, 1], outputRange: [1, 1, 0] }), transform: [{ translateX: progress.interpolate({ inputRange: [0, 1], outputRange: [0, x * 25] }) }, { translateY: progress.interpolate({ inputRange: [0, 1], outputRange: [0, y * 25] }) }] }]} />)}
                  </Animated.View> : null}
                  {participant && <DropOutline outcome="multi-merge" reduced={reducedMotion} showMark={false} />}
                  {readyParticipant && <View pointerEvents="none" style={[styles.outline, styles.readyHint]} />}
                  {isSelected && !drag && <View style={[styles.outline, styles.selected]} />}
                  {outcome && <DropOutline outcome={outcome} reduced={reducedMotion} />}
                </View>
                </Pressable>
              </View>;
            })}
            {!reducedMotion && cellSize > 0 && feedback?.inputs?.map(({ index, entity }) => {
              const left = (index % BOARD_COLUMNS) * cellSize;
              const top = Math.floor(index / BOARD_COLUMNS) * cellSize;
              const travel = (distance: number) => gather.interpolate({
                inputRange: [0, 0.18, 1], outputRange: [0, 0, distance],
              });
              return <View key={`input-${index}`} pointerEvents="none" aria-hidden
                style={[styles.dragPreview, { left, top, width: cellSize, height: cellSize }]}>
                <Animated.View style={[styles.outline, styles.participant, { opacity: gather.interpolate({
                  inputRange: [0, 0.4, 1], outputRange: [1, 1, 0],
                }) }]} />
                <Animated.View style={[styles.itemWrap, {
                  opacity: gather.interpolate({ inputRange: [0, 0.9, 1], outputRange: [1, 1, 0] }),
                  transform: [
                    { translateX: travel((feedback.to % BOARD_COLUMNS) * cellSize - left) },
                    { translateY: travel(Math.floor(feedback.to / BOARD_COLUMNS) * cellSize - top) },
                    { scale: gather.interpolate({ inputRange: [0, 0.18, 1], outputRange: [1, 1.08, 0.65] }) },
                  ],
                }]}>
                  <ItemArt entity={entity} />
                </Animated.View>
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
          {pending && <PurchaseFireworks label={`${spawnerNames[pending.type]} purchased!`} onComplete={finishPurchase} />}
          </View>
          <View accessibilityLiveRegion="polite" style={styles.itemInfo}>
            <View style={styles.itemInfoHeading}>
              <Text style={styles.itemInfoName}>{selectedName}{selectedEntity ? ` (Tier ${selectedEntity.level}${selectedEntity.kind === 'item' ? `, Size ${selectedEntity.sizeLevel}` : ''})` : ''}</Text>
              <Text style={styles.itemInfoClass}>{selectedClass}</Text>
            </View>
            <Text style={styles.itemInfoUse}>{selectedUse}</Text>
            {selectedEntity?.kind === 'item' && selectedEntity.sizeLevel < MAX_SIZE_LEVEL && (
              <Pressable accessibilityRole="button" accessibilityLabel={mergeMode === 'bundle' ? 'Cancel bundle mode' : `Bundle ${selectedName} with another matching item`}
                accessibilityState={{ selected: mergeMode === 'bundle' }} onPress={() => setMergeMode(mergeMode === 'bundle' ? 'craft' : 'bundle')}
                style={({ pressed }) => [styles.bundleButton, mergeMode === 'bundle' && styles.bundleSelected, pressed && styles.pressed]}>
                <Text style={styles.bundleText}>{mergeMode === 'bundle' ? 'Cancel bundle mode' : 'Bundle instead'}</Text>
              </Pressable>
            )}
            {selectedItem && selectedRecipes.map((recipe, recipeIndex) => (
              <View key={`recipe-${recipeIndex}`} accessible accessibilityRole="text"
                  accessibilityLabel={`Recipe: ${recipe.ingredients.map(type => itemName(type, selectedItem.sizeLevel)).join(' and ')} makes ${itemName(recipe.result, selectedItem.sizeLevel)} for ${getRecipeProfit(recipe, selectedItem.sizeLevel)} coins profit`} style={styles.recipeRow}>
                {recipe.ingredients.map((type, index) => {
                    const ingredient = { kind: 'item' as const, type, level: ITEM_DEFINITIONS[type].level, sizeLevel: selectedItem.sizeLevel };
                  return <View key={`${type}-${index}`} style={styles.recipeIcon}><ItemArt entity={ingredient} /></View>;
                })}
                <Text accessible={false} style={styles.recipeArrow}>→</Text>
                  <View style={[styles.recipeIcon, styles.recipeResult]}><ItemArt entity={{ kind: 'item', type: recipe.result, level: ITEM_DEFINITIONS[recipe.result].level, sizeLevel: selectedItem.sizeLevel }} /></View>
                  <Text accessible={false} style={styles.recipeName}>{itemName(recipe.result, selectedItem.sizeLevel)} (+{getRecipeProfit(recipe, selectedItem.sizeLevel)})</Text>
              </View>
            ))}
            <View style={styles.saleRow}>
              <Text style={styles.saleValue}>{selectedEntity?.kind === 'item' ? `Sell for ${getItemValue(selectedEntity)} coins` : ''}</Text>
              <Pressable accessibilityRole="button" accessibilityLabel={selectedEntity?.kind === 'item' ? `Sell ${selectedName} for ${getItemValue(selectedEntity)} coins` : 'Sell unavailable'} accessibilityState={{ disabled: selectedEntity?.kind !== 'item' }} disabled={selectedEntity?.kind !== 'item'} onPress={sellSelected} style={({ pressed }) => [styles.sellButton, selectedEntity?.kind !== 'item' && styles.sellDisabled, pressed && selectedEntity?.kind === 'item' && styles.pressed]}>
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
  safe: { flex: 1, backgroundColor: '#37736B' },
  counter: { position: 'absolute', width: '100%', height: '100%', top: 0, left: 0 },
  content: { flexGrow: 1, paddingHorizontal: 20, paddingBottom: 36 },
  page: { width: '100%', maxWidth: 440, alignSelf: 'center' },
  header: { flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center', gap: 12, paddingTop: 26, paddingBottom: 34, marginBottom: 8 },
  window: StyleSheet.absoluteFill,
  windowImage: { width: '100%', height: '100%' },
  logo: { width: 52, height: 52, borderRadius: 17, backgroundColor: '#FFE5A8', borderWidth: 2, borderColor: '#CE883C', transform: [{ rotate: '-6deg' }] },
  wheat: { position: 'absolute', width: 38, height: 38, top: -9, right: -5, transform: [{ rotate: '20deg' }] },
  loaf: { position: 'absolute', width: 50, height: 50, left: -5, bottom: -6 },
  adminButton: { minHeight: 40, justifyContent: 'center', paddingHorizontal: 10, borderRadius: 12, backgroundColor: '#243F34' },
  adminButtonText: { color: '#FFF8DC', fontSize: 13, fontWeight: '700' },
  wallet: { flexDirection: 'row', alignItems: 'center', backgroundColor: '#243F34', borderRadius: 20, minHeight: 34, paddingRight: 16, flexShrink: 1 },
  coin: { width: 44, height: 44, marginVertical: -5, marginLeft: -7 },
  amount: { flexShrink: 1, minWidth: 48, textAlign: 'center', color: '#FFF8DC', fontSize: 18, fontWeight: '900', fontVariant: ['tabular-nums'] },
  shopButton: { width: 52, height: 52, borderRadius: 26, alignItems: 'center', justifyContent: 'center', backgroundColor: '#315244', borderBottomWidth: 3, borderColor: '#19392D' },
  shopOpen: { backgroundColor: '#A04A30', borderColor: '#71311E' },
  shopIcon: { width: 43, height: 43 },
  badge: { position: 'absolute', right: -3, bottom: -4, width: 22, height: 22, borderRadius: 11, backgroundColor: '#FFE295', alignItems: 'center', justifyContent: 'center', borderWidth: 1, borderColor: '#94632C' },
  sign: { color: '#243F34', fontSize: 18, lineHeight: 20, fontWeight: '900' },
  boardFrame: { backgroundColor: '#AD7953', padding: 3, paddingBottom: 6, borderRadius: 4, boxShadow: '0 3px 0 #71462F, 0 6px 8px #183F3955' },
  board: { flexDirection: 'row', flexWrap: 'wrap' },
  itemInfo: { marginTop: 10, paddingHorizontal: 14, paddingVertical: 11, backgroundColor: '#DDE8E5', borderColor: '#9BB8AA', borderWidth: 1, borderRadius: 12 },
  itemInfoHeading: { flexDirection: 'row', alignItems: 'baseline', justifyContent: 'space-between', gap: 8, flexWrap: 'wrap' },
  itemInfoName: { color: '#294638', fontSize: 15, fontWeight: '800' },
  itemInfoClass: { color: '#53685B', fontSize: 12, fontWeight: '700' },
  itemInfoUse: { color: '#3F5146', fontSize: 13, lineHeight: 18, marginTop: 4 },
  bundleButton: { alignSelf: 'flex-start', marginTop: 8, minHeight: 40, justifyContent: 'center', paddingHorizontal: 12, borderRadius: 9, backgroundColor: '#315D46' },
  bundleSelected: { backgroundColor: '#A04A30' },
  bundleText: { color: '#FFFFFF', fontSize: 13, fontWeight: '800' },
  recipeRow: { flexDirection: 'row', alignItems: 'center', gap: 5, marginTop: 7 },
  recipeIcon: { width: 30, height: 30, padding: 2, borderRadius: 6, backgroundColor: '#F6EEE3' },
  recipeResult: { borderWidth: 1, borderColor: '#B35135' },
  recipeArrow: { color: '#3F5146', fontSize: 16, fontWeight: '700', marginHorizontal: 2 },
  recipeName: { color: '#243F34', fontSize: 12, fontWeight: '700', marginLeft: 3 },
  saleRow: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', gap: 12, marginTop: 9 },
  saleValue: { flexShrink: 1, color: '#294638', fontSize: 14, fontWeight: '800' },
  sellButton: { width: 44, height: 44, alignItems: 'center', justifyContent: 'center' },
  sellDisabled: { opacity: 0.45 },
  sellIcon: { width: 42, height: 42 },
  cell: { aspectRatio: 1 },
  draggable: { cursor: 'pointer', ...Platform.select({ web: { touchAction: 'none' }, default: {} }) },
  tile: { flex: 1, backgroundColor: '#E4D2C2' },
  darkTile: { backgroundColor: '#D2BAAA' },
  itemWrap: { flex: 1 },
  spawnerShade: { ...StyleSheet.absoluteFill, overflow: 'hidden' },
  chargeBadge: { position: 'absolute', bottom: 3, right: 3, paddingHorizontal: 4, paddingVertical: 1, borderRadius: 5, backgroundColor: '#315244' },
  emptyChargeBadge: { backgroundColor: '#8E3529' },
  chargeText: { color: '#FFFFFF', fontSize: 11, fontWeight: '800' },
  outline: { position: 'absolute', top: 2, bottom: 2, left: 2, right: 2, borderWidth: 3, borderRadius: 9 },
  selected: { borderColor: '#285941' },
  move: { borderColor: '#FFF8DC', borderStyle: 'dashed' },
  merge: { borderColor: '#367746' },
  participant: { borderColor: '#367746', borderWidth: 3, backgroundColor: 'rgba(255, 221, 110, 0.3)' },
  readyHint: { borderColor: '#367746', borderWidth: 2, backgroundColor: 'rgba(255, 221, 110, 0.16)' },
  invalid: { borderColor: '#963C2B' },
  mark: { position: 'absolute', bottom: 0, right: 0, width: 22, lineHeight: 22, textAlign: 'center', borderRadius: 6, backgroundColor: '#FFF8DC', color: '#442D21', fontSize: 20, fontWeight: '900' },
  burst: { position: 'absolute', top: 0, bottom: 0, left: 0, right: 0, alignItems: 'center', justifyContent: 'center' }, crumb: { position: 'absolute', width: 7, height: 7, borderRadius: 4, backgroundColor: '#B35135' }, disabledButton: { backgroundColor: '#66786A' },
  fullExplanation: { color: '#674831', backgroundColor: '#FFF5DF', padding: 10, borderRadius: 10, fontSize: 14, lineHeight: 20, marginTop: 10, fontWeight: '600' },
  dragPreview: { position: 'absolute', left: 0, top: 0, zIndex: 2 },
  message: { color: '#375441', fontSize: 14, lineHeight: 20, fontWeight: '700', marginTop: 12, minHeight: 40 }, actions: { flexDirection: 'row', gap: 10, marginTop: 10 }, primaryButton: { backgroundColor: '#315D46', borderRadius: 13, minHeight: 54, flex: 1, paddingHorizontal: 18, flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center' }, primaryText: { color: '#FFFFFF', fontSize: 16, fontWeight: '800' }, primaryPlus: { color: '#FFFFFF', fontSize: 25, fontWeight: '400' }, resetButton: { borderColor: '#9C785C', borderWidth: 1, borderRadius: 13, minHeight: 54, paddingHorizontal: 22, justifyContent: 'center' }, resetText: { color: '#674831', fontSize: 15, fontWeight: '700' }, pressed: { opacity: 0.72 },
  instructions: { borderTopWidth: 1, borderTopColor: '#DFD0B8', marginTop: 25, paddingTop: 18 }, instructionsTitle: { color: '#294638', fontSize: 17, fontWeight: '800' }, instructionsText: { color: '#5D5C4D', fontSize: 14, lineHeight: 21, marginTop: 7 },
});
