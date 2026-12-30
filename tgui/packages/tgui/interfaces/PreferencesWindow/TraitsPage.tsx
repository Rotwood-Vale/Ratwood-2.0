import { type ReactNode, useState } from 'react';
import { useBackend } from 'tgui/backend';
import {
  Box,
  Button,
  Icon,
  NoticeBox,
  Section,
  Stack,
  Table,
  Tabs,
  Tooltip,
} from 'tgui-core/components';
import { type BooleanLike, classes } from 'tgui-core/react';

import { SetPreferenceContext } from '../common/preferences';
import { type Control, ControlRow, StripedRow } from './FeaturesPage';
import { ItemIcon, type ItemLayer } from './ItemIcon';
import { LoadingNote } from './LoadingNote';
import { type PickerOption, PickerPanel } from './PickerPanel';
import { Statline } from './Statline';
import { useInstantChoice } from './useInstantChoice';
import { useJsonAsset } from './useJsonAsset';

/** A virtue, quirk or vice the character has. */
type HeldTrait = {
  value: string;
  name: string;
  /** Its own choices, such as a language. */
  controls: Control[];
  /** Set for the vice that stands for having none. It goes when another is added. */
  required?: BooleanLike;
  /** Why it does nothing on this character. */
  problem: string | null;
};

type TraitKind = 'statpack' | 'virtue' | 'virtuetwo' | 'quirk' | 'vice';

export type TraitsData = {
  statpack: string;
  virtue: HeldTrait | null;
  /** Null also without the statpack that allows it. */
  virtuetwo: HeldTrait | null;
  quirks: HeldTrait[];
  vices: HeldTrait[];
  max_vices: number;
  /** What the quirks leave of the points from vices. Negative if they cost more. */
  points: number;
  points_earned: number;
  /** What the missing points cost at spawn. */
  triumph_cost: number;
  /** Why traits can't be picked, by type. No second virtue without the statpack that allows it. */
  refusals: Record<string, Record<string, string>>;
};

export type LoadoutData = {
  items: {
    value: string;
    controls: Control[];
    /** Names of the items that take its place at spawn. */
    clash: string[] | null;
    /** Whether the points run out before this item. */
    unpaid: BooleanLike;
  }[];
  max_items: number;
  /** Negative if a vice was removed after spending its point. */
  points: number;
  total_points: number;
  noble: BooleanLike;
  /** Items for donators that this player may take. */
  donator_items: string[];
};

/** Everything by type. */
export type TraitPreset = {
  name: string | null;
  statpack: string | null;
  virtues: (string | null)[];
  quirks: string[];
  vices: string[];
  /** Each with only the settings that change its colors. */
  items: { value: string; controls: Pick<Control, 'key' | 'value'>[] }[];
};

export type LoadoutOption = PickerOption & {
  layers: ItemLayer[];
  cost: number;
  needs_nobility: BooleanLike;
  donator_only: BooleanLike;
};

type TraitOptions = {
  statpacks: PickerOption[];
  virtues: PickerOption[];
  quirks: PickerOption[];
  vices: PickerOption[];
  items: LoadoutOption[];
  /** The groups of the items, in the order to list them. */
  item_categories: string[];
  colors: { value: string; name: string }[];
};

const KIND_OPTIONS = {
  statpack: 'statpacks',
  virtue: 'virtues',
  virtuetwo: 'virtues',
  quirk: 'quirks',
  vice: 'vices',
} as const;

const KIND_TITLES: Record<TraitKind, string> = {
  statpack: 'Choose a statpack',
  virtue: 'Choose a virtue',
  virtuetwo: 'Choose a second virtue',
  quirk: 'Choose quirks',
  vice: 'Choose vices',
};

export const useTraitOptions = () =>
  useJsonAsset<TraitOptions>('trait_options.json');

const findOption = (options: PickerOption[] | undefined, value: string) =>
  options?.find((option) => option.value === value);

