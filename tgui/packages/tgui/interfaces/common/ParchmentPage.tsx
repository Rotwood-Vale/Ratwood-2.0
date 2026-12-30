import { type MouseEvent, type ReactNode, useMemo } from 'react';
import { Box } from 'tgui-core/components';

import { cleanPage } from './cleanPage';

type ParchmentPageProps = {
  html: string;
  /** Blank being filled in, by its number on the page. */
  selectedBlank?: number | null;
  /** Makes the blanks clickable. */
  onBlank?: (blank: number) => void;
  /** Drawn below the text. */
  children?: ReactNode;
};

/** A written page. The letter reader and the letter editor both draw it. */
export const ParchmentPage = (props: ParchmentPageProps) => {
  const { html, selectedBlank, onBlank, children } = props;
  const canFill = !!onBlank;
  const clean = useMemo(
    () => cleanPage(html, canFill, selectedBlank),
    [html, canFill, selectedBlank],
  );

  const onClick = (event: MouseEvent<HTMLDivElement>) => {
    const blank = (event.target as Element).closest('[data-blank]');
    if (blank) {
      onBlank?.(Number(blank.getAttribute('data-blank')));
    }
  };

  return (
    <div className="ParchmentPage">
      <Box onClick={onClick} dangerouslySetInnerHTML={{ __html: clean }} />
      {children}
    </div>
  );
};
