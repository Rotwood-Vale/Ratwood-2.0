import { useBackend } from 'tgui/backend';
import { Window } from 'tgui/layouts';
import {
  Box,
  Button,
  Divider,
  Section,
  TimeDisplay,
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
  departments: Department[];
};

const BONUSES = [
  '20 mammons in a stashed pouch',
  'Full Hydration',
  'Great Meal bonus',
  '+1 Triumph',
];

/** The countdown to the round and who is ready for it. */
export const LobbyStatus = () => {
  const { data } = useBackend<Data>();
  const { time_left, total_ready, ready, departments } = data;

  return (
    <Window title="Lobby" width={330} height={430} canClose={false}>
      <Window.Content>
        <Section fill scrollable>
          <Box textAlign="center">
            <Box>
              Time To Start:{' '}
              {time_left < 0 ? (
                'DELAYED'
              ) : (
                <TimeDisplay
                  auto="down"
                  value={time_left * 10}
                  format={(left) => `${left / 10}s`}
                />
              )}
            </Box>
            <Box>Total players ready: {total_ready}</Box>
            <Box color={ready ? 'good' : 'label'}>
              {ready ? 'Ready Bonus!' : 'No bonus! Ready up!'}
            </Box>
            <Button
              mt={0.5}
              tooltip={
                <>
                  Ready up before the round starts to gain:
                  {BONUSES.map((bonus) => (
                    <Box key={bonus}>{bonus}</Box>
                  ))}
                </>
              }
            >
              What is the Bonus(?)
            </Button>
            <Box bold mt={1}>
              Classes:
            </Box>
          </Box>
          <Divider />
          {departments.map((department) => (
            <Box key={department.name} mb={1}>
              <Box
                bold
                my={0.5}
                textAlign="center"
                textColor={department.color}
              >
                ----- {department.name} -----
              </Box>
              {department.classes.map(({ name, players }) => (
                <Box key={name}>
                  <b>{name}</b> ({players.length}) - {players.join(', ')}
                </Box>
              ))}
            </Box>
          ))}
        </Section>
      </Window.Content>
    </Window>
  );
};