const count = (amount: number, noun: string) =>
  `${amount} ${noun}${amount === 1 ? '' : 's'}`;

/** The description of an option without its name and the lists of what it grants. */
const shortDescription = (desc?: string | null) =>
  desc?.replace(/^<b>.*?<\/b><br>/, '').split('<br><br>')[0] ?? '';

/** What the names of a preset's contents are, as lines of text. */
const summarizePreset = (preset: TraitPreset, options: TraitOptions) => {
  const names = (values: (string | null)[], from: PickerOption[]) =>
    values
      .map((value) => value && findOption(from, value)?.name)
      .filter(Boolean)
      .join(', ');
  return [
    ['Statpack', names([preset.statpack], options.statpacks)],
    ['Virtues', names(preset.virtues, options.virtues)],
    ['Quirks', names(preset.quirks, options.quirks)],
    ['Vices', names(preset.vices, options.vices)],
    [
      'Loadout',
      names(
        preset.items.map(({ value }) => value),
        options.items,
      ),
    ],
  ];
};

/** The current traits and loadout at a glance, and the presets to switch to. */
export const LoadoutCard = (props: {
  /** Null until the server has sent it. */
  current: TraitPreset | null;
  presets: (TraitPreset | null)[] | null;
  /** Opens the Loadout category. */
  onEdit: () => void;
}) => {
  const { presets, onEdit } = props;
  const { act } = useBackend();
  const options = useTraitOptions();
  const [current, setCurrent] = useInstantChoice(props.current);
  const [selected, setSelected] = useState<number | null>(null);
  const shown = (selected !== null && presets?.[selected]) || current;
  return (
    <Section
      title="Loadout"
      buttons={
        <Button icon="pen" onClick={onEdit}>
          Edit
        </Button>
      }
    >
      {!shown || !options ? (
        <LoadingNote>The loadout is loading.</LoadingNote>
      ) : (
        <>
          <div className="PreferencesWindow__actions">
            <Button
              selected={shown === current}
              onClick={() => setSelected(null)}
            >
              Current
            </Button>
            {presets?.map((preset, index) => (
              <Button
                key={index}
                ellipsis
                maxWidth={8}
                disabled={!preset}
                selected={!!preset && shown === preset}
                tooltip={!preset && 'Empty. Presets are saved under Loadout.'}
                tooltipPosition="bottom"
                onClick={() => setSelected(index)}
              >
                {preset?.name || `Preset ${index + 1}`}
              </Button>
            ))}
            {shown !== current && selected !== null && (
              <Button
                icon="upload"
                ml="auto"
                tooltip="Replaces the current traits and loadout with this preset. Save the character to keep them."
                tooltipPosition="bottom-end"
                onClick={() => {
                  act('trait_preset', { task: 'load', slot: selected + 1 });
                  setCurrent({ ...shown });
                  setSelected(null);
                }}
              >
                Use
              </Button>
            )}
          </div>
          <Box mt={1} className="PreferencesWindow__pickerDesc">
            {summarizePreset(shown, options)
              .filter(([label]) => label !== 'Loadout')
              .map(([label, names]) => (
                <Stack key={label}>
                  <Stack.Item width={6} color="label">
                    {label}
                  </Stack.Item>
                  <Stack.Item grow basis={0}>
                    {names || 'None'}
                  </Stack.Item>
                </Stack>
              ))}
          </Box>
          <Stack wrap mt={0.5}>
            {shown.items.map(({ value, controls }) => {
              const item = options.items.find((entry) => entry.value === value);
              return (
                item && (
                  <Stack.Item key={value}>
                    <Tooltip content={item.name}>
                      <div>
                        <ItemIcon
                          layers={item.layers}
                          controls={controls}
                          size={2.5}
                        />
                      </div>
                    </Tooltip>
                  </Stack.Item>
                )
              );
            })}
          </Stack>
        </>
      )}
    </Section>
  );
};

