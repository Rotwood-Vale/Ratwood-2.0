import { type ReactNode, useEffect, useRef, useState } from 'react';
import { useBackend } from 'tgui/backend';
import {
  Box,
  Button,
  Icon,
  Section,
  Stack,
  Table,
  Tabs,
  Tooltip,
} from 'tgui-core/components';
import type { BooleanLike } from 'tgui-core/react';

import {
  type PreferenceEntry,
  PreferenceRow,
  SetPreferenceContext,
} from '../common/preferences';
import type { SearchTopic } from './CharacterSearch';
import { AccessoryTile, type MarkingPicture, MarkingTile } from './FeatureTile';
import {
  type HairDetails,
  HairEditor,
  HairTile,
  TILE_COLORS,
  Tint,
  useFeatureGuide,
} from './HairPages';
import { LoadingNote } from './LoadingNote';
import { type PickerOption, PickerPanel } from './PickerPanel';
import { useJsonAsset } from './useJsonAsset';

type Option = { value: string | number; name: string };

/** From feature_control() in features.dm. A preference with its value, a style picked from the options file, or hair details. */
export type Control = {
  key: string;
  name: string;
  desc?: string;
  kind: PreferenceEntry['kind'] | 'style' | 'details';
  value: string | number | HairDetails | null;
  /** The name of the chosen style. */
  value_name?: string;
  options?: Option[];
  default?: string;
  /** For hair details, see HairEditor. */
  shades?: Record<string, string>;
  shade_groups?: Record<string, number>;
};

type Feature = {
  type: string;
  name: string;
  enabled: BooleanLike;
  can_disable: BooleanLike;
  /** Its type, which the styles in the options file are listed under. */
  choice: string;
  /** Empty while the feature is off. */
  controls: Control[];
};

type Marking = { name: string; color: string; default: string };

export type FeatureData = {
  features: Feature[];
  /** By body part, in the order they are drawn. */
  markings: Record<string, Marking[]>;
};

export type DescriptionData = {
  descriptors: Control[];
  brands: Control[];
  preview: DescriptorPreview;
};

/** What others get to see and hear of the character. The lines are HTML. */
type DescriptorPreview = {
  hidden_name: string;
  voice_name: string;
  voice_color: string;
  hidden_lines: string[];
  shown_lines: string[];
};

export type MarkingZone = {
  zone: string;
  name: string;
  /** The markings this species may have there. */
  options: string[];
};

/** Both by type. */
type FeatureOptions = {
  /** Hairstyles come with their image, and ears, tails and the like with a picture. */
  styles: Record<string, PickerOption[]>;
  descriptors: Record<string, Option[]>;
  /** By name. */
  markings: Record<string, MarkingPicture>;
  /** The names of the markings in each preset. */
  marking_sets: Record<string, string[]>;
};

/** What a preference has and a control leaves out. */
const CONTROL_DEFAULTS = {
  desc: null,
  override_key: null,
  override_note: null,
  inverted: false,
  default: null,
  random_action: null,
};

export const ControlRow = (props: { control: Control }) => {
  const { control } = props;
  return (
    <PreferenceRow
      entry={{ ...CONTROL_DEFAULTS, ...control } as PreferenceEntry}
      values={{ [control.key]: control.value as string | number }}
    />
  );
};

export const StripedRow = (props: { children: ReactNode }) => (
  <Table.Row className="candystripe">
    <Table.Cell>{props.children}</Table.Cell>
  </Table.Row>
);

