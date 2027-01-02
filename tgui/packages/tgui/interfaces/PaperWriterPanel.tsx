import {
  Fragment,
  type KeyboardEvent,
  useEffect,
  useRef,
  useState,
} from 'react';
import { Box, Button, Section, Stack } from 'tgui-core/components';

import { useBackend } from '../backend';
import { Window } from '../layouts';
import {
  applyFormat,
  type Format,
  pressedFormat,
  typeOver,
} from './common/formatText';
import { ParchmentPage } from './common/ParchmentPage';

type Data = {
  draft: string;
  preview_html: string;
  page_length: number;
  times_written: number;
  font: string;
  standard_font: string;
  fonts: string[];
  maxlen: number;
  /** Number of the last action the game accepted; a reloaded window counts on from here. */
  action_seq: number;
};

const inkFormat = (label: string, hex: string): Format => ({
  label,
  tooltip: 'Colors the selected text',
  color: hex,
});

const FORMATS: Record<string, Format[]> = {
  Text: [
    {
      label: 'Bold',
      tooltip: 'Ctrl+B',
      wrap: ['**', '**'],
      hotkey: 'KeyB',
    },
    {
      label: 'Italics',
      tooltip: 'Ctrl+I',
      wrap: ['*', '*'],
      hotkey: 'KeyI',
    },
    {
      label: 'Small',
      tooltip: 'Makes the selected text smaller',
      wrap: ['((', '))'],
    },
    {
      label: 'Center',
      tooltip: 'Puts the selected text in the middle of the page',
      wrap: ['|', '|'],
    },
  ],
  Line: [
    {
      label: 'Header',
      tooltip: 'Makes the line a title',
      line: () => '# ',
    },
    {
      label: 'Bullet List',
      tooltip: 'Puts a dot before every selected line',
      line: () => '* ',
    },
    {
      label: 'Numbered List',
      tooltip: 'Numbers the selected lines',
      line: (index) => `${index + 1}. `,
    },
  ],
  Insert: [
    {
      label: 'Field',
      tooltip: 'A blank for someone else to fill in',
      text: '%f ',
    },
    {
      label: 'Signature',
      tooltip: 'Your name, signed',
      text: '%s ',
    },
    {
      label: 'Rule',
      tooltip: 'A line across the page',
      text: '\n---\n',
    },
  ],
  Color: [
    inkFormat('Red Ink', '862F20'),
    inkFormat('Blue Ink', '14103F'),
    inkFormat('Green', '1A3A1A'),
    inkFormat('Gold', '8B6914'),
  ],
};

const HELP: [string, string][] = [
  ['# text', 'Header'],
  ['**text**', 'Bold'],
  ['*text*', 'Italics'],
  ['|text|', 'Centered text'],
  ['((text))', 'Small text'],
  ['-=862F20text=-', 'Colored text'],
  ['* item', 'Bullet list'],
  ['1. item', 'Numbered list'],
  ['---', 'Line across the page'],
  ['%f', 'Field for someone to fill in'],
  ['%s', 'Your signature'],
  ['\\', 'Put before a special character to write it as it is'],
];

const PREVIEW_DELAY = 450;

