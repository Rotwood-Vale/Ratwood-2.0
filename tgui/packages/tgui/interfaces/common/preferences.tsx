import {
  createContext,
  type ReactNode,
  useContext,
  useEffect,
  useRef,
  useState,
} from 'react';
import { useBackend } from 'tgui/backend';
import { DragSlider } from 'tgui/components';
import {
  Box,
  Button,
  ColorBox,
  Dropdown,
  Input,
  Section,
  Stack,
  Table,
  Tabs,
  Tooltip,
} from 'tgui-core/components';
import type { BooleanLike } from 'tgui-core/react';

type EntryBase = {
  key: string;
  name: string;
  desc: string | null;
  /** A toggle that, while on, stops this setting from having any effect. */
  override_key: string | null;
  override_note: string | null;
};

type NumericEntry = EntryBase & {
  kind: 'numeric';
  minimum: number;
  maximum: number;
  step: number;
  unit: string;
};

export type ToggleEntry = EntryBase & {
  kind: 'toggle';
  /** TRUE turns the feature off, so FALSE shows as on. */
  inverted: BooleanLike;
};

export type ChoicedEntry = EntryBase & {
  kind: 'choiced';
  options: { value: string | number; name: string }[];
};

type BitflagsEntry = EntryBase & {
  kind: 'bitflags';
  inverted: BooleanLike;
  flags: { id: string; bit: number; name: string; desc: string | null }[];
};

type ColorEntry = EntryBase & {
  kind: 'color';
  /** Null leaves out the reset button. */
  default: string | null;
};

export type TextEntry = EntryBase & {
  kind: 'text';
  max_length: number;
  /** The action of a dice button beside the box, which fills it in. */
  random_action: string | null;
  /** Has a large box of its own on the Flavor Text page. */
  multiline: BooleanLike;
};

type SubsetEntry = EntryBase & {
  kind: 'subset';
  options: string[];
};

export type PreferenceEntry =
  | NumericEntry
  | ToggleEntry
  | BitflagsEntry
  | ChoicedEntry
  | ColorEntry
  | TextEntry
  | SubsetEntry;

export type PreferenceGroup = {
  name: string;
  desc: string | null;
  icon: string | null;
  entries: PreferenceEntry[];
};

export type PreferenceCategory = {
  name: string;
  groups: PreferenceGroup[];
};

/** Null for a choice that was never made, a list for a subset. */
export type PreferenceValues = Record<
  string,
  number | string | string[] | null
>;

/** The note to show beside a setting while the toggle overriding it is on. */
export const overrideNote = (
  entry: PreferenceEntry,
  values: PreferenceValues,
) =>
  entry.override_key && values[entry.override_key] ? entry.override_note : null;

type Detail = { name: string; desc: string | null };

type SetDetail = (detail: Detail) => void;

/** Icons of a switch when on and when off. */
type SwitchIcons = [string, string];

/** Speaker icons for the audio switches. */
const AUDIO_SWITCH_ICONS: SwitchIcons = ['volume-up', 'volume-mute'];

/**
 * Where rows show their description. Without a provider, rows use tooltips;
 * inside one, hovering a row shows it in the window's detail card instead.
 */
export const PreferenceDetailContext = createContext<SetDetail | null>(null);

/** Holds the hovered row for a window that shows a detail card. */
export const usePreferenceDetail = () => useState<Detail | null>(null);

const useDescribe = (name: string, desc: string | null) => {
  const setDetail = useContext(PreferenceDetailContext);
  return {
    hint: setDetail ? undefined : (desc ?? undefined),
    onMouseEnter: setDetail ? () => setDetail({ name, desc }) : undefined,
  };
};

/** Stores a setting. A color without a value opens BYOND's color picker. */
type SetPreference = (key: string, value?: number | string | string[]) => void;

/** Takes the changes of the rows inside it, for rows that are not stored as preferences. */
export const SetPreferenceContext = createContext<SetPreference | null>(null);

const useSetPreference = (): SetPreference => {
  const { act } = useBackend();
  return (
    useContext(SetPreferenceContext) ??
    ((key, value) => act('set_preference', { key, value }))
  );
};

const Note = (props: { note: string | null }) =>
  props.note ? (
    <Box as="span" color="label" ml={1}>
      ({props.note})
    </Box>
  ) : null;

