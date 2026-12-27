import { useBackend } from 'tgui/backend';
import { Box, Button, Section, Stack } from 'tgui-core/components';
import type { BooleanLike } from 'tgui-core/react';

import {
  type PreferenceCategory,
  PreferenceCategoryPanel,
  type PreferenceValues,
} from '../common/preferences';
import { TabLayout } from './TabLayout';

type Data = {
  tab_static: { categories: PreferenceCategory[] };
  tab_data: {
    current_category: string;
    values: PreferenceValues;
    /** Lowest and highest value by key, for numbers whose range depends on another setting. */
    ranges: Record<string, [number, number]>;
    character_name: string;
    can_save: BooleanLike;
    unsaved: BooleanLike;
  };
};

/** Settings of the current character slot, with Save and Undo. */
export const CharacterTab = () => {
  const { act, data } = useBackend<Data>();
  const { categories } = data.tab_static;
  const {
    current_category,
    values,
    ranges,
    character_name,
    can_save,
    unsaved,
  } = data.tab_data;
  const category =
    categories.find((entry) => entry.name === current_category) ??
    categories[0];

  return (
    <TabLayout
      categories={categories.map((entry) => entry.name)}
      selected={category?.name}
      onSelect={(name) => act('select_category', { category: name })}
      header={
        <Section>
          <Stack align="center">
            <Stack.Item grow>
              <b>{character_name}</b>
              {!!unsaved && (
                <Box as="span" color="label" ml={1}>
                  Unsaved changes
                </Box>
              )}
            </Stack.Item>
            {can_save ? (
              <Stack.Item>
                <Button
                  icon="save"
                  selected={!!unsaved}
                  tooltip="Saves this whole character, including changes made on the character page."
                  tooltipPosition="bottom"
                  onClick={() => act('save')}
                >
                  Save
                </Button>
                <Button
                  ml={1}
                  icon="undo"
                  tooltip="Drops every unsaved change to this character, including those made on the character page."
                  tooltipPosition="bottom"
                  onClick={() => act('undo')}
                >
                  Undo
                </Button>
              </Stack.Item>
            ) : (
              <Stack.Item color="label">
                Guests cannot save characters.
              </Stack.Item>
            )}
          </Stack>
        </Section>
      }
    >
      {category && (
        <PreferenceCategoryPanel
          category={withRanges(category, ranges)}
          values={values}
          buttons={{
            'Vocal Bark': (
              <Button icon="play" onClick={() => act('preview_bark')}>
                Preview
              </Button>
            ),
          }}
        />
      )}
    </TabLayout>
  );
};

/** The category with the current range of each number filled in. */
const withRanges = (
  category: PreferenceCategory,
  ranges: Record<string, [number, number]>,
): PreferenceCategory => ({
  ...category,
  groups: category.groups.map((group) => ({
    ...group,
    entries: group.entries.map((entry) => {
      const range = ranges[entry.key];
      return entry.kind === 'numeric' && range
        ? { ...entry, minimum: range[0], maximum: range[1] }
        : entry;
    }),
  })),
});
