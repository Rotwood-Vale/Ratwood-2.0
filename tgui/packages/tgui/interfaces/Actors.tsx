import { useState } from 'react';
import { useBackend } from 'tgui/backend';
import { Window } from 'tgui/layouts';
import { Input, NoticeBox, Section, Stack } from 'tgui-core/components';
import { createSearch } from 'tgui-core/string';

type Actor = {
  name: string;
  species: string | null;
  title: string;
  /** Place of the class in its department, lowest first. */
  order: number;
};

type Data = {
  departments: { name: string; color: string; actors: Actor[] }[];
};

/** Who is in the round, by department. */
export const Actors = () => {
  const { data } = useBackend<Data>();
  const { departments } = data;
  const [query, setQuery] = useState('');

  const matches = createSearch(
    query,
    ({ name, species, title }: Actor) => `${name} ${title} ${species ?? ''}`,
  );
  const found = departments
    .map((department) => ({
      ...department,
      actors: department.actors
        .filter(matches)
        .sort((a, b) => a.order - b.order || a.name.localeCompare(b.name)),
    }))
    .filter(({ actors }) => actors.length);
  const total = departments.reduce((sum, { actors }) => sum + actors.length, 0);

  return (
    <Window width={520} height={620}>
      <Window.Content>
        <Stack vertical fill>
          <Stack.Item>
            <Stack align="center">
              <Stack.Item grow>
                <Input
                  autoFocus
                  fluid
                  placeholder="Search by name, class or species..."
                  value={query}
                  onChange={setQuery}
                />
              </Stack.Item>
              <Stack.Item color="label">
                {total} {total === 1 ? 'person' : 'people'}
              </Stack.Item>
            </Stack>
          </Stack.Item>
          <Stack.Item grow>
            <Section fill scrollable>
              {!found.length && (
                <NoticeBox>
                  {total ? 'Nobody like that is here.' : 'Nobody is here yet.'}
                </NoticeBox>
              )}
              {found.map(({ name, color, actors }) => (
                <fieldset
                  key={name}
                  className="People__group"
                  style={{ borderColor: color }}
                >
                  <legend style={{ color }}>
                    {name} ({actors.length})
                  </legend>
                  {actors.map((actor, index) => (
                    <div key={index} className="People__actor">
                      <b>{actor.name}</b>
                      <span>{actor.title}</span>
                      <span className="People__detail">{actor.species}</span>
                    </div>
                  ))}
                </fieldset>
              ))}
            </Section>
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};
