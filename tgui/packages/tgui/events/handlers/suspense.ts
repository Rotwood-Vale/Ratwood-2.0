import { flushSync } from 'react-dom';

import { focusMap } from '../../focus';
import { logger } from '../../logging';
import { suspendRenderer } from '../../renderer';
import {
  configAtom,
  gameDataAtom,
  sharedAtom,
  store,
  suspendedAtom,
  suspendingAtom,
  windowSessionAtom,
} from '../store';

let suspendInterval: ReturnType<typeof setInterval> | undefined;

/** Resets all state and hides the window */
export function suspend(): void {
  suspendRenderer();
  clearInterval(suspendInterval);
  suspendInterval = undefined;

  // Render the suspended state now, so a pooled window reused for the next UI
  // doesn't keep the old interface mounted with its old state.
  flushSync(() => {
    store.set(gameDataAtom, {});
    store.set(sharedAtom, {});
    store.set(configAtom, (prev) => ({
      ...prev,
      title: '',
      status: 1,
    }));
    store.set(suspendingAtom, false);
    store.set(suspendedAtom, Date.now());
    store.set(windowSessionAtom, (prev) => prev + 1);
  });

  Byond.winset(Byond.windowId, {
    'is-visible': false,
  });
  setTimeout(() => focusMap());
}

/** Hides the window but keeps its interface as it is, until show() */
export function hide(): void {
  clearInterval(suspendInterval);
  suspendInterval = undefined;
  store.set(suspendingAtom, false);
  Byond.winset(Byond.windowId, {
    'is-visible': false,
  });
  setTimeout(() => focusMap());
}

/** Asks DM to dismiss the window, retrying since topic rate limiting can drop it */
export function suspendStart(): void {
  store.set(suspendingAtom, true);
  if (suspendInterval) {
    return;
  }

  logger.log(`suspending (${Byond.windowId})`);
  const suspendMsg = () => Byond.sendMessage('suspend');
  suspendMsg();
  suspendInterval = setInterval(suspendMsg, 2000);
}
