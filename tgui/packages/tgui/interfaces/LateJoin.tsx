import { useState } from 'react';
import { useBackend } from 'tgui/backend';
import { Window } from 'tgui/layouts';
import {
  Box,
  Button,
  NoticeBox,
  Section,
  TimeDisplay,
  Tooltip,
} from 'tgui-core/components';

import { adaptiveWindowSize, useAdaptiveScale } from './common/adaptiveWindow';
import { ClassDescription } from './common/ClassDescription';
import type { ClassOption } from './PreferencesWindow/ClassesPage';
import { useJsonAsset } from './PreferencesWindow/useJsonAsset';

type LateJoinClass = {
  title: string;
  name: string;
  /** Slots taken. */
  current: number;
  /** Slots in all, -1 for no limit. */
  total: number;
  /** What the player lacks to join as it, one line each. */
  needs: string[];
  /** Subclasses with their own slots, and how many are taken. */
  limited_subclasses: string[];
  /** Subclasses the character can't be, and why. */
  clashes: string[];
};

type Group = { name: string; color: string; classes: LateJoinClass[] };

type Data = {
  /** Lists the villain classes instead of the others. */
  villains: boolean;
  /** Deciseconds since the round started. Only sent when something changes, the window counts up by itself. */
  duration: number;
  groups: Group[];
  /** Only sent to admins, with the villain classes. */
  greater_villains: string[] | null;
};

/** Also the size on small screens. */
const SMALLEST_WIDTH = 720;
const SMALLEST_HEIGHT = 580;

const Lines = (props: { title: string; lines: string[] }) => (
  <>
    <b>{props.title}</b>
    {props.lines.map((line) => (
      <Box key={line}>{line}</Box>
    ))}
  </>
);

const ClassLine = (props: {
  entry: LateJoinClass;
  option: ClassOption | undefined;
  bold: boolean;
}) => {
  const { entry, option, bold } = props;
  const { act } = useBackend();
  const { title, name, current, total, needs, limited_subclasses, clashes } =
    entry;
  return (
    <div className="LateJoin__class">
      <Tooltip
        position="bottom"
        content={<ClassDescription needs={needs} desc={option?.desc} />}
      >
        <Button
          className="LateJoin__join"
          bold={bold}
          disabled={!!needs.length}
          onClick={() => act('join', { title })}
        >
          {name} ({current}
          {total >= 0 && `/${total}`})
        </Button>
      </Tooltip>
      {!!clashes.length && (
        <Button
          icon="triangle-exclamation"
          color="transparent"
          textColor="bad"
          aria-label="Subclasses you can't be"
          tooltip={
            <Lines title="Your virtues rule out these:" lines={clashes} />
          }
        />
      )}
      {(!!option?.has_details || !!limited_subclasses.length) && (
        <Button
          icon="circle-info"
          color="transparent"
          aria-label={`About ${name}`}
          tooltip={
            limited_subclasses.length ? (
              <Lines title="Limited subclasses:" lines={limited_subclasses} />
            ) : (
              'Subclasses, stats and traits'
            )
          }
          onClick={() => act('show_details', { title })}
        />
      )}
    </div>
  );
};

/** The classes the player can join a round in progress as, by department. */
export const LateJoin = () => {
  const { data } = useBackend<Data>();
  const { villains, duration, groups, greater_villains } = data;
  const options = useJsonAsset<ClassOption[]>('class_options.json');
  const [[width, height]] = useState(() =>
    adaptiveWindowSize(
      [SMALLEST_WIDTH, SMALLEST_HEIGHT],
      [screen.availWidth, screen.availHeight],
    ),
  );
  useAdaptiveScale(SMALLEST_WIDTH, SMALLEST_HEIGHT);

  return (
    <Window
      title={villains ? 'Villains' : 'Choose Class'}
      width={width}
      height={height}
    >
      <Window.Content>
        <Section
          fill
          scrollable
          title={
            <>
              Round Duration: <TimeDisplay auto="up" value={duration} />
            </>
          }
        >
          {!groups.length && (
            <NoticeBox>
              {villains
                ? 'There are no villain classes to join as.'
                : 'There is no class you can join as right now.'}
            </NoticeBox>
          )}
          <div className="LateJoin__columns">
            {groups.map((group) => (
              <fieldset
                key={group.name}
                className="LateJoin__group"
                style={{ borderColor: group.color }}
              >
                <legend style={{ color: group.color }}>{group.name}</legend>
                {group.classes.map((entry) => (
                  <ClassLine
                    key={entry.title}
                    entry={entry}
                    option={options?.find(({ title }) => title === entry.title)}
                    bold={group.name === 'Noblemen'}
                  />
                ))}
              </fieldset>
            ))}
          </div>
          {greater_villains && (
            <Box mt={1}>
              <Lines
                title="Greater villains (only admins see this):"
                lines={greater_villains.length ? greater_villains : ['None']}
              />
            </Box>
          )}
        </Section>
      </Window.Content>
    </Window>
  );
};
