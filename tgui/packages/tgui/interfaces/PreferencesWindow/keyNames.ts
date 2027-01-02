/** Browser names of keys that BYOND calls something else. */
const NAMED_KEYS: Record<string, string> = {
  ' ': 'Space',
  ArrowDown: 'South',
  ArrowLeft: 'West',
  ArrowRight: 'East',
  ArrowUp: 'North',
  CapsLock: 'Capslock',
  Clear: 'Center',
  ContextMenu: 'Apps',
  Delete: 'Delete',
  End: 'Southwest',
  Enter: 'Return',
  Home: 'Northwest',
  Insert: 'Insert',
  PageDown: 'Southeast',
  PageUp: 'Northeast',
  Pause: 'Pause',
  ScrollLock: 'Scroll',
};

const NUMPAD_KEYS: Record<string, string> = {
  NumpadAdd: 'Add',
  NumpadDivide: 'Divide',
  NumpadMultiply: 'Multiply',
  NumpadSubtract: 'Subtract',
};

/** BYOND sends the unshifted key, the browser the shifted symbol. */
const SHIFTED_KEYS: Record<string, string> = {
  '"': "'",
  '+': '=',
  ':': ';',
  '<': ',',
  '>': '.',
  '?': '/',
  _: '-',
  '{': '[',
  '|': '\\',
  '}': ']',
  '~': '`',
};

/** Friendlier labels for BYOND key names. */
const KEY_LABELS: Record<string, string> = {
  Add: 'Numpad +',
  Capslock: 'Caps Lock',
  Decimal: 'Numpad .',
  Divide: 'Numpad /',
  East: 'Right',
  Multiply: 'Numpad *',
  North: 'Up',
  Northeast: 'PgUp',
  Northwest: 'Home',
  Return: 'Enter',
  Scroll: 'Scroll Lock',
  South: 'Down',
  Southeast: 'PgDn',
  Southwest: 'End',
  Subtract: 'Numpad -',
  West: 'Left',
};

type KeyPress = Pick<
  KeyboardEvent,
  'altKey' | 'code' | 'ctrlKey' | 'key' | 'shiftKey'
>;

/** The held modifiers, in the order the server expects them. */
export const modifiersOf = (event: KeyPress) =>
  (event.altKey ? 'Alt' : '') +
  (event.ctrlKey ? 'Ctrl' : '') +
  (event.shiftKey ? 'Shift' : '');

export const isModifier = (event: KeyPress) =>
  ['Alt', 'AltGraph', 'Control', 'Shift'].includes(event.key);

/** The BYOND name of the pressed key without modifiers, or null if it cannot be bound. */
export const byondKeyOf = (event: KeyPress): string | null => {
  const { code, key, shiftKey } = event;
  if (code.startsWith('Numpad')) {
    if (/^\d$/.test(key)) {
      return `Numpad${key}`;
    }
    if (code === 'NumpadDecimal' && key.length === 1) {
      return 'Decimal';
    }
    if (NUMPAD_KEYS[code]) {
      return NUMPAD_KEYS[code];
    }
  }
  const digit = code.match(/^Digit(\d)$/)?.[1];
  if (digit) {
    return digit;
  }
  if (NAMED_KEYS[key] || /^F\d+$/.test(key)) {
    return NAMED_KEYS[key] ?? key;
  }
  if (/^[a-z]$/i.test(key)) {
    return key.toUpperCase();
  }
  const letter = code.match(/^Key([A-Z])$/)?.[1];
  if (letter) {
    return letter;
  }
  if (/^[!-~]$/.test(key)) {
    return (shiftKey && SHIFTED_KEYS[key]) || key;
  }
  return null;
};

/** Turns a stored key such as "CtrlShiftNortheast" into "Ctrl+Shift+PgUp". */
export const keyLabel = (key: string) => {
  const [, alt, ctrl, shift, rest] =
    key.match(/^(Alt)?(Ctrl)?(Shift)?(.*)$/) ?? [];
  const main = KEY_LABELS[rest] ?? rest?.replace(/^Numpad(?=.)/, 'Numpad ');
  return [alt, ctrl, shift, main].filter(Boolean).join('+');
};
