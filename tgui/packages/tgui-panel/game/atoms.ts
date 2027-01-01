import { atom } from 'jotai';

import { lastPingedAtAtom } from '../ping/atoms';
import { CONNECTION_LOST_AFTER } from './constants';

export const roundRestartedAtAtom = atom<number | null>(null);

/** Ticking clock, only runs while something is subscribed to it */
const nowAtom = atom(0);
nowAtom.onMount = (set) => {
  set(Date.now());
  const id = setInterval(() => set(Date.now()), 1000);
  return () => clearInterval(id);
};

/**
 * When the pings stopped arriving, or null while they still do.
 * Stays stable while lost, so the ticking clock doesn't rerender anything.
 */
export const connectionLostAtAtom = atom<number | null>((get) => {
  const lastPingedAt = get(lastPingedAtAtom);
  if (!lastPingedAt) {
    return null;
  }
  const deadline = lastPingedAt + CONNECTION_LOST_AFTER;
  return get(nowAtom) >= deadline ? deadline : null;
});
