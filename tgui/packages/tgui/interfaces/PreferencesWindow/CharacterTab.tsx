import { useEffect, useState } from 'react';
import { useBackend } from 'tgui/backend';
import {
  Box,
  Button,
  Icon,
  NoticeBox,
  Section,
  Stack,
} from 'tgui-core/components';
import type { BooleanLike } from 'tgui-core/react';

import {
  type PreferenceCategory,
  PreferenceCategoryPanel,
  PreferenceTable,
  type PreferenceValues,
} from '../common/preferences';
import { CharacterView, type Headshot } from './CharacterView';
import {
  type DescriptionData,
  DescriptionPage,
  type FeatureData,
  FeaturesPage,
  type MarkingZone,
} from './FeaturesPage';
import { FlavorTextPage } from './FlavorTextPage';
import {
  CULINARY_SLOTS,
  type CulinarySlot,
  type Origin,
  OriginMap,
  OriginPanel,
} from './OriginPanel';
import { type PickerOption, PickerPanel } from './PickerPanel';
import {
  type RelationshipBoard,
  RelationshipsPanel,
} from './RelationshipsPanel';
import { TabLayout } from './TabLayout';
import {
  LoadoutCard,
  type LoadoutData,
  LoadoutPage,
  type TraitPreset,
  type TraitsData,
} from './TraitsPage';
import { useInstantChoice } from './useInstantChoice';
import { useJsonAsset } from './useJsonAsset';

type CulinaryOptions = {
  /** Both grouped by quality. */
  foods: PickerOption[];
  drinks: PickerOption[];
};

type Data = {
  tab_statics: {
    character: {
      categories: (PreferenceCategory & { heading: string | null })[];
      /** The species this player may pick. */
      species: PickerOption[];
      origins: Origin[];
      /** Grouped by faith. */
      patrons: PickerOption[];
      appearance_banned: BooleanLike;
      relation_options: string[];
      marking_zones: MarkingZone[];
      marking_sets: string[];
      max_markings: number;
    };
  };
  tab_data: {
    current_category: string;
    values: PreferenceValues;
    /** Lowest and highest value by key, for numbers whose range depends on another setting. */
    ranges: Record<string, [number, number]>;
    character_name: string;
    species_name: string;
    /** Null until chosen. */
    origin: string | null;
    patron: string;
    culinary: Record<CulinarySlot, string | null>;
    species_allowed: BooleanLike;
    /** Only sent while its category is shown. */
    relationships: RelationshipBoard | null;
    /** Only sent while its category is shown. */
    features: FeatureData | null;
    /** Only sent while its category is shown. */
    description: DescriptionData | null;
    /** Only sent while its category is shown. */
    traits: TraitsData | null;
    /** Only sent while its category is shown. */
    loadout: LoadoutData | null;
    /** Null for an empty one. Only sent while the Loadout or Identity category is shown. */
    trait_presets: (TraitPreset | null)[] | null;
    /** The current traits and loadout. Only sent while the Identity category is shown. */
    loadout_summary: TraitPreset | null;
    headshot: Headshot | null;
    can_save: BooleanLike;
    unsaved: BooleanLike;
  };
};

