import { type ReactNode, useEffect, useRef, useState } from 'react';
import { useBackend } from 'tgui/backend';
import { Box, Button, Section, Stack, Tabs } from 'tgui-core/components';

import { applyFormat, type Format, pressedFormat } from '../common/formatText';
import {
  type PreferenceGroup,
  PreferenceTable,
  type PreferenceValues,
  type TextEntry,
} from '../common/preferences';
import { FormattingBar, TOOLS } from './FormattingBar';

/** How long typing has to pause before the text is sent. */
const SEND_DELAY_MS = 1000;

/** The most the server accepts in one message (TGUI_MAX_CHUNKS parts of 1024 encoded characters), less some room for the rest of the message. */
const MAX_ENCODED_LENGTH = 30 * 1024;

const encodedLength = (text: string) => {
  try {
    return encodeURIComponent(JSON.stringify(text)).length;
  } catch {
    return Infinity;
  }
};

const FORMATS: [string, ReactNode][] = [
  ['**text**', <b key="bold">Bold</b>],
  ['*text*', <i key="italic">Italic</i>],
  [
    '^text^',
    <Box key="large" as="span" fontSize={1.3}>
      Large
    </Box>,
  ],
  [
    '((text))',
    <Box key="small" as="span" fontSize={0.8}>
      Small
    </Box>,
  ],
  [
    '-=C9A96Etext=-',
    <Box key="color" as="span" color="#C9A96E">
      Colored
    </Box>,
  ],
  ['# text', 'Heading'],
  ['|text|', 'Centered'],
  ['* text', 'List item'],
  ['---', 'Line across'],
  ['\\*', 'A plain *'],
];

/** The texts others can read about the character, one tab per group. */
export const FlavorTextPage = (props: {
  groups: PreferenceGroup[];
  values: PreferenceValues;
  /** Told whether a typed text still has to reach the server. */
  onSending: (sending: boolean) => void;
  /** Whose texts they are, if not the character's. */
  form?: string;
  /** Shown above the settings of a group, by its name. */
  top?: Record<string, ReactNode>;
}) => {
  const { groups, values, onSending, form, top } = props;
  const { act } = useBackend();
  const [groupName, setGroupName] = useState(groups[0]?.name);
  const [showFormats, setShowFormats] = useState(false);
  const [sending, setSending] = useState<Record<string, boolean>>({});
  /** The long texts, and the text box last used, which the buttons act on. */
  const texts = useRef<HTMLDivElement>(null);
  const lastUsed = useRef<HTMLTextAreaElement>(null);
  const isSending = Object.values(sending).some(Boolean);
  const group = groups.find((entry) => entry.name === groupName) ?? groups[0];

  useEffect(() => onSending(isSending), [isSending]);
  useEffect(() => () => onSending(false), []);

  const getTextBox = () =>
    lastUsed.current?.isConnected
      ? lastUsed.current
      : texts.current?.querySelector('textarea');

  const format = (chosen: Format) => {
    const node = getTextBox();
    if (node) {
      applyFormat(node, chosen);
    }
  };

  if (!group) {
    return null;
  }
  const longTexts = group.entries.filter(
    (entry): entry is TextEntry => entry.kind === 'text' && !!entry.multiline,
  );
  const rows = group.entries.filter(
    (entry) => !longTexts.some((text) => text === entry),
  );

  return (
    <Stack fill vertical>
      <Stack.Item>
        <Tabs fluid>
          {groups.map((entry) => (
            <Tabs.Tab
              key={entry.name}
              selected={entry === group}
              onClick={() => setGroupName(entry.name)}
            >
              {entry.name}
            </Tabs.Tab>
          ))}
        </Tabs>
      </Stack.Item>
      <Stack.Item grow minHeight={0}>
        <Section
          key={group.name}
          fill
          scrollable
          title={group.name}
          buttons={
            longTexts.length > 0 && (
              <Box className="PreferencesWindow__actions">
                {group.name === 'Rumours' && (
                  <Button
                    icon="eye"
                    onClick={() => act('preview_rumours', { form })}
                  >
                    Preview in Chat
                  </Button>
                )}
                {!!form && group.name !== 'Rumours' && (
                  <Button
                    icon="eye"
                    tooltip="Shows it as others see it, and keeps up as you write"
                    onClick={() => act('preview_examine', { form })}
                  >
                    Preview Examine
                  </Button>
                )}
                <Button
                  icon="paragraph"
                  selected={showFormats}
                  onClick={() => setShowFormats(!showFormats)}
                >
                  Codes
                </Button>
              </Box>
            )
          }
        >
          {group.desc && (
            <Box mb={1} fontSize="0.85em">
              {group.desc}
            </Box>
          )}
          {top?.[group.name]}
          {rows.length > 0 && (
            <PreferenceTable entries={rows} values={values} />
          )}
          {longTexts.length > 0 && (
            <Stack fill vertical>
              <Stack.Item>
                <FormattingBar
                  onFormat={format}
                  getText={() => getTextBox()?.value ?? ''}
                />
              </Stack.Item>
              {showFormats && (
                <Stack.Item>
                  <div className="PreferencesWindow__formatting">
                    {FORMATS.map(([typed, shown]) => (
                      <div key={typed}>
                        <code>{typed}</code>
                        <span>{shown}</span>
                      </div>
                    ))}
                  </div>
                </Stack.Item>
              )}
              <Stack.Item grow>
                <div ref={texts} className="PreferencesWindow__longTexts">
                  {longTexts.map((entry) => (
                    <LongText
                      key={entry.key}
                      entry={entry}
                      value={String(values[entry.key] ?? '')}
                      onSending={(now) =>
                        setSending((all) => ({ ...all, [entry.key]: now }))
                      }
                      onUse={(node) => {
                        lastUsed.current = node;
                      }}
                    />
                  ))}
                </div>
              </Stack.Item>
            </Stack>
          )}
        </Section>
      </Stack.Item>
    </Stack>
  );
};