export const PaperWriterPanel = () => {
  const { act, data } = useBackend<Data>();
  const { preview_html, page_length, times_written } = data;
  const { standard_font, fonts, maxlen } = data;

  const [draft, setDraft] = useState(data.draft);
  const [font, setFont] = useState(data.font);
  const [dirty, setDirty] = useState(false);
  const [help, setHelp] = useState(false);
  const input = useRef<HTMLTextAreaElement>(null);
  const pageEnd = useRef<HTMLDivElement>(null);
  const seq = useRef(data.action_seq);
  const lastWritten = useRef(times_written);

  const send = (action: 'update_draft' | 'sign') => {
    seq.current += 1;
    act(action, { draft, font, seq: seq.current });
    setDirty(false);
  };

  useEffect(() => {
    if (!dirty) {
      return;
    }
    const timer = setTimeout(() => send('update_draft'), PREVIEW_DELAY);
    return () => clearTimeout(timer);
  }, [dirty, draft, font]);

  useEffect(() => {
    if (times_written !== lastWritten.current) {
      lastWritten.current = times_written;
      setDraft('');
    }
  }, [times_written]);

  useEffect(() => {
    if (draft) {
      pageEnd.current?.scrollIntoView({ block: 'nearest' });
    }
  }, [preview_html]);

  const change = (next: string) => {
    setDraft(next);
    setDirty(true);
  };

  const apply = (format: Format) => {
    if (input.current) {
      applyFormat(input.current, format, maxlen);
    }
  };

  const onKeyDown = (event: KeyboardEvent) => {
    const format = pressedFormat(event, FORMATS.Text);
    if (format) {
      event.preventDefault();
      apply(format);
    }
  };

  const used = Math.round((page_length / maxlen) * 100);
  const full = page_length > maxlen;

  return (
    <Window width={1040} height={640} title="Letter Editor">
      <Window.Content>
        <Stack fill>
          <Stack.Item grow basis={0}>
            <Section fill title="Input">
              <Stack vertical fill>
                <Stack.Item>
                  <div className="PaperWriter__tools">
                    {Object.entries(FORMATS).map(([group, formats]) => (
                      <Fragment key={group}>
                        <Box color="label">{group}:</Box>
                        <div>
                          {formats.map((format) => (
                            <Button
                              key={format.label}
                              tooltip={format.tooltip}
                              onClick={() => apply(format)}
                            >
                              {format.color && (
                                <span
                                  className="PaperWriter__ink"
                                  style={{ background: `#${format.color}` }}
                                />
                              )}
                              {format.label}
                            </Button>
                          ))}
                        </div>
                      </Fragment>
                    ))}
                  </div>
                  <Stack align="center" mb={1}>
                    <Stack.Item grow>
                      <label>
                        <Box inline color="label" mr={1}>
                          Font:
                        </Box>
                        <select
                          className="PaperWriter__font"
                          value={font}
                          onChange={(event) => {
                            setFont(event.target.value);
                            setDirty(true);
                          }}
                        >
                          {fonts.map((name) => (
                            <option key={name} value={name}>
                              {name === 'default'
                                ? `Standard (${standard_font})`
                                : name}
                            </option>
                          ))}
                        </select>
                      </label>
                    </Stack.Item>
                    <Stack.Item color={full ? 'bad' : 'label'}>
                      {full
                        ? `Too long for this page (${used}% used)`
                        : `Page used: ${used}%`}
                    </Stack.Item>
                    <Stack.Item>
                      <Button
                        icon="question-circle"
                        selected={help}
                        onClick={() => setHelp(!help)}
                      >
                        Help
                      </Button>
                    </Stack.Item>
                  </Stack>
                </Stack.Item>
                <Stack.Item grow>
                  <textarea
                    ref={input}
                    autoFocus
                    className="PaperWriter__input"
                    maxLength={maxlen}
                    value={draft}
                    onChange={(event) => change(event.target.value)}
                    onKeyDown={onKeyDown}
                    placeholder="Write your letter..."
                  />
                </Stack.Item>
                {help && (
                  <Stack.Item>
                    <table className="PaperWriter__help">
                      <tbody>
                        {HELP.map(([code, meaning]) => (
                          <tr key={code}>
                            <td style={{ whiteSpace: 'nowrap' }}>{code}</td>
                            <td>{meaning}</td>
                          </tr>
                        ))}
                      </tbody>
                    </table>
                  </Stack.Item>
                )}
                <Stack.Item>
                  <Button
                    color="good"
                    icon="signature"
                    disabled={!draft.trim() || (full && !dirty)}
                    onClick={() => send('sign')}
                    tooltip="Writes this on the page for good"
                  >
                    Done
                  </Button>
                  <Button
                    icon="eraser"
                    disabled={!draft}
                    onClick={() =>
                      input.current &&
                      typeOver(input.current, 0, draft.length, '')
                    }
                    tooltip="Ctrl+Z brings the text back"
                  >
                    Clear
                  </Button>
                </Stack.Item>
              </Stack>
            </Section>
          </Stack.Item>
          <Stack.Item style={{ width: '582px' }}>
            <Section fill title="Preview">
              <div className="PaperWriter__preview">
                <ParchmentPage html={preview_html}>
                  <div ref={pageEnd} />
                </ParchmentPage>
              </div>
            </Section>
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};
