import { useContext, useEffect, useState } from 'react';
import { useBackend } from 'tgui/backend';
import {
  Box,
  Button,
  Input,
  KeyListener,
  Section,
  Stack,
} from 'tgui-core/components';
import type { KeyEvent } from 'tgui-core/events';
import { isEscape } from 'tgui-core/keys';

import { PreferenceDetailContext } from '../common/preferences';
import { byondKeyOf, isModifier, keyLabel, modifiersOf } from './keyNames';
import { TabLayout } from './TabLayout';

type Keybind = {
  id: string;
  name: string;
  desc: string | null;
  default_keys: string[];
};

type Data = {
  tab_static: {
    categories: { name: string; keybinds: Keybind[] }[];
    max_keys: number;
  };
  tab_data: {
    /** Keys of each keybinding by id. Unbound ones are missing. */
    keys: Record<string, string[]>;
  };
};

/** Waits for a key press and reports it, or an empty string for ESC. Any click cancels. */
const KeyCapture = (props: {
  onCapture: (key: string) => void;
  onCancel: () => void;
}) => {
  const { onCapture, onCancel } = props;
  const [prompt, setPrompt] = useState('Press a key');

  useEffect(() => {
    document.addEventListener('click', onCancel);
    return () => document.removeEventListener('click', onCancel);
  }, [onCancel]);

  const handleKeyDown = ({ event }: KeyEvent) => {
    event.preventDefault();
    if (isEscape(event.key)) {
      onCapture('');
      return;
    }
    if (isModifier(event)) {
      setPrompt(`${keyLabel(modifiersOf(event))}+...`);
      return;
    }
    const key = byondKeyOf(event);
    if (key) {
      onCapture(modifiersOf(event) + key);
    } else {
      setPrompt(`Can't use ${event.key}`);
    }
  };

  const handleKeyUp = ({ event }: KeyEvent) => {
    event.preventDefault();
    if (isModifier(event)) {
      const released = event.key === 'Control' ? 'Ctrl' : event.key;
      const held = {
        altKey: event.altKey || released === 'Alt' || released === 'AltGraph',
        ctrlKey:
          event.ctrlKey || released === 'Ctrl' || released === 'AltGraph',
        shiftKey: event.shiftKey || released === 'Shift',
        code: event.code,
        key: event.key,
      };
      onCapture(modifiersOf(held));
    }
  };

  return (
    <>
      <KeyListener onKeyDown={handleKeyDown} onKeyUp={handleKeyUp} />
      <Button
        fluid
        selected
        textAlign="center"
        className="PreferencesWindow__key"
        captureKeys={false}
      >
        {prompt}
      </Button>
    </>
  );
};