const StyleRow = (props: {
  control: Control;
  options: PickerOption[];
  onChoose: (value: string) => void;
  onPick: () => void;
}) => {
  const { control, options, onChoose, onPick } = props;
  const index = options.findIndex((option) => option.value === control.value);
  const step = (change: number) =>
    onChoose(options[(index + change + options.length) % options.length].value);
  return (
    <Stack align="center">
      <Stack.Item grow>{control.name}</Stack.Item>
      <Stack.Item my={0.25}>
        <Button
          icon="chevron-left"
          tooltip="Previous"
          disabled={!options.length}
          onClick={() => step(-1)}
        />
      </Stack.Item>
      <Stack.Item>
        <Button width="14rem" onClick={onPick}>
          <Box
            textAlign="center"
            style={{ overflow: 'hidden', textOverflow: 'ellipsis' }}
          >
            {control.value_name}
          </Box>
        </Button>
      </Stack.Item>
      <Stack.Item>
        <Button
          icon="chevron-right"
          tooltip="Next"
          disabled={!options.length}
          onClick={() => step(1)}
        />
      </Stack.Item>
    </Stack>
  );
};

const Features = (props: {
  features: Feature[];
  styles: FeatureOptions['styles'] | undefined;
  onPickStyle: (feature: string) => void;
  onEditDetails: (feature: string) => void;
}) => {
  const { features, styles, onPickStyle, onEditDetails } = props;
  const { act } = useBackend();
  return (
    <>
      {features.map((feature) => {
        const { type, name, enabled, can_disable, choice, controls } = feature;
        const change = (key: string, value?: unknown) =>
          act('change_feature', { feature: type, key, value });
        return (
          <Section
            key={type}
            id={type}
            title={name}
            buttons={
              !!can_disable && (
                <Button
                  width={5}
                  textAlign="center"
                  icon={enabled ? 'check' : 'times'}
                  selected={!!enabled}
                  onClick={() => change('enabled', enabled ? 0 : 1)}
                >
                  {enabled ? 'On' : 'Off'}
                </Button>
              )
            }
          >
            {controls.length > 0 && (
              <SetPreferenceContext.Provider value={change}>
                <Table>
                  {controls.map((control) => (
                    <StripedRow key={control.key}>
                      {control.kind === 'style' ? (
                        <StyleRow
                          control={control}
                          options={styles?.[choice] ?? []}
                          onChoose={(value) => change(control.key, value)}
                          onPick={() => onPickStyle(type)}
                        />
                      ) : control.kind === 'details' ? (
                        <Stack align="center">
                          <Stack.Item grow>{control.name}</Stack.Item>
                          <Stack.Item my={0.25}>
                            <Button
                              icon="paintbrush"
                              tooltip="Paint or cut single pixels of the hairstyle."
                              tooltipPosition="bottom-end"
                              onClick={() => onEditDetails(type)}
                            >
                              {control.value ? 'Edit' : 'Add'}
                            </Button>
                          </Stack.Item>
                        </Stack>
                      ) : (
                        <ControlRow control={control} />
                      )}
                    </StripedRow>
                  ))}
                </Table>
              </SetPreferenceContext.Provider>
            )}
          </Section>
        );
      })}
    </>
  );
};

/** The body part a marking is picked for, and the marking it replaces. */
type MarkingPick = { zone: MarkingZone; replaced?: string };