/** Settings of the current character slot beside a live view of it, with Save and Undo. */
export const CharacterTab = () => {
  const { act, data } = useBackend<Data>();
  const { categories, species, origins, patrons } = data.tab_statics.character;
  const { values, ranges, species_name, origin, patron, culinary } =
    data.tab_data;
  const [current_category, selectCategory] = useInstantChoice(
    data.tab_data.current_category,
  );
  const [picking, setPicking] = useState<
    'species' | 'origin' | 'patron' | CulinarySlot | null
  >(null);
  const [sendingText, setSendingText] = useState(false);
  const category =
    categories.find((entry) => entry.name === current_category) ??
    categories[0];
  const shown = category && withRanges(category, ranges);

  useEffect(
    () => setPicking(null),
    [species_name, origin, patron, Object.values(culinary).join()],
  );

  const culinaryOptions = useJsonAsset<CulinaryOptions>(
    'culinary_options.json',
  );
  const optionsOf = (slot: CulinarySlot) =>
    slot.endsWith('Food') ? culinaryOptions?.foods : culinaryOptions?.drinks;
  const culinarySlot = CULINARY_SLOTS.find((slot) => slot === picking);

  const openCategory = (name: string) => {
    setPicking(null);
    selectCategory(name);
    act('select_category', { category: name });
  };

  return (
    <Stack fill vertical>
      <Stack.Item>
        <CharacterBar sendingText={sendingText} />
      </Stack.Item>
      <Stack.Item grow minHeight={0}>
        <TabLayout
          categories={categories.map((entry) => entry.name)}
          selected={category?.name}
          onSelect={openCategory}
          headings={Object.fromEntries(
            categories.map((entry) => [entry.name, entry.heading]),
          )}
          hideCard
          side={
            picking !== 'origin' && (
              <CharacterView headshot={data.tab_data.headshot} />
            )
          }
          panel={
            (picking === 'species' && (
              <PickerPanel
                title="Choose a species"
                options={species}
                value={species_name}
                warning="Resets this character's name, looks and classes."
                onChoose={(name) => act('choose_species', { species: name })}
                onClose={() => setPicking(null)}
              />
            )) ||
            (picking === 'patron' && (
              <PickerPanel
                title="Choose a patron"
                options={patrons}
                value={patron}
                onChoose={(value) => act('choose_patron', { patron: value })}
                onClose={() => setPicking(null)}
              />
            )) ||
            (picking === 'origin' && (
              <OriginMap
                origins={origins}
                value={origin}
                onChoose={(value) => act('choose_origin', { origin: value })}
                onClose={() => setPicking(null)}
              />
            )) ||
            (culinarySlot && (
              <PickerPanel
                key={culinarySlot}
                title={culinarySlot}
                options={optionsOf(culinarySlot) ?? []}
                value={culinary[culinarySlot]}
                onChoose={(value) =>
                  act('choose_culinary', { slot: culinarySlot, option: value })
                }
                onClose={() => setPicking(null)}
              />
            )) ||
            (shown?.name === 'Features' && (
              <FeaturesPage
                key={`${species_name}/${data.tab_data.character_name}`}
                data={data.tab_data.features}
                zones={data.tab_statics.character.marking_zones}
                sets={data.tab_statics.character.marking_sets}
                maxMarkings={data.tab_statics.character.max_markings}
              />
            )) ||
            (shown?.name === 'Loadout' && (
              <LoadoutPage
                traits={data.tab_data.traits}
                loadout={data.tab_data.loadout}
                presets={data.tab_data.trait_presets}
              />
            )) ||
            (shown?.name === 'Flavor Text' && (
              <FlavorTextPage
                key={data.tab_data.character_name}
                groups={shown.groups}
                values={values}
                onSending={setSendingText}
              />
            ))
          }
        >
          {shown?.name === 'Identity' ? (
            <IdentityPanel
              category={shown}
              onPickSpecies={() => setPicking('species')}
              onEditLoadout={() => openCategory('Loadout')}
            />
          ) : shown?.name === 'Origin' ? (
            <OriginPanel
              category={shown}
              values={values}
              origin={origins.find((entry) => entry.value === origin)}
              patron={patrons.find((entry) => entry.value === patron)}
              culinary={culinary}
              findCulinary={(slot, value) =>
                optionsOf(slot)?.find((entry) => entry.value === value)
              }
              onPickCulinary={setPicking}
              onPickOrigin={() => setPicking('origin')}
              onPickPatron={() => setPicking('patron')}
            />
          ) : shown?.name === 'Description' ? (
            <DescriptionPage
              data={data.tab_data.description}
              name={data.tab_data.character_name}
              entries={shown.groups.flatMap((group) => group.entries)}
              values={values}
            />
          ) : shown?.name === 'Relationships' ? (
            <RelationshipsPanel
              category={shown}
              values={values}
              board={data.tab_data.relationships}
              relationOptions={data.tab_statics.character.relation_options}
            />
          ) : (
            shown && (
              <PreferenceCategoryPanel
                category={shown}
                values={values}
                buttons={{
                  'Vocal Bark': (
                    <Button icon="play" onClick={() => act('preview_bark')}>
                      Preview
                    </Button>
                  ),
                }}
              />
            )
          )}
        </TabLayout>
      </Stack.Item>
    </Stack>
  );
};

