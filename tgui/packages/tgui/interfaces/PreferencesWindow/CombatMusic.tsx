import { useEffect } from 'react';
import { useBackend } from 'tgui/backend';
import { Box, Button, Section } from 'tgui-core/components';

import { type PickerOption, PickerPanel } from './PickerPanel';
import { useJsonAsset } from './useJsonAsset';

type Track = PickerOption & {
  /** False for the default, which leaves the music to the game. */
  has_music: boolean;
};

const useTracks = () => useJsonAsset<Track[]>('combat_music_options.json');

const ListenButton = (props: {
  track: Track;
  /** Name of the track playing now. */
  playing: string | null;
  label?: boolean;
}) => {
  const { track, playing, label } = props;
  const { act } = useBackend();
  const isPlaying = track.name === playing;
  return (
    <Button
      icon={isPlaying ? 'stop' : 'play'}
      color={label ? undefined : 'transparent'}
      selected={isPlaying}
      aria-label={isPlaying ? 'Stop' : 'Listen'}
      onClick={() =>
        act('preview_combat_music', { track: isPlaying ? '' : track.value })
      }
    >
      {label && (isPlaying ? 'Stop' : 'Listen')}
    </Button>
  );
};

/** The track that plays in combat. */
export const CombatMusicSection = (props: {
  value: string;
  playing: string | null;
  onPick: () => void;
}) => {
  const { value, playing, onPick } = props;
  const track = useTracks()?.find((entry) => entry.value === value);
  return (
    <Section
      title="Combat Music"
      buttons={
        <>
          {track?.has_music && (
            <ListenButton track={track} playing={playing} label />
          )}
          <Button ml={1} icon="pen" onClick={onPick}>
            Change
          </Button>
        </>
      }
    >
      <Box
        className="PreferencesWindow__pickerDesc"
        dangerouslySetInnerHTML={{
          __html: `<div>${track?.desc ?? ''}</div>`,
        }}
      />
      <Box color="label" fontSize="0.85em" mt={1}>
        Any track but Default replaces the music set by your class, villain role
        and events. The Combat Mode Music verb changes it for one round.
      </Box>
    </Section>
  );
};

/** The list of tracks, each with a button to listen to it. */
export const CombatMusicPicker = (props: {
  value: string;
  playing: string | null;
  onClose: () => void;
}) => {
  const { value, playing, onClose } = props;
  const { act } = useBackend();
  const tracks = useTracks() ?? [];
  const byValue = Object.fromEntries(
    tracks.map((track) => [track.value, track]),
  );

  useEffect(() => () => act('preview_combat_music', { track: '' }), []);

  return (
    <PickerPanel
      title="Choose your combat music"
      options={tracks}
      value={value}
      optionButton={(option) =>
        byValue[option.value].has_music && (
          <ListenButton track={byValue[option.value]} playing={playing} />
        )
      }
      onChoose={(track) => act('choose_combat_music', { track })}
      onClose={onClose}
    />
  );
};