/** What a preset holds, for a tooltip. */
const PresetSummary = (props: {
  preset: TraitPreset;
  options: TraitOptions;
}) => (
  <>
    {summarizePreset(props.preset, props.options).map(([label, names]) => (
      <Box key={label}>
        <b>{label}:</b> {names || 'none'}
      </Box>
    ))}
  </>
);

/** Three saved sets of traits and loadout in one row. None is selected at first, so that Save can't overwrite one nobody chose. */
const Presets = (props: {
  presets: (TraitPreset | null)[] | null;
  /** What each preset held before it was last overwritten or cleared. */
  replacedPresets: (TraitPreset | null)[] | null;
  options: TraitOptions | undefined;
}) => {
  const { presets, replacedPresets, options } = props;
  const { act } = useBackend();
  const [selected, setSelected] = useState<number | null>(null);
  const preset = selected === null ? null : presets?.[selected];
  const replaced = selected === null ? null : replacedPresets?.[selected];
  const presetName = (index: number) =>
    presets?.[index]?.name || `Preset ${index + 1}`;
  const change = (task: string, name?: string) =>
    selected !== null &&
    act('trait_preset', { task, slot: selected + 1, name });
  return (
    <>
      <Stack className="PreferencesWindow__presets">
        {presets?.map((entry, index) => (
          <Stack.Item key={index} grow basis={0}>
            <Button
              fluid
              ellipsis
              selected={index === selected}
              color={entry ? undefined : 'transparent'}
              tooltip={
                entry && options ? (
                  <PresetSummary preset={entry} options={options} />
                ) : (
                  'Empty. Save keeps the current statpack, virtues, quirks, vices, loadout and extra language here.'
                )
              }
              tooltipPosition="bottom"
              onClick={() => setSelected(index)}
            >
              {presetName(index)}
            </Button>
          </Stack.Item>
        ))}
      </Stack>
      <Box mt={0.5} className="PreferencesWindow__actions">
        <Button
          icon="upload"
          disabled={!preset}
          tooltip={
            selected === null
              ? 'Choose a preset first.'
              : 'Replaces the current traits and loadout with this preset. Save the character to keep them.'
          }
          tooltipPosition="bottom-end"
          onClick={() => change('load')}
        >
          Load
        </Button>
        {preset && selected !== null ? (
          <Button.Confirm
            key={`save${selected}`}
            icon="save"
            tooltip="Overwrites this preset with the current traits and loadout, at once."
            tooltipPosition="bottom-end"
            confirmContent={`Overwrite ${presetName(selected)}?`}
            onClick={() => change('save')}
          >
            Save
          </Button.Confirm>
        ) : (
          <Button
            icon="save"
            disabled={selected === null}
            tooltip={
              selected === null
                ? 'Choose a preset first.'
                : 'Keeps the current traits and loadout here, at once.'
            }
            tooltipPosition="bottom-end"
            onClick={() => change('save')}
          >
            Save
          </Button>
        )}
        <Button
          icon="undo"
          disabled={!replaced}
          tooltip={
            replaced && options ? (
              <>
                Brings back what this preset held before it was last overwritten
                or cleared. Click again to switch back.
                <PresetSummary preset={replaced} options={options} />
              </>
            ) : (
              'Brings back an overwritten or cleared preset.'
            )
          }
          tooltipPosition="bottom-end"
          onClick={() => change('restore')}
        />
        <Tooltip
          key={`rename${selected}`}
          content="Rename"
          position="bottom-end"
        >
          <Button.Input
            icon="pen"
            disabled={!preset}
            buttonText=" "
            maxLength={24}
            value={preset?.name ?? ''}
            onCommit={(name) => change('rename', name)}
          />
        </Tooltip>
        <Button.Confirm
          key={`clear${selected}`}
          icon="trash"
          disabled={!preset}
          tooltip="Clear this preset"
          tooltipPosition="bottom-end"
          confirmContent=""
          confirmIcon="check"
          onClick={() => change('clear')}
        />
      </Box>
    </>
  );
};