const NumericRow = (props: { entry: NumericEntry; value: number }) => {
  const { entry, value } = props;
  const setPreference = useSetPreference();
  const { hint, onMouseEnter } = useDescribe(entry.name, entry.desc);
  return (
    <div onMouseEnter={onMouseEnter}>
      <DragSlider
        label={entry.name}
        hint={hint}
        value={value}
        minValue={entry.minimum}
        maxValue={entry.maximum}
        step={entry.step}
        unit={entry.unit}
        onChange={(next) => setPreference(entry.key, next)}
      />
    </div>
  );
};

const RowLabel = (props: {
  name: string;
  hint: string | undefined;
  note: string | null;
}) => {
  const { name, hint, note } = props;
  const label = (
    <>
      <b>{name}</b>
      <Note note={note} />
    </>
  );
  return hint ? (
    <Tooltip content={hint} position="right">
      {label}
    </Tooltip>
  ) : (
    label
  );
};

const SwitchRow = (props: {
  name: string;
  desc: string | null;
  note?: string | null;
  enabled: boolean;
  icons: SwitchIcons;
  onToggle: () => void;
}) => {
  const { name, desc, note = null, enabled, icons, onToggle } = props;
  const { hint, onMouseEnter } = useDescribe(name, desc);
  return (
    <Stack align="center" mb={0.75} onMouseEnter={onMouseEnter}>
      <Stack.Item basis="36%" shrink={0}>
        <RowLabel name={name} hint={hint} note={note} />
      </Stack.Item>
      <Stack.Item grow>
        <Button
          width={5}
          textAlign="center"
          icon={enabled ? icons[0] : icons[1]}
          selected={enabled}
          onClick={onToggle}
        >
          {enabled ? 'On' : 'Off'}
        </Button>
      </Stack.Item>
    </Stack>
  );
};

const CheckboxRow = (props: {
  name: string;
  desc: string | null;
  note?: string | null;
  checked: boolean;
  onToggle: () => void;
}) => {
  const { name, desc, note = null, checked, onToggle } = props;
  const { hint, onMouseEnter } = useDescribe(name, desc);
  return (
    <Box onMouseEnter={onMouseEnter}>
      <Button.Checkbox
        checked={checked}
        fluid
        tooltip={hint}
        tooltipPosition="bottom"
        onClick={onToggle}
      >
        {name}
        <Note note={note} />
      </Button.Checkbox>
    </Box>
  );
};

/** Lists longer than this are a dropdown instead of a row of buttons. */
const MAX_CHOICE_BUTTONS = 5;

/** So are lists whose labels add up to more characters than this, as their buttons would not fit in the smallest window. */
const MAX_CHOICE_CHARACTERS = 40;

const needsDropdown = (options: ChoicedEntry['options']) =>
  options.length > MAX_CHOICE_BUTTONS ||
  options.map((option) => option.name).join('').length > MAX_CHOICE_CHARACTERS;

const ChoicedRow = (props: {
  entry: ChoicedEntry;
  value: string;
  note: string | null;
}) => {
  const { entry, value, note } = props;
  const setPreference = useSetPreference();
  const { hint, onMouseEnter } = useDescribe(entry.name, entry.desc);
  const label = (
    <Box>
      {entry.name}
      <Note note={note} />
    </Box>
  );
  return (
    <Stack align="center" onMouseEnter={onMouseEnter}>
      <Stack.Item grow>
        {hint ? (
          <Tooltip content={hint} position="bottom">
            {label}
          </Tooltip>
        ) : (
          label
        )}
      </Stack.Item>
      {needsDropdown(entry.options) ? (
        <Stack.Item my={0.25}>
          <Dropdown
            width="18rem"
            menuWidth="18rem"
            options={entry.options.map((option) => ({
              value: String(option.value),
              displayText: option.name,
            }))}
            selected={value}
            displayText={
              entry.options.find((option) => String(option.value) === value)
                ?.name ??
              (value || 'Not chosen')
            }
            onSelected={(next) => setPreference(entry.key, next)}
          />
        </Stack.Item>
      ) : (
        entry.options.map((option) => (
          <Stack.Item key={option.value}>
            <Button
              selected={value === String(option.value)}
              onClick={() => setPreference(entry.key, option.value)}
            >
              {option.name}
            </Button>
          </Stack.Item>
        ))
      )}
    </Stack>
  );
};

/** Reports what was typed when the player leaves the box, then goes back to the stored text until that changes. Escape cancels. */
const DraftInput = (props: {
  value: string;
  width: string;
  maxLength: number;
  onCommit: (text: string) => void;
}) => {
  const { value, width, maxLength, onCommit } = props;
  const [draft, setDraft] = useState(value);
  const cancelled = useRef(false);

  useEffect(() => setDraft(value), [value]);

  return (
    <Input
      width={width}
      maxLength={maxLength}
      alwaysUpdate
      value={draft}
      onChange={setDraft}
      onEscape={() => {
        cancelled.current = true;
      }}
      onBlur={() => {
        setDraft(value);
        if (draft !== value && !cancelled.current) {
          onCommit(draft);
        }
        cancelled.current = false;
      }}
    />
  );
};

