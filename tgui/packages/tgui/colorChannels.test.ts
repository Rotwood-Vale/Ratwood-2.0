import { describe, expect, it } from 'bun:test';
import { hexToHsva, hsvaToHex } from 'common/colorpicker';

import { readChannels, writeChannel } from './interfaces/common/colorChannels';

describe('color channels', () => {
  it('reads both kinds of numbers', () => {
    expect(readChannels(hexToHsva('7FA8E0'))).toEqual({
      r: 127,
      g: 168,
      b: 224,
      h: 215,
      s: 61,
      l: 69,
    });
  });

  it('changes one of red, green and blue exactly', () => {
    for (let value = 0; value <= 255; value++) {
      const color = writeChannel(hexToHsva('7FA8E0'), 'g', value);
      expect(readChannels(color)).toMatchObject({ r: 127, g: value, b: 224 });
    }
  });

  it('changes hue, saturation and lightness', () => {
    const red = hexToHsva('FF0000');
    expect(hsvaToHex(writeChannel(red, 'h', 120))).toBe('#00ff00');
    expect(hsvaToHex(writeChannel(red, 's', 0))).toBe('#808080');
    expect(hsvaToHex(writeChannel(red, 'l', 100))).toBe('#ffffff');
    expect(hsvaToHex(writeChannel(red, 'l', 0))).toBe('#000000');
  });

  it('keeps numbers within their range', () => {
    const red = hexToHsva('FF0000');
    expect(readChannels(writeChannel(red, 'g', 999)).g).toBe(255);
    expect(readChannels(writeChannel(red, 'l', -5)).l).toBe(0);
  });
});
