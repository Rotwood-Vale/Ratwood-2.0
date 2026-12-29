import { type ReactNode, useState } from 'react';
import { useBackend } from 'tgui/backend';
import { Box, Button, Section, Stack } from 'tgui-core/components';

import { GameIcon } from '../common/GameIcon';
import type { PreferenceGroup, PreferenceValues } from '../common/preferences';
import { FlavorTextPage } from './FlavorTextPage';
import { type PickerOption, PickerPanel } from './PickerPanel';
import { Statline } from './Statline';
import { useJsonAsset } from './useJsonAsset';

type FormProps = {
  groups: PreferenceGroup[];
  values: PreferenceValues;
  /** Told whether a typed text still has to reach the server. */
  onSending: (sending: boolean) => void;
  /** Opens the page of another form. */
  onSwitch: (form: string) => void;
};

const GNOLL_ICON = 'icons/roguetown/mob/monster/gnoll.dmi';

/** The one statpack gnolls can't have, as it is for a second virtue. */
const VIRTUOUS = '/datum/statpack/wildcard/virtuous';

/** The page of one form below the switch between them. */
const FormLayout = (props: {
  selected: string;
  onSwitch: (form: string) => void;
  /** Whether the values of the form have arrived, as they are only sent while it is shown. */
  ready: boolean;
  children: ReactNode;
}) => {
  const { selected, onSwitch, ready, children } = props;
  return (
    <Stack fill vertical>
      <Stack.Item className="PreferencesWindow__actions">
        {[
          ['Gnoll', 'paw'],
          ['Familiar', 'cat'],
        ].map(([form, icon]) => (
          <Button
            key={form}
            icon={icon}
            selected={form === selected}
            onClick={() => onSwitch(form)}
          >
            {form}
          </Button>
        ))}
      </Stack.Item>
      <Stack.Item grow minHeight={0}>
        {ready && children}
      </Stack.Item>
    </Stack>
  );
};

/** A choice with a picture and a description, and the button to change it. */
const ChoiceCard = (props: {
  title: string;
  picture: ReactNode;
  option: PickerOption | undefined;
  onPick: () => void;
  children?: ReactNode;
}) => {
  const { title, picture, option, onPick, children } = props;
  return (
    <Stack align="center" mb={1}>
      <Stack.Item width={7} textAlign="center">
        {picture}
      </Stack.Item>
      <Stack.Item grow basis={0}>
        <Section
          title={title}
          buttons={
            <Button icon="pen" onClick={onPick}>
              Change
            </Button>
          }
        >
          {option?.desc ? (
            <Box
              className="PreferencesWindow__pickerDesc"
              dangerouslySetInnerHTML={{ __html: option.desc }}
            />
          ) : (
            <Box color="label">Not chosen yet.</Box>
          )}
          {option?.stats && <Statline stats={option.stats} />}
        </Section>
        {children}
      </Stack.Item>
    </Stack>
  );
};

/** Everything about the player's gnoll. */
export const GnollPage = (props: FormProps & { statpack: string }) => {
  const { statpack, onSwitch, ...form } = props;
  const { act } = useBackend();
  const [picking, setPicking] = useState(false);
  const options = useJsonAsset<{ statpacks: PickerOption[] }>(
    'trait_options.json',
  );
  const statpacks =
    options?.statpacks.filter((entry) => entry.value !== VIRTUOUS) ?? [];

  if (picking) {
    return (
      <PickerPanel
        title="Choose your gnoll's statpack"
        options={statpacks}
        value={statpack}
        onChoose={(value) => {
          act('choose_gnoll_statpack', { statpack: value });
          setPicking(false);
        }}
        onClose={() => setPicking(false)}
      />
    );
  }
  return (
    <FormLayout
      selected="Gnoll"
      onSwitch={onSwitch}
      ready={'gnoll_name' in form.values}
    >
      <FlavorTextPage
        {...form}
        form="gnoll"
        top={{
          Gnoll: (
            <ChoiceCard
              title="Statpack"
              picture={
                <GameIcon
                  icon={GNOLL_ICON}
                  icon_state={String(form.values.gnoll_pelt_type)}
                  width={6}
                  height={6}
                />
              }
              option={statpacks.find((entry) => entry.value === statpack)}
              onPick={() => setPicking(true)}
            >
              <Box className="PreferencesWindow__actions">
                <Button
                  icon="images"
                  onClick={() => act('open_gallery', { form: 'gnoll' })}
                >
                  Gallery
                </Button>
                <Button
                  icon="eye"
                  onClick={() => act('preview_examine', { form: 'gnoll' })}
                >
                  Preview Examine
                </Button>
              </Box>
            </ChoiceCard>
          ),
        }}
      />
    </FormLayout>
  );
};

/** Everything about the player's familiar. */
export const FamiliarPage = (props: FormProps & { type: string | null }) => {
  const { type, onSwitch, ...form } = props;
  const { act } = useBackend();
  const [picking, setPicking] = useState(false);
  const types = useJsonAsset<PickerOption[]>('familiar_options.json') ?? [];
  const chosen = types.find((entry) => entry.value === type);

  if (picking) {
    return (
      <PickerPanel
        title="Choose your kind of familiar"
        options={types}
        value={type}
        onChoose={(value) => {
          act('choose_familiar_type', { type: value });
          setPicking(false);
        }}
        onClose={() => setPicking(false)}
      />
    );
  }
  return (
    <FormLayout
      selected="Familiar"
      onSwitch={onSwitch}
      ready={'familiar_name' in form.values}
    >
      <FlavorTextPage
        {...form}
        top={{
          Familiar: (
            <ChoiceCard
              title="Kind"
              picture={
                chosen?.image && (
                  <GameIcon {...chosen.image} width={5} height={5} />
                )
              }
              option={chosen}
              onPick={() => setPicking(true)}
            />
          ),
        }}
      />
    </FormLayout>
  );
};