/** A box for the hex code, and a tile that opens BYOND's colour picker. */
const ColorRow = (props: { entry: ColorEntry; value: string }) => {
  const { entry, value } = props;
  const color = value.startsWith('#') ? value : `#${value}`;
  const setPreference = useSetPreference();
  const { hint, onMouseEnter } = useDescribe(entry.name, entry.desc);
  return (
    <Stack align="center" onMouseEnter={onMouseEnter}>
      <Stack.Item grow>
        {hint ? (
          <Tooltip content={hint} position="bottom">
            <Box>{entry.name}</Box>
          </Tooltip>
        ) : (
          entry.name
        )}
      </Stack.Item>
      <Stack.Item className="PreferencesWindow__color">
        <DraftInput
          width="6rem"
          maxLength={7}
          value={color}
          onCommit={(text) =>
            setPreference(entry.key, `#${text.trim().replace('#', '')}`)
          }
        />
        <Button
          className="PreferencesWindow__colorTile"
          tooltip="Pick a color"
          tooltipPosition="bottom-end"
          onClick={() => setPreference(entry.key)}
        >
          <ColorBox color={color} />
        </Button>
        {entry.default !== null && (
          <Button
            icon="undo"
            tooltip="Reset to default"
            tooltipPosition="bottom-end"
            disabled={value === entry.default}
            onClick={() => setPreference(entry.key, entry.default as string)}
          />
        )}
      </Stack.Item>
    </Stack>
  );
};

const TextRow = (props: { entry: TextEntry; value: string }) => {
  const { entry, value } = props;
  const { act } = useBackend();
  const setPreference = useSetPreference();
  const { hint, onMouseEnter } = useDescribe(entry.name, entry.desc);
  return (
    <Stack align="center" onMouseEnter={onMouseEnter}>
      <Stack.Item grow>
        {hint ? (
          <Tooltip content={hint} position="bottom">
            <Box>{entry.name}</Box>
          </Tooltip>
        ) : (
          entry.name
        )}
      </Stack.Item>
      <Stack.Item my={0.25}>
        <DraftInput
          width={entry.random_action ? '15.7rem' : '18rem'}
          maxLength={entry.max_length}
          value={value}
          onCommit={(text) => setPreference(entry.key, text)}
        />
        {entry.random_action && (
          <Button
            ml={0.5}
            icon="dice"
            tooltip="Random"
            tooltipPosition="bottom-end"
            onClick={() => act(entry.random_action as string)}
          />
        )}
      </Stack.Item>
    </Stack>
  );
};

/** Any number of items from a list. */
const SubsetRow = (props: { entry: SubsetEntry; value: string[] }) => {
  const { entry, value } = props;
  const setPreference = useSetPreference();
  const { hint, onMouseEnter } = useDescribe(entry.name, entry.desc);
  return (
    <Box onMouseEnter={onMouseEnter}>
      <Box mb={0.5}>
        <RowLabel name={entry.name} hint={hint} note={null} />
      </Box>
      {entry.options.map((option) => {
        const checked = value.includes(option);
        return (
          <Button.Checkbox
            key={option}
            checked={checked}
            onClick={() =>
              setPreference(
                entry.key,
                checked
                  ? value.filter((item) => item !== option)
                  : [...value, option],
              )
            }
          >
            {option}
          </Button.Checkbox>
        );
      })}
    </Box>
  );
};

/**
 * One control per setting, chosen by its kind. On/off settings are checkboxes,
 * or On/Off switches with the given icons. Bitflags show one per flag.
 */
