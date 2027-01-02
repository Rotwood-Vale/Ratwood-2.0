import { useEffect } from 'react';
import { useBackend } from 'tgui/backend';
import { Button, ByondUi, Section, Stack } from 'tgui-core/components';

import { HeadshotFrame } from '../common/HeadshotFrame';

export type Headshot = { src: string; zoom: number; x: number; y: number };

export type Outfit = { value: string; name: string };

/** The character from all four sides, above its headshot. BYOND draws it on top of the page, so nothing may open over it. */
export const CharacterView = (props: {
  /** Null without one. */
  headshot: Headshot | null;
  /** What its top class wears, to try on. */
  outfits: Outfit[];
  /** Value of the worn one, or null for its own look. */
  outfit: string | null;
  /** Name of what is behind it. */
  background: string;
}) => {
  const { headshot, outfits, outfit, background } = props;
  const { act } = useBackend();
  const hasHeadshot = !!headshot;
  const hasOutfits = !!outfits.length;
  const looks = [null, ...outfits.map((entry) => entry.value)];
  const wearNext = (step: number) => {
    const next = looks.indexOf(outfit) + step + looks.length;
    act('choose_preview_outfit', { outfit: looks[next % looks.length] });
  };

  useEffect(() => {
    act('show_character');
  }, []);

  /** ByondUi only follows the size of the window, and a headshot or outfit takes some of its height. */
  useEffect(() => {
    window.dispatchEvent(new Event('resize'));
  }, [hasHeadshot, hasOutfits]);

  return (
    <Section fill>
      <Stack fill vertical>
        <Stack.Item grow minHeight={0}>
          <ByondUi
            height="100%"
            params={{
              id: 'preferences_character_map',
              type: 'map',
              'background-color': '#000000',
              'zoom-mode': 'distort',
            }}
          />
        </Stack.Item>
        <Stack.Item>
          {hasOutfits && (
            <Button
              fluid
              mb={0.5}
              icon="shirt"
              onClick={() => wearNext(1)}
              onContextMenu={(event) => {
                event.preventDefault();
                wearNext(-1);
              }}
            >
              {outfits.find((entry) => entry.value === outfit)?.name ??
                'Own look'}
            </Button>
          )}
          <Stack align="center">
            <Stack.Item color="label">Background</Stack.Item>
            <Stack.Item grow basis={0}>
              <Button
                fluid
                ellipsis
                textAlign="center"
                tooltip="Changes what is behind your character here. Right-click to go back."
                tooltipPosition="bottom"
                onClick={() => act('cycle_background')}
                onContextMenu={(event) => {
                  event.preventDefault();
                  act('cycle_background', { back: true });
                }}
              >
                {background}
              </Button>
            </Stack.Item>
          </Stack>
        </Stack.Item>
        <Stack.Divider />
        <Stack.Item>
          <Stack align="center">
            {headshot && (
              <Stack.Item>
                <Button
                  className="PreferencesWindow__headshot"
                  onClick={() => act('open_gallery')}
                >
                  <HeadshotFrame {...headshot} />
                </Button>
              </Stack.Item>
            )}
            <Stack.Item grow basis={0}>
              <Button
                fluid
                icon={headshot ? 'images' : 'image'}
                onClick={() => act('open_gallery')}
              >
                {headshot ? 'Gallery' : 'Add a Headshot'}
              </Button>
              <Button
                fluid
                mt={0.5}
                icon="eye"
                onClick={() => act('preview_examine')}
              >
                {headshot ? 'Examine' : 'Preview Examine'}
              </Button>
            </Stack.Item>
          </Stack>
        </Stack.Item>
      </Stack>
    </Section>
  );
};
