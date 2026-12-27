import { useState } from 'react';
import { resolveAsset } from 'tgui/assets';
import { useBackend } from 'tgui/backend';
import { Box, Button, DmIcon, Section, Stack } from 'tgui-core/components';
import { classes } from 'tgui-core/react';

import {
  type PreferenceCategory,
  PreferenceCategoryPanel,
  type PreferenceValues,
} from '../common/preferences';
import type { PickerOption } from './PickerPanel';

/** Size of the picture the pins were placed on. */
const MAP_WIDTH = 550;
const MAP_HEIGHT = 400;

/** The keys the game stores them under, which are also their labels. */
export const CULINARY_SLOTS = [
  'Favourite Food',
  'Favourite Drink',
  'Hated Food',
  'Hated Drink',
] as const;

export type CulinarySlot = (typeof CULINARY_SLOTS)[number];

export type Origin = {
  value: string;
  name: string;
  desc: string;
  short_desc: string;
  map_x: number;
  map_y: number;
  language: string | null;
  /** The descriptions are HTML written by the game. */
  traits: { name: string; desc: string | null }[];
};

const OriginTraits = (props: { origin: Origin }) => (
  <>
    {props.origin.traits.map((trait) => (
      <Box key={trait.name} mt={1}>
        <Box color="label">{trait.name}</Box>
        <Box dangerouslySetInnerHTML={{ __html: trait.desc ?? '' }} />
      </Box>
    ))}
  </>
);

/** Where the character comes from, what they speak and whom they worship. */
export const OriginPanel = (props: {
  category: PreferenceCategory;
  values: PreferenceValues;
  origin: Origin | undefined;
  patron: PickerOption | undefined;
  culinary: Record<CulinarySlot, string | null>;
  findCulinary: (
    slot: CulinarySlot,
    value: string | null,
  ) => PickerOption | undefined;
  onPickOrigin: () => void;
  onPickPatron: () => void;
  onPickCulinary: (slot: CulinarySlot) => void;
}) => {
  const {
    category,
    values,
    origin,
    patron,
    culinary,
    findCulinary,
    onPickOrigin,
    onPickPatron,
    onPickCulinary,
  } = props;
  const { act } = useBackend();
  return (
    <>
      <Section
        title="Origin"
        buttons={
          <Button icon="pen" onClick={onPickOrigin}>
            Change
          </Button>
        }
      >
        <Box className="PreferencesWindow__pickerDesc">
          {origin ? (
            <div>
              <b>{origin.name}</b>
              <Box>{origin.short_desc}</Box>
              <OriginTraits origin={origin} />
            </div>
          ) : (
            'Not chosen. You count as Ferentian, but without the traits, until you pick a homeland.'
          )}
        </Box>
      </Section>
      {origin?.language ? (
        <Section title="Language">
          You speak {origin.language}, the language of your homeland.
        </Section>
      ) : (
        <PreferenceCategoryPanel category={category} values={values} />
      )}
      <Section
        title="Patron"
        buttons={
          <Button icon="pen" onClick={onPickPatron}>
            Change
          </Button>
        }
      >
        {patron ? (
          <>
            <Box color="label">{patron.group}</Box>
            <Box
              className="PreferencesWindow__pickerDesc"
              dangerouslySetInnerHTML={{
                __html: `<div>${patron.desc ?? ''}</div>`,
              }}
            />
          </>
        ) : (
          'Your patron is not one you can pick here.'
        )}
      </Section>
      <Section title="Food and Drink">
        {CULINARY_SLOTS.map((slot) => {
          const option = findCulinary(slot, culinary[slot]);
          return (
            <Stack key={slot} align="center" mb={0.5}>
              <Stack.Item grow shrink={0}>
                {slot}
              </Stack.Item>
              <Stack.Item>
                <Button maxWidth="18rem" onClick={() => onPickCulinary(slot)}>
                  <Box style={{ overflow: 'hidden', textOverflow: 'ellipsis' }}>
                    {option?.image && (
                      <DmIcon
                        {...option.image}
                        width={1.5}
                        height={1.5}
                        mr={0.5}
                        verticalAlign="middle"
                      />
                    )}
                    {option?.name ??
                      (culinary[slot] ? 'Not on the menu' : 'None')}
                  </Box>
                </Button>
              </Stack.Item>
            </Stack>
          );
        })}
      </Section>
      <Section
        title="Relationships"
        buttons={
          <Button
            icon="up-right-from-square"
            onClick={() => act('show_relationships')}
          >
            Open
          </Button>
        }
      >
        Look for family, friends and lovers among the other characters.
      </Section>
    </>
  );
};

/** The world map with a pin per origin. Hovering a pin describes it, clicking selects it. */
export const OriginMap = (props: {
  origins: Origin[];
  /** The origin in use now. */
  value: string | null;
  onChoose: (value: string) => void;
  onClose: () => void;
}) => {
  const { origins, value, onChoose, onClose } = props;
  const [selected, setSelected] = useState(value);
  const [hovered, setHovered] = useState<string | null>(null);
  const shown = origins.find((entry) => entry.value === (hovered ?? selected));
  const chosen = origins.find((entry) => entry.value === selected);

  return (
    <Section
      fill
      title="Choose your homeland"
      buttons={
        <Button icon="arrow-left" onClick={onClose}>
          Back
        </Button>
      }
    >
      <Stack fill>
        <Stack.Item className="PreferencesWindow__mapSide">
          <div className="PreferencesWindow__map">
            <img src={resolveAsset('rwmap1.png')} alt="" />
            {origins.map((entry) => (
              <button
                key={entry.value}
                type="button"
                aria-label={entry.name}
                aria-pressed={entry.value === selected}
                className={classes([
                  'PreferencesWindow__pin',
                  entry.value === selected &&
                    'PreferencesWindow__pin--selected',
                ])}
                style={{
                  left: `${(entry.map_x / MAP_WIDTH) * 100}%`,
                  top: `${(entry.map_y / MAP_HEIGHT) * 100}%`,
                }}
                onClick={() => setSelected(entry.value)}
                onFocus={() => setHovered(entry.value)}
                onBlur={() => setHovered(null)}
                onMouseEnter={() => setHovered(entry.value)}
                onMouseLeave={() => setHovered(null)}
              />
            ))}
          </div>
        </Stack.Item>
        <Stack.Item grow basis={0} ml={1.5}>
          <Stack fill vertical>
            <Stack.Item
              grow
              basis={0}
              minHeight={0}
              className="PreferencesWindow__pickerScroll PreferencesWindow__pickerDesc"
            >
              {shown ? (
                <div>
                  <b>{shown.name}</b>
                  <Box>{shown.desc}</Box>
                  <Box mt={1}>
                    <Box as="span" color="label">
                      Language:
                    </Box>{' '}
                    {shown.language ?? 'Your choice'}
                  </Box>
                  <OriginTraits origin={shown} />
                </div>
              ) : (
                <Box color="label">Pick a place on the map.</Box>
              )}
            </Stack.Item>
            {chosen && selected !== value && (
              <Stack.Item>
                <Button
                  fluid
                  textAlign="center"
                  icon="check"
                  onClick={() => onChoose(chosen.value)}
                >
                  Choose {chosen.name}
                </Button>
              </Stack.Item>
            )}
          </Stack>
        </Stack.Item>
      </Stack>
    </Section>
  );
};
