/**
 * @file
 * @copyright 2020 Aleksej Komarov
 * @license MIT
 */

import { globalEvents } from 'tgui-core/events';
import { acquireHotKey } from 'tgui-core/hotkeys';
import { KEY_BACKSPACE, KEY_F11, KEY_F12 } from 'tgui-core/keycodes';

import { debugLayoutAtom, kitchenSinkAtom, store } from '../events/store';

/** Binds F11 to the debug layout, F12 to the kitchen sink and Ctrl+Alt+Backspace to a fatal error */
export function setDebugHotKeys(): void {
  acquireHotKey(KEY_F11);
  acquireHotKey(KEY_F12);

  globalEvents.on('keydown', (key) => {
    if (key.code === KEY_F11) {
      store.set(debugLayoutAtom, (prev) => !prev);
    }
    if (key.code === KEY_F12) {
      store.set(kitchenSinkAtom, (prev) => !prev);
    }
    if (key.ctrl && key.alt && key.code === KEY_BACKSPACE) {
      // NOTE: We need to call this in a timeout, because we need a clean
      // stack in order for this to be a fatal error.
      setTimeout(() => {
        throw new Error(
          'OOPSIE WOOPSIE!! UwU We made a fucky wucky!! A wittle' +
            ' fucko boingo! The code monkeys at our headquarters are' +
            ' working VEWY HAWD to fix this!',
        );
      });
    }
  });
}