export const PreferenceRow = (props: {
  entry: PreferenceEntry;
  values: PreferenceValues;
  switchIcons?: SwitchIcons;
}) => {
  const { entry, values, switchIcons } = props;
  const setPreference = useSetPreference();
  const value = values[entry.key];
  const note = overrideNote(entry, values);
  switch (entry.kind) {
    case 'numeric':
      return <NumericRow entry={entry} value={Number(value)} />;
    case 'toggle': {
      const enabled = !!value !== !!entry.inverted;
      const onToggle = () => setPreference(entry.key, value ? 0 : 1);
      return switchIcons ? (
        <SwitchRow
          name={entry.name}
          desc={entry.desc}
          note={note}
          enabled={enabled}
          icons={switchIcons}
          onToggle={onToggle}
        />
      ) : (
        <CheckboxRow
          name={entry.name}
          desc={entry.desc}
          note={note}
          checked={enabled}
          onToggle={onToggle}
        />
      );
    }
    case 'choiced':
      return (
        <ChoicedRow entry={entry} value={String(value ?? '')} note={note} />
      );
    case 'color':
      return <ColorRow entry={entry} value={String(value)} />;
    case 'text':
      return <TextRow entry={entry} value={String(value)} />;
    case 'subset':
      return (
        <SubsetRow entry={entry} value={Array.isArray(value) ? value : []} />
      );
    case 'bitflags': {
      const bits = Number(value);
      return (
        <>
          {entry.flags.map((flag) => {
            const enabled = !!(bits & flag.bit) !== !!entry.inverted;
            const onToggle = () => setPreference(entry.key, bits ^ flag.bit);
            return switchIcons ? (
              <SwitchRow
                key={flag.id}
                name={flag.name}
                desc={flag.desc}
                enabled={enabled}
                icons={switchIcons}
                onToggle={onToggle}
              />
            ) : (
              <CheckboxRow
                key={flag.id}
                name={flag.name}
                desc={flag.desc}
                checked={enabled}
                onToggle={onToggle}
              />
            );
          })}
        </>
      );
    }
  }
};

/** A group's rows, with extra content after the row of a given key. */
const GroupRows = (props: {
  group: PreferenceGroup;
  values: PreferenceValues;
  after?: Record<string, ReactNode>;
  switchIcons?: SwitchIcons;
}) => {
  const { group, values, after, switchIcons } = props;
  return (
    <>
      {group.entries.map((entry) => (
        <Box key={entry.key}>
          <PreferenceRow
            entry={entry}
            values={values}
            switchIcons={switchIcons}
          />
          {after?.[entry.key]}
        </Box>
      ))}
    </>
  );
};

/** Settings as striped table rows, the look of the Toggles window. */
export const PreferenceTable = (props: {
  entries: PreferenceEntry[];
  values: PreferenceValues;
}) => {
  const { entries, values } = props;
  return (
    <Table>
      {entries.map((entry) => (
        <Table.Row key={entry.key} className="candystripe">
          <Table.Cell>
            <PreferenceRow entry={entry} values={values} />
          </Table.Cell>
        </Table.Row>
      ))}
    </Table>
  );
};

/** Any category without its own layout: one section per group. */
export const PreferenceCategoryPanel = (props: {
  category: PreferenceCategory;
  values: PreferenceValues;
  /** Extra buttons in a section's title, by group name. */
  buttons?: Record<string, ReactNode>;
}) => {
  const { category, values, buttons } = props;
  return (
    <>
      {category.groups.map((group) => (
        <Section
          key={group.name}
          title={group.name}
          buttons={buttons?.[group.name]}
        >
          {group.desc && (
            <Box mb={1} fontSize="0.85em">
              {group.desc}
            </Box>
          )}
          <PreferenceTable entries={group.entries} values={values} />
        </Section>
      ))}
    </>
  );
};

/** Key of the setting the uploaded songs checkbox sits under. */
const UPLOADED_SONGS_AFTER = 'instrumentvol';

const UPLOADED_SONGS_LABEL = 'Use In-Game Songs Instead';

const UploadedSongsCheckbox = (props: { checked: boolean }) => {
  const { act } = useBackend();
  return (
    <Box ml={1} mt={-0.5} mb={0.5}>
      <Button.Checkbox
        checked={props.checked}
        color="transparent"
        compact
        fontSize="0.85em"
        tooltip="For lower bandwidth: replaces player-uploaded instrument and music-box songs with built-in songs. The uploaded file is not sent to you."
        tooltipPosition="right"
        onClick={() => act('toggle_uploaded_songs')}
      >
        {UPLOADED_SONGS_LABEL}
      </Button.Checkbox>
    </Box>
  );
};

/** The part of an entry that matches a search, or null. Bitflags keep only their matching flags. */
const searchEntry = (
  entry: PreferenceEntry,
  matches: (text: string | null) => boolean,
): PreferenceEntry | null => {
  if (matches(entry.name) || matches(entry.desc)) {
    return entry;
  }
  if (entry.kind === 'bitflags') {
    const flags = entry.flags.filter(
      (flag) => matches(flag.name) || matches(flag.desc),
    );
    return flags.length ? { ...entry, flags } : null;
  }
  return entry.key === UPLOADED_SONGS_AFTER && matches(UPLOADED_SONGS_LABEL)
    ? entry
    : null;
};

