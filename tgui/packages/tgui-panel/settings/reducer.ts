/**
 * @file
 * @copyright 2020 Aleksej Komarov
 * @license MIT
 */

import {
  addHighlightSetting,
  changeSettingsTab,
  importSettings,
  loadSettings,
  openChatSettings,
  removeHighlightSetting,
  toggleSettings,
  updateHighlightSetting,
  updateSettings,
} from './actions';
import { FONTS, SETTINGS_TABS } from './constants';
import { createDefaultHighlightSetting } from './model';

const defaultHighlightSetting = createDefaultHighlightSetting();

const initialState = {
  version: 2,
  fontSize: 19,
  fontFamily: FONTS[0],
  lineHeight: 1.2,
  adminMusicVolume: 0.5,
  // Keep these two state vars for compatibility with other servers
  highlightText: '',
  highlightColor: '#ffdd44',
  // END compatibility state vars
  highlightSettings: [defaultHighlightSetting.id],
  highlightSettingById: {
    [defaultHighlightSetting.id]: defaultHighlightSetting,
  },
  view: {
    visible: false,
    activeTab: SETTINGS_TABS[0].id,
  },
  initialized: false,
  statLinked: false,
  statFontSize: 16,
  statTabFontSize: 27,
  statVerbFontSize: 16,
  statTabsStyle: 'default',
  settingsSeen: false,
  statTabSeen: false,
} as const;

export function settingsReducer(
  state = initialState,
  action: { type: string; payload: any },
) {
  const { type, payload } = action;

  switch (type) {
    case updateSettings.type:
      return {
        ...state,
        ...payload,
      };

    case loadSettings.type: {
      {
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
          const nextState = {
            ...state,
            ...payload,
          };
          nextState.initialized = true;
          return nextState;
        }

        delete payload.view;
        const nextState = {
          ...state,
          ...payload,
        };
        nextState.initialized = true;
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

        return nextState;
      }
    }

    case importSettings.type: {
      const newSettings = payload.newSettings;
      if (!newSettings) {
        return state;
      }
      const nextState = {
        ...state,
        ...newSettings,
      };
      return nextState;
    }

    case toggleSettings.type: {
      return {
        ...state,
        view: {
          ...state.view,
          visible: !state.view.visible,
        },
      };
    }

    case openChatSettings.type: {
      return {
        ...state,
        view: {
          ...state.view,
          visible: true,
          activeTab: 'chatPage',
        },
      };
    }

    case changeSettingsTab.type: {
      const { tabId } = payload;

      return {
        ...state,
        view: {
          ...state.view,
          activeTab: tabId,
        },
      };
    }

    case addHighlightSetting.type: {
      const highlightSetting = payload;

      return {
        ...state,
        highlightSettings: [...state.highlightSettings, highlightSetting.id],
        highlightSettingById: {
          ...state.highlightSettingById,
          [highlightSetting.id]: highlightSetting,
        },
      };
    }

    case removeHighlightSetting.type: {
      const { id } = payload;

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
        nextState.highlightText = initialState.highlightText;
        nextState.highlightColor = initialState.highlightColor;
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

      return nextState;
    }

    case updateHighlightSetting.type: {
      const { id, ...settings } = payload;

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
        if ('highlightText' in settings) {
          nextState.highlightText = settings.highlightText;
        }
        if ('highlightColor' in settings) {
          nextState.highlightColor = settings.highlightColor;
        }
      }

      if (nextState.highlightSettingById[id]) {
        nextState.highlightSettingById[id] = {
          ...nextState.highlightSettingById[id],
          ...settings,
        };
      }

      return nextState;
    }
  }

  return state;
}
