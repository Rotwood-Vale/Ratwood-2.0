/**
 * @file
 * @copyright 2020 Aleksej Komarov
 * @license MIT
 */

import { atom } from 'jotai';

import { createMainPage } from './model';
import type { Page } from './types';

export const mainPage: Page = createMainPage();

export const initialChatState = {
  version: 5,
  currentPageId: mainPage.id,
  scrollTracking: true,
  pages: [mainPage.id],
  pageById: {
    [mainPage.id]: mainPage,
  } as Record<string, Page>,
};

export type ChatState = typeof initialChatState;

export const chatAtom = atom(initialChatState);

export const chatPagesAtom = atom((get) => {
  const { pages, pageById } = get(chatAtom);
  return pages.map((id) => pageById[id]);
});

export const currentPageAtom = atom((get) => {
  const { currentPageId, pageById } = get(chatAtom);
  return pageById[currentPageId];
});
