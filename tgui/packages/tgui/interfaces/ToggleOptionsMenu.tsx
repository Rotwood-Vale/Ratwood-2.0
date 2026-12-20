import { Section, Stack } from 'tgui-core/components';

import { useBackend } from '../backend';
import { Window } from '../layouts';
import {
  type PreferenceCategory,
  PreferenceTable,
  type PreferenceValues,
} from './common/preferences';

type Data = {
  categories: PreferenceCategory[];
  values: PreferenceValues;
};

/** Every on/off and choice setting, as checkboxes, from the same datums as the preferences window. */
export const ToggleOptionsMenu = () => {
  const { data } = useBackend<Data>();
  const { categories = [], values = {} } = data;

  return (
    <Window width={560} height={840}>
      <Window.Content scrollable>
        <Stack vertical>
          {categories.map((category) => (
            <Stack.Item key={category.name}>
              <Section title={category.name}>
                <PreferenceTable
                  entries={category.groups
                    .flatMap((group) => group.entries)
                    .filter(
                      (entry) =>
                        entry.kind === 'toggle' || entry.kind === 'choiced',
                    )}
                  values={values}
                />
              </Section>
            </Stack.Item>
          ))}
        </Stack>
      </Window.Content>
    </Window>
  );
};