const KeybindRow = (props: {
  keybind: Keybind;
  /** Names of the keybindings on each key. */
  namesByKey: Record<string, string[]>;
  capturingSlot: number | null;
  onStartCapture: (slot: number) => void;
  onStopCapture: () => void;
}) => {
  const { keybind, namesByKey, capturingSlot, onStartCapture, onStopCapture } =
    props;
  const { act, data } = useBackend<Data>();
  const setDetail = useContext(PreferenceDetailContext);
  const { max_keys } = data.tab_static;
  const keys = data.tab_data.keys[keybind.id] ?? [];
  const isDefault =
    keys.length === keybind.default_keys.length &&
    keys.every((key) => keybind.default_keys.includes(key));
  const defaults = keybind.default_keys.map(keyLabel).join(', ') || 'Unbound';

  const setSlot = (slot: number, key: string) => {
    const next = keys.filter((old, index) => index !== slot && old !== key);
    if (key) {
      next.splice(slot, 0, key);
    }
    act('set_keys', { keybind: keybind.id, keys: next });
    onStopCapture();
  };

  return (
    <Stack
      align="center"
      className="candystripe"
      py={0.25}
      onMouseEnter={() =>
        setDetail?.({
          name: keybind.name,
          desc: `${keybind.desc || 'No description.'}\n\nDefault: ${defaults}`,
        })
      }
    >
      <Stack.Item grow basis={0} pl={0.5}>
        {keybind.name}
      </Stack.Item>
      {Array.from({ length: max_keys }, (_, slot) => {
        const key = keys[slot];
        const others = (namesByKey[key] ?? []).filter(
          (name) => name !== keybind.name,
        );
        return (
          <Stack.Item key={slot} width={8} shrink={0}>
            {capturingSlot === slot ? (
              <KeyCapture
                onCapture={(captured) => setSlot(slot, captured)}
                onCancel={onStopCapture}
              />
            ) : (
              <Button
                fluid
                textAlign="center"
                className="PreferencesWindow__key"
                color={key ? undefined : 'transparent'}
                textColor={others.length ? 'yellow' : undefined}
                tooltip={
                  others.length
                    ? `Also used by: ${others.join(', ')}`
                    : undefined
                }
                onClick={(event) => {
                  event.stopPropagation();
                  onStartCapture(slot);
                }}
              >
                {key ? keyLabel(key) : '-'}
              </Button>
            )}
          </Stack.Item>
        );
      })}
      <Stack.Item>
        <Button
          icon="undo"
          disabled={isDefault}
          tooltip="Reset to default"
          tooltipPosition="left"
          onClick={() => act('reset_keys', { keybind: keybind.id })}
        />
      </Stack.Item>
    </Stack>
  );
};

export const KeybindsTab = () => {
  const { act, data } = useBackend<Data>();
  const { categories } = data.tab_static;
  const { keys } = data.tab_data;
  const [selected, setSelected] = useState(categories[0]?.name);
  const [search, setSearch] = useState('');
  const [capturing, setCapturing] = useState<{
    id: string;
    slot: number;
  } | null>(null);

  const namesByKey: Record<string, string[]> = {};
  for (const { keybinds } of categories) {
    for (const { id, name } of keybinds) {
      for (const key of keys[id] ?? []) {
        namesByKey[key] = [...(namesByKey[key] ?? []), name];
      }
    }
  }

  const query = search.trim().toLowerCase();
  const matches = ({ id, name }: Keybind) =>
    name.toLowerCase().includes(query) ||
    (keys[id] ?? []).some((key) => keyLabel(key).toLowerCase() === query);
  const shown = query
    ? categories
        .map(({ name, keybinds }) => ({
          name,
          keybinds: keybinds.filter(matches),
        }))
        .filter(({ keybinds }) => keybinds.length)
    : categories.filter(({ name }) => name === selected);

  return (
    <TabLayout
      categories={categories.map(({ name }) => name)}
      selected={query ? undefined : selected}
      onSelect={(category) => {
        setSearch('');
        setSelected(category);
      }}
      header={
        <Section>
          <Stack align="center">
            <Stack.Item grow>
              <Input
                fluid
                placeholder="Search by name or key"
                value={search}
                onChange={setSearch}
              />
            </Stack.Item>
            <Stack.Item>
              <Button.Confirm
                icon="undo"
                confirmContent="Reset every key?"
                onClick={() => act('reset_all')}
              >
                Reset all
              </Button.Confirm>
            </Stack.Item>
          </Stack>
          <Box color="label" mt={0.5}>
            Click a key to change it, then press the new one. ESC clears it.
            Yellow keys do more than one thing.
          </Box>
        </Section>
      }
    >
      {shown.length === 0 && <Box color="label">Nothing found.</Box>}
      {shown.map(({ name, keybinds }) => (
        <Section key={name} title={name}>
          {keybinds.map((keybind) => (
            <KeybindRow
              key={keybind.id}
              keybind={keybind}
              namesByKey={namesByKey}
              capturingSlot={
                capturing?.id === keybind.id ? capturing.slot : null
              }
              onStartCapture={(slot) => setCapturing({ id: keybind.id, slot })}
              onStopCapture={() => setCapturing(null)}
            />
          ))}
        </Section>
      ))}
    </TabLayout>
  );
};
