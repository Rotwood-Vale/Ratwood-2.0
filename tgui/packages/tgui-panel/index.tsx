/**
 * @file
 * @copyright 2020 Aleksej Komarov
 * @license MIT
 */

// Themes
import './styles/main.scss';

import { perf } from 'common/perf';
import { storage } from 'common/storage';
import { Provider } from 'jotai';
import { setDebugHotKeys } from 'tgui/debug/use-debug';
import { store } from 'tgui/events/store';
import { captureExternalLinks } from 'tgui/links';
import { render } from 'tgui/renderer';
import { createStackAugmentor } from 'tgui/stack';
import { setupGlobalEvents } from 'tgui-core/events';
import { setupHotReloading } from 'tgui-dev-server/link/client';

import { loadChatFromStorage } from './chat/actions';
import { bus } from './events/listeners';
import { Panel } from './Panel';
import { setupPanelFocusHacks } from './panelFocus';
import { loadSettings } from './settings/actions';
import { setDisplayScaling } from './settings/scaling';

perf.mark('inception', window.performance?.timeOrigin);
perf.mark('init');

function App() {
  return (
    <Provider store={store}>
      <Panel />
    </Provider>
  );
}

function setupApp() {
  // Delay setup
  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', setupApp);
    return;
  }
  window.__augmentStack__ = createStackAugmentor();

  setupGlobalEvents({
    ignoreWindowFocus: true,
  });

  setupPanelFocusHacks();
  captureExternalLinks();
  if (process.env.NODE_ENV !== 'production') {
    setDebugHotKeys();
  }

  setDisplayScaling();
  storage.get('panel-settings').then(loadSettings).then(loadChatFromStorage);

  Byond.subscribe((type, payload) => bus.dispatch({ type, payload }));

  render(<App />);

  // Unhide the panel
  Byond.winset('outputwindow.legacy_output_selector', {
    left: 'output_browser',
  });

  // Resize the panel to match the non-browser output
  Byond.winget('output_browser').then((output: { size: string }) => {
    Byond.winset('browseroutput', {
      size: output.size,
    });
  });

  // Enable hot module reloading
  if (import.meta.webpackHot) {
    setupHotReloading();

    import.meta.webpackHot.accept(['./Panel'], () => {
      render(<App />);
    });
  }
}

setupApp();
