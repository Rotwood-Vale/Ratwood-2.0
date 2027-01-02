import {
  Fragment,
  type KeyboardEvent,
  type MouseEvent,
  type ReactNode,
  useEffect,
  useRef,
  useState,
} from 'react';
import { Box, Button, Input, Section, Stack, Tabs } from 'tgui-core/components';

import { GameIcon } from '../common/GameIcon';
import type { AccessoryPicture } from './FeatureTile';
import { LAZY } from './HairPages';
import { type StatChange, Statline, statSearchText } from './Statline';

export type PickerOption = {
  value: string;
  name: string;
  /** Heading the option is listed under. Options of one group must follow each other. */
  group?: string;
  /** The state of an icon file to show beside the name. */
  image?: { icon: string; icon_state: string };
  /** For features. */
  picture?: AccessoryPicture | null;
  /** HTML written by the game, never by a player. */
  desc?: string | null;
  /** More HTML, shown on request. */
  details?: string | null;
  /** Shown at the right of the name, such as a cost. */
  note?: string | null;
  /** Why it can't be chosen now. */
  blocked?: string;
  /** For statpacks. The list then takes the whole width to show them, with the description below it. */
  stats?: StatChange[];
};

/** A searchable list with the description of the selected option, for choices too big for a dropdown. Up and Down move through the list. */
export const PickerPanel = (props: {
  title: string;
  options: PickerOption[];
  /** The option in use now. */
  value: string | null;
  /** What choosing another option resets. The button then asks again before doing it. */
  warning?: string;
  /** Selecting an option chooses it at once. For options that show on the character and have no description. */
  instant?: boolean;
  /** Draws the picture of an option. The options are then a grid of pictures instead of a list. */
  tile?: (option: PickerOption) => ReactNode;
  /** The options taken so far. The panel is then for taking several: it stays open, and lists what `onChoose` and `onRemove` add and remove. */
  held?: string[];
  onRemove?: (value: string) => void;
  /** A button at the right of an option in the list. Clicking it also selects the option. */
  optionButton?: (option: PickerOption) => ReactNode;
  /** Shown above the options, such as the points left. */
  status?: ReactNode;
  onChoose: (value: string) => void;
  onClose: () => void;
}) => {
  const {
    title,
    options,
    value,
    warning,
    instant,
    tile,
    held,
    onRemove,
    optionButton,
    status,
    onChoose,
    onClose,
  } = props;
  const [search, setSearch] = useState('');
  const [selected, setSelected] = useState(value);
  const [showDetails, setShowDetails] = useState(false);
  const listRef = useRef<HTMLDivElement>(null);
  const query = search.trim().toLowerCase();
  const wide = options.some((option) => option.stats);
  const shown = options.filter((option) => {
    const text =
      `${option.name} ${option.group ?? ''} ${statSearchText(option.stats ?? [])}`.toLowerCase();
    return query.split(',').every((part) => text.includes(part.trim()));
  });
  const option = options.find((entry) => entry.value === selected);
  const ChooseButton = warning ? Button.Confirm : Button;
  const isHeld = (entry: PickerOption) =>
    held ? held.includes(entry.value) : entry.value === value;

  /** A small button that takes or drops an option without reading about it first. */
  const quickButton = (entry: PickerOption) => (
    <Button
      ml={0.5}
      color="transparent"
      icon={isHeld(entry) ? 'minus' : 'plus'}
      disabled={!isHeld(entry) && !!entry.blocked}
      onClick={(event: MouseEvent) => {
        event.stopPropagation();
        setSelected(entry.value);
        (isHeld(entry) ? onRemove : onChoose)?.(entry.value);
      }}
    />
  );

  useEffect(() => {
    setShowDetails(false);
    listRef.current
      ?.querySelector('.Tab--selected, .Button--selected')
      ?.scrollIntoView({ block: 'nearest' });
  }, [selected]);

  const select = (next: string) => {
    setSelected(next);
    if (instant && next !== value) {
      onChoose(next);
    }
  };

  const onKeyDown = (event: KeyboardEvent) => {
    const step = { ArrowDown: 1, ArrowUp: -1 }[event.key];
    if (!step || !shown.length) {
      return;
    }
    event.preventDefault();
    const index = shown.findIndex((entry) => entry.value === selected);
    const next =
      index < 0 ? 0 : Math.min(shown.length - 1, Math.max(0, index + step));
    select(shown[next].value);
  };

  return (
    <Section
      fill
      title={title}
      buttons={
        <Button icon="arrow-left" onClick={onClose}>
          Back
        </Button>
      }
    >
      <Stack fill vertical={wide} onKeyDown={onKeyDown}>
        <Stack.Item
          width={
            instant || wide
              ? undefined
              : tile
                ? 29
                : held || optionButton
                  ? 15
                  : 11
          }
          grow={instant || wide}
          minHeight={0}
        >
          <Stack fill vertical>
            {status && <Stack.Item>{status}</Stack.Item>}
            <Stack.Item>
              <Input
                fluid
                autoFocus
                placeholder={
                  wide ? 'Search by name or stat, such as "+2 str"' : 'Search'
                }
                value={search}
                onChange={setSearch}
              />
            </Stack.Item>
            <Stack.Item
              grow
              minHeight={0}
              className="PreferencesWindow__pickerScroll"
            >
              <div ref={listRef}>
                {tile ? (
                  <div className="PreferencesWindow__tiles">
                    {shown.map((entry) => (
                      <Button
                        key={entry.value}
                        selected={entry.value === selected}
                        onClick={() => select(entry.value)}
                      >
                        {tile(entry)}
                        <div className="PreferencesWindow__tileName">
                          {entry.name}
                        </div>
                      </Button>
                    ))}
                  </div>
                ) : (
                  <Tabs vertical>
                    {shown.map((entry, index) => (
                      <Fragment key={entry.value}>
                        {entry.group &&
                          entry.group !== shown[index - 1]?.group && (
                            <Box
                              color="label"
                              mt={index ? 1 : 0}
                              mb={0.5}
                              ml={0.5}
                            >
                              {entry.group}
                            </Box>
                          )}
                        <Tabs.Tab
                          icon={isHeld(entry) ? 'check' : undefined}
                          selected={entry.value === selected}
                          rightSlot={
                            held ? (
                              <>
                                {entry.note}
                                {quickButton(entry)}
                              </>
                            ) : (
                              (optionButton?.(entry) ?? entry.note)
                            )
                          }
                          style={{
                            opacity:
                              entry.blocked && !isHeld(entry) ? 0.5 : undefined,
                          }}
                          onClick={() => select(entry.value)}
                        >
                          {entry.image ? (
                            <Stack align="center">
                              <Stack.Item>
                                <GameIcon
                                  {...entry.image}
                                  width={2}
                                  height={2}
                                  {...LAZY}
                                />
                              </Stack.Item>
                              <Stack.Item grow>{entry.name}</Stack.Item>
                            </Stack>
                          ) : entry.stats ? (
                            <Stack>
                              <Stack.Item width={8}>{entry.name}</Stack.Item>
                              <Stack.Item
                                grow
                                basis={0}
                                className="PreferencesWindow__pickerDesc"
                              >
                                <Statline stats={entry.stats} />
                              </Stack.Item>
                            </Stack>
                          ) : (
                            entry.name.replaceAll('/', '/\u200b')
                          )}
                        </Tabs.Tab>
                      </Fragment>
                    ))}
                  </Tabs>
                )}
                {!shown.length && <Box color="label">Nothing found.</Box>}
              </div>
            </Stack.Item>
          </Stack>
        </Stack.Item>
        {!instant && (
          <Stack.Item
            {...(wide
              ? { height: 8.5 }
              : { grow: true, basis: 0, minWidth: 0, ml: 1.5 })}
          >
            {option && (
              <Stack fill vertical>
                <Stack.Item
                  grow
                  basis={0}
                  minHeight={0}
                  className="PreferencesWindow__pickerScroll PreferencesWindow__pickerDesc"
                >
                  {option.image && (
                    <GameIcon {...option.image} width={5} height={5} />
                  )}
                  <Box
                    dangerouslySetInnerHTML={{ __html: option.desc ?? '' }}
                  />
                  {option.details &&
                    (showDetails ? (
                      <Box
                        mt={2}
                        dangerouslySetInnerHTML={{ __html: option.details }}
                      />
                    ) : (
                      <Button
                        mt={1}
                        icon="book-open"
                        onClick={() => setShowDetails(true)}
                      >
                        Read more
                      </Button>
                    ))}
                </Stack.Item>
                {held && isHeld(option) && (
                  <Stack.Item>
                    <Button
                      fluid
                      ellipsis
                      textAlign="center"
                      icon="minus"
                      onClick={() => onRemove?.(option.value)}
                    >
                      {`Remove ${option.name}`}
                    </Button>
                  </Stack.Item>
                )}
                {option.blocked && !isHeld(option) && (
                  <Stack.Item color="label">{option.blocked}</Stack.Item>
                )}
                {!option.blocked && !isHeld(option) && (
                  <Stack.Item>
                    {warning && (
                      <Box color="label" mb={0.5}>
                        {warning}
                      </Box>
                    )}
                    <ChooseButton
                      key={option.value}
                      fluid
                      ellipsis
                      textAlign="center"
                      icon={held ? 'plus' : 'check'}
                      confirmContent={
                        warning && `Really choose ${option.name}?`
                      }
                      onClick={() => onChoose(option.value)}
                    >
                      {`${held ? 'Add' : 'Choose'} ${option.name}`}
                    </ChooseButton>
                  </Stack.Item>
                )}
              </Stack>
            )}
          </Stack.Item>
        )}
      </Stack>
    </Section>
  );
};