const Markings = (props: {
  markings: FeatureData['markings'];
  zones: MarkingZone[];
  maxMarkings: number;
  hasSets: boolean;
  onPick: (pick: MarkingPick) => void;
  onPickSet: () => void;
}) => {
  const { markings, zones, maxMarkings, hasSets, onPick, onPickSet } = props;
  const { act } = useBackend();
  return (
    <>
      <Box mb={1}>
        {hasSets && (
          <Button icon="swatchbook" onClick={onPickSet}>
            Use Preset
          </Button>
        )}
        <Button.Confirm
          icon="undo"
          confirmContent="Reset every color?"
          onClick={() => act('reset_marking_colors')}
        >
          Reset Colors
        </Button.Confirm>
      </Box>
      {zones.map((zone) => {
        const present = markings[zone.zone] ?? [];
        return (
          <Section
            key={zone.zone}
            id={zone.zone}
            title={zone.name}
            buttons={
              <Button
                icon="plus"
                disabled={
                  present.length >= maxMarkings ||
                  present.length >= zone.options.length
                }
                onClick={() => onPick({ zone })}
              >
                Add
              </Button>
            }
          >
            {present.map((marking, index) => {
              const { name } = marking;
              const change = (task: string, value?: unknown) =>
                act('change_marking', { zone: zone.zone, task, name, value });
              return (
                <Stack key={name} align="center" mb={0.5}>
                  <Stack.Item grow>
                    <SetPreferenceContext.Provider value={change}>
                      <ControlRow
                        control={{
                          key: 'color',
                          name,
                          kind: 'color',
                          value: marking.color,
                          default: marking.default,
                        }}
                      />
                    </SetPreferenceContext.Provider>
                  </Stack.Item>
                  <Stack.Item>
                    <Button
                      icon="pen"
                      tooltip="Change"
                      onClick={() => onPick({ zone, replaced: name })}
                    />
                    <Button
                      icon="arrow-up"
                      tooltip="Move up"
                      disabled={!index}
                      onClick={() => change('move_up')}
                    />
                    <Button
                      icon="arrow-down"
                      tooltip="Move down"
                      disabled={index === present.length - 1}
                      onClick={() => change('move_down')}
                    />
                    <Button
                      icon="trash"
                      tooltip="Remove"
                      tooltipPosition="bottom-end"
                      onClick={() => change('remove')}
                    />
                  </Stack.Item>
                </Stack>
              );
            })}
          </Section>
        );
      })}
    </>
  );
};

/** One situation others meet the character in. */
const Situation = (props: { label: string; children: ReactNode }) => (
  <Stack mb={0.5}>
    <Stack.Item width={7} color="label">
      {props.label}
    </Stack.Item>
    <Stack.Item grow basis={0}>
      {props.children}
    </Stack.Item>
  </Stack>
);

/** What others see and hear of the character, with the face hidden or shown. */
const SeenByOthers = (props: { preview: DescriptorPreview; name: string }) => {
  const { preview, name } = props;
  const [hidden, setHidden] = useState(true);
  const seenName = hidden ? preview.hidden_name : name;
  const speech = (speaker: string) => (
    <>
      <Box as="b" style={{ color: preview.voice_color }}>
        {speaker}
      </Box>{' '}
      says, &quot;Well met.&quot;
    </>
  );
  return (
    <Section
      title="Seen by Others"
      buttons={
        <>
          <Button selected={hidden} onClick={() => setHidden(true)}>
            Face hidden
          </Button>
          <Button selected={!hidden} onClick={() => setHidden(false)}>
            Face shown
          </Button>
        </>
      }
    >
      <Situation label="Examined">
        <b>{seenName}</b>
        <Box className="PreferencesWindow__pickerDesc">
          {(hidden ? preview.hidden_lines : preview.shown_lines).map((line) => (
            <Box key={line} dangerouslySetInnerHTML={{ __html: line }} />
          ))}
        </Box>
      </Situation>
      <Situation label="Emoting">
        <b>{seenName}</b> waves.
      </Situation>
      <Situation label="Speaking">
        {speech(hidden ? preview.voice_name : name)}
        <Tooltip content="You can change the color of the name in the Voice category.">
          <Icon name="circle-info" color="label" ml={1} />
        </Tooltip>
      </Situation>
      <Situation label="Out of sight">{speech(preview.voice_name)}</Situation>
    </Section>
  );
};

