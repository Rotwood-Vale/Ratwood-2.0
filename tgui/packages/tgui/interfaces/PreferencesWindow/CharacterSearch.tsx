import { Box, Button, Section } from 'tgui-core/components';

import {
  type PreferenceCategory,
  PreferenceSearchResults,
  type PreferenceValues,
  searchPreferences,
} from '../common/preferences';
import type { MarkingZone } from './FeaturesPage';

/** Where a found topic is. */
export type SearchTopic = {
  name: string;
  category: string;
  /** The heading on the Features page to scroll to. */
  feature?: string;
  /** The body part on the Features page to scroll to. */
  zone?: string;
};

/** What the pages with their own layout hold, by category. */
const TOPICS: Record<string, string[]> = {
  Identity: ['Species', 'Loadout Presets'],
  Origin: ['Patron', 'Food and Drink'],
  Loadout: ['Statpack', 'Virtues', 'Quirks', 'Vices', 'Items', 'Languages'],
  Relationships: ['Requests', 'Your Ad', 'Relationship Board'],
  Features: ['Marking Presets'],
  Voice: ['Combat Music'],
  Description: ['Descriptors', 'Brands', 'Seen by Others'],
  Classes: ['Jobs', 'Villain Roles'],
};

/** Categories with long texts, whose values are only sent while they are shown. */
const UNSENT = ['Flavor Text', 'Gnoll', 'Familiar'];

/** What matches a lowercase query on the Character tab: the settings themselves, and buttons that open the pages of everything else. */
export const CharacterSearch = (props: {
  categories: PreferenceCategory[];
  values: PreferenceValues;
  query: string;
  /** Names of the features this species has, by type. */
  featureNames: Record<string, string>;
  zones: MarkingZone[];
  onOpen: (topic: SearchTopic) => void;
}) => {
  const { categories, values, query, featureNames, zones, onOpen } = props;
  const sent = categories.filter(({ name }) => !UNSENT.includes(name));
  const topics: SearchTopic[] = [
    ...categories.flatMap(({ name, groups }) => [
      { name, category: name },
      ...(TOPICS[name] ?? []).map((topic) => ({ name: topic, category: name })),
      ...(UNSENT.includes(name)
        ? groups.flatMap((group) =>
            group.entries.map((entry) => ({
              name: entry.name,
              category: name,
            })),
          )
        : []),
    ]),
    ...Object.entries(featureNames).map(([feature, name]) => ({
      name,
      category: 'Features',
      feature,
    })),
    ...zones.map(({ zone, name }) => ({
      name: `${name} Markings`,
      category: 'Features',
      zone,
    })),
  ];
  const found = topics.filter(
    ({ name, category }, index) =>
      name.toLowerCase().includes(query) &&
      index ===
        topics.findIndex(
          (topic) => topic.name === name && topic.category === category,
        ),
  );
  const hasSettings = !!searchPreferences(sent, query).length;

  return (
    <>
      {!!found.length && (
        <Section title="Go to">
          {found.map((topic) => (
            <Button
              key={`${topic.category}/${topic.name}`}
              icon="arrow-right"
              mb={0.5}
              onClick={() => onOpen(topic)}
            >
              {topic.name}
              {topic.name !== topic.category && (
                <Box as="span" ml={1} opacity={0.6}>
                  {topic.category}
                </Box>
              )}
            </Button>
          ))}
        </Section>
      )}
      {(hasSettings || !found.length) && (
        <PreferenceSearchResults
          categories={sent}
          query={query}
          values={values}
          replaceUploadedSongs={false}
        />
      )}
    </>
  );
};
