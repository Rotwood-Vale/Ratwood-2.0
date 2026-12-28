/**
 * @file
 * @copyright 2020 Aleksej Komarov
 * @license MIT
 */

import { storage } from 'common/storage';
import { createLogger } from 'tgui/logging';

const logger = createLogger('telemetry');

const MAX_CONNECTIONS_STORED = 10;

type ConnectionRecord = {
  ckey: string;
  address: string;
  computer_id: string;
};

type TelemetryRequestPayload = {
  limits?: {
    connections?: number;
  };
};

let telemetry: { connections: ConnectionRecord[] } | undefined;
let wasRequestedWithPayload: TelemetryRequestPayload | null = null;

const connectionsMatch = (a: ConnectionRecord, b: ConnectionRecord) =>
  a.ckey === b.ckey &&
  a.address === b.address &&
  a.computer_id === b.computer_id;

export function telemetryRequest(payload: TelemetryRequestPayload): void {
  // Defer telemetry request until we have the actual telemetry
  if (!telemetry) {
    logger.debug('deferred');
    wasRequestedWithPayload = payload;
    return;
  }
  logger.debug('sending');
  // Trim connections according to the server limit
  const connections = telemetry.connections.slice(
    0,
    payload?.limits?.connections,
  );
  Byond.sendMessage('telemetry', { connections });
}

/** For whatever reason we didn't get the telemetry, re-request */
export function testTelemetryCommand(): void {
  setTimeout(() => {
    if (!telemetry) {
      Byond.sendMessage('ready');
    }
  }, 500);
}

/** Keeps the stored connection records up to date */
export async function update(payload: {
  config?: { client?: ConnectionRecord };
}): Promise<void> {
  const client = payload?.config?.client;
  if (!client) {
    logger.error('update payload is missing client data!');
    return;
  }
  if (!telemetry) {
    const stored = await storage.get('telemetry');
    telemetry = { connections: stored?.connections ?? [] };
    logger.debug('retrieved telemetry from storage', telemetry);
  }
  if (!telemetry.connections.some((conn) => connectionsMatch(conn, client))) {
    telemetry.connections.unshift(client);
    if (telemetry.connections.length > MAX_CONNECTIONS_STORED) {
      telemetry.connections.pop();
    }
    logger.debug('saving telemetry to storage', telemetry);
    storage.set('telemetry', telemetry);
  }
  // Continue deferred telemetry requests
  if (wasRequestedWithPayload) {
    const deferred = wasRequestedWithPayload;
    wasRequestedWithPayload = null;
    telemetryRequest(deferred);
  }
}
