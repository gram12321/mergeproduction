import { Image, Text, View, type ImageSourcePropType } from 'react-native';
import { getItemName, type BoardEntity, type ItemKind, type SpawnerKind } from '../game/core';

type SizeSprites = readonly [ImageSourcePropType, ImageSourcePropType, ImageSourcePropType, ImageSourcePropType, ImageSourcePropType, ImageSourcePropType];

const itemSprites: Record<ItemKind, SizeSprites> = {
  grain: [require('./art/catalog/farm/grain-s1.png'), require('./art/catalog/farm/grain-s2.png'), require('./art/catalog/farm/grain-s3.png'), require('./art/catalog/farm/grain-s4.png'), require('./art/catalog/farm/grain-s5.png'), require('./art/catalog/farm/grain-s6.png')],
  flour: [require('./art/catalog/farm/flour-s1.png'), require('./art/catalog/farm/flour-s2.png'), require('./art/catalog/farm/flour-s3.png'), require('./art/catalog/farm/flour-s4.png'), require('./art/catalog/farm/flour-s5.png'), require('./art/catalog/farm/flour-s6.png')],
  bread: [require('./art/catalog/farm/bread-s1.png'), require('./art/catalog/farm/bread-s2.png'), require('./art/catalog/farm/bread-s3.png'), require('./art/catalog/farm/bread-s4.png'), require('./art/catalog/farm/bread-s5.png'), require('./art/catalog/farm/bread-s6.png')],
  cake: [require('./art/catalog/farm/cake-s1.png'), require('./art/catalog/farm/cake-s2.png'), require('./art/catalog/farm/cake-s3.png'), require('./art/catalog/farm/cake-s4.png'), require('./art/catalog/farm/cake-s5.png'), require('./art/catalog/farm/cake-s6.png')],
  pastry: [require('./art/catalog/farm/pastry-s1.png'), require('./art/catalog/farm/pastry-s2.png'), require('./art/catalog/farm/pastry-s3.png'), require('./art/catalog/farm/pastry-s4.png'), require('./art/catalog/farm/pastry-s5.png'), require('./art/catalog/farm/pastry-s6.png')],
  sweetbread: [require('./art/catalog/farm/sweetbread-s1.png'), require('./art/catalog/farm/sweetbread-s2.png'), require('./art/catalog/farm/sweetbread-s3.png'), require('./art/catalog/farm/sweetbread-s4.png'), require('./art/catalog/farm/sweetbread-s5.png'), require('./art/catalog/farm/sweetbread-s6.png')],
  sugarcane: [require('./art/catalog/plantation/sugarcane-s1.png'), require('./art/catalog/plantation/sugarcane-s2.png'), require('./art/catalog/plantation/sugarcane-s3.png'), require('./art/catalog/plantation/sugarcane-s4.png'), require('./art/catalog/plantation/sugarcane-s5.png'), require('./art/catalog/plantation/sugarcane-s6.png')],
  sugar: [require('./art/catalog/plantation/sugar-s1.png'), require('./art/catalog/plantation/sugar-s2.png'), require('./art/catalog/plantation/sugar-s3.png'), require('./art/catalog/plantation/sugar-s4.png'), require('./art/catalog/plantation/sugar-s5.png'), require('./art/catalog/plantation/sugar-s6.png')],
  syrup: [require('./art/catalog/plantation/syrup-s1.png'), require('./art/catalog/plantation/syrup-s2.png'), require('./art/catalog/plantation/syrup-s3.png'), require('./art/catalog/plantation/syrup-s4.png'), require('./art/catalog/plantation/syrup-s5.png'), require('./art/catalog/plantation/syrup-s6.png')],
  candy: [require('./art/catalog/plantation/candy-s1.png'), require('./art/catalog/plantation/candy-s2.png'), require('./art/catalog/plantation/candy-s3.png'), require('./art/catalog/plantation/candy-s4.png'), require('./art/catalog/plantation/candy-s5.png'), require('./art/catalog/plantation/candy-s6.png')],
  caramel: [require('./art/catalog/plantation/caramel-s1.png'), require('./art/catalog/plantation/caramel-s2.png'), require('./art/catalog/plantation/caramel-s3.png'), require('./art/catalog/plantation/caramel-s4.png'), require('./art/catalog/plantation/caramel-s5.png'), require('./art/catalog/plantation/caramel-s6.png')],
  ironOre: [require('./art/catalog/metal/ironOre-s1.png'), require('./art/catalog/metal/ironOre-s2.png'), require('./art/catalog/metal/ironOre-s3.png'), require('./art/catalog/metal/ironOre-s4.png'), require('./art/catalog/metal/ironOre-s5.png'), require('./art/catalog/metal/ironOre-s6.png')],
  ironIngot: [require('./art/catalog/metal/ironIngot-s1.png'), require('./art/catalog/metal/ironIngot-s2.png'), require('./art/catalog/metal/ironIngot-s3.png'), require('./art/catalog/metal/ironIngot-s4.png'), require('./art/catalog/metal/ironIngot-s5.png'), require('./art/catalog/metal/ironIngot-s6.png')],
  steel: [require('./art/catalog/metal/steel-s1.png'), require('./art/catalog/metal/steel-s2.png'), require('./art/catalog/metal/steel-s3.png'), require('./art/catalog/metal/steel-s4.png'), require('./art/catalog/metal/steel-s5.png'), require('./art/catalog/metal/steel-s6.png')],
  metalPart: [require('./art/catalog/metal/metalPart-s1.png'), require('./art/catalog/metal/metalPart-s2.png'), require('./art/catalog/metal/metalPart-s3.png'), require('./art/catalog/metal/metalPart-s4.png'), require('./art/catalog/metal/metalPart-s5.png'), require('./art/catalog/metal/metalPart-s6.png')],
  machine: [require('./art/catalog/metal/machine-s1.png'), require('./art/catalog/metal/machine-s2.png'), require('./art/catalog/metal/machine-s3.png'), require('./art/catalog/metal/machine-s4.png'), require('./art/catalog/metal/machine-s5.png'), require('./art/catalog/metal/machine-s6.png')],
  coal: [require('./art/catalog/fuel/coal-s1.png'), require('./art/catalog/fuel/coal-s2.png'), require('./art/catalog/fuel/coal-s3.png'), require('./art/catalog/fuel/coal-s4.png'), require('./art/catalog/fuel/coal-s5.png'), require('./art/catalog/fuel/coal-s6.png')],
  coke: [require('./art/catalog/fuel/coke-s1.png'), require('./art/catalog/fuel/coke-s2.png'), require('./art/catalog/fuel/coke-s3.png'), require('./art/catalog/fuel/coke-s4.png'), require('./art/catalog/fuel/coke-s5.png'), require('./art/catalog/fuel/coke-s6.png')],
  fuelBriquette: [require('./art/catalog/fuel/fuelBriquette-s1.png'), require('./art/catalog/fuel/fuelBriquette-s2.png'), require('./art/catalog/fuel/fuelBriquette-s3.png'), require('./art/catalog/fuel/fuelBriquette-s4.png'), require('./art/catalog/fuel/fuelBriquette-s5.png'), require('./art/catalog/fuel/fuelBriquette-s6.png')],
  industrialFuel: [require('./art/catalog/fuel/industrialFuel-s1.png'), require('./art/catalog/fuel/industrialFuel-s2.png'), require('./art/catalog/fuel/industrialFuel-s3.png'), require('./art/catalog/fuel/industrialFuel-s4.png'), require('./art/catalog/fuel/industrialFuel-s5.png'), require('./art/catalog/fuel/industrialFuel-s6.png')],
  battery: [require('./art/catalog/fuel/battery-s1.png'), require('./art/catalog/fuel/battery-s2.png'), require('./art/catalog/fuel/battery-s3.png'), require('./art/catalog/fuel/battery-s4.png'), require('./art/catalog/fuel/battery-s5.png'), require('./art/catalog/fuel/battery-s6.png')],
  coin: [require('./art/catalog/currency/coin-s1.png'), require('./art/catalog/currency/coin-s2.png'), require('./art/catalog/currency/coin-s3.png'), require('./art/catalog/currency/coin-s4.png'), require('./art/catalog/currency/coin-s5.png'), require('./art/catalog/currency/coin-s6.png')],
  diamond: [require('./art/catalog/gems/diamond-s1.png'), require('./art/catalog/gems/diamond-s2.png'), require('./art/catalog/gems/diamond-s3.png'), require('./art/catalog/gems/diamond-s4.png'), require('./art/catalog/gems/diamond-s5.png'), require('./art/catalog/gems/diamond-s6.png')],
};

