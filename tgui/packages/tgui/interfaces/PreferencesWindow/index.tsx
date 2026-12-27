import { useEffect, useState } from 'react';
import { useBackend } from 'tgui/backend';
import { Window } from 'tgui/layouts';
import { Input, Section, Stack, Tabs } from 'tgui-core/components';

import { adaptiveWindowSize, useAdaptiveScale } from '../common/adaptiveWindow';
import {
  AudioSettingsPanel,
  type PreferenceCategory,
  PreferenceCategoryPanel,
  PreferenceSearchResults,
  type PreferenceValues,
} from '../common/preferences';
import { BottomBar } from './BottomBar';
import { CharacterTab } from './CharacterTab';
import { KeybindsTab } from './KeybindsTab';
import { TabLayout } from './TabLayout';
import { useInstantChoice } from './useInstantChoice';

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
  tab_statics: { settings: SettingsStatic };
  /** Data of current_tab only. */
  tab_data: SettingsData;
};

/** Also the size on small screens. */
const SMALLEST_WIDTH = 820;
const SMALLEST_HEIGHT = 600;

export const PreferencesWindow = () => {
  const { act, data } = useBackend<Data>();
  const { tabs = [], current_tab } = data;
  const [selectedTab, selectTab] = useInstantChoice(current_tab);
  const [[width, height]] = useState(() =>
    adaptiveWindowSize(
      [SMALLEST_WIDTH, SMALLEST_HEIGHT],
      [screen.availWidth, screen.availHeight],
    ),
  );
  useAdaptiveScale(SMALLEST_WIDTH, SMALLEST_HEIGHT);

  return (
    <Window width={width} height={height}>
      <Window.Content>
        <Stack fill vertical>
          <Stack.Item>
            <Tabs fluid className="PreferencesWindow__tabs">
              {tabs.map((tab) => (
                <Tabs.Tab
                  key={tab.id}
                  icon={tab.icon}
                  selected={tab.id === selectedTab}
                  onClick={() => {
                    selectTab(tab.id);
                    act('select_tab', { tab: tab.id });
                  }}
                >
                  {tab.name}
                </Tabs.Tab>
              ))}
            </Tabs>
          </Stack.Item>
          <Stack.Item grow minHeight={0}>
            {current_tab === 'character' && <CharacterTab />}
            {current_tab === 'settings' && <SettingsTab />}
            {current_tab === 'keybinds' && <KeybindsTab />}
          </Stack.Item>
          <Stack.Item>
            <BottomBar />
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};

const SettingsTab = () => {
  const { act, data } = useBackend<Data>();
  const { categories } = data.tab_statics.settings;
  const { values, replace_uploaded_songs } = data.tab_data;
  const [current_category, selectCategory] = useInstantChoice(
    data.tab_data.current_category,
  );
  const category =
    categories.find((entry) => entry.name === current_category) ??
    categories[0];
  const [search, setSearch] = useState('');
  const query = search.trim().toLowerCase();

  useEffect(() => setSearch(''), [current_category]);

  return (
    <TabLayout
      categories={categories.map((entry) => entry.name)}
      selected={query ? undefined : category?.name}
      onSelect={(name) => {
        setSearch('');
        selectCategory(name);
        act('select_category', { category: name });
      }}
      header={
        <Section>
          <Input
            fluid
            placeholder="Search all settings"
            value={search}
            onChange={setSearch}
          />
        </Section>
      }
    >
      {query ? (
        <PreferenceSearchResults
          categories={categories}
          query={query}
          values={values}
          replaceUploadedSongs={!!replace_uploaded_songs}
        />
      ) : category?.name === 'Audio' ? (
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
