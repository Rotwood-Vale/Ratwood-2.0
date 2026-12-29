import { perf } from 'common/perf';

import { setupDrag } from '../../drag';
import { logger } from '../../logging';
import { resumeRenderer } from '../../renderer';
import {
  configAtom,
  gameDataAtom,
  sharedAtom,
  store,
  suspendedAtom,
  suspendingAtom,
  windowSessionAtom,
} from '../store';
import type { Config } from '../types';

type UpdatePayload = {
  config?: Partial<Config>;
  data?: Record<string, unknown>;
  static_data?: Record<string, unknown>;
  shared?: Record<string, string>;
};

let fancyState: Config['window']['fancy'] | undefined;
/** The window session whose window was last revealed by windowGeometryReady() */
let revealedSession: number | undefined;

/** Interfaces that stay hidden until their Window has restored its geometry */
export function waitsForWindowGeometry(interfaceName: string | undefined) {
  return (
    interfaceName === 'CharacterGallery' ||
    interfaceName === 'ArtworkEditorPreview' ||
    interfaceName === 'TextInputModal'
  );
}

/**
 * An interface can only start from a full update, which always has static_data.
 * A page that lost its data, such as by a reload, asks for one with "ready".
 */
export function update(payload: UpdatePayload): void {
  if (store.get(suspendedAtom) && !payload.static_data) {
    Byond.sendMessage('ready');
    return;
  }

  updateFancy(payload.config?.window?.fancy);

  if (store.get(suspendedAtom)) {
    resume(payload);
  }

  updateData(payload);
  store.set(suspendedAtom, false);
}

/** Reveals a window that waitsForWindowGeometry() once its geometry is restored */
export function windowGeometryReady(): void {
  const config = store.get(configAtom);
  if (
    store.get(suspendedAtom) ||
    store.get(suspendingAtom) ||
    !waitsForWindowGeometry(config?.interface?.name)
  ) {
    return;
  }

  const session = store.get(windowSessionAtom);
  if (revealedSession === session) {
    Byond.winset(Byond.windowId, { 'is-visible': true });
  } else {
    revealedSession = session;
    showResumedWindow();
  }
}

/** Shows a window hidden by hide(), once the update sent before it has rendered. A page still waiting for a full update shows itself after that */
export function show(): void {
  setTimeout(() => {
    if (store.get(suspendedAtom)) {
      return;
    }
    showResumedWindow();
    window.dispatchEvent(new Event('resize'));
  });
}

function updateFancy(fancy: Config['window']['fancy'] | undefined): void {
  if (fancyState === undefined) {
    fancyState = fancy;
  } else if (fancyState !== fancy) {
    logger.log('changing fancy mode to', fancy);
    fancyState = fancy;
    Byond.winset(Byond.windowId, {
      titlebar: !fancy,
      'can-resize': !fancy,
    });
  }
}

function showResumedWindow(): void {
  perf.mark('resume/start');
  Byond.winset(Byond.windowId, { 'is-visible': true });
  Byond.winset(`${Byond.windowId}.browser`, { focus: true });
  Byond.sendMessage('visible');
  perf.mark('resume/finish');
  if (process.env.NODE_ENV !== 'production') {
    logger.log('visible in', perf.measure('render/finish', 'resume/finish'));
  }
}

function resume(payload: UpdatePayload): void {
  logger.log('backend/update', payload);
  resumeRenderer();
  const waitForGeometry = waitsForWindowGeometry(
    payload.config?.interface?.name ?? store.get(configAtom)?.interface?.name,
  );
  setupDrag(waitForGeometry);
  if (waitForGeometry || payload.config?.window?.hidden) {
    return;
  }
  // Resizing and unhiding in the same tick can flash a white background.
  setTimeout(() => {
    if (
      !store.get(suspendedAtom) &&
      !waitsForWindowGeometry(store.get(configAtom)?.interface?.name)
    ) {
      showResumedWindow();
    }
  });
}

function updateData(payload: UpdatePayload): void {
  if (payload.config) {
    store.set(configAtom, (prev) => ({
      ...prev,
      ...payload.config,
    }));
  }

  if (payload.static_data || payload.data) {
    store.set(gameDataAtom, (prev) => ({
      ...prev,
      ...payload.static_data,
      ...payload.data,
    }));
  }

  if (payload.shared) {
    const newShared: Record<string, unknown> = {};
    for (const key in payload.shared) {
      const value = payload.shared[key];
      newShared[key] = value === '' ? undefined : JSON.parse(value);
    }

    store.set(sharedAtom, (prev) => ({
      ...prev,
      ...newShared,
    }));
  }
}
