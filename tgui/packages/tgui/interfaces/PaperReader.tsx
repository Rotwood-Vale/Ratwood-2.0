import { useEffect, useState } from 'react';
import { Button, Stack } from 'tgui-core/components';

import { useBackend } from '../backend';
import { Window } from '../layouts';
import { ParchmentPage } from './common/ParchmentPage';
import { WaxSeal } from './common/WaxSeal';

type Seal = {
  label: string;
  color: string;
  official: boolean;
};

type Data = {
  pages: string[];
  seal?: Seal | null;
  can_fill?: boolean;
  can_write?: boolean;
};

const BrokenSeal = (props: { seal: Seal }) => {
  const { label, color, official } = props.seal;
  return (
    <div className="PaperReader__seal">
      <WaxSeal
        label={label}
        mark={label.replace(/^the /i, '').charAt(0).toUpperCase()}
        color={color}
        size={56}
        broken
      />
      <div style={{ textDecoration: official ? 'underline' : undefined }}>
        {label}
      </div>
    </div>
  );
};

export const PaperReader = () => {
  const { act, data } = useBackend<Data>();
  const { pages, seal, can_fill, can_write } = data;
  const [blank, setBlank] = useState<number | null>(null);
  const [text, setText] = useState('');
  const page = pages[0];

  useEffect(() => {
    setBlank(null);
    setText('');
  }, [page]);

  return (
    <Window width={560} height={620} theme="parchment">
      <Window.Content>
        <Stack vertical fill>
          <Stack.Item grow basis={0} className="PaperReader__pages">
            {pages.map((html, index) => (
              <ParchmentPage
                key={index}
                html={html}
                selectedBlank={blank}
                onBlank={can_fill ? setBlank : undefined}
              >
                {!!seal && <BrokenSeal seal={seal} />}
                {pages.length > 1 && (
                  <div className="PaperReader__number">
                    {index + 1} of {pages.length}
                  </div>
                )}
              </ParchmentPage>
            ))}
          </Stack.Item>
          {blank !== null && (
            <Stack.Item p={1} pt={0}>
              <textarea
                key={blank}
                autoFocus
                className="PaperReader__input"
                aria-label="Text for the blank"
                placeholder="Fill in the marked blank..."
                rows={3}
                value={text}
                onChange={(event) => setText(event.target.value)}
              />
              <Button
                icon="feather"
                disabled={!text.trim()}
                onClick={() => act('fill', { blank, text })}
              >
                Write
              </Button>
              <Button onClick={() => setBlank(null)}>Cancel</Button>
            </Stack.Item>
          )}
          {!!can_write && blank === null && (
            <Stack.Item p={1} pt={0}>
              <Button icon="feather" onClick={() => act('write')}>
                Write on this page
              </Button>
            </Stack.Item>
          )}
        </Stack>
      </Window.Content>
    </Window>
  );
};