/** A large text box that sends what was typed when typing pauses or the player leaves the box. */
const LongText = (props: {
  entry: TextEntry;
  value: string;
  onSending: (sending: boolean) => void;
  /** Told which text box it is when the player goes to it. */
  onUse: (node: HTMLTextAreaElement) => void;
}) => {
  const { entry, value, onSending, onUse } = props;
  const { act } = useBackend();
  const [draft, setDraft] = useState(value);
  /** Sent texts the server has not answered yet, oldest first. */
  const unanswered = useRef<string[]>([]);
  const stored = useRef(value);
  const timer = useRef<ReturnType<typeof setTimeout>>(undefined);
  stored.current = value;

  const isTooLong = (text: string) =>
    text.length > entry.max_length || encodedLength(text) > MAX_ENCODED_LENGTH;
  const tooLong = isTooLong(draft);
  const sending = draft !== value && !tooLong;

  /** An answer to an earlier text must not undo what was typed since. Anything else, such as Undo, replaces the draft. */
  useEffect(() => {
    const answered = unanswered.current.indexOf(value);
    if (answered >= 0) {
      unanswered.current.splice(0, answered + 1);
      return;
    }
    unanswered.current = [];
    clearTimeout(timer.current);
    setDraft(value);
  }, [value]);

  useEffect(() => onSending(sending), [sending]);
  useEffect(
    () => () => {
      clearTimeout(timer.current);
      onSending(false);
    },
    [],
  );

  const send = (text: string) => {
    clearTimeout(timer.current);
    const latest = unanswered.current.at(-1) ?? stored.current;
    if (text === latest || isTooLong(text)) {
      return;
    }
    unanswered.current.push(text);
    act('set_preference', { key: entry.key, value: text });
  };

  return (
    <div className="PreferencesWindow__longText">
      <Stack align="baseline">
        <Stack.Item grow bold>
          {entry.name}
        </Stack.Item>
        <Stack.Item color={tooLong ? 'bad' : 'label'} fontSize="0.85em">
          {tooLong &&
            (draft === value ? 'Too long. ' : 'Too long, not saved. ')}
          {draft.length} / {entry.max_length}
        </Stack.Item>
      </Stack>
      <Box fontSize="0.85em" color="label">
        {entry.desc}
      </Box>
      <textarea
        className="ReadingText Input Input--fluid TextArea"
        aria-label={entry.name}
        autoComplete="off"
        spellCheck={false}
        value={draft}
        onChange={(event) => {
          const text = event.currentTarget.value;
          setDraft(text);
          clearTimeout(timer.current);
          timer.current = setTimeout(() => send(text), SEND_DELAY_MS);
        }}
        onFocus={(event) => onUse(event.currentTarget)}
        onKeyDown={(event) => {
          const pressed = pressedFormat(event, TOOLS);
          if (pressed) {
            event.preventDefault();
            applyFormat(event.currentTarget, pressed);
          }
        }}
        onBlur={() => send(draft)}
      />
    </div>
  );
};