/** The longest Save and Undo wait for a text on its way to the server. */
const TEXT_WAIT_MS = 3000;

const CharacterBar = (props: {
  /** A typed text has not reached the server yet. */
  sendingText: boolean;
}) => {
  const { sendingText } = props;
  const { act, data } = useBackend<Data>();
  const { character_name, can_save, unsaved } = data.tab_data;
  const [queued, setQueued] = useState<'save' | 'undo' | null>(null);

  /** Long texts arrive in several messages, which a click on Save would overtake. */
  useEffect(() => {
    if (!queued) {
      return;
    }
    const send = () => {
      act(queued);
      setQueued(null);
    };
    if (!sendingText) {
      send();
      return;
    }
    const timer = setTimeout(send, TEXT_WAIT_MS);
    return () => clearTimeout(timer);
  }, [queued, sendingText]);

  return (
    <Section>
      <Stack align="center">
        <Stack.Item>
          <Box as="span" bold fontSize={1.15}>
            {character_name}
          </Box>
        </Stack.Item>
        <Stack.Item>
          <Button icon="users" onClick={() => act('change_slot')}>
            Change Character
          </Button>
        </Stack.Item>
        <Stack.Item grow />
        {!!unsaved && (
          <Stack.Item bold color="average" mr={1}>
            <Icon name="triangle-exclamation" mr={0.5} />
            Unsaved changes
          </Stack.Item>
        )}
        {can_save ? (
          <Stack.Item>
            <Button
              icon="save"
              selected={!!unsaved}
              tooltip="Saves this whole character, including changes made on the character page."
              tooltipPosition="left"
              onClick={() => setQueued('save')}
            >
              Save
            </Button>
            <Button
              ml={1}
              icon="undo"
              tooltip="Drops every unsaved change to this character, including those made on the character page."
              tooltipPosition="left"
              onClick={() => setQueued('undo')}
            >
              Undo
            </Button>
          </Stack.Item>
        ) : (
          <Stack.Item color="label">Guests cannot save characters.</Stack.Item>
        )}
      </Stack>
    </Section>
  );
};

/** The Species group gets a card for the species itself, and shows even when that species has no settings of its own. */
const IdentityPanel = (props: {
  category: PreferenceCategory;
  onPickSpecies: () => void;
  onEditLoadout: () => void;
}) => {
  const { category, onPickSpecies, onEditLoadout } = props;
  const { data } = useBackend<Data>();
  const { species, appearance_banned } = data.tab_statics.character;
  const { values, species_name, species_allowed } = data.tab_data;
  const { loadout_summary, trait_presets } = data.tab_data;
  const speciesGroup = category.groups.find(
    (group) => group.name === 'Species',
  );
  const desc = species.find((entry) => entry.value === species_name)?.desc;

  return (
    <>
      {!!appearance_banned && (
        <NoticeBox>
          You are banned from custom names and appearances. You can edit your
          characters, but they are randomized when you join the game.
        </NoticeBox>
      )}
      <PreferenceCategoryPanel
        category={{
          ...category,
          groups: category.groups.filter((group) => group !== speciesGroup),
        }}
        values={values}
      />
      <LoadoutCard
        current={loadout_summary}
        presets={trait_presets}
        onEdit={onEditLoadout}
      />
      <Section
        title="Species"
        buttons={
          <Button icon="pen" onClick={onPickSpecies}>
            Change
          </Button>
        }
      >
        {!species_allowed && (
          <NoticeBox>
            You cannot play {species_name}. Pick another species.
          </NoticeBox>
        )}
        {speciesGroup && (
          <PreferenceTable entries={speciesGroup.entries} values={values} />
        )}
        <Box mt={1} className="PreferencesWindow__pickerDesc">
          {desc ? (
            <Box dangerouslySetInnerHTML={{ __html: desc }} />
          ) : (
            <b>{species_name}</b>
          )}
        </Box>
      </Section>
    </>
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
