import { type KeyboardEvent, useEffect, useRef, useState } from 'react';
import { Box, Button, Input, Section, Stack, Tabs } from 'tgui-core/components';

export type PickerOption = {
  value: string;
  name: string;
  /** HTML written by the game, never by a player. */
  desc: string | null;
  /** More HTML, shown on request. */
  details: string | null;
};

/** A searchable list with the description of the selected option, for choices too big for a dropdown. Up and Down move through the list. */
export const PickerPanel = (props: {
  title: string;
  options: PickerOption[];
  /** The option in use now. */
  value: string;
  /** What choosing another option resets. The button asks again before doing it. */
  warning: string;
  onChoose: (value: string) => void;
  onClose: () => void;
}) => {
  const { title, options, value, warning, onChoose, onClose } = props;
  const [search, setSearch] = useState('');
  const [selected, setSelected] = useState(value);
  const [showDetails, setShowDetails] = useState(false);
  const listRef = useRef<HTMLDivElement>(null);
  const query = search.trim().toLowerCase();
  const shown = options.filter((option) =>
    option.name.toLowerCase().includes(query),
  );
  const option = options.find((entry) => entry.value === selected);

  useEffect(() => {
    setShowDetails(false);
    listRef.current
      ?.querySelector('.Tab--selected')
      ?.scrollIntoView({ block: 'nearest' });
  }, [selected]);

  const onKeyDown = (event: KeyboardEvent) => {
    const step = { ArrowDown: 1, ArrowUp: -1 }[event.key];
    if (!step || !shown.length) {
      return;
    }
    event.preventDefault();
    const index = shown.findIndex((entry) => entry.value === selected);
    const next =
      index < 0 ? 0 : Math.min(shown.length - 1, Math.max(0, index + step));
    setSelected(shown[next].value);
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
        <Stack.Item width={11}>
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
                <Tabs vertical>
                  {shown.map((entry) => (
                    <Tabs.Tab
                      key={entry.value}
                      icon={entry.value === value ? 'check' : undefined}
                      selected={entry.value === selected}
                      onClick={() => setSelected(entry.value)}
                    >
                      {entry.name}
                    </Tabs.Tab>
                  ))}
                </Tabs>
                {!shown.length && <Box color="label">Nothing found.</Box>}
              </div>
            </Stack.Item>
          </Stack>
        </Stack.Item>
        <Stack.Item grow basis={0} ml={1.5}>
          {option && (
            <Stack fill vertical>
              <Stack.Item
                grow
                basis={0}
                minHeight={0}
                className="PreferencesWindow__pickerScroll PreferencesWindow__pickerDesc"
              >
                <Box dangerouslySetInnerHTML={{ __html: option.desc ?? '' }} />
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
                  <Box color="label" mb={0.5}>
                    {warning}
                  </Box>
                  <Button.Confirm
                    key={option.value}
                    fluid
                    textAlign="center"
                    icon="check"
                    confirmContent={`Become ${option.name}?`}
                    onClick={() => onChoose(option.value)}
                  >
                    Choose {option.name}
                  </Button.Confirm>
                </Stack.Item>
              )}
            </Stack>
          )}
        </Stack.Item>
      </Stack>
    </Section>
  );
};
