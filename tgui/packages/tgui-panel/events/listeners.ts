import { loadStyleSheet } from 'common/assets';
import { handleLoadAssets } from 'tgui/events/handlers/assets';
import { EventBus } from 'tgui-core/eventbus';

import { playMusic, stopMusic } from '../audio/handlers';
import { chatMessage } from '../chat/actions';
import { roundrestart } from '../game/handlers';
import { pingReply, pingSoft } from '../ping/handlers';
import { updateSettings } from '../settings/actions';
import { telemetryRequest, testTelemetryCommand, update } from '../telemetry';

const listeners = {
  'asset/mappings': handleLoadAssets,
  'asset/stylesheet': loadStyleSheet,
  'audio/playMusic': playMusic,
  'audio/stopMusic': stopMusic,
  'chat/message': chatMessage,
  'ping/reply': pingReply,
  'ping/soft': pingSoft,
  roundrestart,
  'settings/update': updateSettings,
  'telemetry/request': telemetryRequest,
  testTelemetryCommand,
  update,
} as const;

export const bus = new EventBus(listeners);