/** An explanation to hover over. */
const Hint = (props: { children: string }) => (
  <Tooltip content={props.children}>
    <Icon name="circle-info" color="label" ml={1} />
  </Tooltip>
);

/** A description of an option for a tooltip. */
export const ShortDescription = (props: { option?: PickerOption }) => (
  <Box
    dangerouslySetInnerHTML={{ __html: shortDescription(props.option?.desc) }}
  />
);

/** One thing the character has, in one line. Its description is a tooltip until asked for. */
const HeldCard = (props: {
  /** What it is, if the heading above does not say so. */
  label?: string;
  name: ReactNode;
  /** Shown faintly after the name. */
  note?: ReactNode;
  /** One faint line under the name. */
  summary?: ReactNode;
  /** What the player changed about it, as icons before the summary. */
  edits?: { icon: string; name: string }[];
  /** Removes it, with a bin in the corner. */
  onRemove?: () => void;
  /** Shown after the buttons. */
  cost?: string;
  icon?: ReactNode;
  option: PickerOption | undefined;
  controls?: Control[];
  /** Hides the choices until the card is opened, and puts the buttons under the name. */
  tucked?: boolean;
  problem?: string | null;
  buttons?: ReactNode;
  onChange?: (key: string, value: unknown) => void;
}) => {
  const { label, name, note, icon, option, controls = [], tucked } = props;
  const {
    summary,
    edits = [],
    cost,
    onRemove,
    problem,
    buttons,
    onChange,
  } = props;
  const [open, setOpen] = useState(false);
  const showControls = controls.length > 0 && (open || !tucked);
  const actions = (
    <div className="PreferencesWindow__actions">
      {option && (
        <Button
          icon={!tucked ? 'book-open' : open ? 'check' : 'pen'}
          tooltip={tucked ? 'Name, description and color' : 'Read more'}
          selected={open}
          onClick={() => setOpen(!open)}
        >
          {open && tucked && 'Done'}
        </Button>
      )}
      {buttons}
      {cost && <span className="PreferencesWindow__cost">{cost}</span>}
    </div>
  );
  return (
    <Box
      position="relative"
      className={classes([
        'PreferencesWindow__held',
        (open || showControls || problem) && 'PreferencesWindow__held--wide',
      ])}
    >
      <Stack align="center">
        {label && (
          <Stack.Item width={8} color="label">
            {label}
          </Stack.Item>
        )}
        {icon && <Stack.Item>{icon}</Stack.Item>}
        <Stack.Item grow basis={0} minWidth={0}>
          <Tooltip
            position="bottom-end"
            content={
              option && (
                <>
                  <b>{option.name}</b>
                  <ShortDescription option={option} />
                </>
              )
            }
          >
            <div
              className="PreferencesWindow__heldName"
              style={{ paddingRight: onRemove && '1.25rem' }}
            >
              <b>{name}</b>
              {note && (
                <Box as="span" color="label" ml={1}>
                  {note}
                </Box>
              )}
            </div>
          </Tooltip>
          {summary && (
            <div className="PreferencesWindow__heldSummary">
              {edits.length > 0 && (
                <Tooltip
                  content={`You changed: ${edits.map((edit) => edit.name).join(', ')}`}
                >
                  <span className="PreferencesWindow__heldEdits">
                    {edits.map((edit) => (
                      <Icon key={edit.icon} name={edit.icon} />
                    ))}
                  </span>
                </Tooltip>
              )}
              {summary}
            </div>
          )}
          {tucked && actions}
        </Stack.Item>
        {!tucked && <Stack.Item>{actions}</Stack.Item>}
      </Stack>
      {onRemove && (
        <Button
          compact
          className="PreferencesWindow__heldRemove"
          icon="trash"
          color="transparent"
          tooltip="Remove this item"
          tooltipPosition="left"
          onClick={onRemove}
        />
      )}
      {problem && <NoticeBox my={0.5}>{problem}</NoticeBox>}
      {open && (
        <Box
          my={0.5}
          className="PreferencesWindow__pickerDesc"
          dangerouslySetInnerHTML={{
            __html: option?.desc?.replace(/^<b>.*?<\/b><br>/, '') ?? '',
          }}
        />
      )}
      {showControls && (
        <SetPreferenceContext.Provider value={onChange ?? null}>
          <Table>
            {controls.map((control) => (
              <StripedRow key={control.key}>
                <ControlRow control={control} />
              </StripedRow>
            ))}
          </Table>
        </SetPreferenceContext.Provider>
      )}
    </Box>
  );
};

