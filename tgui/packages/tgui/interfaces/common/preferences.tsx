import { createContext, type ReactNode, useContext, useState } from 'react';
import { useBackend } from 'tgui/backend';
import { DragSlider } from 'tgui/components';
import {
  Box,
  Button,
  Section,
  Stack,
  Tabs,
  Tooltip,
} from 'tgui-core/components';

type EntryBase = {
  key: string;
  name: string;
  desc: string | null;
};

type NumericEntry = EntryBase & {
  kind: 'numeric';
  minimum: number;
  maximum: number;
  step: number;
  unit: string;
};

type ToggleEntry = EntryBase & {
  kind: 'toggle';
};

type BitflagsEntry = EntryBase & {
  kind: 'bitflags';
  inverted: boolean;
  flags: { id: string; bit: number; name: string; desc: string | null }[];
};

export type PreferenceEntry = NumericEntry | ToggleEntry | BitflagsEntry;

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

export type PreferenceValues = Record<string, number>;

type Detail = { name: string; desc: string | null };

type SetDetail = (detail: Detail) => void;

/** Icons of a switch when on and when off. */
type SwitchIcons = [string, string];

const DEFAULT_SWITCH_ICONS: SwitchIcons = ['toggle-on', 'toggle-off'];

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

const setPreference = (
  act: (action: string, params?: object) => void,
  key: string,
  value: number,
) => act('set_preference', { key, value });

const NumericRow = (props: { entry: NumericEntry; value: number }) => {
  const { entry, value } = props;
  const { act } = useBackend();
  const { hint, onMouseEnter } = useDescribe(entry.name, entry.desc);
  return (
    <div onMouseEnter={onMouseEnter}>
      <DragSlider
        label={entry.name}
        hint={hint}
        value={value}
        minValue={entry.minimum}
        maxValue={entry.maximum}
        unit={entry.unit}
        onChange={(next) => setPreference(act, entry.key, next)}
      />
    </div>
  );
};

const SwitchRow = (props: {
  name: string;
  desc: string | null;
  enabled: boolean;
  icons: SwitchIcons;
  onToggle: () => void;
}) => {
  const { name, desc, enabled, icons, onToggle } = props;
  const { hint, onMouseEnter } = useDescribe(name, desc);
  const label = <b>{name}</b>;
  return (
    <Stack align="center" mb={0.75} onMouseEnter={onMouseEnter}>
      <Stack.Item basis="36%" shrink={0}>
        {hint ? (
          <Tooltip content={hint} position="right">
            {label}
          </Tooltip>
        ) : (
          label
        )}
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

/** One control per setting, chosen by its kind. Bitflags show a switch per flag. */
export const PreferenceRow = (props: {
  entry: PreferenceEntry;
  value: number;
  switchIcons?: SwitchIcons;
}) => {
  const { entry, value, switchIcons = DEFAULT_SWITCH_ICONS } = props;
  const { act } = useBackend();
  switch (entry.kind) {
    case 'numeric':
      return <NumericRow entry={entry} value={value} />;
    case 'toggle':
      return (
        <SwitchRow
          name={entry.name}
          desc={entry.desc}
          enabled={!!value}
          icons={switchIcons}
          onToggle={() => setPreference(act, entry.key, value ? 0 : 1)}
        />
      );
    case 'bitflags':
      return (
        <>
          {entry.flags.map((flag) => (
            <SwitchRow
              key={flag.id}
              name={flag.name}
              desc={flag.desc}
              enabled={!!(value & flag.bit) !== entry.inverted}
              icons={switchIcons}
              onToggle={() => setPreference(act, entry.key, value ^ flag.bit)}
            />
          ))}
        </>
      );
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
            value={values[entry.key]}
            switchIcons={switchIcons}
          />
          {after?.[entry.key]}
        </Box>
      ))}
    </>
  );
};

/** Any category without its own layout: one section per group. */
export const PreferenceCategoryPanel = (props: {
  category: PreferenceCategory;
  values: PreferenceValues;
}) => {
  const { category, values } = props;
  return (
    <>
      {category.groups.map((group) => (
        <Section key={group.name} title={group.name}>
          {group.desc && <Box mb={1}>{group.desc}</Box>}
          <GroupRows group={group} values={values} />
        </Section>
      ))}
    </>
  );
};

const audioNotice = (values: PreferenceValues) => {
  const master = values.overallvol ?? 100;
  const pointVolume = values.pointambiencevol ?? 100;
  const independent = !!(values.pointambience_independent ?? 1);
  const pointOn = !((values.point_ambience_toggles ?? 0) & 1);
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
  const { act } = useBackend();
  const [tab, setTab] = useState(0);
  const [master, ...tabGroups] = category.groups;
  const shown = tabGroups[tab];
  const notice = audioNotice(values);
  const uploadedSongs = (
    <Box ml={1} mt={-0.5} mb={0.5}>
      <Button.Checkbox
        checked={replaceUploadedSongs}
        color="transparent"
        compact
        fontSize="0.85em"
        tooltip="For lower bandwidth: replaces player-uploaded instrument and music-box songs with built-in songs. The uploaded file is not sent to you."
        tooltipPosition="right"
        onClick={() => act('toggle_uploaded_songs')}
      >
        Use In-Game Songs Instead
      </Button.Checkbox>
    </Box>
  );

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
            {shown.desc && <Box mb={1}>{shown.desc}</Box>}
            <GroupRows
              group={shown}
              values={values}
              after={{ instrumentvol: uploadedSongs }}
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
