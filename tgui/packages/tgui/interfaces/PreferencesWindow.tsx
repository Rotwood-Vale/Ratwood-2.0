import { useBackend } from 'tgui/backend';
import { Window } from 'tgui/layouts';
import { Box, Section, Stack, Tabs } from 'tgui-core/components';

import {
  AudioSettingsPanel,
  type PreferenceCategory,
  PreferenceCategoryPanel,
  PreferenceDetailContext,
  type PreferenceValues,
  usePreferenceDetail,
} from './common/preferences';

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
  tab_static: SettingsStatic;
  tab_data: SettingsData;
};

export const PreferencesWindow = () => {
  const { act, data } = useBackend<Data>();
  const { tabs = [], current_tab } = data;

  return (
    <Window width={820} height={600}>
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
            {current_tab === 'settings' && <SettingsTab />}
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};

const SettingsTab = () => {
  const { act, data } = useBackend<Data>();
  const { categories = [] } = data.tab_static ?? {};
  const {
    current_category,
    values = {},
    replace_uploaded_songs,
  } = data.tab_data ?? {};
  const [detail, setDetail] = usePreferenceDetail();
  const category = categories.find((entry) => entry.name === current_category);

  return (
    <PreferenceDetailContext.Provider value={setDetail}>
      <Stack fill className="PreferencesWindow">
        <Stack.Item width={11} className="PreferencesWindow__rail">
          <Tabs vertical>
            {categories.map((entry) => (
              <Tabs.Tab
                key={entry.name}
                selected={entry.name === current_category}
                onClick={() => act('select_category', { category: entry.name })}
              >
                {entry.name}
              </Tabs.Tab>
            ))}
          </Tabs>
        </Stack.Item>
        <Stack.Item grow basis={0}>
          <Section fill scrollable>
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
          </Section>
        </Stack.Item>
        <Stack.Item width={14}>
          <Section
            fill
            title={detail?.name ?? 'Details'}
            className="PreferencesWindow__card"
          >
            <Box className="PreferencesWindow__desc">
              {detail
                ? (detail.desc ?? 'No description.')
                : 'Hover over a setting to see what it does.'}
            </Box>
          </Section>
        </Stack.Item>
      </Stack>
    </PreferenceDetailContext.Provider>
  );
};