/** A small badge with the points left, explained when hovered. Red when there are too few. */
const PointsBadge = (props: {
  points: number;
  total?: number;
  /** Shown after the points, such as what missing ones cost. */
  children?: ReactNode;
  tooltip: ReactNode;
}) => {
  const { points, total, children, tooltip } = props;
  return (
    <Tooltip content={tooltip}>
      <span className="PreferencesWindow__points">
        Points{' '}
        <Box as="b" color={points < 0 ? 'bad' : undefined}>
          {points}
          {total !== undefined && ` / ${total}`}
          {children}
        </Box>
      </span>
    </Tooltip>
  );
};

/** What the vices pay for and the quirks cost. */
const QuirkPoints = (props: { data: TraitsData }) => {
  const { points, points_earned, triumph_cost } = props.data;
  return (
    <PointsBadge
      points={points}
      tooltip={
        <>
          {points_earned} from vices, {points_earned - points} spent on quirks.
          <br />
          {points < 0
            ? `You pay ${count(triumph_cost, 'triumph')} for the missing points when you spawn.`
            : 'Unspent points become triumphs.'}
        </>
      }
    >
      {points < 0 && ` (${count(triumph_cost, 'triumph')})`}
    </PointsBadge>
  );
};

/** The loadout points left. */
export const LoadoutPoints = (props: { data: LoadoutData }) => {
  const { points, total_points } = props.data;
  return (
    <PointsBadge
      points={points}
      total={total_points}
      tooltip="Points left for items. Each vice gives one more."
    />
  );
};

/** The marks of an item with a changed name, description or color. The keys of all its colors end the same. */
const EDIT_MARKS = [
  { key: 'name', icon: 'tag', name: 'name' },
  { key: 'desc', icon: 'align-left', name: 'description' },
  { key: 'color', icon: 'palette', name: 'color' },
];

/** The items the character has, one line each. */
const HeldItems = (props: { items: LoadoutData['items'] }) => {
  const { act } = useBackend();
  const options = useTraitOptions();
  return (
    <div className="PreferencesWindow__heldGrid">
      {props.items.map((item) => {
        const option = options?.items.find(({ value }) => value === item.value);
        const find = (key: string) =>
          item.controls.find((control) => control.key === key);
        const name = find('name')?.value as string;
        const wear = find('wear');
        const desc = find('desc')?.value as string;
        const change = (key: string, value?: unknown) =>
          act('change_loadout_item', { item: item.value, key, value });
        return (
          <HeldCard
            key={item.value}
            tucked
            name={name || option?.name}
            cost={option?.cost ? `Cost: ${option.cost} pt` : undefined}
            summary={
              name ? option?.name : desc || <ShortDescription option={option} />
            }
            edits={EDIT_MARKS.filter(({ key }) =>
              item.controls.some(
                (control) => control.key.endsWith(key) && control.value,
              ),
            )}
            option={option}
            icon={
              option && (
                <ItemIcon
                  layers={option.layers}
                  controls={item.controls}
                  size={3.25}
                />
              )
            }
            controls={item.controls
              .filter((control) => control !== wear)
              .map((control) =>
                control.key.endsWith('color')
                  ? {
                      ...control,
                      options: [
                        { value: '', name: 'None' },
                        ...(options?.colors ?? []),
                      ],
                    }
                  : control,
              )}
            problem={
              item.unpaid
                ? "You don't have the points for this, so you spawn without it."
                : item.clash &&
                  `${item.clash.join(' and ')} will be worn there already, so this waits in your stash.`
            }
            buttons={
              wear && (
                <Button
                  selected={!!wear.value}
                  tooltip={
                    <>
                      <b>
                        {wear.value ? 'Worn at spawn' : 'Waits in your stash'}
                      </b>
                      <br />
                      When worn: {wear.desc}
                    </>
                  }
                  onClick={() => change('wear', wear.value ? 0 : 1)}
                >
                  {wear.value ? 'Worn' : 'Stash'}
                </Button>
              )
            }
            onRemove={() => change('remove')}
            onChange={change}
          />
        );
      })}
    </div>
  );
};

