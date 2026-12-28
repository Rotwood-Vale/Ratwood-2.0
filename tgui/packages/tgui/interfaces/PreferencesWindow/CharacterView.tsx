import { useEffect } from 'react';
import { useBackend } from 'tgui/backend';
import { Button, ByondUi, Section, Stack } from 'tgui-core/components';

import { HeadshotFrame } from '../common/HeadshotFrame';

export type Headshot = { src: string; zoom: number; x: number; y: number };

/** The character from all four sides, above its headshot. BYOND draws it on top of the page, so nothing may open over it. */
export const CharacterView = (props: {
  /** Null without one. */
  headshot: Headshot | null;
}) => {
  const { headshot } = props;
  const { act } = useBackend();
  const hasHeadshot = !!headshot;

  useEffect(() => {
    act('show_character');
  }, []);

  /** ByondUi only follows the size of the window, and a headshot takes some of its height. */
  useEffect(() => {
    window.dispatchEvent(new Event('resize'));
  }, [hasHeadshot]);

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
