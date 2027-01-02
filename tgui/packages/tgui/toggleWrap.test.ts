import { describe, expect, it } from 'bun:test';

import { toggleWrap } from './interfaces/common/toggleWrap';

const BOLD: [string, string] = ['**', '**'];
const ITALICS: [string, string] = ['*', '*'];

/** Applies the marks; the selection is written as [text]. */
const press = (marked: string, marks: [string, string]) => {
  const start = marked.indexOf('[');
  const end = marked.indexOf(']') - 1;
  const value = marked.replace('[', '').replace(']', '');
  const { from, to, text, select } = toggleWrap(value, start, end, marks);
  const next = value.slice(0, from) + text + value.slice(to);
  const inner = text.length < end - start ? text.length : end - start;
  return `${next.slice(0, select)}[${next.slice(select, select + inner)}]${next.slice(select + inner)}`;
};

describe('toggleWrap', () => {
  it.each([
    ['a [b] c', BOLD, 'a **[b]** c'],
    ['a [b] c', ITALICS, 'a *[b]* c'],
    ['a [] c', BOLD, 'a **[]** c'],
    ['a [b] c', ['-=862F20', '=-'], 'a -=862F20[b]=- c'],
    ['a [b] c', ['((', '))'], 'a (([b])) c'],
  ] as [string, [string, string], string][])(
    'puts marks on %p and takes them off again',
    (before, marks, after) => {
      expect(press(before, marks)).toBe(after);
      expect(press(after, marks)).toBe(before);
    },
  );

  it('keeps bold and italics apart', () => {
    expect(press('**[b]**', ITALICS)).toBe('***[b]***');
    expect(press('***[b]***', ITALICS)).toBe('**[b]**');
    expect(press('***[b]***', BOLD)).toBe('*[b]*');
    expect(press('*[b]*', BOLD)).toBe('***[b]***');
  });

  it('takes off marks that are selected too', () => {
    expect(press('[**b**]', BOLD)).toBe('[b]');
    expect(press('[**b**]', ITALICS)).toBe('*[**b**]*');
  });

  it('does not break two bold words selected together', () => {
    expect(press('[**a** and **b**]', BOLD)).toBe('**[**a** and **b**]**');
  });
});
