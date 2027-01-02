import { resolveAsset } from './assets';
import { iconMapLoadedAtom, store } from './events/store';
import { logger } from './logging';

const RETRY_DELAY = 1000;
const MAX_ATTEMPTS = 30;

let isLoading = false;

/** Fills Byond.iconRefMap. The file may arrive later than its name, so a failure is tried again */
export async function loadIconMap(): Promise<void> {
  if (isLoading || store.get(iconMapLoadedAtom)) {
    return;
  }
  isLoading = true;
  for (let attempt = 1; attempt <= MAX_ATTEMPTS; attempt++) {
    try {
      const response = await fetch(resolveAsset('icon_ref_map.json'));
      Byond.iconRefMap = await response.json();
      store.set(iconMapLoadedAtom, true);
      break;
    } catch (error) {
      if (attempt === MAX_ATTEMPTS) {
        logger.error('Failed to load the list of icon files', error);
      }
      await new Promise((resolve) => setTimeout(resolve, RETRY_DELAY));
    }
  }
  isLoading = false;
}
