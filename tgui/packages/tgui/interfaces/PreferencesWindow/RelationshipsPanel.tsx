import { type ReactNode, useState } from 'react';
import { useBackend } from 'tgui/backend';
import { Box, Button, Section, Stack, TextArea } from 'tgui-core/components';
import type { BooleanLike } from 'tgui-core/react';

import {
  type PreferenceCategory,
  PreferenceCategoryPanel,
  type PreferenceValues,
} from '../common/preferences';
import { LoadingNote } from './LoadingNote';

/** Match the limits in relationship_board.dm. */
const MAX_AD_LENGTH = 300;
const MAX_REQUEST_LENGTH = 200;

type Person = {
  /** Stands for the character in actions. */
  token: string;
  name: string;
  species: string;
  pronouns: string;
  headshot: string | null;
  relations: string[];
  text: string;
};

type Link = {
  token: string;
  name: string;
  role: string;
  /** Turned off by either side. */
  disabled: BooleanLike;
  disabled_by_me: BooleanLike;
};

export type RelationshipBoard = {
  /** Answers to this character's ad. */
  requests: Person[];
  links: Link[];
  ad: Person | null;
  /** The ads this character may answer. */
  ads: (Person & { requested: BooleanLike })[];
  /** How many players this one has blocked. */
  blocked: number;
};

const useBoardAct = () => {
  const { act } = useBackend();
  return (action: string, params?: object) =>
    act('relationship', { ...params, act: action });
};

const PersonCard = (props: {
  person: Person;
  label: string;
  actions: ReactNode;
  children?: ReactNode;
}) => {
  const { person, label, actions, children } = props;
  const boardAct = useBoardAct();
  return (
    <Box className="PreferencesWindow__person">
      <Stack>
        {person.headshot && (
          <Stack.Item>
            <img src={person.headshot} alt="" loading="lazy" />
          </Stack.Item>
        )}
        <Stack.Item grow basis={0}>
          <b>{person.name}</b>
          <Box color="label">
            {person.species}, {person.pronouns}
          </Box>
          <Box>
            {label}: <b>{person.relations.join(', ')}</b>
          </Box>
          {person.text && <Box italic>{person.text}</Box>}
        </Stack.Item>
      </Stack>
      <Box mt={0.5}>
        <Button
          icon="user"
          onClick={() => boardAct('view', { token: person.token })}
        >
          View Character
        </Button>
        {actions}
      </Box>
      {children}
    </Box>
  );
};

/** Relationships to tick and a message, for posting an ad or answering one. */
const MessageForm = (props: {
  options: string[];
  /** Only one relationship can be ticked. */
  single?: boolean;
  relations: string[];
  text: string;
  maxLength: number;
  submitLabel: string;
  onSubmit: (relations: string[], text: string) => void;
  onCancel: () => void;
}) => {
  const { options, single, maxLength, submitLabel, onSubmit, onCancel } = props;
  const [relations, setRelations] = useState(props.relations);
  const [text, setText] = useState(props.text);

  const toggle = (relation: string) => {
    if (single) {
      setRelations([relation]);
    } else if (relations.includes(relation)) {
      setRelations(relations.filter((entry) => entry !== relation));
    } else {
      setRelations([...relations, relation]);
    }
  };

  return (
    <Box mt={0.5}>
      {options.map((relation) => (
        <Button.Checkbox
          key={relation}
          checked={relations.includes(relation)}
          onClick={() => toggle(relation)}
        >
          {relation}
        </Button.Checkbox>
      ))}
      <TextArea
        fluid
        my={0.5}
        height="5rem"
        maxLength={maxLength}
        placeholder="Anything else they should know?"
        value={text}
        onChange={setText}
      />
      <Button
        icon="check"
        disabled={!relations.length}
        onClick={() => onSubmit(relations, text)}
      >
        {submitLabel}
      </Button>
      <Button icon="times" onClick={onCancel}>
        Cancel
      </Button>
    </Box>
  );
};

const Requests = (props: { requests: Person[] }) => {
  const boardAct = useBoardAct();
  return (
    <Section title={`Requests (${props.requests.length})`}>
      {props.requests.map((person) => {
        const { token } = person;
        return (
          <PersonCard
            key={token}
            person={person}
            label="Wants to be your"
            actions={
              <>
                <Button
                  icon="check"
                  selected
                  onClick={() => boardAct('accept', { token })}
                >
                  Accept
                </Button>
                <Button
                  icon="times"
                  onClick={() => boardAct('decline', { token })}
                >
                  Decline
                </Button>
                <Button.Confirm
                  icon="ban"
                  confirmContent="Block this player?"
                  onClick={() => boardAct('block', { token })}
                >
                  Decline and Block
                </Button.Confirm>
              </>
            }
          />
        );
      })}
    </Section>
  );
};

