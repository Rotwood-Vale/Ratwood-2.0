import { useAtomValue } from 'jotai';
import type { ComponentProps } from 'react';
import { DmIcon } from 'tgui-core/components';

import { iconMapLoadedAtom } from '../../events/store';

/** A DmIcon that also appears when it is drawn before the list of icon files has loaded. */
export const GameIcon = (props: ComponentProps<typeof DmIcon>) => {
  useAtomValue(iconMapLoadedAtom);
  return <DmIcon {...props} />;
};
