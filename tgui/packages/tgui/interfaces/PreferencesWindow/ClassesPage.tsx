import type { ReactNode } from 'react';
import { useBackend } from 'tgui/backend';
import { Box, Button, Section, Stack, Tooltip } from 'tgui-core/components';
import { type BooleanLike, classes as classNames } from 'tgui-core/react';

import { ClassDescription } from '../common/ClassDescription';
import { LoadingNote } from './LoadingNote';
import { useJsonAsset } from './useJsonAsset';

export type ClassOption = {
  title: string;
  desc: string | null;
  department: string;
  /** Of the department. */
  color: string;
  /** Has a window with its subclasses, stats and traits. */
  has_details: BooleanLike;
};

type ClassState = {
  name: string;
  /** Index of LEVELS. */
  level: number;
  slots: number;
  /** Contribution points for playing it, 0 for none. */
  contribution: number;
  /** What the player lacks to pick it, one line each. */
  needs: string[];
  banned: BooleanLike;
  /** The player's quality only allows Low. */
  low_only: BooleanLike;
};

type VillainRole = {
  role: string;
  name: string;
  enabled: BooleanLike;
  /** What the player lacks to turn it on, one line each. */
  needs: string[];
  banned: BooleanLike;
};

export type ClassData = {
  /** By title. */
  classes: Record<string, ClassState>;
  random_class: BooleanLike;
  /** The class played last round, which can't be played again yet. */
  last_class: string | null;
  /** Special roles given to players of any class. */
  roles: VillainRole[];
  /** Only sent to admins. */
  greater_villains: string[] | null;
};

const LEVELS = [
  { label: 'Never', color: '#8c807a' },
  { label: 'Low', color: '#d99a4e' },
  { label: 'Medium', color: '#7fae62' },
  { label: 'High', color: '#8f9be0' },
];
const LOW = 1;
const VILLAIN_COLOR = '#c0504d';

/** One line of a column: a name, and what is chosen for it. */
const Row = (props: {
  name: string;
  desc?: string | null;
  tooltip?: ReactNode;
  needs: string[];
  banned: BooleanLike;
  /** The title or role to look the ban up by. */
  banRole: string;
  onOpen?: () => void;
  /** The button with the choice. Left out while the row is blocked and nothing is chosen. */
  children: ReactNode;
}) => {
  const { name, desc, tooltip, needs, banned, banRole, onOpen, children } =
    props;
  const blocked = !!needs.length;
  const { act } = useBackend();
  const content = (
    <ClassDescription needs={needs} desc={desc}>
      {tooltip}
    </ClassDescription>
  );
  const label = (
    <Box
      as="span"
      className={classNames([
        'PreferencesWindow__className',
        blocked && 'PreferencesWindow__className--blocked',
      ])}
    >
      {onOpen ? (
        <Button color="transparent" onClick={onOpen}>
          {name}
        </Button>
      ) : (
        name
      )}
    </Box>
  );
  return (
    <div className="PreferencesWindow__class">
      <Tooltip position="bottom" content={content}>
        {label}
      </Tooltip>
      {banned ? (
        <Button color="bad" onClick={() => act('show_ban', { role: banRole })}>
          Banned
        </Button>
      ) : (
        children || (
          <Button
            disabled
            icon="lock"
            tooltip={content}
            aria-label={`${name}: ${needs.join(' ')}`}
          />
        )
      )}
    </div>
  );
};

