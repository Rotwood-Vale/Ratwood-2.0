import type { Page } from '../chat/types';
import { importSettings } from './actions';

/** Saves the settings and chat tabs to a file the player picks */
export function exportChatSettings(
  settings: Record<string, any>,
  pages: Record<string, Page>,
) {
  const opts: SaveFilePickerOptions = {
    id: `ss13-chatprefs-${Date.now()}`,
    suggestedName: `ss13-chatsettings-${new Date().toJSON().slice(0, 10)}.json`,
    types: [
      {
        description: 'SS13 file',
        accept: { 'application/json': ['.json'] },
      },
    ],
  };

  const exportObject = { ...settings, chatPages: pages };

  window
    .showSaveFilePicker(opts)
    .then((fileHandle) => {
      fileHandle.createWritable().then((writableHandle) => {
        writableHandle.write(JSON.stringify(exportObject));
        writableHandle.close();
      });
    })
    .catch((e) => {
      // Log the error if the error has nothing to do with the user aborting the download
      if (e.name !== 'AbortError') {
        console.error(e);
      }
    });
}

/** Applies a settings file made by exportChatSettings() */
export function importChatSettings(settings: string | string[]) {
  if (Array.isArray(settings)) {
    return;
  }
  const ourImport = JSON.parse(settings);
  if (!ourImport?.version) {
    return;
  }
  const pageRecord = ourImport.chatPages;
  delete ourImport.chatPages;

  importSettings(ourImport, pageRecord);
}