/** How the character is described to others, and its brands. */
export const DescriptionPage = (props: {
  /** Null until the server has sent it. */
  data: DescriptionData | null;
  /** The character's own name. */
  name: string;
}) => {
  const { data, name } = props;
  const { act } = useBackend();
  const options = useJsonAsset<FeatureOptions>(
    'feature_options.json',
  )?.descriptors;
  if (!data) {
    return <LoadingNote>The description is loading.</LoadingNote>;
  }
  const { descriptors, brands, preview } = data;
  return (
    <>
      <SeenByOthers preview={preview} name={name} />
      <Section title="Descriptors">
        <Box mb={1}>
          Descriptors can vary based on gender. Some do not appear if you do not
          match a requirement.
        </Box>
        {options && (
          <SetPreferenceContext.Provider
            value={(key, value) => act('change_descriptor', { key, value })}
          >
            <Table>
              {descriptors.map((control) => (
                <StripedRow key={control.key}>
                  <ControlRow
                    control={{ options: options[control.key], ...control }}
                  />
                </StripedRow>
              ))}
            </Table>
          </SetPreferenceContext.Provider>
        )}
      </Section>
      <Section title="Branding">
        <Box mb={1}>
          Brands set here are already healed when you spawn. They can be burned
          away in the round like any other brand, and return next time.
        </Box>
        <SetPreferenceContext.Provider
          value={(key, value) => act('change_brand', { key, value })}
        >
          <Table>
            {brands.map((control) => (
              <StripedRow key={control.key}>
                <ControlRow control={control} />
              </StripedRow>
            ))}
          </Table>
        </SetPreferenceContext.Provider>
      </Section>
    </>
  );
};

/** South and north, as BYOND numbers them. */
const FRONT = 2;
const BACK = 1;

/** Markings are drawn in red, as their own color is often that of the skin. */
const MARKING_COLOR = '#d03030';

const findValue = (feature: Feature, key: string) =>
  feature.controls.find((control) => control.key === key)?.value as
    | string
    | undefined;

const MARKING_NOTE = (
  <Box>Shown in red. Their colors can be changed afterwards.</Box>
);

const PARTS = ['Features', 'Markings'] as const;

const toOption = (name: string): PickerOption => ({ value: name, name });