const Links = (props: { links: Link[]; blocked: number }) => {
  const { links, blocked } = props;
  const boardAct = useBoardAct();
  return (
    <Section
      title="Your Relationships"
      buttons={
        blocked > 0 && (
          <Button.Confirm onClick={() => boardAct('unblock_all')}>
            Clear Blocked Players ({blocked})
          </Button.Confirm>
        )
      }
    >
      {!links.length && 'None yet. Answer an ad below, or post your own.'}
      {links.map((link) => (
        <Stack key={link.token} align="center" mb={0.5}>
          <Stack.Item grow basis={0}>
            <b>{link.name}</b>, {link.role}
            {!!link.disabled && (
              <Box as="span" color="label">
                {link.disabled_by_me ? ' (off)' : ' (turned off by them)'}
              </Box>
            )}
          </Stack.Item>
          <Stack.Item>
            <Button
              tooltip="A relationship that is off is kept, but does nothing when you spawn."
              tooltipPosition="bottom"
              onClick={() => boardAct('toggle_link', { token: link.token })}
            >
              {link.disabled_by_me ? 'Turn On' : 'Turn Off'}
            </Button>
            <Button.Confirm
              ml={0.5}
              icon="trash"
              confirmContent="Remove?"
              onClick={() => boardAct('unlink', { token: link.token })}
            >
              Remove
            </Button.Confirm>
          </Stack.Item>
        </Stack>
      ))}
    </Section>
  );
};

const YourAd = (props: { ad: Person | null; relationOptions: string[] }) => {
  const { ad, relationOptions } = props;
  const boardAct = useBoardAct();
  const [editing, setEditing] = useState(false);
  return (
    <Section
      title="Your Ad"
      buttons={
        !ad &&
        !editing && (
          <Button icon="plus" onClick={() => setEditing(true)}>
            Post Ad
          </Button>
        )
      }
    >
      {editing ? (
        <MessageForm
          options={relationOptions}
          relations={ad?.relations ?? []}
          text={ad?.text ?? ''}
          maxLength={MAX_AD_LENGTH}
          submitLabel={ad ? 'Update' : 'Post'}
          onSubmit={(relations, text) => {
            boardAct('post', { relations, text });
            setEditing(false);
          }}
          onCancel={() => setEditing(false)}
        />
      ) : ad ? (
        <PersonCard
          person={ad}
          label="Looking for"
          actions={
            <>
              <Button icon="pen" onClick={() => setEditing(true)}>
                Edit
              </Button>
              <Button.Confirm icon="trash" onClick={() => boardAct('unpost')}>
                Take Down
              </Button.Confirm>
            </>
          }
        />
      ) : (
        'Post an ad to let others ask to be related to this character.'
      )}
    </Section>
  );
};

const Board = (props: { ads: RelationshipBoard['ads'] }) => {
  const { ads } = props;
  const boardAct = useBoardAct();
  const [answering, setAnswering] = useState<string | null>(null);
  return (
    <Section title={`Board (${ads.length})`}>
      {!ads.length && 'No matching ads right now.'}
      {ads.map((person) => {
        const { token, relations, requested } = person;
        return (
          <PersonCard
            key={token}
            person={person}
            label="Looking for"
            actions={
              requested ? (
                <Button
                  icon="undo"
                  onClick={() => boardAct('withdraw', { token })}
                >
                  Withdraw Request
                </Button>
              ) : (
                answering !== token && (
                  <Button icon="envelope" onClick={() => setAnswering(token)}>
                    Send Request
                  </Button>
                )
              )
            }
          >
            {answering === token && !requested && (
              <MessageForm
                single
                options={relations}
                relations={relations.length === 1 ? relations : []}
                text=""
                maxLength={MAX_REQUEST_LENGTH}
                submitLabel="Send"
                onSubmit={([relation], text) => {
                  boardAct('request', { token, relation, text });
                  setAnswering(null);
                }}
                onCancel={() => setAnswering(null)}
              />
            )}
          </PersonCard>
        );
      })}
    </Section>
  );
};

/** The live board of relationship ads, with this character's own ad, requests, relationships and matching settings. */
export const RelationshipsPanel = (props: {
  category: PreferenceCategory;
  values: PreferenceValues;
  /** Null until the server has sent it. */
  board: RelationshipBoard | null;
  relationOptions: string[];
}) => {
  const { category, values, board, relationOptions } = props;
  const matches = values.random_match;
  const wantsPartner =
    Array.isArray(matches) &&
    (matches.includes('Spouse') || matches.includes('Lover'));

  /** Leaves out the settings that do nothing right now. */
  const isUsed = (key: string) =>
    (key !== 'random_match' && key !== 'gender_choice') ||
    (!!values.random_match_on && (key === 'random_match' || wantsPartner));

  return (
    <>
      {board && (
        <>
          {board.requests.length > 0 && <Requests requests={board.requests} />}
          <Links links={board.links} blocked={board.blocked} />
          <YourAd ad={board.ad} relationOptions={relationOptions} />
        </>
      )}
      <PreferenceCategoryPanel
        category={{
          ...category,
          groups: category.groups.map((group) => ({
            ...group,
            entries: group.entries.filter((entry) => isUsed(entry.key)),
          })),
        }}
        values={values}
      />
      {board ? (
        <Board ads={board.ads} />
      ) : (
        <LoadingNote>The board is loading.</LoadingNote>
      )}
    </>
  );
};
