/**
 * @file
 * @copyright 2020 Aleksej Komarov
 * @license MIT
 */

import { storage } from 'common/storage';
import DOMPurify from 'dompurify';
import { store } from 'tgui/events/store';

import {
  chatAtom,
  type ChatState,
  currentPageAtom,
  initialChatState,
  mainPage,
} from './atoms';
import { MAX_PERSISTED_MESSAGES, MESSAGE_SAVE_INTERVAL } from './constants';
import {
  canPageAcceptType,
  createMessage,
  createPage,
  serializeMessage,
} from './model';
import { chatRenderer } from './renderer';
import { SequenceTracker } from './sequences';
import type { Page } from './types';

// List of blacklisted tags
const FORBID_TAGS = ['a', 'iframe', 'link', 'video'];

/** Set once the stored chat is restored, unread counts are only trusted after that */
let loaded = false;
const sequences = new SequenceTracker();

function showStorageProblem(message: string): void {
  const title = document.createElement('b');
  title.textContent = 'Chat storage problem';

  const box = document.createElement('span');
  box.className = 'warning';
  box.append(title, document.createElement('br'), message);

  chatRenderer.processBatch([
    createMessage({
      type: 'internal/storage',
      html: box.outerHTML,
    }),
  ]);
}

storage.subscribe((diagnostic) => {
  if (diagnostic.level !== 'info') {
    showStorageProblem(diagnostic.message);
  }
});

chatRenderer.events.on('batchProcessed', (countByType) => {
  // Use this flag to workaround unread messages caused by
  // loading them from storage. Side effect of that, is that
  // message count can not be trusted, only unread count.
  if (loaded) {
    updateMessageCount(countByType);
  }
});

chatRenderer.events.on('scrollTrackingChanged', changeScrollTracking);

/** Applies a chat state change and shows the resulting current page */
function setChatAndPage(update: (state: ChatState) => ChatState): void {
  store.set(chatAtom, update);
  chatRenderer.changePage(store.get(currentPageAtom));
}

/** Replaces one page with a copy that has the given changes */
function withPage(
  state: ChatState,
  pageId: string,
  update: Partial<Page>,
): ChatState {
  return {
    ...state,
    pageById: {
      ...state.pageById,
      [pageId]: {
        ...state.pageById[pageId],
        ...update,
      },
    },
  };
}

export function chatMessage(payload: string): void {
  let message;
  try {
    message = JSON.parse(payload);
  } catch {
    return;
  }

  const { show, request } = sequences.receive(message.sequence);
  for (const missing of request) {
    Byond.sendMessage('chat/resend', missing);
  }
  if (show) {
    chatRenderer.processBatch([message.content]);
  }
}

export function saveChatToStorage(): void {
  const fromIndex = Math.max(
    0,
    chatRenderer.messages.length - MAX_PERSISTED_MESSAGES,
  );
  const messages = chatRenderer.messages
    .slice(fromIndex)
    .map((message) => serializeMessage(message));
  storage.set('chat-state', store.get(chatAtom));
  storage.set('chat-messages', messages);
}

/** Restores the saved chat messages and tabs, then starts saving them */
export async function loadChatFromStorage(): Promise<void> {
  let state;
  try {
    let messages;
    [state, messages] = await Promise.all([
      storage.get('chat-state'),
      storage.get('chat-messages'),
    ]);
    // Discard incompatible versions
    if (state && state.version <= 4) {
      state = undefined;
    } else if (messages) {
      for (const message of messages) {
        if (message.html) {
          message.html = DOMPurify.sanitize(message.html, {
            FORBID_TAGS,
          });
        }
      }
      chatRenderer.processBatch(
        [
          ...messages,
          createMessage({
            type: 'internal/reconnected',
          }),
        ],
        {
          prepend: true,
        },
      );
    }
  } catch {
    showStorageProblem(
      "Your saved chat couldn't be loaded, so chat is starting fresh.",
    );
    state = undefined;
  }
  loadChat(state);
}

