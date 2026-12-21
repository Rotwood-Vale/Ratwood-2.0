import { memo, type ReactNode } from 'react';
import { Box, DmIcon, Section } from 'tgui-core/components';

import { useBackend } from '../backend';
import { INK_SOFT } from './common/parchment';

// ---- Page shapes, built by encyclopedia_kinds.dm ----

/** An item or reagent on a page. Reagents have no icon. */
type EntryItem = {
  name: string;
  icon?: string;
  icon_state?: string;
  /** e.g. "2 x", "10 drams of", "3 parts". */
  amount?: string;
  /** Key of the entry that makes this, when there is one. */
  link?: string;
};

/** One line of a section. More than one item means any one of them will do. */
type EntryRow = {
  label?: string | null;
  items: EntryItem[];
  note?: string | null;
};

type EntrySection = {
  title: string;
  rows: EntryRow[];
  ordered?: boolean;
};

/**
 * Every page has a name and a kind. A recipe's page is structured; a written
 * guide's page is prose, its text sent as body_html.
 */
export type EntryPage = {
  name: string;
  /** The kind's label, e.g. "Crafting", "Smithing", "Potion" or "Guide". */
  kind: string;
  description?: string | null;
  sections?: EntrySection[];
  notes?: string[];
  results?: EntryItem[];
  food_info?: string[];
  /** Weapon or armour properties of a crafted item, as HTML from code. */
  extra_html?: string | null;
  /** A written guide's text, as HTML from code. */
  body_html?: string | null;
  used_in?: { name: string; key: string }[];
};

const PAGE_STYLES = `
  .recipe-detail h2 { border-bottom: 1px solid currentColor; padding-bottom: 4px; margin-bottom: 8px; }
  .recipe-detail h3,
  .recipe-detail .recipe-body h1,
  .recipe-detail .recipe-body h2 { font-size: 1.17em; border-bottom: 1px solid currentColor; padding-bottom: 4px; margin-top: 16px; margin-bottom: 8px; }
  .recipe-detail .recipe-body { line-height: 1.5; }
  .recipe-detail .recipe-desc { font-style: italic; margin-bottom: 12px; white-space: pre-line; }
  .recipe-detail ul, .recipe-detail ol { padding-left: 20px; }
  .recipe-detail li { margin: 4px 0; }
  .recipe-detail .icon { margin-right: 8px; vertical-align: middle; }
  .recipe-detail .toc-link { background: none; border: none; padding: 0; cursor: pointer; text-decoration: underline; color: inherit; font: inherit; }
`;

const InlineIcon = (props: { icon: string; icon_state?: string }) => (
  <span
    style={{
      display: 'inline-block',
      width: '32px',
      height: '32px',
      verticalAlign: 'middle',
      marginRight: '6px',
      flexShrink: 0,
    }}
  >
    <DmIcon
      icon={props.icon}
      icon_state={props.icon_state || ''}
      width={2}
      height={2}
    />
  </span>
);

/** A link that opens another entry. */
const EntryLink = (props: { entryKey: string; label: string }) => {
  const { act } = useBackend();
  return (
    <button
      type="button"
      className="toc-link"
      onClick={() => act('view_entry', { key: props.entryKey })}
    >
      {props.label}
    </button>
  );
};

const ItemLabel = (props: { item: EntryItem }) => {
  const { item } = props;
  return (
    <span>
      {!!item.icon && (
        <InlineIcon icon={item.icon} icon_state={item.icon_state} />
      )}
      {item.amount ? `${item.amount} ` : ''}
      {item.link ? (
        <EntryLink entryKey={item.link} label={item.name} />
      ) : (
        item.name
      )}
    </span>
  );
};

/** A titled list, drawn only when it has items. */
const ListBlock = (props: { title: string; items: ReactNode[] }) => {
  const { title, items } = props;
  if (items.length === 0) {
    return null;
  }
  return (
    <>
      <h3>{title}</h3>
      <ul>
        {items.map((item, i) => (
          <li key={i}>{item}</li>
        ))}
      </ul>
    </>
  );
};

const Row = (props: { row: EntryRow }) => {
  const { label, items, note } = props.row;
  const anyOf = items.length > 1;
  return (
    <>
      {!!label && `${label} `}
      {anyOf && 'any one of: '}
      {items.map((item, i) => (
        <span key={i}>
          <ItemLabel item={item} />
          {i < items.length - 1 ? ', ' : ''}
        </span>
      ))}
      {!!note && <span style={{ color: INK_SOFT }}> ({note})</span>}
    </>
  );
};

const PageSection = (props: { section: EntrySection }) => {
  const { title, rows, ordered } = props.section;
  const listItems = rows.map((row, i) => (
    <li key={i}>
      <Row row={row} />
    </li>
  ));
  return (
    <>
      <h3>{title}</h3>
      {ordered ? <ol>{listItems}</ol> : <ul>{listItems}</ul>}
    </>
  );
};

const EntryPageView = (props: { data: EntryPage }) => {
  const {
    name,
    kind,
    description,
    sections = [],
    notes = [],
    results = [],
    food_info = [],
    extra_html,
    body_html,
    used_in = [],
  } = props.data;

  return (
    <div className="recipe-detail">
      <h2>{name}</h2>
      <Box style={{ color: INK_SOFT, marginBottom: '8px' }}>{kind}</Box>
      {!!description && <p className="recipe-desc">{description}</p>}
      {!!body_html && (
        <Box
          className="recipe-body"
          dangerouslySetInnerHTML={{ __html: body_html }}
        />
      )}
      {sections.map((section, i) => (
        <PageSection key={i} section={section} />
      ))}
      <ListBlock
        title="Makes"
        items={results.map((item, i) => (
          <ItemLabel key={i} item={item} />
        ))}
      />
      <ListBlock title="How" items={notes} />
      <ListBlock title="As food" items={food_info} />
      {!!extra_html && <Box dangerouslySetInnerHTML={{ __html: extra_html }} />}
      <ListBlock
        title="Used in"
        items={used_in.map((entry) => (
          <EntryLink key={entry.key} entryKey={entry.key} label={entry.name} />
        ))}
      />
    </div>
  );
};

type Props = {
  page?: EntryPage | null;
  /** An item's stat card, drawn under the page. Nothing fills it yet. */
  statCard?: ReactNode;
};

export const EncyclopediaEntry = memo((props: Props) => {
  const { page, statCard } = props;

  if (!page) {
    return (
      <Section fill scrollable>
        <Box color="label" textAlign="center" mt={4}>
          Select an entry from the list to view details.
        </Box>
      </Section>
    );
  }

  return (
    <Section fill scrollable>
      <style>{PAGE_STYLES}</style>
      <Box style={{ textAlign: 'left', padding: '4px 8px 24px 8px' }}>
        <EntryPageView data={page} />
        {statCard}
      </Box>
    </Section>
  );
});
