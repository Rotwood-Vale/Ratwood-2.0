import { useBackend } from 'tgui/backend';
import { Window } from 'tgui/layouts';
import { Stack, Tabs } from 'tgui-core/components';

import {
  AudioSettingsPanel,
  type PreferenceCategory,
  PreferenceCategoryPanel,
  type PreferenceValues,
} from '../common/preferences';
import { KeybindsTab } from './KeybindsTab';
import { TabLayout } from './TabLayout';

type Tab = { id: string; name: string; icon: string };

type SettingsStatic = { categories: PreferenceCategory[] };

type SettingsData = {
  current_category: string;
  values: PreferenceValues;
  replace_uploaded_songs: boolean;
};

type Data = {
  tabs: Tab[];
  current_tab: string;
  /** The tab that tab_static belongs to. Lags behind current_tab for a moment after a switch. */
  static_tab: string;
  tab_static: SettingsStatic;
  tab_data: SettingsData;
};

export const PreferencesWindow = () => {
  const { act, data } = useBackend<Data>();
  const { tabs = [], current_tab, static_tab } = data;
  const shownTab = static_tab === current_tab ? current_tab : null;

  return (
    <Window width={960} height={600}>
      <Window.Content>
        <Stack fill vertical>
          <Stack.Item>
            <Tabs fluid>
              {tabs.map((tab) => (
                <Tabs.Tab
                  key={tab.id}
                  icon={tab.icon}
                  selected={tab.id === current_tab}
                  onClick={() => act('select_tab', { tab: tab.id })}
                >
                  {tab.name}
                </Tabs.Tab>
              ))}
            </Tabs>
          </Stack.Item>
          <Stack.Item grow minHeight={0}>
            {shownTab === 'settings' && <SettingsTab />}
            {shownTab === 'keybinds' && <KeybindsTab />}
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};

const SettingsTab = () => {
  const { act, data } = useBackend<Data>();
  const { categories } = data.tab_static;
  const { current_category, values, replace_uploaded_songs } = data.tab_data;
  const category = categories.find((entry) => entry.name === current_category);

  return (
    <TabLayout
      categories={categories.map((entry) => entry.name)}
      selected={current_category}
      onSelect={(name) => act('select_category', { category: name })}
    >
      {category?.name === 'Audio' ? (
        <AudioSettingsPanel
          category={category}
          values={values}
          replaceUploadedSongs={!!replace_uploaded_songs}
        />
      ) : (
        category && (
          <PreferenceCategoryPanel category={category} values={values} />
        )
      )}
    </TabLayout>
  );
};
