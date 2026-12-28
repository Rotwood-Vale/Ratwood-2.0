import { useState } from 'react';
import {
  Box,
  Button,
  Icon,
  Input,
  Section,
  Stack,
  Tabs,
} from 'tgui-core/components';

import { useBackend } from '../backend';
import { Window } from '../layouts';
import { IncrementalList } from './common/IncrementalList';
import { ItemIcon } from './PreferencesWindow/ItemIcon';
import { LoadingNote } from './PreferencesWindow/LoadingNote';
import {
  type LoadoutData,
  type LoadoutOption,
  LoadoutPoints,
  ShortDescription,
  useTraitOptions,
} from './PreferencesWindow/TraitsPage';

export const LoadoutMenu = () => (
  <Window width={820} height={640}>
    <Window.Content>
      <LoadoutPicker />
    </Window.Content>
  </Window>
);

const LoadoutPicker = () => {
  const { act, data } = useBackend<LoadoutData>();
  const { items, points, max_items, noble, donator_items } = data;
  const options = useTraitOptions();
  const [tab, setTab] = useState<string | null>(null);
  const [search, setSearch] = useState('');

  if (!options) {
    return <LoadingNote>The items are loading.</LoadingNote>;
  }
  const offered = options.items.filter(
    (option) => !option.donator_only || donator_items.includes(option.value),
  );
  const held = new Map(items.map((item) => [item.value, item]));
  const categories = options.item_categories;
  const countHeld = (category: string) =>
    offered.filter(
      (option) => option.group === category && held.has(option.value),
    ).length;
  const query = search.trim().toLowerCase();
  const current = tab ?? categories[0];
  const shown = offered.filter((option) => {
    if (query) {
      return option.name.toLowerCase().includes(query);
    }
    return option.group === current;
  });

  const getRefusal = (option: LoadoutOption) => {
    if (option.needs_nobility && !noble) {
      return 'Needs the Nobility quirk, or a noble, courtier or yeoman class set to high.';
    }
    if (items.length >= max_items) {
      return `You can't take more than ${max_items} items.`;
    }
    if (option.cost > Math.max(points, 0)) {
      return `You have ${points} of the ${option.cost} points it costs.`;
    }
    return null;
  };

  return (
    <Stack fill vertical>
      <Stack.Item grow minHeight={0}>
        <Stack fill>
          <Stack.Item width={11} className="PreferencesWindow__rail">
            <Tabs vertical>
              {categories.map((category) => (
                <Tabs.Tab
                  key={category}
                  selected={!query && current === category}
                  rightSlot={countHeld(category) || undefined}
                  onClick={() => {
                    setSearch('');
                    setTab(category);
                  }}
                >
                  {category}
                </Tabs.Tab>
              ))}
            </Tabs>
          </Stack.Item>
          <Stack.Item grow basis={0} minWidth={0}>
            <Stack fill vertical>
              <Stack.Item>
                <Input
                  fluid
                  autoFocus
                  placeholder="Search all items"
                  value={search}
                  onChange={setSearch}
                />
              </Stack.Item>
              <Stack.Item grow minHeight={0}>
                <Section fill scrollable>
                  {!shown.length && <Box color="label">Nothing found.</Box>}
                  <div className="PreferencesWindow__tiles">
                    <IncrementalList key={`${current}|${query}`}>
                      {shown.map((option) => (
                        <ItemTile
                          key={option.value}
                          option={option}
                          held={held.get(option.value)}
                          refusal={getRefusal(option)}
                        />
                      ))}
                    </IncrementalList>
                  </div>
                </Section>
              </Stack.Item>
            </Stack>
          </Stack.Item>
        </Stack>
      </Stack.Item>
      <Stack.Item>
        <Stack align="center">
          <Stack.Item>
            <Button.Confirm
              icon="trash"
              disabled={!items.length}
              confirmContent="Remove everything?"
              onClick={() => act('clear_loadout')}
            >
              Clear All
            </Button.Confirm>
          </Stack.Item>
          <Stack.Item bold>
            Items {items.length} / {max_items}
          </Stack.Item>
          <Stack.Item bold>
            <LoadoutPoints data={data} />
          </Stack.Item>
          <Stack.Item grow color="label" textAlign="right">
            Changes are kept when you save the character.
          </Stack.Item>
        </Stack>
      </Stack.Item>
    </Stack>
  );
};

/** An item to add or remove with a click. */
const ItemTile = (props: {
  option: LoadoutOption;
  /** Set if the character has the item. */
  held?: LoadoutData['items'][number];
  /** Why it can't be added now. */
  refusal: string | null;
}) => {
  const { option, held, refusal } = props;
  const { act } = useBackend();
  const item = option.value;
  const blocked = !held && refusal;
  return (
    <Button
      selected={!!held}
      disabled={!!blocked}
      tooltip={
        <>
          <b>{option.name}</b>
          <ShortDescription option={option} />
          {blocked && <Box color="bad">{blocked}</Box>}
        </>
      }
      onClick={() =>
        held
          ? act('change_loadout_item', { item, key: 'remove' })
          : act('add_loadout_item', { item })
      }
    >
      <div className="LoadoutMenu__picture">
        <ItemIcon layers={option.layers} controls={held?.controls} size={4} />
      </div>
      <div className="PreferencesWindow__tileName">
        {option.name}
        {(option.cost > 0 || !!option.needs_nobility) && (
          <Box color="label">
            {!!option.needs_nobility && <Icon name="crown" mr={0.5} />}
            {option.cost > 0 &&
              `${option.cost} ${option.cost === 1 ? 'point' : 'points'}`}
          </Box>
        )}
      </div>
    </Button>
  );
};
