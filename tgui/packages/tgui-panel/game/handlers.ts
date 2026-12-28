import { store } from 'tgui/events/store';

import { saveChatToStorage } from '../chat/actions';
import { roundRestartedAtAtom } from './atoms';

export function roundrestart(): void {
  store.set(roundRestartedAtAtom, Date.now());
  // Save chat as soon as possible
  saveChatToStorage();
}
