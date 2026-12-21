/**
 * @file
 * @copyright 2020 Aleksej Komarov
 * @license MIT
 */

import { useAtom, useAtomValue } from 'jotai';
import { KitchenSink } from 'tgui/debug/KitchenSink';
import { kitchenSinkAtom } from 'tgui/events/store';
import { Pane } from 'tgui/layouts';
import { Button, Section, Stack } from 'tgui-core/components';

import { visibleAtom } from './audio/atoms';
import { NowPlayingWidget } from './audio/NowPlayingWidget';
import { ChatPanel } from './chat/ChatPanel';
import { ChatTabs } from './chat/ChatTabs';
import { connectionLostAtAtom, roundRestartedAtAtom } from './game/atoms';
import { Notifications } from './Notifications';
import { PingIndicator } from './ping/PingIndicator';
import { ReconnectButton } from './reconnect';
import { toggleSettings, updateSettings } from './settings/actions';
import { settingsAtom } from './settings/atoms';
import { SettingsPanel } from './settings/SettingsPanel';

export const Panel = (props) => {
  const [audioVisible, setAudioVisible] = useAtom(visibleAtom);
  const settings = useAtomValue(settingsAtom);
  const settingsVisible = settings.view.visible;
  const connectionLostAt = useAtomValue(connectionLostAtAtom);
  const roundRestartedAt = useAtomValue(roundRestartedAtAtom);
  const kitchenSink = useAtomValue(kitchenSinkAtom);
  if (process.env.NODE_ENV !== 'production') {
    if (kitchenSink) {
      return <KitchenSink panel />;
    }
  }

  return (
    <Pane theme="dark">
      <Stack fill vertical>
        <Stack.Item fontSize={1.2}>
          <Section fitted>
            <Stack mr={1} align="center">
              <Stack.Item grow overflowX="auto">
                <ChatTabs />
              </Stack.Item>
              <Stack.Item>
                <PingIndicator />
              </Stack.Item>
              <Stack.Item>
                <Button
                  color="grey"
                  selected={audioVisible}
                  icon="music"
                  tooltip="Music player"
                  tooltipPosition="bottom-start"
                  onClick={() => setAudioVisible((visible) => !visible)}
                />
              </Stack.Item>
              <Stack.Item>
                <Button
                  className={settings.settingsSeen ? undefined : 'pulse-hint'}
                  icon={settingsVisible ? 'times' : 'cog'}
                  selected={settingsVisible}
                  tooltip={settingsVisible ? 'Close settings' : 'Open settings'}
                  tooltipPosition="bottom-start"
                  onClick={() => {
                    if (!settings.settingsSeen) {
                      updateSettings({ settingsSeen: true });
                    }
                    toggleSettings();
                  }}
                />
              </Stack.Item>
            </Stack>
          </Section>
        </Stack.Item>
        {audioVisible && (
          <Stack.Item fontSize={1.2}>
            <Section>
              <NowPlayingWidget />
            </Section>
          </Stack.Item>
        )}
        {settingsVisible && (
          <Stack.Item fontSize={1.2}>
            <SettingsPanel />
          </Stack.Item>
        )}
        <Stack.Item grow>
          <Section fill fitted position="relative">
            <Pane.Content scrollable id="chat-pane">
              <ChatPanel lineHeight={settings.lineHeight} />
            </Pane.Content>
            <Notifications>
              {connectionLostAt && (
                <Notifications.Item rightSlot={<ReconnectButton />}>
                  You are either AFK, experiencing lag or the connection has
                  closed.
                </Notifications.Item>
              )}
              {roundRestartedAt && (
                <Notifications.Item>
                  The connection has been closed because the server is
                  restarting. Please wait while you automatically reconnect.
                </Notifications.Item>
              )}
            </Notifications>
          </Section>
        </Stack.Item>
      </Stack>
    </Pane>
  );
};
