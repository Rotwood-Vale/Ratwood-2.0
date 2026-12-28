import { useBackend } from 'tgui/backend';
import { Window } from 'tgui/layouts';
import { Box, NoticeBox, Section } from 'tgui-core/components';

type Data = {
  departments: { name: string; color: string; actors: string[] }[];
};

/** Who is in the round, by department. */
export const Actors = () => {
  const { data } = useBackend<Data>();
  const { departments } = data;

  return (
    <Window width={387} height={420}>
      <Window.Content>
        <Section fill scrollable>
          {!departments.length && <NoticeBox>Nobody is here yet.</NoticeBox>}
          {departments.map(({ name, color, actors }) => (
            <Box key={name} mb={1.5}>
              <Box
                bold
                fontSize={1.2}
                mb={0.5}
                textColor={color}
                style={{ borderBottom: '1px solid' }}
              >
                {name}
              </Box>
              {actors.map((actor, index) => (
                <Box key={index}>{actor}</Box>
              ))}
            </Box>
          ))}
        </Section>
      </Window.Content>
    </Window>
  );
};
