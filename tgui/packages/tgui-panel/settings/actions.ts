/**
 * @file
 * @copyright 2020 Aleksej Komarov
 * @license MIT
 */

import { storage } from 'common/storage';
import { store } from 'tgui/events/store';

import { setMusicVolume } from '../audio/handlers';
import { importChatPages } from '../chat/actions';
import { chatAtom } from '../chat/atoms';
import { chatRenderer } from '../chat/renderer';
import type { Page } from '../chat/types';
import {
  defaultHighlightSetting,
  defaultSettings,
  type HighlightSetting,
  settingsAtom,
  type SettingsState,
} from './atoms';
import { FONTS_DISABLED } from './constants';
import { createHighlightSetting } from './model';
import { exportChatSettings } from './settingsImExport';

let statFontTimer: NodeJS.Timeout;
let statTabsTimer: NodeJS.Timeout;
let statTabFontTimer: NodeJS.Timeout;
let statVerbFontTimer: NodeJS.Timeout;
let overrideRule: HTMLStyleElement;
let overrideFontFamily: string | undefined;
let overrideFontSize: string;

/** Updates the global CSS rule to override the font family and size. */
function updateGlobalOverrideRule() {
  let fontFamily = '';

  if (overrideFontFamily !== undefined) {
    fontFamily = `font-family: ${overrideFontFamily} !important;`;
  }

  const constructedRule = `body * :not(.Icon) {
    ${fontFamily}
  }`;

  if (overrideRule === undefined) {
    overrideRule = document.createElement('style');
    document.querySelector('head')!.append(overrideRule);
  }

  // no other way to force a CSS refresh other than to update its innerText
  overrideRule.innerText = constructedRule;

  document.body.style.setProperty('font-size', overrideFontSize);
}

function setGlobalFontSize(
  fontSize: number,
  statFontSize: number,
  statLinked: boolean,
) {
  overrideFontSize = `${fontSize}px`;

  // Used solution from theme.ts
  clearInterval(statFontTimer);
  Byond.command(
    `.output statbrowser:set_font_size ${statLinked ? fontSize : statFontSize}px`,
  );
  statFontTimer = setTimeout(() => {
    Byond.command(
      `.output statbrowser:set_font_size ${statLinked ? fontSize : statFontSize}px`,
    );
  }, 1500);
}

function setGlobalFontFamily(fontFamily: string) {
  overrideFontFamily = fontFamily === FONTS_DISABLED ? undefined : fontFamily;
}

function setStatTabsStyle(style: string) {
  clearInterval(statTabsTimer);
  Byond.command(`.output statbrowser:set_tabs_style ${style}`);
  statTabsTimer = setTimeout(() => {
    Byond.command(`.output statbrowser:set_tabs_style ${style}`);
  }, 1500);
}

function setStatTabFontSize(size: number) {
  clearInterval(statTabFontTimer);
  Byond.command(`.output statbrowser:set_tab_font_size ${size}px`);
  statTabFontTimer = setTimeout(() => {
    Byond.command(`.output statbrowser:set_tab_font_size ${size}px`);
  }, 1500);
}

function setStatVerbFontSize(size: number) {
  clearInterval(statVerbFontTimer);
  Byond.command(`.output statbrowser:set_verb_font_size ${size}px`);
  statVerbFontTimer = setTimeout(() => {
    Byond.command(`.output statbrowser:set_verb_font_size ${size}px`);
  }, 1500);
}

/** Stores the settings, applies them to the stat panel, fonts and chat, and saves them */
function commitSettings(settings: SettingsState): void {
  store.set(settingsAtom, settings);

  setStatTabsStyle(settings.statTabsStyle);
  setStatTabFontSize(settings.statTabFontSize);
  setStatVerbFontSize(settings.statVerbFontSize);
  setGlobalFontSize(
    settings.fontSize,
    settings.statFontSize,
    settings.statLinked,
  );
  setGlobalFontFamily(settings.fontFamily);
  updateGlobalOverrideRule();

  storage.set('panel-settings', settings);

  chatRenderer.setHighlight(
    settings.highlightSettings,
    settings.highlightSettingById,
  );
}

/** Updates any set of settings. Also sent by DM, for the streamed music volume. */
export function updateSettings(update: Partial<SettingsState>): void {
  commitSettings({
    ...store.get(settingsAtom),
    ...update,
  });
  setMusicVolume(update?.adminMusicVolume);
}

