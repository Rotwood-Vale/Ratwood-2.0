import type { ReactNode } from 'react';
import { Box } from 'tgui-core/components';

/** The contents of a tooltip about a class or role: what the player lacks for it, then what it is. */
export const ClassDescription = (props: {
  /** What the player still needs, one line each. */
  needs: string[];
  /** Contains HTML from the server. */
  desc?: string | null;
  children?: ReactNode;
}) => {
  const { needs, desc, children } = props;
  return (
    <div className="ReadingText">
      {!!needs.length && (
        <Box mb={0.5} bold color="bad">
          {"You can't pick this yet:"}
          {needs.map((need) => (
            <Box key={need}>- {need}</Box>
          ))}
        </Box>
      )}
      {desc && <Box dangerouslySetInnerHTML={{ __html: desc }} />}
      {children}
    </div>
  );
};
