/**
 * @file
 * @copyright 2020 Aleksej Komarov
 * @license MIT
 */

import { store } from 'tgui/events/store';
import { clamp01, scale } from 'tgui-core/math';

import { lastPingedAtAtom, pingAtom, type PingState } from './atoms';
import {
  PING_MAX_FAILS,
  PING_QUEUE_SIZE,
  PING_ROUNDTRIP_BEST,
  PING_ROUNDTRIP_WORST,
  PING_TIMEOUT,
} from './constants';

type Ping = {
  index: number;
  sentAt: number;
} | null;

let index = 0;
const pings: Ping[] = [];

function sendPing(): void {
  for (let i = 0; i < PING_QUEUE_SIZE; i++) {
    const ping = pings[i];
    if (ping && Date.now() - ping.sentAt > PING_TIMEOUT) {
      pings[i] = null;
      pingFail();
    }
  }
  pings[index] = { index, sentAt: Date.now() };
  Byond.sendMessage('ping', { index });
  index = (index + 1) % PING_QUEUE_SIZE;
}

function pingSuccess(roundtrip: number): void {
  const state = store.get(pingAtom);
  const prevRoundtrip = state.roundtripAvg || roundtrip;
  const roundtripAvg = Math.round(prevRoundtrip * 0.4 + roundtrip * 0.6);
  const networkQuality =
    1 - scale(roundtripAvg, PING_ROUNDTRIP_BEST, PING_ROUNDTRIP_WORST);

  store.set(pingAtom, {
    roundtrip,
    roundtripAvg,
    failCount: 0,
    networkQuality,
  });
  store.set(lastPingedAtAtom, Date.now());
}

function pingFail(): void {
  const state = store.get(pingAtom);
  const { failCount = 0 } = state;
  const nextState: PingState = {
    ...state,
    failCount: failCount + 1,
    networkQuality: clamp01(state.networkQuality - failCount / PING_MAX_FAILS),
  };
  if (failCount > PING_MAX_FAILS) {
    nextState.roundtrip = undefined;
    nextState.roundtripAvg = undefined;
  }
  store.set(pingAtom, nextState);
}

/**
 * Soft ping from the server.
 * It's intended to send periodic server-side metadata about the client,
 * e.g. its AFK status.
 */
export function pingSoft(payload: { afk: boolean }): void {
  store.set(lastPingedAtAtom, Date.now());
  // On each soft ping where client is not flagged as afk,
  // initiate a new ping.
  if (!payload.afk) {
    sendPing();
  }
}

export function pingReply(payload: { index: number }): void {
  const ping = pings[payload.index];
  // Received a timed out ping
  if (!ping) {
    return;
  }
  pings[payload.index] = null;
  pingSuccess((Date.now() - ping.sentAt) * 0.5);
}