/** Applies the settings read from storage, migrating older versions */
export function loadSettings(payload: Record<string, any> | undefined): void {
  const state = store.get(settingsAtom);
  setMusicVolume(payload?.adminMusicVolume);

  if (payload) {
    payload.settingsSeen ??= true;
    payload.statTabSeen ??= true;
  }
  if (payload && (payload.version || 0) < 2) {
    payload.statLinked = false;
    payload.statFontSize = 16;
    payload.version = 2;
  }
  // Validate version and/or migrate state
  if (!payload?.version) {
    commitSettings({
      ...state,
      ...payload,
      initialized: true,
    });
    return;
  }

  delete payload.view;
  const nextState: SettingsState = {
    ...state,
    ...payload,
    initialized: true,
  };
  // Lazy init the list for compatibility reasons
  if (!nextState.highlightSettings) {
    nextState.highlightSettings = [defaultHighlightSetting.id];
    nextState.highlightSettingById[defaultHighlightSetting.id] =
      defaultHighlightSetting;
  }
  // Compensating for mishandling of default highlight settings
  else if (!nextState.highlightSettingById[defaultHighlightSetting.id]) {
    nextState.highlightSettings = [
      defaultHighlightSetting.id,
      ...nextState.highlightSettings,
    ];
    nextState.highlightSettingById[defaultHighlightSetting.id] =
      defaultHighlightSetting;
  }

  // Update the highlight settings for default highlight
  // settings compatibility
  nextState.highlightSettingById = {
    ...nextState.highlightSettingById,
    [defaultHighlightSetting.id]: {
      ...nextState.highlightSettingById[defaultHighlightSetting.id],
      highlightColor: nextState.highlightColor,
      highlightText: nextState.highlightText,
    },
  };

  commitSettings(nextState);
}

/** Replaces the settings and chat tabs with an imported settings file */
export function importSettings(
  newSettings: Record<string, any>,
  newPages: Record<string, Page> | undefined,
): void {
  if (newPages) {
    importChatPages(newPages);
  }
  commitSettings({
    ...store.get(settingsAtom),
    ...newSettings,
  });
}

export function exportSettings(): void {
  exportChatSettings(store.get(settingsAtom), store.get(chatAtom).pageById);
}

export function toggleSettings(): void {
  store.set(settingsAtom, (state) => ({
    ...state,
    view: {
      ...state.view,
      visible: !state.view.visible,
    },
  }));
}

export function openChatSettings(): void {
  store.set(settingsAtom, (state) => ({
    ...state,
    view: {
      ...state.view,
      visible: true,
      activeTab: 'chatPage',
    },
  }));
}

export function changeSettingsTab(tabId: string): void {
  store.set(settingsAtom, (state) => ({
    ...state,
    view: {
      ...state.view,
      activeTab: tabId,
    },
  }));
}

export function addHighlightSetting(): void {
  const state = store.get(settingsAtom);
  const highlightSetting = createHighlightSetting();

  commitSettings({
    ...state,
    highlightSettings: [...state.highlightSettings, highlightSetting.id],
    highlightSettingById: {
      ...state.highlightSettingById,
      [highlightSetting.id]: highlightSetting,
    },
  });
}

export function removeHighlightSetting(id: string): void {
  const state = store.get(settingsAtom);
  const nextState = {
    ...state,
    highlightSettings: [...state.highlightSettings],
    highlightSettingById: {
      ...state.highlightSettingById,
    },
  };

  if (id === defaultHighlightSetting.id) {
    nextState.highlightSettingById[defaultHighlightSetting.id] =
      defaultHighlightSetting;
    nextState.highlightText = defaultSettings.highlightText;
    nextState.highlightColor = defaultSettings.highlightColor;
  } else {
    delete nextState.highlightSettingById[id];
    nextState.highlightSettings = nextState.highlightSettings.filter(
      (sid) => sid !== id,
    );
    if (!nextState.highlightSettings.length) {
      nextState.highlightSettings.push(defaultHighlightSetting.id);
      nextState.highlightSettingById[defaultHighlightSetting.id] =
        defaultHighlightSetting;
    }
  }

  commitSettings(nextState);
}

export function updateHighlightSetting(
  update: Partial<HighlightSetting> & { id: string },
): void {
  const { id, ...settings } = update;
  const state = store.get(settingsAtom);
  const nextState = {
    ...state,
    highlightSettings: [...state.highlightSettings],
    highlightSettingById: {
      ...state.highlightSettingById,
    },
  };

  // Transfer this data from the default highlight setting
  // so they carry over to other servers
  if (id === defaultHighlightSetting.id) {
    if (settings.highlightText !== undefined) {
      nextState.highlightText = settings.highlightText;
    }
    if (settings.highlightColor !== undefined) {
      nextState.highlightColor = settings.highlightColor;
    }
  }

  if (nextState.highlightSettingById[id]) {
    nextState.highlightSettingById[id] = {
      ...nextState.highlightSettingById[id],
      ...settings,
    };
  }

  commitSettings(nextState);
}
