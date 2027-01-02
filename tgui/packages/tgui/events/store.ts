import { atom, createStore } from 'jotai';

import type { Config } from './types';

export const chunkingAtom = atom<Record<string, string[]>>({});
export const configAtom = atom<Config>({} as Config);
export const debugLayoutAtom = atom(false);
export const gameDataAtom = atom<Record<string, any>>({});
/** Whether Byond.iconRefMap has been filled. */
export const iconMapLoadedAtom = atom(false);
export const kitchenSinkAtom = atom(false);
export const sharedAtom = atom<Record<string, any>>({});
export const suspendedAtom = atom<number | false>(Date.now()); // Start as suspended
export const suspendingAtom = atom(false);
/** Distinguishes uses of the same pooled window when an earlier geometry read finishes late. */
export const windowSessionAtom = atom(0);

export const backendStateAtom = atom((get) => ({
  config: get(configAtom),
  data: get(gameDataAtom),
  debug: {
    debugLayout: get(debugLayoutAtom),
    kitchenSink: get(kitchenSinkAtom),
  },
  outgoingPayloadQueues: get(chunkingAtom),
  shared: get(sharedAtom),
  suspended: get(suspendedAtom),
  suspending: get(suspendingAtom),
  windowSession: get(windowSessionAtom),
}));

export const store = createStore();
