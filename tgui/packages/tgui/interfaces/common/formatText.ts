import { toggleWrap } from './toggleWrap';

export type Format = {
  label: string;
  tooltip: string;
  /** Text put around the selection, or taken off if it is there already. */
  wrap?: [string, string];
  /** Start of every selected line, by its position in the selection. Taken off if every line has it already. */
  line?: (index: number) => string;
  /** Text put in at the cursor. */
  text?: string;
  /** Key that does the same together with Ctrl. */
  hotkey?: string;
  /** Color for the selection, as six hex digits. Null takes the color off. */
  color?: string | null;
};

type Run = { text: string; color: string | null; at: number };

const COLORED = /-=([A-Za-z0-9]{6})([\S\s]+?)=-/g;
const MARK_LENGTH = 8;

/** The colors used in a text, most recent last. */
export const usedColors = (value: string) => [
  ...new Set([...value.matchAll(COLORED)].map(([, hex]) => hex.toUpperCase())),
];

const paint = (text: string, color: string | null) =>
  color && text ? `-=${color}${text}=-` : text;

/**
 * Colors a selection, or takes the color off if it has that color already.
 * The game can't read a color inside another one, so colors around or in the selection are split up or replaced.
 * Tells which part of the text to replace, with what, and what to select after.
 */
export const colorText = (
  value: string,
  start: number,
  end: number,
  color: string | null,
) => {
  const runs: Run[] = [];
  let from = start;
  let to = end;
  let last = 0;
  for (const match of value.matchAll(COLORED)) {
    const close = match.index + match[0].length;
    runs.push({
      text: value.slice(last, match.index),
      color: null,
      at: last,
    });
    runs.push({
      text: match[2],
      color: match[1],
      at: match.index + MARK_LENGTH,
    });
    if (match.index < end && close > start) {
      from = Math.min(from, match.index);
      to = Math.max(to, close);
    }
    last = close;
  }
  runs.push({ text: value.slice(last), color: null, at: last });

  const cut = (low: number, high: number) =>
    runs
      .map((run) => ({
        ...run,
        text: run.text.slice(
          Math.max(low - run.at, 0),
          Math.max(high - run.at, 0),
        ),
      }))
      .filter((run) => run.text);
  const repaint = (part: Run[]) =>
    part.map((run) => paint(run.text, run.color)).join('');

  const selected = cut(start, end);
  const plain = selected.map((run) => run.text).join('');
  const hasColor =
    selected.length > 0 &&
    selected.every((run) => run.color?.toUpperCase() === color?.toUpperCase());
  const next = hasColor ? null : color;
  const before = repaint(cut(from, start));

  return {
    from,
    to,
    text:
      before + (next ? `-=${next}${plain}=-` : plain) + repaint(cut(end, to)),
    select: from + before.length + (next ? MARK_LENGTH : 0),
    length: plain.length,
  };
};

/** Puts a mark before every line, or takes them off if every line has its mark already. */
export const toggleLines = (text: string, mark: (index: number) => string) => {
  const lines = text.split('\n');
  const marked = lines.every((line, i) => line.startsWith(mark(i)));
  return lines
    .map((line, i) => (marked ? line.slice(mark(i).length) : mark(i) + line))
    .join('\n');
};

/** Types over a part of the text, so that Ctrl+Z can take it back. Does nothing if the result is too long. */
export const typeOver = (
  node: HTMLTextAreaElement,
  start: number,
  end: number,
  text: string,
  maxLength = Infinity,
) => {
  if (node.value.length - (end - start) + text.length > maxLength) {
    return false;
  }
  node.focus();
  node.setSelectionRange(start, end);
  document.execCommand(text ? 'insertText' : 'delete', false, text);
  return true;
};

/** Formats the selection of a text box. */
export const applyFormat = (
  node: HTMLTextAreaElement,
  { wrap, line, text, color }: Format,
  maxLength?: number,
) => {
  const { value, selectionStart: start, selectionEnd: end } = node;
  if (color !== undefined) {
    const edit = colorText(value, start, end, color);
    if (typeOver(node, edit.from, edit.to, edit.text, maxLength)) {
      node.setSelectionRange(edit.select, edit.select + edit.length);
    }
  } else if (wrap) {
    const edit = toggleWrap(value, start, end, wrap);
    if (typeOver(node, edit.from, edit.to, edit.text, maxLength)) {
      const length = Math.min(edit.text.length, end - start);
      node.setSelectionRange(edit.select, edit.select + length);
    }
  } else if (line) {
    const from = start && value.lastIndexOf('\n', start - 1) + 1;
    const next = value.indexOf('\n', end);
    const to = next < 0 ? value.length : next;
    const lines = toggleLines(value.slice(from, to), line);
    if (typeOver(node, from, to, lines, maxLength) && start !== end) {
      node.setSelectionRange(from, from + lines.length);
    }
  } else if (text) {
    typeOver(node, end, end, text, maxLength);
  }
};

/** The format whose hotkey was pressed, if any. */
export const pressedFormat = (
  event: {
    ctrlKey: boolean;
    altKey: boolean;
    shiftKey: boolean;
    code: string;
  },
  formats: Format[],
) =>
  event.ctrlKey && !event.altKey && !event.shiftKey
    ? formats.find(({ hotkey }) => hotkey === event.code)
    : undefined;
