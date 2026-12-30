/** Whether the text between the two parts already has these marks around it. */
const isWrapped = (
  left: string,
  right: string,
  before: string,
  after: string,
) => {
  if (!left.endsWith(before) || !right.startsWith(after)) {
    return false;
  }
  if (before !== '*') {
    return true;
  }
  const stars = Math.min(
    left.match(/\*+$/)![0].length,
    right.match(/^\*+/)![0].length,
  );
  return stars % 2 === 1;
};

/**
 * Puts marks around a selection, or takes them off if they are there already.
 * Tells which part of the text to replace, with what, and what to select after.
 */
export const toggleWrap = (
  value: string,
  start: number,
  end: number,
  [before, after]: [string, string],
) => {
  const selected = value.slice(start, end);
  const inner = selected.slice(before.length, -after.length);
  if (
    selected.length >= before.length + after.length &&
    selected.startsWith(before) &&
    selected.endsWith(after) &&
    !inner.includes(before) &&
    !inner.includes(after)
  ) {
    return { from: start, to: end, text: inner, select: start };
  }
  if (isWrapped(value.slice(0, start), value.slice(end), before, after)) {
    const from = start - before.length;
    return { from, to: end + after.length, text: selected, select: from };
  }
  return {
    from: start,
    to: end,
    text: before + selected + after,
    select: start + before.length,
  };
};
