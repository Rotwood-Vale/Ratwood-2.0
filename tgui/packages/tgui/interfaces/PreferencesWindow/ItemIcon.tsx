import { useId } from 'react';
import { DmIcon } from 'tgui-core/components';

import type { Control } from './FeaturesPage';

/** One picture of an item. The first is the item itself, the others are its details. */
export type ItemLayer = {
  icon: string;
  icon_state: string;
  color: string | null;
  /** Which color setting of a loadout item changes it. */
  dye_key: string;
};

/** Loads an icon only once it is scrolled near. The image passes it on, though its type does not list it. */
const LAZY = { loading: 'lazy' };

/** The red, green, blue and alpha of a color such as "#abc" or "#aabbccdd", from 0 to 1. Null if it is something else. */
const parseColor = (color: string | null) => {
  let hex = color?.replace(/^#/, '') ?? '';
  if (hex.length === 3 || hex.length === 4) {
    hex = hex.replace(/./g, '$&$&');
  }
  if (!/^[0-9a-f]{6}([0-9a-f]{2})?$/i.test(hex)) {
    return null;
  }
  const [r, g, b, a = 1] = (hex.match(/../g) ?? []).map(
    (pair) => parseInt(pair, 16) / 255,
  );
  return { r, g, b, a };
};

const Layer = (props: { layer: ItemLayer; size: number }) => {
  const { layer, size } = props;
  const id = useId();
  const color = parseColor(layer.color);
  return (
    <>
      {color && (
        <svg width={0} height={0} style={{ position: 'absolute' }}>
          <filter id={id} colorInterpolationFilters="sRGB">
            <feColorMatrix
              values={`${color.r} 0 0 0 0 0 ${color.g} 0 0 0 0 0 ${color.b} 0 0 0 0 0 ${color.a} 0`}
            />
          </filter>
        </svg>
      )}
      <DmIcon
        icon={layer.icon}
        icon_state={layer.icon_state}
        width={size}
        height={size}
        position="absolute"
        top={0}
        left={0}
        style={color ? { filter: `url("#${id}")` } : undefined}
        {...LAZY}
      />
    </>
  );
};

/** An item as it looks on the ground, in its colors. */
export const ItemIcon = (props: {
  layers: ItemLayer[];
  /** The settings of the item in the loadout, whose colors replace its own. */
  controls?: Pick<Control, 'key' | 'value'>[];
  /** Width and height in rem. */
  size: number;
}) => {
  const { layers, controls, size } = props;
  return (
    <div
      style={{
        position: 'relative',
        flexShrink: 0,
        width: `${size}rem`,
        height: `${size}rem`,
      }}
    >
      {layers.map((layer) => {
        const dye = controls?.find(({ key }) => key === layer.dye_key)?.value;
        return (
          <Layer
            key={layer.icon_state}
            layer={dye ? { ...layer, color: String(dye) } : layer}
            size={size}
          />
        );
      })}
    </div>
  );
};
