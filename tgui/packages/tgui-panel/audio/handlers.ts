/**
 * @file
 * @copyright 2020 Aleksej Komarov
 * @license MIT
 */

import { store } from 'tgui/events/store';

import { type Meta, metaAtom, playingAtom, visibleAtom } from './atoms';
import { AudioPlayer } from './player';

const player = new AudioPlayer();

player.onPlay(() => {
  store.set(playingAtom, true);
  store.set(visibleAtom, true);
});

player.onStop(() => {
  store.set(playingAtom, false);
  store.set(visibleAtom, false);
});

type PlayPayload = {
  url: string;
  pitch?: number;
  start?: number;
  end?: number;
} & Meta;

export function playMusic(payload: PlayPayload): void {
  const { url, ...options } = payload;
  player.play(url, options);
  store.set(metaAtom, options);
}

export function stopMusic(): void {
  player.stop();
  store.set(playingAtom, false);
  store.set(visibleAtom, false);
  store.set(metaAtom, null);
}

/** Applies the streamed music volume, from zero to one */
export function setMusicVolume(volume: unknown): void {
  if (typeof volume === 'number') {
    player.setVolume(volume);
  }
}
