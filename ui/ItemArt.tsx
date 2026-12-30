import { Image, type ImageSourcePropType } from 'react-native';
import type { BoardEntity, ItemKind, SpawnerKind } from '../game/core';

const sprites: Record<ItemKind | SpawnerKind, ImageSourcePropType> = {
  grain: require('./art/grain-blender.png'),
  flour: require('./art/flour-blender.png'),
  bread: require('./art/bread-blender.png'),
  cake: require('./art/cake.png'),
  farm: require('./art/farm.png'),
  plantation: require('./art/plantation.png'),
  sugarcane: require('./art/sugarcane.png'),
  mine: require('./art/mine.png'),
  iron: require('./art/iron.png'),
  coal: require('./art/coal.png'),
  diamond: require('./art/diamond.png'),
  coin: require('./art/coin.png'),
  purseOfCoins: require('./art/purse-of-coins.png'),
};

export function ItemArt({ entity }: { entity: BoardEntity }) {
  return (
    <Image
      accessible={false}
      source={sprites[entity.type]}
      resizeMode="contain"
      fadeDuration={0}
      style={{ width: '100%', height: '100%' }}
    />
  );
}
