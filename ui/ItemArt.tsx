import { Image, type ImageSourcePropType } from 'react-native';
import type { Item } from '../game/core';

const sprites: Record<Item['type'], ImageSourcePropType> = {
  grain: require('./art/grain.png'),
  flour: require('./art/flour.png'),
  bread: require('./art/bread.png'),
};

export function ItemArt({ item }: { item: Item }) {
  return (
    <Image
      accessible={false}
      source={sprites[item.type]}
      resizeMode="contain"
      fadeDuration={0}
      style={{ width: '100%', height: '100%' }}
    />
  );
}