function loadChat(payload: ChatState | undefined): void {
  // Validate version and/or migrate state
  if (payload?.version === initialChatState.version) {
    for (const page of Object.values(payload.pageById)) {
      // Enable any filters that are not explicitly set, that are
      // enabled by default on the main page.
      for (const type of Object.keys(mainPage.acceptedTypes)) {
        if (page.acceptedTypes[type] === undefined) {
          page.acceptedTypes[type] = mainPage.acceptedTypes[type];
        }
      }
      page.unreadCount = 0;
    }
    store.set(chatAtom, (state) => ({
      ...state,
      ...payload,
    }));
  }
  chatRenderer.changePage(store.get(currentPageAtom));
  chatRenderer.onStateLoaded();
  if (!loaded) {
    setInterval(saveChatToStorage, MESSAGE_SAVE_INTERVAL);
  }
  loaded = true;
}

function changeScrollTracking(scrollTracking: boolean): void {
  store.set(chatAtom, (state) =>
    scrollTracking
      ? withPage({ ...state, scrollTracking }, state.currentPageId, {
          unreadCount: 0,
        })
      : { ...state, scrollTracking },
  );
}

function updateMessageCount(countByType: Record<string, number>): void {
  store.set(chatAtom, (state) => {
    const currentPage = state.pageById[state.currentPageId];
    const nextPageById = { ...state.pageById };
    for (const id of state.pages) {
      const page = state.pageById[id];
      let unreadCount = 0;
      for (const type of Object.keys(countByType)) {
        // Message does not belong here
        if (!canPageAcceptType(page, type)) {
          continue;
        }
        // Current page is scroll tracked
        if (page === currentPage && state.scrollTracking) {
          continue;
        }
        // This page received the same message which we can read
        // on the current page.
        if (page !== currentPage && canPageAcceptType(currentPage, type)) {
          continue;
        }
        unreadCount += countByType[type];
      }
      if (unreadCount > 0) {
        nextPageById[page.id] = {
          ...page,
          unreadCount: page.unreadCount + unreadCount,
        };
      }
    }
    return {
      ...state,
      pageById: nextPageById,
    };
  });
}

export function addChatPage(): void {
  const page = createPage();
  setChatAndPage((state) => ({
    ...state,
    currentPageId: page.id,
    pages: [...state.pages, page.id],
    pageById: {
      ...state.pageById,
      [page.id]: page,
    },
  }));
}

/** Replaces all chat tabs with imported ones */
export function importChatPages(pageById: Record<string, Page>): void {
  const pages = Object.keys(pageById);
  if (!pages.length) {
    return;
  }
  setChatAndPage((state) => ({
    ...state,
    currentPageId: pages[0],
    pages,
    pageById: { ...pageById },
  }));
}

export function changeChatPage(pageId: string): void {
  setChatAndPage((state) => ({
    ...withPage(state, pageId, { unreadCount: 0 }),
    currentPageId: pageId,
  }));
}

export function updateChatPage(pageId: string, update: Partial<Page>): void {
  store.set(chatAtom, (state) => withPage(state, pageId, update));
}

export function toggleAcceptedType(pageId: string, type: string): void {
  setChatAndPage((state) =>
    withPage(state, pageId, {
      acceptedTypes: {
        ...state.pageById[pageId].acceptedTypes,
        [type]: !state.pageById[pageId].acceptedTypes[type],
      },
    }),
  );
}

export function removeChatPage(pageId: string): void {
  setChatAndPage((state) => {
    const pageById = { ...state.pageById };
    delete pageById[pageId];
    let pages = state.pages.filter((id) => id !== pageId);
    let currentPageId = state.currentPageId;
    if (pages.length === 0) {
      pages = [mainPage.id];
      pageById[mainPage.id] = mainPage;
      currentPageId = mainPage.id;
    }
    if (!currentPageId || currentPageId === pageId) {
      currentPageId = pages[0];
    }
    return { ...state, currentPageId, pages, pageById };
  });
}

/** Swaps a tab with its neighbour, never moving the leftmost (main) tab */
export function moveChatPage(pageId: string, offset: -1 | 1): void {
  setChatAndPage((state) => {
    const fromIndex = state.pages.indexOf(pageId);
    const toIndex = fromIndex + offset;
    if (fromIndex <= 0 || toIndex <= 0 || toIndex >= state.pages.length) {
      return state;
    }
    const pages = [...state.pages];
    pages[fromIndex] = pages[toIndex];
    pages[toIndex] = pageId;
    return { ...state, pages };
  });
}
