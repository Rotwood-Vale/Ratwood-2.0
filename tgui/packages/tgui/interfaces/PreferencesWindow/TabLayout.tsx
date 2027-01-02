import { Fragment, type ReactNode, useEffect } from 'react';
import { Box, Section, Stack, Tabs } from 'tgui-core/components';

import {
  PreferenceDetailContext,
  usePreferenceDetail,
} from '../common/preferences';

/** A tab with a category rail on the left and a card describing the hovered row on the right. Without the card, rows describe themselves in tooltips. */
export const TabLayout = (props: {
  categories: string[];
  selected: string | undefined;
  onSelect: (category: string) => void;
  /** The heading each category is listed under, for a rail with headings. Null sets it apart with a line instead. */
  headings?: Record<string, string | null>;
  /** Shown above the rows, and stays in place when they scroll. */
  header?: ReactNode;
  /** Leaves out the card, for rows that need its width. */
  hideCard?: boolean;
  /** Shown on the right instead of the card. */
  side?: ReactNode;
  /** Shown instead of the header and rows while it is set. */
  panel?: ReactNode;
  children: ReactNode;
}) => {
  const {
    categories,
    selected,
    onSelect,
    headings,
    header,
    hideCard,
    side,
    panel,
    children,
  } = props;
  const [detail, setDetail] = usePreferenceDetail();

  useEffect(() => setDetail(null), [selected, setDetail]);

  return (
    <PreferenceDetailContext.Provider value={side ? null : setDetail}>
      <Stack fill className="PreferencesWindow">
        <Stack.Item
          width={headings ? 8.5 : 11}
          className="PreferencesWindow__rail"
        >
          <Tabs vertical>
            {categories.map((category, index) => (
              <Fragment key={category}>
                {headings &&
                  headings[category] !== headings[categories[index - 1]] && (
                    <div className="PreferencesWindow__railHeading">
                      {headings[category]}
                    </div>
                  )}
                <Tabs.Tab
                  selected={category === selected}
                  onClick={() => onSelect(category)}
                >
                  {category}
                </Tabs.Tab>
              </Fragment>
            ))}
          </Tabs>
        </Stack.Item>
        <Stack.Item grow basis={0} minWidth={0}>
          {panel || (
            <Stack fill vertical>
              {header && <Stack.Item>{header}</Stack.Item>}
              <Stack.Item grow minHeight={0}>
                <Section key={selected} fill scrollable>
                  {children}
                </Section>
              </Stack.Item>
            </Stack>
          )}
        </Stack.Item>
        {side && <Stack.Item width={15}>{side}</Stack.Item>}
        {!hideCard && !side && (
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
