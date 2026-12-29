import { type CSSProperties, useCallback } from 'react';
import { Box, Section, Stack } from 'tgui-core/components';

import { useBackend } from '../backend';
import { Window } from '../layouts';
import {
  INK,
  INK_FAINT,
  INK_SOFT,
  rulerStyle,
  SERIF,
  titleStyle,
} from './common/parchment';
import { EncyclopediaEntry, type EntryPage } from './EncyclopediaEntry';
import { EncyclopediaSidebar, type SidebarEntry } from './EncyclopediaSidebar';

const TITLE = 'Encyclopedia Grimoria';

const ROMAN = [
  '',
  'I',
  'II',
  'III',
  'IV',
  'V',
  'VI',
  'VII',
  'VIII',
  'IX',
  'X',
  'XI',
  'XII',
  'XIII',
  'XIV',
  'XV',
  'XVI',
  'XVII',
  'XVIII',
  'XIX',
  'XX',
];

const chapterRowStyle: CSSProperties = {
  display: 'flex',
  alignItems: 'baseline',
  gap: '14px',
  width: '100%',
  textAlign: 'left',
  background: 'transparent',
  border: 'none',
  borderBottom: `1px dashed ${INK_FAINT}`,
  padding: '10px 12px',
  fontFamily: SERIF,
  fontSize: '17px',
  color: INK,
  cursor: 'pointer',
  whiteSpace: 'normal',
  lineHeight: 1.35,
};

const chapterNumeralStyle: CSSProperties = {
  color: INK_SOFT,
  minWidth: '48px',
  textAlign: 'right',
  flexShrink: 0,
};

const libraryHeadingStyle: CSSProperties = {
  fontFamily: SERIF,
  fontSize: '20px',
  fontWeight: 'bold',
  color: INK,
  textAlign: 'center',
  letterSpacing: '2px',
  marginTop: '20px',
  marginBottom: '8px',
};

type ChapterLink = {
  name: string;
  key: string;
};

/** A part of the contents page, e.g. "Guides". */
type LibrarySection = {
  name: string;
  chapters: ChapterLink[];
};

type ChapterContents = {
  entries: SidebarEntry[];
  /** In display order. */
  categories: string[];
};

type EncyclopediaData = {
  library_sections: LibrarySection[];
  chapters: Record<string, ChapterContents>;
  /** Key of the open Chapter, or null on the contents page. */
  chapter: string | null;
  chapter_name: string | null;
  /** The category shown, or null for every category. */
  category: string | null;
  entry: string | null;
  page: EntryPage | null;
};

export const Encyclopedia = () => {
  const { data } = useBackend<EncyclopediaData>();

  return (
    <Window
      width={1150}
      height={810}
      theme="parchment"
      title={data.chapter_name ? `${TITLE} - ${data.chapter_name}` : TITLE}
    >
      <Window.Content>
        {data.chapter ? <ChapterPage /> : <LibraryPage />}
      </Window.Content>
    </Window>
  );
};

const ChapterList = (props: { section: LibrarySection }) => {
  const { act } = useBackend<EncyclopediaData>();
  const { name, chapters } = props.section;
  return (
    <>
      <Box style={libraryHeadingStyle}>{name}</Box>
      <Box
        style={{
          display: 'grid',
          gridTemplateColumns: '1fr 1fr',
          columnGap: '36px',
        }}
      >
        {chapters.map((chapter, idx) => (
          <button
            key={chapter.key}
            type="button"
            className="toc-link"
            style={chapterRowStyle}
            onClick={() => act('open_chapter', { chapter: chapter.key })}
          >
            <span style={chapterNumeralStyle}>{ROMAN[idx + 1]}.</span>
            <span>{chapter.name}</span>
          </button>
        ))}
      </Box>
    </>
  );
};

const LibraryPage = () => {
  const { data } = useBackend<EncyclopediaData>();
  const { library_sections = [] } = data;

  return (
    <Section fill scrollable>
      <Box style={{ padding: '20px 36px 28px 36px' }}>
        <Box style={titleStyle}>{TITLE}</Box>
        <hr style={rulerStyle} />
        {library_sections.map((section) => (
          <ChapterList key={section.name} section={section} />
        ))}
      </Box>
    </Section>
  );
};

const ChapterPage = () => {
  const { data, act } = useBackend<EncyclopediaData>();
  const contents = data.chapter ? data.chapters[data.chapter] : undefined;

  const onSelectEntry = useCallback(
    (key: string) => act('view_entry', { key }),
    [act],
  );
  const onCategoryChange = useCallback(
    (category: string | null) => act('set_category', { category }),
    [act],
  );
  const onBack = useCallback(() => act('open_library'), [act]);

  return (
    <Stack fill>
      <Stack.Item basis="30%">
        <EncyclopediaSidebar
          entries={contents?.entries || []}
          categories={contents?.categories || []}
          category={data.category}
          selectedEntry={data.entry}
          onCategoryChange={onCategoryChange}
          onSelectEntry={onSelectEntry}
          onBack={onBack}
        />
      </Stack.Item>
      <Stack.Item grow basis={0}>
        <EncyclopediaEntry page={data.page} />
      </Stack.Item>
    </Stack>
  );
};