const ClassRow = (props: { option: ClassOption; state: ClassState }) => {
  const { option, state } = props;
  const { act } = useBackend();
  const { title, desc, has_details } = option;
  const { name, level, slots, contribution, needs, banned, low_only } = state;
  const blocked = !!needs.length;
  const choices = blocked ? 1 : low_only ? LOW + 1 : LEVELS.length;
  const current = LEVELS[level] ?? LEVELS[0];
  const choose = (next: number) =>
    act('choose_class_level', { title, level: next });
  return (
    <Row
      name={name}
      desc={desc}
      needs={needs}
      banned={banned}
      banRole={title}
      tooltip={
        <>
          <Box color="label" mt={0.5}>
            Slots: {slots < 0 ? 'unlimited' : slots}
            {contribution > 0 && `, RCP: +${contribution}`}
          </Box>
          {!!low_only && (
            <Box color="average">Your PQ is too low to set this above Low.</Box>
          )}
        </>
      }
      onOpen={
        has_details ? () => act('show_class_details', { title }) : undefined
      }
    >
      {(!blocked || level > 0) && (
        <Button
          aria-label={`${name}: ${current.label}`}
          textColor={current.color}
          bold={level > 0}
          onClick={() => choose(level + 1 < choices ? level + 1 : 0)}
          onContextMenu={(event) => {
            event.preventDefault();
            choose(level > 0 && !blocked ? level - 1 : choices - 1);
          }}
        >
          {current.label}
        </Button>
      )}
    </Row>
  );
};

const Group = (props: {
  title: string;
  color: string;
  children: ReactNode;
}) => (
  <div className="PreferencesWindow__classGroup">
    <div
      className="PreferencesWindow__classHeading"
      style={{ borderColor: props.color, color: props.color }}
    >
      {props.title}
    </div>
    {props.children}
  </div>
);

/** How much the player wants each class, by department, and which villain roles they accept. */
export const ClassesPage = (props: { data: ClassData | null }) => {
  const { data } = props;
  const { act } = useBackend();
  const options = useJsonAsset<ClassOption[]>('class_options.json');
  if (!data || !options) {
    return (
      <Section fill>
        <LoadingNote>The classes are loading...</LoadingNote>
      </Section>
    );
  }
  const { classes, random_class, last_class, roles, greater_villains } = data;
  const offered = options.filter((option) => classes[option.title]);
  const departments = Object.entries(
    Object.fromEntries(
      offered.map((option) => [option.department, option.color]),
    ),
  );

  return (
    <Section
      fill
      scrollable
      title="Classes"
      buttons={
        <Button.Confirm icon="trash" onClick={() => act('reset_classes')}>
          Set all to Never
        </Button.Confirm>
      }
    >
      <Stack align="center" wrap mb={1}>
        <Stack.Item>If my classes are taken</Stack.Item>
        <Stack.Item>
          <Button
            selected={!random_class}
            onClick={() => act('choose_jobless_role', { random: false })}
          >
            Return to lobby
          </Button>
          <Button
            selected={!!random_class}
            onClick={() => act('choose_jobless_role', { random: true })}
          >
            Pick another
          </Button>
        </Stack.Item>
        <Stack.Item grow />
        {last_class && (
          <Stack.Item>
            <Button
              icon="rotate-left"
              tooltip={`You played ${last_class} last time.`}
              onClick={() => act('reset_last_class')}
            >
              Play {last_class} again (2 Triumphs)
            </Button>
          </Stack.Item>
        )}
      </Stack>
      <div className="PreferencesWindow__classColumns">
        {departments.map(([department, color]) => (
          <Group key={department} title={department} color={color}>
            {offered
              .filter((option) => option.department === department)
              .map((option) => (
                <ClassRow
                  key={option.title}
                  option={option}
                  state={classes[option.title]}
                />
              ))}
          </Group>
        ))}
        <Group title="Special Roles" color={VILLAIN_COLOR}>
          {roles.map(({ role, name, enabled, needs, banned }) => (
            <Row
              key={role}
              name={name}
              tooltip="You may be given this role while you play your class."
              needs={needs}
              banned={banned}
              banRole={role}
            >
              {(!needs.length || !!enabled) && (
                <Button
                  aria-label={`${name}: ${enabled ? 'On' : 'Off'}`}
                  textColor={LEVELS[enabled ? 2 : 0].color}
                  bold={!!enabled}
                  onClick={() => act('toggle_villain_role', { role })}
                >
                  {enabled ? 'On' : 'Off'}
                </Button>
              )}
            </Row>
          ))}
        </Group>
        {greater_villains && (
          <Group title="Greater Villains (Admins)" color={VILLAIN_COLOR}>
            {greater_villains.length
              ? greater_villains.map((villain) => (
                  <div key={villain}>{villain}</div>
                ))
              : 'None.'}
          </Group>
        )}
      </div>
    </Section>
  );
};