/** The list to pick a trait from. */
const TraitPicker = (props: {
  data: TraitsData;
  options: TraitOptions | undefined;
  picking: TraitKind;
  onClose: () => void;
}) => {
  const { data, options, picking, onClose } = props;
  const { act } = useBackend();
  const { statpack, quirks, vices, refusals } = data;
  const blocked = refusals[picking] ?? {};
  /** Quirks and vices are picked several at a time. */
  const several = { quirk: quirks, vice: vices }[picking as string];
  const current = {
    statpack,
    virtue: data.virtue?.value ?? null,
    virtuetwo: data.virtuetwo?.value ?? null,
    quirk: null,
    vice: null,
  }[picking];
  return (
    <PickerPanel
      title={KIND_TITLES[picking]}
      options={(options?.[KIND_OPTIONS[picking]] ?? []).map((option) => ({
        ...option,
        blocked: blocked[option.value],
      }))}
      value={current}
      held={several?.filter((held) => !held.required).map((held) => held.value)}
      status={several && <QuirkPoints data={data} />}
      onRemove={(trait) => act('remove_trait', { kind: picking, trait })}
      onChoose={(trait) => {
        act('choose_trait', { kind: picking, trait });
        if (!several) {
          onClose();
        }
      }}
      onClose={onClose}
    />
  );
};

/** What the character is good and bad at. */
const Traits = (props: {
  data: TraitsData;
  options: TraitOptions | undefined;
  onPick: (kind: TraitKind) => void;
}) => {
  const { data, options, onPick } = props;
  const { act } = useBackend();
  const { statpack, quirks, vices, refusals } = data;
  const secondVirtue = !!refusals.virtuetwo;

  const heldCard = (kind: TraitKind, held: HeldTrait, label?: string) => {
    const option = findOption(options?.[KIND_OPTIONS[kind]], held.value);
    return (
      <HeldCard
        key={held.value}
        label={label}
        name={held.name}
        note={option?.note}
        option={option}
        controls={held.controls}
        problem={held.problem}
        buttons={
          <>
            {label && pickButton(kind)}
            {!held.required && (
              <Button
                icon="trash"
                tooltip="Remove"
                tooltipPosition="left"
                onClick={() => act('remove_trait', { kind, trait: held.value })}
              />
            )}
          </>
        }
        onChange={(key, value) =>
          act('configure_trait', { kind, trait: held.value, key, value })
        }
      />
    );
  };

  const pickButton = (kind: TraitKind) => (
    <Button
      icon="pen"
      tooltip={KIND_TITLES[kind]}
      tooltipPosition="bottom-end"
      onClick={() => onPick(kind)}
    />
  );

  const virtueCard = (
    kind: 'virtue' | 'virtuetwo',
    label: string,
    held: HeldTrait | null,
  ) =>
    held ? (
      heldCard(kind, held, label)
    ) : (
      <HeldCard
        label={label}
        name="None"
        option={undefined}
        buttons={pickButton(kind)}
      />
    );

  const pack = findOption(options?.statpacks, statpack);

  return (
    <>
      <Section title="Statpack and Virtues">
        <div className="PreferencesWindow__heldGrid PreferencesWindow__heldGrid--single">
          <HeldCard
            label="Statpack"
            name={pack?.name}
            note={pack?.stats && <Statline stats={pack.stats} />}
            option={pack}
            buttons={pickButton('statpack')}
          />
          {virtueCard('virtue', 'Virtue', data.virtue)}
          {secondVirtue &&
            virtueCard('virtuetwo', 'Second Virtue', data.virtuetwo)}
        </div>
      </Section>
      <Section
        title={
          <>
            Vices ({vices.filter((held) => !held.required).length}/
            {data.max_vices})
            <Hint>
              Vices pay for quirks, though one point is always held back. Each
              vice also gives a loadout point.
            </Hint>
          </>
        }
        buttons={
          <Button icon="list" onClick={() => onPick('vice')}>
            Choose
          </Button>
        }
      >
        <div className="PreferencesWindow__heldGrid">
          {vices.map((held) => heldCard('vice', held))}
        </div>
      </Section>
      <Section
        title="Quirks"
        buttons={
          <>
            <QuirkPoints data={data} />
            <Button icon="list" onClick={() => onPick('quirk')}>
              Choose
            </Button>
          </>
        }
      >
        <div className="PreferencesWindow__heldGrid">
          {quirks.map((held) => heldCard('quirk', held))}
        </div>
      </Section>
    </>
  );
};