/** The looks a species leaves to the player: features and markings. */
export const FeaturesPage = (props: {
  /** Null until the server has sent it. */
  data: FeatureData | null;
  zones: MarkingZone[];
  /** Names of the marking presets. */
  sets: string[];
  maxMarkings: number;
  /** What to scroll to once the page is there. */
  target?: SearchTopic | null;
}) => {
  const { data, zones, sets, maxMarkings, target } = props;
  const { act } = useBackend();
  const options = useJsonAsset<FeatureOptions>('feature_options.json');
  const [part, setPart] = useState<(typeof PARTS)[number]>(
    target?.zone ? 'Markings' : 'Features',
  );
  const [styledType, setStyledType] = useState<string | null>(null);
  const [detailedType, setDetailedType] = useState<string | null>(null);
  const [markingPick, setMarkingPick] = useState<MarkingPick | null>(null);
  const [pickingSet, setPickingSet] = useState(false);
  const returnTo = useRef<string | undefined>(target?.feature ?? target?.zone);
  const pickingFor = styledType ?? detailedType ?? markingPick?.zone.zone;

  /** Closing a list scrolls back to the heading it was opened from. */
  useEffect(() => {
    if (!pickingFor && returnTo.current) {
      document
        .getElementById(returnTo.current)
        ?.scrollIntoView({ block: 'center' });
    }
    if (data) {
      returnTo.current = pickingFor;
    }
  }, [pickingFor, !data]);

  const styled = data?.features.find((feature) => feature.type === styledType);
  const style = styled?.controls.find((control) => control.kind === 'style');
  const styles = (styled && options?.styles[styled.choice]) || [];
  const isHair = styles.some((option) => option.image);
  const area = styles.find((option) => option.picture)?.picture?.area;
  const dir = area && area !== 'head' ? BACK : FRONT;
  const guide = useFeatureGuide(
    markingPick || pickingSet ? 'markings' : isHair || area ? styledType : null,
    dir,
  );

  const markingTile = (names: string[], zone?: string) => (
    <MarkingTile
      pictures={guide ? names.map((name) => options?.markings[name]) : []}
      zone={zone}
      bare={guide?.bare}
      gender={guide?.gender ?? 'm'}
      dir={FRONT}
    />
  );

  if (!data) {
    return <LoadingNote>The features are loading.</LoadingNote>;
  }

  if (styled && style) {
    return (
      <>
        {isHair && (
          <Tint color={findValue(styled, 'hair_color') ?? '#ffffff'} />
        )}
        {area &&
          Array.from({ length: TILE_COLORS }, (_, index) => (
            <Tint
              key={index}
              index={index + 1}
              color={
                findValue(styled, `accessory_color_${index + 1}`) ??
                findValue(styled, 'accessory_color_1') ??
                '#ffffff'
              }
            />
          ))}
        <PickerPanel
          instant
          title={styled.name}
          options={styles}
          tile={
            isHair
              ? (option) => <HairTile image={option.image} bare={guide?.bare} />
              : area
                ? (option) => (
                    <AccessoryTile
                      picture={option.picture}
                      bare={guide?.bare}
                      dir={dir}
                    />
                  )
                : undefined
          }
          value={String(style.value)}
          onChoose={(value) =>
            act('change_feature', {
              feature: styled.type,
              key: style.key,
              value,
            })
          }
          onClose={() => setStyledType(null)}
        />
      </>
    );
  }

  const detailed = data.features.find(
    (feature) => feature.type === detailedType,
  );
  const details = detailed?.controls.find(
    (control) => control.kind === 'details',
  );
  if (detailed && details) {
    return (
      <HairEditor
        feature={detailed.type}
        style={findValue(detailed, 'accessory_type') ?? ''}
        details={details.value as HairDetails | null}
        shades={details.shades ?? {}}
        shadeGroups={details.shade_groups ?? {}}
        onPaint={(value) =>
          act('change_feature', {
            feature: detailed.type,
            key: details.key,
            value,
          })
        }
        onClose={() => setDetailedType(null)}
      />
    );
  }

  if (markingPick) {
    const { zone, replaced } = markingPick;
    const present = data.markings[zone.zone] ?? [];
    return (
      <>
        <Tint color={MARKING_COLOR} />
        <PickerPanel
          instant
          title={`${zone.name} marking`}
          status={MARKING_NOTE}
          tile={(option) => markingTile([option.value], zone.zone)}
          options={zone.options
            .filter((name) => !present.some((marking) => marking.name === name))
            .map(toOption)}
          value={null}
          onChoose={(value) => {
            act('change_marking', {
              zone: zone.zone,
              task: replaced ? 'replace' : 'add',
              name: replaced,
              value,
            });
            setMarkingPick(null);
          }}
          onClose={() => setMarkingPick(null)}
        />
      </>
    );
  }

  if (pickingSet) {
    return (
      <>
        <Tint color={MARKING_COLOR} />
        <PickerPanel
          title="Marking presets"
          status={MARKING_NOTE}
          tile={(option) =>
            markingTile(options?.marking_sets[option.value] ?? [])
          }
          options={sets.map(toOption)}
          value={null}
          warning="Replaces every marking this character has."
          onChoose={(name) => {
            act('use_marking_set', { name });
            setPickingSet(false);
          }}
          onClose={() => setPickingSet(false)}
        />
      </>
    );
  }

  return (
    <Stack fill vertical>
      <Stack.Item>
        <Tabs fluid textAlign="center">
          {PARTS.map((name) => (
            <Tabs.Tab
              key={name}
              selected={name === part}
              onClick={() => setPart(name)}
            >
              {name}
            </Tabs.Tab>
          ))}
        </Tabs>
      </Stack.Item>
      <Stack.Item grow minHeight={0}>
        <Section key={part} fill scrollable>
          {part === 'Features' && (
            <Features
              features={data.features}
              styles={options?.styles}
              onPickStyle={setStyledType}
              onEditDetails={setDetailedType}
            />
          )}
          {part === 'Markings' && (
            <Markings
              markings={data.markings}
              zones={zones}
              maxMarkings={maxMarkings}
              hasSets={sets.length > 0}
              onPick={setMarkingPick}
              onPickSet={() => setPickingSet(true)}
            />
          )}
        </Section>
      </Stack.Item>
    </Stack>
  );
};
