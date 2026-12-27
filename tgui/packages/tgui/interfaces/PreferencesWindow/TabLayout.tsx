import { type ReactNode, useEffect } from 'react';
import { Box, Section, Stack, Tabs } from 'tgui-core/components';

import {
  PreferenceDetailContext,
  usePreferenceDetail,
} from '../common/preferences';

/** A tab with a category rail on the left and, unless hidden, a card describing the hovered row on the right. */
export const TabLayout = (props: {
  categories: string[];
  selected: string | undefined;
  onSelect: (category: string) => void;
  /** Shown above the rows, and stays in place when they scroll. */
  header?: ReactNode;
  /** Leaves out the card, for rows that need its width. */
  hideCard?: boolean;
  children: ReactNode;
}) => {
  const { categories, selected, onSelect, header, hideCard, children } = props;
  const [detail, setDetail] = usePreferenceDetail();

  useEffect(() => setDetail(null), [selected, setDetail]);

  return (
    <PreferenceDetailContext.Provider value={setDetail}>
      <Stack fill className="PreferencesWindow">
        <Stack.Item width={11} className="PreferencesWindow__rail">
          <Tabs vertical>
            {categories.map((category) => (
              <Tabs.Tab
                key={category}
                selected={category === selected}
                onClick={() => onSelect(category)}
              >
                {category}
              </Tabs.Tab>
            ))}
          </Tabs>
        </Stack.Item>
        <Stack.Item grow basis={0}>
          <Stack fill vertical>
            {header && <Stack.Item>{header}</Stack.Item>}
            <Stack.Item grow minHeight={0}>
              <Section fill scrollable>
                {children}
              </Section>
            </Stack.Item>
          </Stack>
        </Stack.Item>
        {!hideCard && (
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
        )}
      </Stack>
    </PreferenceDetailContext.Provider>
  );
};