/** The items waiting in the character's stash. */
const Items = (props: { data: LoadoutData }) => {
  const { data } = props;
  const { act } = useBackend();
  return (
    <Section
      title={
        <>
          Chosen Items
          <Hint>
            You find these in your stash, unless you choose to wear them at
            spawn. They sell for nothing, barely protect as armor and are worse
            as weapons.
          </Hint>
        </>
      }
      buttons={
        <>
          <LoadoutPoints data={data} />
          <Button icon="list" onClick={() => act('open_loadout')}>
            Choose
          </Button>
        </>
      }
    >
      <HeldItems items={data.items} />
    </Section>
  );
};

/** The traits and items of the character, below the presets that hold both. */
export const LoadoutPage = (props: {
  /** Null until the server has sent it. */
  traits: TraitsData | null;
  /** Null until the server has sent it. */
  loadout: LoadoutData | null;
  presets: (TraitPreset | null)[] | null;
  /** What each preset held before it was last overwritten or cleared. */
  replacedPresets: (TraitPreset | null)[] | null;
}) => {
  const { traits, loadout, presets, replacedPresets } = props;
  const options = useTraitOptions();
  const [showItems, setShowItems] = useState(false);
  const [picking, setPicking] = useState<TraitKind | null>(null);

  if (!traits || !loadout) {
    return <LoadingNote>The loadout is loading.</LoadingNote>;
  }
  if (picking) {
    return (
      <TraitPicker
        data={traits}
        options={options}
        picking={picking}
        onClose={() => setPicking(null)}
      />
    );
  }
  return (
    <Stack fill vertical>
      <Stack.Item>
        <Presets
          presets={presets}
          replacedPresets={replacedPresets}
          options={options}
        />
      </Stack.Item>
      <Stack.Item>
        <Tabs fluid textAlign="center">
          <Tabs.Tab selected={!showItems} onClick={() => setShowItems(false)}>
            Traits
          </Tabs.Tab>
          <Tabs.Tab selected={showItems} onClick={() => setShowItems(true)}>
            Items ({loadout.items.length}/{loadout.max_items})
          </Tabs.Tab>
        </Tabs>
      </Stack.Item>
      <Stack.Item grow>
        <Section key={String(showItems)} fill scrollable>
          {showItems ? (
            <Items data={loadout} />
          ) : (
            <Traits data={traits} options={options} onPick={setPicking} />
          )}
        </Section>
      </Stack.Item>
    </Stack>
  );
};
