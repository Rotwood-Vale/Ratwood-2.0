import {
  Fragment,
  type KeyboardEvent,
  type ReactNode,
  useEffect,
  useRef,
  useState,
} from 'react';
import {
  Box,
  Button,
  DmIcon,
  Input,
  Section,
  Stack,
  Tabs,
} from 'tgui-core/components';

export type PickerOption = {
  value: string;
  name: string;
  /** Heading the option is listed under. Options of one group must follow each other. */
  group?: string;
  /** The state of an icon file to show beside the name. */
  image?: { icon: string; icon_state: string };
  /** HTML written by the game, never by a player. */
  desc?: string | null;
  /** More HTML, shown on request. */
  details?: string | null;
};

/** Loads an icon only once it is scrolled near. The image passes it on, though its type does not list it. */
const LAZY = { loading: 'lazy' };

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
  onChoose: (value: string) => void;
  onClose: () => void;
}) => {
  const { title, options, value, warning, instant, tile, onChoose, onClose } =
    props;
  const [search, setSearch] = useState('');
  const [selected, setSelected] = useState(value);
  const [showDetails, setShowDetails] = useState(false);
  const listRef = useRef<HTMLDivElement>(null);
  const query = search.trim().toLowerCase();
  const shown = options.filter((option) =>
    `${option.name} ${option.group ?? ''}`.toLowerCase().includes(query),
  );
  const option = options.find((entry) => entry.value === selected);
  const ChooseButton = warning ? Button.Confirm : Button;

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
      <Stack fill onKeyDown={onKeyDown}>
        <Stack.Item width={instant ? undefined : 11} grow={instant}>
          <Stack fill vertical>
            <Stack.Item>
              <Input
                fluid
                autoFocus
                placeholder="Search"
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
                          icon={entry.value === value ? 'check' : undefined}
                          selected={entry.value === selected}
                          onClick={() => select(entry.value)}
                        >
                          {entry.image ? (
                            <Stack align="center">
                              <Stack.Item>
                                <DmIcon
                                  {...entry.image}
                                  width={2}
                                  height={2}
                                  {...LAZY}
                                />
                              </Stack.Item>
                              <Stack.Item grow>{entry.name}</Stack.Item>
                            </Stack>
                          ) : (
                            entry.name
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
          <Stack.Item grow basis={0} ml={1.5}>
            {option && (
              <Stack fill vertical>
                <Stack.Item
                  grow
                  basis={0}
                  minHeight={0}
                  className="PreferencesWindow__pickerScroll PreferencesWindow__pickerDesc"
                >
                  {option.image && (
                    <DmIcon {...option.image} width={5} height={5} />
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
                {option.value !== value && (
                  <Stack.Item>
                    {warning && (
                      <Box color="label" mb={0.5}>
                        {warning}
                      </Box>
                    )}
                    <ChooseButton
                      key={option.value}
                      fluid
                      textAlign="center"
                      icon="check"
                      confirmContent={
                        warning && `Really choose ${option.name}?`
                      }
                      onClick={() => onChoose(option.value)}
                    >
                      Choose {option.name}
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
