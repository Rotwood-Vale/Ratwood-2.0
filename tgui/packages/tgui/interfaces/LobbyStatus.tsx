import type { ReactNode } from 'react';
import { useBackend } from 'tgui/backend';
import { Window } from 'tgui/layouts';
import {
  Box,
  Section,
  Stack,
  TimeDisplay,
  Tooltip,
} from 'tgui-core/components';
import type { BooleanLike } from 'tgui-core/react';

type Department = {
  name: string;
  color: string;
  /** The classes readied characters want most, and those characters. */
  classes: { name: string; players: string[] }[];
};

type Data = {
  /** Seconds until the round starts, negative while the start is delayed. Only sent when something changes, the window counts down by itself. */
  time_left: number;
  total_ready: number;
  ready: BooleanLike;
  /** The name of the player's own character, to point it out. */
  character: string;
  departments: Department[];
};

const BONUSES = [
  '20 mammons in a stashed pouch',
  'Full Hydration',
  'Great Meal bonus',
  '+1 Triumph',
];

/** A caption with its value below. */
const Stat = (props: { label: string; children: ReactNode }) => (
  <Stack.Item grow basis={0}>
    <Box color="label">{props.label}</Box>
    <Box className="LobbyStatus__value">{props.children}</Box>
  </Stack.Item>
);

/** The countdown to the round and whether the player is ready for it. */
const Status = () => {
  const { data } = useBackend<Data>();
  const { time_left, total_ready, ready } = data;

  return (
    <Section>
      <Stack textAlign="center">
        <Stat label="Time to start">
          {time_left < 0 ? (
            'Delayed'
          ) : (
            <TimeDisplay
              auto="down"
              value={time_left * 10}
              format={(left) => `${left / 10}s`}
            />
          )}
        </Stat>
        <Stat label="Players ready">{total_ready}</Stat>
        <Stat label="Ready bonus">
          <Tooltip
            content={
              <>
                Ready up before the round starts to gain:
                {BONUSES.map((bonus) => (
                  <Box key={bonus}>{bonus}</Box>
                ))}
              </>
            }
          >
            <Box inline color={ready ? 'good' : 'bad'}>
              {ready ? 'Yes' : 'No'}
            </Box>
          </Tooltip>
        </Stat>
      </Stack>
    </Section>
  );
};

const DepartmentList = (props: { department: Department }) => {
  const { name, color, classes } = props.department;
  const { data } = useBackend<Data>();

  return (
    <>
      <div
        className="LobbyStatus__heading"
        style={{ color: `color-mix(in oklab, ${color} 65%, white)` }}
      >
        {name} (
        {classes.reduce((total, { players }) => total + players.length, 0)})
      </div>
      {classes.map(({ name, players }) => (
        <div key={name} className="LobbyStatus__class">
          <Box color="label">
            {name} ({players.length})
          </Box>
          <div>
            {players.map((player, index) => (
              <span key={index}>
                <span className="LobbyStatus__name">
                  <span
                    className={
                      player === data.character ? 'LobbyStatus__own' : undefined
                    }
                  >
                    {player}
                  </span>
                  {index < players.length - 1 && ','}
                </span>{' '}
              </span>
            ))}
          </div>
        </div>
      ))}
    </>
  );
};

/** The countdown to the round and who is ready for it. */
export const LobbyStatus = () => {
  const { data } = useBackend<Data>();
  const { departments } = data;

  return (
    <Window title="Lobby" width={540} height={600} canClose={false}>
      <Window.Content>
        <Stack fill vertical>
          <Stack.Item>
            <Status />
          </Stack.Item>
          <Stack.Item grow>
            <Section fill scrollable>
              {!departments.length && (
                <Box color="label" textAlign="center">
                  Nobody has readied up yet.
                </Box>
              )}
              <div className="LobbyStatus__list">
                {departments.map((department) => (
                  <DepartmentList
                    key={department.name}
                    department={department}
                  />
                ))}
              </div>
            </Section>
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};
