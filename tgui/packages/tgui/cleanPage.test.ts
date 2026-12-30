import { describe, expect, it } from 'bun:test';

import { cleanPage } from './interfaces/common/cleanPage';

const BLANK = '<span class="paper_field"></span>';

describe('cleanPage', () => {
  it('should keep the markup of a letter', () => {
    const letter =
      '<font face="Segoe Script" color="#14103f"><h2>Hail</h2><b>friend</b><br></font>';
    expect(cleanPage(letter)).toBe(letter);
  });

  it('should keep the styles of an official letter', () => {
    const letter = '<div style="background:#fdf6e3;padding:12px;">Hail</div>';
    expect(cleanPage(letter)).toContain('background');
  });

  it('should remove event handlers, links and inputs', () => {
    expect(cleanPage('<b onclick="a()">x</b>')).toBe('<b>x</b>');
    expect(cleanPage('<a href="byond://?a">y</a>')).toBe('y');
    expect(cleanPage('z<input>')).toBe('z');
  });

  it('should remove styles that load files or cover the window', () => {
    for (const style of [
      'background:url(//a.b/c)',
      'position:fixed;top:0',
      'background:u\\72l(//a.b/c)',
    ]) {
      expect(cleanPage(`<div style="${style}">x</div>`)).toBe('<div>x</div>');
    }
  });

  it('should number blanks with the filled ones counted', () => {
    const page = cleanPage(
      `${BLANK}<span class="paper_field">done</span>${BLANK}`,
      true,
      3,
    );
    expect(page.match(/data-blank="\d"/g)).toEqual([
      'data-blank="1"',
      'data-blank="3"',
    ]);
    expect(page.match(/--selected/g)).toHaveLength(1);
  });

  it('should not offer blanks to those who only look', () => {
    expect(cleanPage(BLANK)).not.toContain('button');
  });
});
