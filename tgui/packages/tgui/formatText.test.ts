import { describe, expect, it } from 'bun:test';

import {
  colorText,
  toggleLines,
  usedColors,
} from './interfaces/common/formatText';

const RED = 'AA0000';
const BLUE = '0000BB';

/** Colors the text; the selection is written as [text]. */
const press = (marked: string, color: string | null) => {
  const start = marked.indexOf('[');
  const end = marked.indexOf(']') - 1;
  const value = marked.replace('[', '').replace(']', '');
  const { from, to, text, select, length } = colorText(
    value,
    start,
    end,
    color,
  );
  const next = value.slice(0, from) + text + value.slice(to);
  return `${next.slice(0, select)}[${next.slice(select, select + length)}]${next.slice(select + length)}`;
};

describe('colorText', () => {
  it.each([
    ['colors plain text', 'a [b] c', RED, 'a -=AA0000[b]=- c'],
    ['takes its own color off', 'a -=AA0000[b]=- c', RED, 'a [b] c'],
    ['ignores the case of the color', '-=aa0000[b]=-', RED, '[b]'],
    ['takes any color off', 'a -=0000BB[b]=- c', null, 'a [b] c'],
    ['replaces a color', '-=AA0000[b]=-', BLUE, '-=0000BB[b]=-'],
    ['replaces a color selected whole', '[-=AA0000b=-]', BLUE, '-=0000BB[b]=-'],
    [
      'splits a color around the selection',
      '-=AA0000a [b] c=-',
      BLUE,
      '-=AA0000a =--=0000BB[b]=--=AA0000 c=-',
    ],
    ['takes the color off a part', '-=AA0000a [b]=-', null, '-=AA0000a =-[b]'],
    [
      'covers colors partly in the selection',
      '-=AA0000a[b=- c -=AA0000d]e=-',
      BLUE,
      '-=AA0000a=--=0000BB[b c d]=--=AA0000e=-',
    ],
    [
      'leaves the other colors alone',
      '-=AA0000a=- [b]',
      BLUE,
      '-=AA0000a=- -=0000BB[b]=-',
    ],
    ['starts a color at the cursor', 'a []', RED, 'a -=AA0000[]=-'],
  ] as [string, string, string | null, string][])(
    '%s',
    (_, before, color, after) => {
      expect(press(before, color)).toBe(after);
    },
  );
});

it('lists every used color once', () => {
  expect(usedColors('-=aa0000a=- b -=0000BBc=- -=AA0000d=-')).toEqual([
    RED,
    BLUE,
  ]);
});

it('puts marks on lines and takes them off again', () => {
  const number = (index: number) => `${index + 1}. `;
  expect(toggleLines('a\nb', number)).toBe('1. a\n2. b');
  expect(toggleLines('1. a\n2. b', number)).toBe('a\nb');
  expect(toggleLines('* a\nb', () => '* ')).toBe('* * a\n* b');
});
