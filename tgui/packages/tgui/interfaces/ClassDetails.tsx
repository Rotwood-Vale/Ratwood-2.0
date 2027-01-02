import { type ReactNode, useState } from 'react';
import { useBackend } from 'tgui/backend';
import { Window } from 'tgui/layouts';
import { Box, LabeledList, Section, Stack, Tabs } from 'tgui-core/components';

type Stat = { name: string; value: number };

type Perks = {
  stats: Stat[];
  /** The highest each stat can be at spawn. */
  stat_limits: Stat[];
  /** The descriptions contain HTML from the server. */
  traits: { name: string; desc: string | null }[];
};

type Subclass = {
  name: string;
  /** Contains HTML from the server. */
  desc: string | null;
  /** Contains HTML from the server. */
  context: string | null;
  perks: Perks;
  skills: { name: string; level: string }[];
  languages: string[];
  stashed_items: string[];
};

type Data = {
  title: string;
  /** What the class has, whatever its subclass. */
  shared: Perks;
  subclasses: Subclass[];
  /** Shown instead of everything else, for a class that keeps its secrets. Contains HTML from the server. */
  riddle?: string;
};

const Heading = (props: { children: ReactNode }) => (
  <Box bold color="label" mt={1.5} mb={0.5}>
    {props.children}
  </Box>
);

const PerkList = (props: Perks) => {
  const { stats, stat_limits, traits } = props;
  return (
    <>
      {!!stats.length && (
        <>
          <Heading>Stats</Heading>
          <Stack wrap>
            {stats.map(({ name, value }) => (
              <Stack.Item key={name} mr={1}>
                {name}{' '}
                <Box as="span" bold color={value < 0 ? 'bad' : 'good'}>
                  {value > 0 && '+'}
                  {value}
                </Box>
              </Stack.Item>
            ))}
          </Stack>
        </>
      )}
      {!!stat_limits.length && (
        <>
          <Heading>Stat Limits</Heading>
          {stat_limits.map(({ name, value }) => `${name} ${value}`).join(', ')}
          <Box color="label" italic>
            You can&apos;t spawn with more than this, whatever your statpack or
            species.
          </Box>
        </>
      )}
      {!!traits.length && (
        <>
          <Heading>Traits</Heading>
          {traits.map(({ name, desc }) => (
            <Box key={name} mb={0.5}>
              <b>{name}</b>
              {desc && (
                <Box color="label" dangerouslySetInnerHTML={{ __html: desc }} />
              )}
            </Box>
          ))}
        </>
      )}
    </>
  );
};

const SubclassPage = (props: Subclass) => {
  const { name, desc, context, perks, skills, languages, stashed_items } =
    props;
  return (
    <Section title={name}>
      {desc && <Box italic dangerouslySetInnerHTML={{ __html: desc }} />}
      {context && (
        <Box
          mt={1}
          color="average"
          dangerouslySetInnerHTML={{ __html: context }}
        />
      )}
      <PerkList {...perks} />
      <Heading>Notable Skills</Heading>
      {skills.length ? (
        <LabeledList>
          {skills.map((skill) => (
            <LabeledList.Item key={skill.name} label={skill.name}>
              {skill.level}
            </LabeledList.Item>
          ))}
        </LabeledList>
      ) : (
        'None'
      )}
      {!!languages.length && (
        <>
          <Heading>Languages</Heading>
          {languages.join(', ')}
        </>
      )}
      {!!stashed_items.length && (
        <>
          <Heading>Stashed Items</Heading>
          {stashed_items.join(', ')}
        </>
      )}
    </Section>
  );
};

/** What a class and its subclasses are good at. */
export const ClassDetails = () => {
  const { data } = useBackend<Data>();
  const { title, shared, subclasses, riddle } = data;
  const [selected, setSelected] = useState(0);
  const hasShared = Object.values(shared).some((perks) => perks.length);

  return (
    <Window width={subclasses.length > 1 ? 640 : 475} height={550}>
      <Window.Content>
        {riddle ? (
          <Section className="ReadingText" fill textAlign="center">
            <Box dangerouslySetInnerHTML={{ __html: riddle }} />
          </Section>
        ) : (
          <Stack fill>
            {subclasses.length > 1 && (
              <Stack.Item width={14}>
                <Section fill scrollable title="Subclasses">
                  <Tabs vertical>
                    {subclasses.map(({ name }, index) => (
                      <Tabs.Tab
                        key={index}
                        selected={index === selected}
                        onClick={() => setSelected(index)}
                      >
                        {name}
                      </Tabs.Tab>
                    ))}
                  </Tabs>
                </Section>
              </Stack.Item>
            )}
            <Stack.Item grow basis={0}>
              <Section key={selected} className="ReadingText" fill scrollable>
                {!!subclasses.length && (
                  <SubclassPage {...subclasses[selected]} />
                )}
                {hasShared && (
                  <Section
                    title={
                      subclasses.length > 1 ? `Every ${title}` : `${title}`
                    }
                  >
                    <PerkList {...shared} />
                  </Section>
                )}
                <Box color="label" italic mt={1}>
                  This is not everything. Many classes have other quirks and
                  skills that define them.
                </Box>
              </Section>
            </Stack.Item>
          </Stack>
        )}
      </Window.Content>
    </Window>
  );
};
