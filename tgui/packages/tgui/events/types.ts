import type { ExtractAtomValue } from 'jotai';
import type { BooleanLike } from 'tgui-core/react';

import type { sendAct } from './act';
import type { backendStateAtom } from './store';

type Client = {
  address: string;
  ckey: string;
  computer_id: string;
};

type IFace = {
  layout: string;
  name: string;
};

type TguiWindow = {
  fancy: BooleanLike;
  /** Loaded without being shown yet. */
  hidden?: BooleanLike;
  key: string;
  locked: BooleanLike;
  scale: BooleanLike;
  size: [number, number];
  theme: string;
};

type User = {
  name: string;
  observer: number;
};

export type Config = {
  client: Client;
  interface: IFace;
  refreshing: BooleanLike;
  status: number;
  title: string;
  user: User;
  window: TguiWindow;
};

export type BackendState<TData> = Omit<
  ExtractAtomValue<typeof backendStateAtom>,
  'data'
> & {
  act: typeof sendAct;
  data: TData;
};
