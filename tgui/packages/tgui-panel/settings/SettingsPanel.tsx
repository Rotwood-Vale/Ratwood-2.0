/**
 * @file
 * @copyright 2020 Aleksej Komarov
 * @license MIT
 */

import { useAtomValue } from 'jotai';
import { Section, Stack, Tabs } from 'tgui-core/components';

import { ChatPageSettings } from '../chat/ChatPageSettings';
import { changeSettingsTab, updateSettings } from './actions';
import { settingsAtom } from './atoms';
import { SETTINGS_TABS } from './constants';
import { SettingsGeneral } from './SettingsGeneral';
import { SettingsStatPanel } from './SettingsStatPanel';
import { TextHighlightSettings } from './TextHighlight';

export function SettingsPanel(props) {
  const {
    statTabSeen,
    view: { activeTab },
  } = useAtomValue(settingsAtom);

  return (
    <Stack fill>
      <Stack.Item>
        <Section fitted fill minHeight="8em">
          <Tabs vertical>
            {SETTINGS_TABS.map((tab) => (
              <Tabs.Tab
                key={tab.id}
                className={
                  tab.id === 'statPanel' && !statTabSeen
                    ? 'pulse-hint'
                    : undefined
                }
                selected={tab.id === activeTab}
                onClick={() => {
                  if (tab.id === 'statPanel' && !statTabSeen) {
                    updateSettings({ statTabSeen: true });
                  }
                  changeSettingsTab(tab.id);
                }}
              >
                {tab.name}
              </Tabs.Tab>
            ))}
          </Tabs>
        </Section>
      </Stack.Item>
      <Stack.Item grow basis={0}>
        {activeTab === 'general' && <SettingsGeneral />}
        {activeTab === 'chatPage' && <ChatPageSettings />}
        {activeTab === 'textHighlight' && <TextHighlightSettings />}
        {activeTab === 'statPanel' && <SettingsStatPanel />}
      </Stack.Item>
    </Stack>
  );
}
