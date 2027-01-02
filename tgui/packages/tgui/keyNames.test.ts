import { describe, expect, it } from 'bun:test';

import {
  byondKeyOf,
  keyLabel,
  modifiersOf,
} from './interfaces/PreferencesWindow/keyNames';

const press = (key: string, code: string, modifiers = {}) => ({
  key,
  code,
  altKey: false,
  ctrlKey: false,
  shiftKey: false,
  ...modifiers,
});

describe('keybind key names', () => {
  it('uses the names BYOND sends', () => {
    const shift = { shiftKey: true };
    expect(byondKeyOf(press('w', 'KeyW'))).toBe('W');
    expect(byondKeyOf(press('!', 'Digit1', shift))).toBe('1');
    expect(byondKeyOf(press('<', 'Comma', shift))).toBe(',');
    expect(byondKeyOf(press('ArrowUp', 'ArrowUp'))).toBe('North');
    expect(byondKeyOf(press('8', 'Numpad8'))).toBe('Numpad8');
    expect(byondKeyOf(press('ArrowUp', 'Numpad8'))).toBe('North');
    expect(byondKeyOf(press('-', 'NumpadSubtract'))).toBe('Subtract');
    expect(byondKeyOf(press('.', 'NumpadDecimal'))).toBe('Decimal');
    expect(byondKeyOf(press('F12', 'F12'))).toBe('F12');
    expect(byondKeyOf(press('ф', 'KeyA'))).toBe('A');
  });

  it('refuses keys the game never receives', () => {
    expect(byondKeyOf(press('Tab', 'Tab'))).toBeNull();
    expect(byondKeyOf(press('Backspace', 'Backspace'))).toBeNull();
    expect(byondKeyOf(press('Dead', 'BracketLeft'))).toBeNull();
  });

  it('orders modifiers as the server does', () => {
    expect(
      modifiersOf(
        press('b', 'KeyB', { altKey: true, ctrlKey: true, shiftKey: true }),
      ),
    ).toBe('AltCtrlShift');
  });

  it('labels stored keys, odd old ones included', () => {
    expect(keyLabel('CtrlShiftNortheast')).toBe('Ctrl+Shift+PgUp');
    expect(keyLabel('CtrlShift')).toBe('Ctrl+Shift');
    expect(keyLabel('Numpad8')).toBe('Numpad 8');
    expect(keyLabel('ARROWUP')).toBe('ARROWUP');
  });
});
