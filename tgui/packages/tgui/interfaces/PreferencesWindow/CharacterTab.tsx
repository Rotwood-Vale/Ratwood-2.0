import { useEffect, useState } from 'react';
import { useBackend } from 'tgui/backend';
import {
  Box,
  Button,
  Icon,
  Input,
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
import { CharacterSearch, type SearchTopic } from './CharacterSearch';
import { CharacterView, type Headshot, type Outfit } from './CharacterView';
import { type ClassData, ClassesPage } from './ClassesPage';
import { CombatMusicPicker, CombatMusicSection } from './CombatMusic';
import {
  type DescriptionData,
  DescriptionPage,
  type FeatureData,
  FeaturesPage,
  type MarkingZone,
} from './FeaturesPage';
import { FlavorTextPage } from './FlavorTextPage';
import { FamiliarPage, GnollPage } from './FormPages';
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

type CharacterOptions = {
  species: PickerOption[];
  origins: Origin[];
  /** Grouped by faith. */
  patrons: PickerOption[];
};

type CulinaryOptions = {
  /** Both grouped by quality. */
  foods: PickerOption[];
  drinks: PickerOption[];
};

type Data = {
  tab_statics: {
    character: {
      categories: (PreferenceCategory & { heading: string | null })[];
      /** Names of the species this player may not pick. */
      locked_species: string[];
      appearance_banned: BooleanLike;
      relation_options: string[];
      marking_zones: MarkingZone[];
      /** Names of the features this species has, by type. */
      feature_names: Record<string, string>;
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
    combat_music: string;
    /** Name of the combat track being listened to. */
    playing_music: string | null;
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
    /** What each preset held before it was last overwritten or cleared. Only sent while the Loadout category is shown. */
    replaced_presets: (TraitPreset | null)[] | null;
    /** The current traits and loadout. Only sent while the Identity category is shown. */
    loadout_summary: TraitPreset | null;
    /** Only sent while its category is shown. */
    classes: ClassData | null;
    gnoll_statpack: string;
    /** Null until chosen. */
    familiar_type: string | null;
    /** Name of what is behind the character. */
    background: string;
    outfits: Outfit[];
    /** Value of the worn one, or null for the own look. */
    outfit: string | null;
    headshot: Headshot | null;
    can_save: BooleanLike;
    unsaved: BooleanLike;
  };
};

/** Categories for what the player can be besides this character. They share one rail entry, and a switch on their pages. */
const FORMS = ['Gnoll', 'Familiar'];
const FORMS_NAME = 'Other Forms';
const railName = (name: string) => (FORMS.includes(name) ? FORMS_NAME : name);

/** Categories that take the whole width, as they are not about how the character looks. */
const WITHOUT_VIEW = ['Classes', ...FORMS];

/** Settings of the current character slot beside a live view of it, with Save and Undo. */
export const CharacterTab = () => {
  const { act, data } = useBackend<Data>();
  const { categories, locked_species } = data.tab_statics.character;
  const {
    values,
    ranges,
    species_name,
    origin,
    patron,
    culinary,
    combat_music,
    playing_music,
  } = data.tab_data;
  const [current_category, selectCategory] = useInstantChoice(
    data.tab_data.current_category,
  );
  const [picking, setPicking] = useState<
    'species' | 'origin' | 'patron' | 'combat music' | CulinarySlot | null
  >(null);
  const [sendingText, setSendingText] = useState(false);
  const [search, setSearch] = useState('');
  const [featureTarget, setFeatureTarget] = useState<SearchTopic | null>(null);
  const query = search.trim().toLowerCase();
  const category =
    categories.find((entry) => entry.name === current_category) ??
    categories[0];
  const shown = category && withRanges(category, ranges);

  useEffect(
    () => setPicking(null),
    [
      species_name,
      origin,
      patron,
      combat_music,
      Object.values(culinary).join(),
    ],
  );

  const options = useJsonAsset<CharacterOptions>('character_options.json');
  const { species = [], origins = [], patrons = [] } = options ?? {};
  const culinaryOptions = useJsonAsset<CulinaryOptions>(
    'culinary_options.json',
  );
  const optionsOf = (slot: CulinarySlot) =>
    slot.endsWith('Food') ? culinaryOptions?.foods : culinaryOptions?.drinks;
  const culinarySlot = CULINARY_SLOTS.find((slot) => slot === picking);

  const openCategory = (name: string, target: SearchTopic | null = null) => {
    setPicking(null);
    setSearch('');
    setFeatureTarget(target);
    selectCategory(name);
    act('select_category', { category: name });
  };

  return (
    <Stack fill vertical>
      <Stack.Item>
        <CharacterBar
          sendingText={sendingText}
          search={search}
          onSearch={setSearch}
        />
      </Stack.Item>
      <Stack.Item grow minHeight={0}>
        <TabLayout
          categories={[
            ...new Set(categories.map((entry) => railName(entry.name))),
          ]}
          selected={query ? undefined : category && railName(category.name)}
          onSelect={(name) =>
            openCategory(name === FORMS_NAME ? FORMS[0] : name)
          }
          headings={Object.fromEntries(
            categories.map((entry) => [railName(entry.name), entry.heading]),
          )}
          hideCard
          side={
            picking !== 'origin' &&
            !WITHOUT_VIEW.includes(shown?.name) && (
              <CharacterView
                background={data.tab_data.background}
                headshot={data.tab_data.headshot}
                outfits={data.tab_data.outfits}
                outfit={data.tab_data.outfit}
              />
            )
          }
          panel={
            !query &&
            ((picking === 'species' && (
              <PickerPanel
                title="Choose a species"
                options={species.filter(
                  (entry) => !locked_species.includes(entry.value),
                )}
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
              (picking === 'combat music' && (
                <CombatMusicPicker
                  value={combat_music}
                  playing={playing_music}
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
                    act('choose_culinary', {
                      slot: culinarySlot,
                      option: value,
                    })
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
                  target={featureTarget}
                />
              )) ||
              (shown?.name === 'Classes' && (
                <ClassesPage data={data.tab_data.classes} />
              )) ||
              (shown?.name === 'Loadout' && (
                <LoadoutPage
                  key={data.tab_data.character_name}
                  traits={data.tab_data.traits}
                  loadout={data.tab_data.loadout}
                  presets={data.tab_data.trait_presets}
                  replacedPresets={data.tab_data.replaced_presets}
                />
              )) ||
              (shown?.name === 'Gnoll' && (
                <GnollPage
                  key={data.tab_data.character_name}
                  groups={shown.groups}
                  values={values}
                  onSending={setSendingText}
                  statpack={data.tab_data.gnoll_statpack}
                  onSwitch={(name) => openCategory(name)}
                />
              )) ||
              (shown?.name === 'Familiar' && (
                <FamiliarPage
                  key={data.tab_data.character_name}
                  groups={shown.groups}
                  values={values}
                  onSending={setSendingText}
                  type={data.tab_data.familiar_type}
                  onSwitch={(name) => openCategory(name)}
                />
              )) ||
              (shown?.name === 'Flavor Text' && (
                <FlavorTextPage
                  key={data.tab_data.character_name}
                  groups={shown.groups}
                  values={values}
                  onSending={setSendingText}
                />
              )))
          }
        >
          {query ? (
            <CharacterSearch
              categories={categories.map((entry) => withRanges(entry, ranges))}
              values={values}
              query={query}
              featureNames={data.tab_statics.character.feature_names}
              zones={data.tab_statics.character.marking_zones}
              onOpen={(topic) => openCategory(topic.category, topic)}
            />
          ) : shown?.name === 'Identity' ? (
            <IdentityPanel
              category={shown}
              speciesDesc={
                species.find((entry) => entry.value === species_name)?.desc
              }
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
              <>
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
                {shown.name === 'Voice' && (
                  <CombatMusicSection
                    value={combat_music}
                    playing={playing_music}
                    onPick={() => setPicking('combat music')}
                  />
                )}
              </>
            )
          )}
        </TabLayout>
      </Stack.Item>
    </Stack>
  );
};

/** The longest Save and Undo wait for a text on its way to the server. */
const TEXT_WAIT_MS = 10000;

const CharacterBar = (props: {
  /** A typed text has not reached the server yet. */
  sendingText: boolean;
  search: string;
  onSearch: (search: string) => void;
}) => {
  const { sendingText, search, onSearch } = props;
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
        <Stack.Item width={14}>
          <Input
            fluid
            placeholder="Search preferences"
            value={search}
            onChange={onSearch}
          />
        </Stack.Item>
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
              tooltip="Saves this whole character."
              tooltipPosition="left"
              onClick={() => setQueued('save')}
            >
              Save
            </Button>
            <Button
              ml={1}
              icon="undo"
              tooltip="Drops every unsaved change to this character."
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
  speciesDesc?: string | null;
  onPickSpecies: () => void;
  onEditLoadout: () => void;
}) => {
  const { category, speciesDesc, onPickSpecies, onEditLoadout } = props;
  const { data } = useBackend<Data>();
  const { appearance_banned } = data.tab_statics.character;
  const { values, species_name, species_allowed } = data.tab_data;
  const { loadout_summary, trait_presets } = data.tab_data;
  const speciesGroup = category.groups.find(
    (group) => group.name === 'Species',
  );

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
          {speciesDesc ? (
            <Box dangerouslySetInnerHTML={{ __html: speciesDesc }} />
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
