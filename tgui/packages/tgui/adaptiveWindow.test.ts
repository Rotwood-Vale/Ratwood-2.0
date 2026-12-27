import { describe, expect, test } from 'bun:test';

import {
  adaptiveTextScale,
  adaptiveWindowSize,
} from './interfaces/common/adaptiveWindow';

describe('adaptive windows', () => {
  test('keep their smallest size on small screens', () => {
    expect(adaptiveWindowSize([820, 600], [1366, 728])).toEqual([820, 600]);
  });

  test('grow with the screen and keep their shape', () => {
    const [width, height] = adaptiveWindowSize([820, 600], [2560, 1400]);
    expect(height).toBe(1008);
    expect(width / height).toBeCloseTo(820 / 600, 2);
  });

  test('stay inside a tall, narrow screen', () => {
    expect(adaptiveWindowSize([820, 600], [1080, 1880])[0]).toBeLessThan(1080);
  });

  test('scale text with the window, within limits', () => {
    expect(adaptiveTextScale([820, 600], [400, 300])).toBe(1);
    expect(adaptiveTextScale([820, 600], [820, 1200])).toBe(1);
    expect(adaptiveTextScale([820, 600], [1025, 750])).toBeCloseTo(1.15);
    expect(adaptiveTextScale([820, 600], [8200, 6000])).toBe(1.5);
  });
});
