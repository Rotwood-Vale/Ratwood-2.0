import { atom } from 'jotai';

export type PingState = {
  roundtrip: number | undefined;
  roundtripAvg: number | undefined;
  failCount: number;
  networkQuality: number;
};

/** When the server was last heard from, by soft ping or ping reply */
export const lastPingedAtAtom = atom<number | null>(null);
export const pingAtom = atom({} as PingState);
