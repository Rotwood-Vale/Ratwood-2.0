import { hexToHsva, hsvaToHex } from 'common/colorpicker';
import { type ReactNode, useRef, useState } from 'react';
import { Box, Button, Floating, RestrictedInput } from 'tgui-core/components';

import { HexColorInput, Hue, SaturationValue } from '../ColorPickerModal';
import {
  type Channel,
  CHANNELS,
  readChannels,
  writeChannel,
} from '../common/colorChannels';
import { type Format, usedColors } from '../common/formatText';

/** Colors that are easy to read on a black background. */
const READABLE = [
  'C9A96E',
  'E8D27A',
  'D98C5F',
  'E06C6C',
  'D98FB5',
  'B39DDB',
  '7FA8E0',
  '6FC3C3',
  '8BC48A',
  'B8B8B8',
];

/** Laid out like the numbers of BYOND's own color dialog. */
const FIELDS: [Channel, string][] = [
  ['h', 'Hue'],
  ['r', 'Red'],
  ['s', 'Sat'],
  ['g', 'Green'],
  ['l', 'Lum'],
  ['b', 'Blue'],
];

type Handle = { close: () => void };

type Tool = Format & { shown: ReactNode };

export const TOOLS: Tool[] = [
  {
    label: 'Bold',
    shown: <b>B</b>,
    tooltip: 'Bold, Ctrl+B',
    wrap: ['**', '**'],
    hotkey: 'KeyB',
  },
  {
    label: 'Italic',
    shown: <i>I</i>,
    tooltip: 'Italic, Ctrl+I',
    wrap: ['*', '*'],
    hotkey: 'KeyI',
  },
  {
    label: 'Large',
    shown: 'Large',
    tooltip: 'Makes the selected text larger',
    wrap: ['^', '^'],
  },
  {
    label: 'Small',
    shown: 'Small',
    tooltip: 'Makes the selected text smaller',
    wrap: ['((', '))'],
  },
  {
    label: 'Center',
    shown: 'Center',
    tooltip: 'Puts the selected text in the middle',
    wrap: ['|', '|'],
  },
  {
    label: 'Heading',
    shown: 'Heading',
    tooltip: 'Makes the line a heading',
    line: () => '# ',
  },
  {
    label: 'List',
    shown: 'List',
    tooltip: 'Puts a dot before every selected line',
    line: () => '* ',
  },
  {
    label: 'Line',
    shown: 'Line',
    tooltip: 'Puts a line across the text',
    text: '\n---\n',
  },
];

const Swatches = (props: {
  title: string;
  colors: string[];
  onPick: (color: string) => void;
}) => (
  <>
    <Box color="label">{props.title}</Box>
    <div className="FormattingBar__swatches">
      {props.colors.map((color) => (
        <button
          key={color}
          type="button"
          aria-label={`#${color}`}
          title={`#${color}`}
          style={{ background: `#${color}` }}
          onClick={() => props.onPick(color)}
        />
      ))}
    </div>
  </>
);

const ChannelInput = (props: {
  label: string;
  value: number;
  max: number;
  onChange: (value: number) => void;
}) => {
  const { label, value, max, onChange } = props;
  const [visits, setVisits] = useState(0);
  return (
    <label>
      {label}
      <RestrictedInput
        key={visits}
        value={value}
        maxValue={max}
        onChange={(typed, event) => event?.target.value && onChange(typed)}
        onBlur={() => setVisits(visits + 1)}
      />
    </label>
  );
};

const ColorPanel = (props: {
  used: string[];
  onPick: (color: string | null) => void;
}) => {
  const { used, onPick } = props;
  const [color, setColor] = useState(() =>
    hexToHsva(used.at(-1) ?? READABLE[0]),
  );
  const channels = readChannels(color);
  const hex = hsvaToHex(color).slice(1).toUpperCase();

  return (
    <div className="FormattingBar__colors">
      {used.length > 0 && (
        <Swatches title="In this text" colors={used} onPick={onPick} />
      )}
      <Swatches title="Easy to read" colors={READABLE} onPick={onPick} />
      <Box color="label">Your own</Box>
      <div className="FormattingBar__mixer">
        <div className="react-colorful">
          <SaturationValue
            hsva={color}
            onChange={(change) => setColor((now) => ({ ...now, ...change }))}
          />
          <Hue
            hue={color.h}
            onChange={(change) => setColor((now) => ({ ...now, ...change }))}
            className="react-colorful__last-control"
          />
        </div>
        <div className="FormattingBar__channels">
          {FIELDS.map(([channel, label]) => (
            <ChannelInput
              key={channel}
              label={label}
              value={channels[channel]}
              max={CHANNELS[channel]}
              onChange={(value) =>
                setColor((now) => writeChannel(now, channel, value))
              }
            />
          ))}
        </div>
      </div>
      <div
        className="ReadingText FormattingBar__sample"
        style={{ color: `#${hex}` }}
      >
        The quick brown fox
      </div>
      <div className="FormattingBar__custom">
        <HexColorInput
          fluid
          color={hex}
          onChange={(value) => setColor(hexToHsva(value))}
        />
        <Button onClick={() => onPick(hex)}>Use</Button>
      </div>
      <Button fluid icon="eraser" onClick={() => onPick(null)}>
        Remove Color
      </Button>
    </div>
  );
};

/** Buttons that format the selection of a text box. */
export const FormattingBar = (props: {
  onFormat: (format: Format) => void;
  /** Reads the text the buttons act on, when the colors open. */
  getText: () => string;
}) => {
  const { onFormat, getText } = props;
  const [used, setUsed] = useState<string[]>([]);
  const colors = useRef<Handle>(null);

  return (
    <div className="FormattingBar">
      {TOOLS.map((tool) => (
        <Button
          key={tool.label}
          aria-label={tool.label}
          tooltip={tool.tooltip}
          onClick={() => onFormat(tool)}
        >
          {tool.shown}
        </Button>
      ))}
      <Floating
        ref={colors}
        placement="bottom-end"
        onOpenChange={(open) => open && setUsed(usedColors(getText()))}
        content={
          <ColorPanel
            key={used.join()}
            used={used}
            onPick={(color) => {
              colors.current?.close();
              onFormat({ label: 'Color', tooltip: '', color });
            }}
          />
        }
      >
        <div>
          <Button icon="palette">Color</Button>
        </div>
      </Floating>
    </div>
  );
};
