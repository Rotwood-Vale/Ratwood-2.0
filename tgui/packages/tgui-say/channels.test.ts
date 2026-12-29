import { describe, expect, it } from 'bun:test';

import { type Channel, fitText, nextChannel } from './channels';

const channel = (name: string, extra: Partial<Channel> = {}): Channel => ({
  name,
  color: '#fff',
  maxLength: 10,
  multiline: false,
  cycles: true,
  ...extra,
});
const say = channel('Say');
const me = channel('Me', { multiline: true });
const admin = channel('Admin', { cycles: false });
const channels = [say, admin, me];

describe('channels', () => {
  it('cycles and skips channels Tab does not reach', () => {
    expect(nextChannel(channels, say)).toBe(me);
    expect(nextChannel(channels, me)).toBe(say);
    expect(nextChannel(channels, admin)).toBe(admin);
  });

  it('fits text to the channel', () => {
    expect(fitText('a\r\nb', say)).toBe('a b');
    expect(fitText('a\nb', me)).toBe('a\nb');
    expect(fitText('0123456789abc', say)).toBe('0123456789');
  });
});
