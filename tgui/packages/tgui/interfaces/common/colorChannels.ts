import {
  hslaToHsva,
  type HsvaColor,
  hsvaToHsla,
  hsvaToRgba,
  rgbaToHsva,
} from 'common/colorpicker';
import { clamp } from 'tgui-core/math';

/** The numbers a color can be typed as, with their highest values. */
export const CHANNELS = {
  r: 255,
  g: 255,
  b: 255,
  h: 360,
  s: 100,
  l: 100,
} as const;

export type Channel = keyof typeof CHANNELS;

export function readChannels(color: HsvaColor): Record<Channel, number> {
  const { r, g, b } = hsvaToRgba(color);
  const { h, s, l } = hsvaToHsla(color);
  return { r: Math.round(r), g: Math.round(g), b: Math.round(b), h, s, l };
}

export function writeChannel(
  color: HsvaColor,
  channel: Channel,
  value: number,
): HsvaColor {
  const { r, g, b, h, s, l }: Record<Channel, number> = {
    ...readChannels(color),
    [channel]: clamp(value, 0, CHANNELS[channel]),
  };
  return channel === 'r' || channel === 'g' || channel === 'b'
    ? rgbaToHsva({ r, g, b, a: 1 })
    : hslaToHsva({ h, s, l, a: 1 });
}