/** The groups with only the settings whose name, description or group matches a lowercase query. */
export const searchPreferences = (
  categories: PreferenceCategory[],
  query: string,
) => {
  const matches = (text: string | null) =>
    !!text?.toLowerCase().includes(query);
  return categories.flatMap((category) =>
    category.groups
      .map((group) => ({
        category: category.name,
        group: matches(group.name)
          ? group
          : {
              ...group,
              entries: group.entries
                .map((entry) => searchEntry(entry, matches))
                .filter((entry) => entry !== null),
            },
      }))
      .filter(({ group }) => group.entries.length),
  );
};

/** The settings found by searchPreferences(), one section per group. */
export const PreferenceSearchResults = (props: {
  categories: PreferenceCategory[];
  query: string;
  values: PreferenceValues;
  replaceUploadedSongs: boolean;
}) => {
  const { categories, query, values, replaceUploadedSongs } = props;
  const results = searchPreferences(categories, query);

  if (!results.length) {
    return <Box color="label">Nothing found.</Box>;
  }
  return (
    <>
      {results.map(({ category, group }) => (
        <Section
          key={`${category}/${group.name}`}
          title={
            category === group.name ? category : `${category}: ${group.name}`
          }
        >
          {category === 'Audio' ? (
            <GroupRows
              group={group}
              values={values}
              after={{
                [UPLOADED_SONGS_AFTER]: (
                  <UploadedSongsCheckbox checked={replaceUploadedSongs} />
                ),
              }}
              switchIcons={AUDIO_SWITCH_ICONS}
            />
          ) : (
            <PreferenceTable entries={group.entries} values={values} />
          )}
        </Section>
      ))}
    </>
  );
};

const audioNotice = (values: PreferenceValues) => {
  const master = Number(values.overallvol ?? 100);
  const pointVolume = Number(values.pointambiencevol ?? 100);
  const independent = !!(values.pointambience_independent ?? 1);
  const pointOn = !(Number(values.point_ambience_toggles ?? 0) & 1);
  if (master === 0) {
    return independent && pointOn && pointVolume > 0
      ? 'Master Volume is muted, but independent Point Ambience remains active. Use Stop Sounds for any other continuing loops.'
      : 'You have muted your game. Some loops may continue; use Stop Sounds or wait for them to end.';
  }
  const effectivePointVolume = (independent ? 1 : master / 100) * pointVolume;
  if (pointOn && effectivePointVolume < 50) {
    return 'Effective Point Ambience volume is below 50%. Point ambience may not work as intended at this level.';
  }
  return null;
};

/**
 * The Audio category, shared by the small Audio Settings window and the
 * preferences window: Master on top, the other groups as tabs, and a notice
 * when the game is muted or point ambience is too quiet.
 */
export const AudioSettingsPanel = (props: {
  category: PreferenceCategory;
  values: PreferenceValues;
  replaceUploadedSongs: boolean;
}) => {
  const { category, values, replaceUploadedSongs } = props;
  const [tab, setTab] = useState(0);
  const [master, ...tabGroups] = category.groups;
  const shown = tabGroups[tab];
  const notice = audioNotice(values);

  return (
    <div className="AudioSettings">
      <Section title={master.name} className="AudioSettings__panel">
        <GroupRows
          group={master}
          values={values}
          switchIcons={AUDIO_SWITCH_ICONS}
        />
        {master.desc && <Box fontSize="0.85em">{master.desc}</Box>}
      </Section>
      <Section className="AudioSettings__panel">
        <Tabs fluid className="AudioSettings__tabs">
          {tabGroups.map((group, index) => (
            <Tabs.Tab
              key={group.name}
              icon={group.icon ?? undefined}
              selected={tab === index}
              onClick={() => setTab(index)}
            >
              {group.name}
            </Tabs.Tab>
          ))}
        </Tabs>
        {shown && (
          <Box mt={1}>
            {shown.desc && (
              <Box mb={1} fontSize="0.85em">
                {shown.desc}
              </Box>
            )}
            <GroupRows
              group={shown}
              values={values}
              after={{
                [UPLOADED_SONGS_AFTER]: (
                  <UploadedSongsCheckbox checked={replaceUploadedSongs} />
                ),
              }}
              switchIcons={AUDIO_SWITCH_ICONS}
            />
          </Box>
        )}
      </Section>
      {notice && (
        <Box textAlign="center">
          <Box className="AudioSettings__muteNote">{notice}</Box>
        </Box>
      )}
    </div>
  );
};
