import { useBackend } from 'tgui/backend';
import { Box, Button, Stack } from 'tgui-core/components';
import type { BooleanLike } from 'tgui-core/react';

type Data = {
  theme: string;
  parchment: string;
  /** Coloured HTML. */
  player_quality: string;
  triumphs: string;
  triumph_buys: BooleanLike;
};

/** Looks and player standing, shown under every tab. BYOND draws the character view over the page, so only buttons at the left get tooltips. */
export const BottomBar = () => {
  const { act, data } = useBackend<Data>();
  const { theme, parchment, player_quality, triumphs, triumph_buys } = data;
  return (
    <Stack align="center" className="PreferencesWindow__bar">
      <Stack.Item grow>
        <Button
          color="transparent"
          icon="palette"
          tooltip="Changes the look of the windows. Right-click to go back."
          tooltipPosition="top-start"
          onClick={() => act('cycle_theme')}
          onContextMenu={(event) => {
            event.preventDefault();
            act('cycle_theme', { back: true });
          }}
        >
          Theme: {theme}
        </Button>
        <Button
          color="transparent"
          icon="scroll"
          tooltip="Changes the look of windows drawn as parchment. Right-click to go back."
          tooltipPosition="top-start"
          onClick={() => act('cycle_parchment')}
          onContextMenu={(event) => {
            event.preventDefault();
            act('cycle_parchment', { back: true });
          }}
        >
          Parchment: {parchment}
        </Button>
      </Stack.Item>
      <Stack.Item>
        <Button color="transparent" onClick={() => act('show_player_quality')}>
          PQ:{' '}
          <Box as="span" dangerouslySetInnerHTML={{ __html: player_quality }} />
        </Button>
        <Button color="transparent" onClick={() => act('show_triumphs')}>
          Triumphs: {triumphs}
        </Button>
        {!!triumph_buys && (
          <Button
            color="transparent"
            icon="store"
            onClick={() => act('buy_triumphs')}
          >
            Buy
          </Button>
        )}
      </Stack.Item>
    </Stack>
  );
};
