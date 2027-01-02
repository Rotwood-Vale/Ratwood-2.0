import { type CSSProperties, useState } from 'react';
import { useBackend } from 'tgui/backend';
import { Window } from 'tgui/layouts';
import {
  Box,
  Button,
  Input,
  NoticeBox,
  Section,
  Stack,
} from 'tgui-core/components';
import { capitalizeFirst, createSearch } from 'tgui-core/string';

type Person = {
  name: string;
  /** Color of their voice, without the #. */
  color: string;
  title: string;
  species: string | null;
  gender: string;
  age: string;
  house: string | null;
  /** Mark of a secret allegiance the player can recognize. */
  heresy: string | null;
  /** Color of their social rank, if the player can tell it. */
  rank_color: string | null;
};

type Data = { people: Person[] };

/** Everyone the player's character knows. */
export const KnownPeople = () => {
  const { act, data } = useBackend<Data>();
  const { people } = data;
  const [query, setQuery] = useState('');

  const found = people.filter(
    createSearch(
      query,
      ({ name, title, species, gender, age, house }: Person) =>
        `${name} ${title} ${species ?? ''} ${gender} ${age} ${house ? `House ${house}` : ''}`,
    ),
  );

  return (
    <Window width={400} height={560}>
      <Window.Content>
        <Stack vertical fill>
          <Stack.Item>
            <Stack align="center">
              <Stack.Item grow>
                <Input
                  autoFocus
                  fluid
                  placeholder="Search by name, class, house..."
                  value={query}
                  onChange={setQuery}
                />
              </Stack.Item>
              <Stack.Item color="label">
                {people.length} {people.length === 1 ? 'person' : 'people'}
              </Stack.Item>
            </Stack>
          </Stack.Item>
          <Stack.Item grow>
            <Section fill scrollable>
              {!found.length && (
                <NoticeBox>
                  {people.length
                    ? "I don't know anyone like that."
                    : "I don't know anyone."}
                </NoticeBox>
              )}
              {found.map((person) => (
                <div key={person.name} className="People__person">
                  <b
                    className="People__voice"
                    style={{ '--voice': `#${person.color}` } as CSSProperties}
                  >
                    {person.name}
                  </b>
                  {!!person.rank_color && (
                    <Button
                      className="People__rank"
                      color="transparent"
                      textColor={person.rank_color}
                      tooltip={
                        person.house
                          ? 'Tells their standing and family in chat'
                          : 'Tells their standing in chat'
                      }
                      onClick={() => act('standing', { name: person.name })}
                    >
                      {person.house ? '⛯' : '⛭'}
                    </Button>
                  )}
                  {!!person.heresy && (
                    <Box inline bold ml={0.75} textColor="#f1d669">
                      {person.heresy}
                    </Box>
                  )}
                  <div>
                    {capitalizeFirst(person.title)}
                    {!!person.house && `, House ${person.house}`}
                  </div>
                  <div className="People__detail">
                    {[person.species, person.gender, person.age]
                      .filter(Boolean)
                      .join(', ')}
                  </div>
                </div>
              ))}
            </Section>
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};