const spawnerSprites: Record<SpawnerKind, ImageSourcePropType> = {
  farm: require('./art/farm.png'),
  plantation: require('./art/plantation.png'),
  mine: require('./art/mine.png'),
};

export function ItemArt({ entity }: { entity: BoardEntity }) {
  const sprite = entity.kind === 'item'
    ? itemSprites[entity.type][entity.sizeLevel - 1]
    : spawnerSprites[entity.type];
  const label = entity.kind === 'item'
    ? getItemName(entity)
    : entity.type.replace(/([a-z0-9])([A-Z])/g, '$1 $2');

  if (sprite) {
    return (
      <Image
        accessible={false}
        source={sprite}
        resizeMode="contain"
        fadeDuration={0}
        style={{ width: '100%', height: '100%' }}
      />
    );
  }

  return (
    <View
      accessible={false}
      style={{
        alignItems: 'center',
        backgroundColor: '#E8E3D8',
        borderColor: '#B9B2A5',
        borderRadius: 8,
        borderWidth: 1,
        height: '100%',
        justifyContent: 'center',
        padding: 4,
        width: '100%',
      }}
    >
      <Text
        adjustsFontSizeToFit
        numberOfLines={2}
        style={{ color: '#514B42', fontSize: 12, fontWeight: '600', textAlign: 'center' }}
      >
        {label}
      </Text>
    </View>
  );
}
