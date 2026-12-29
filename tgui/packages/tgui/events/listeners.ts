import { loadStyleSheet } from 'common/assets';
import { EventBus } from 'tgui-core/eventbus';

import { handleLoadAssets } from './handlers/assets';
import {
  acknowledgePayloadChunk,
  oversizePayloadResponse,
} from './handlers/chunking';
import { ping } from './handlers/ping';
import { hide, suspend } from './handlers/suspense';
import { show, update } from './handlers/update';

/**
 * A string/handler map.
 * Ideally, these reference a function named after the respective event type.
 */
const listeners = {
  // Assets
  'asset/mappings': handleLoadAssets,
  'asset/stylesheet': loadStyleSheet,
  // Standard window events
  hide,
  ping,
  show,
  suspend,
  update,
  // Chunking
  oversizePayloadResponse,
  acknowlegePayloadChunk: acknowledgePayloadChunk,
} as const;

export const bus = new EventBus(listeners);
