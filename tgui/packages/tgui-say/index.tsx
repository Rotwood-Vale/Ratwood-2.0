import './styles/main.scss';

import { createRoot } from 'react-dom/client';

import { TguiSay } from './TguiSay';

function setupApp() {
  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', setupApp);
    return;
  }
  createRoot(document.getElementById('react-root')!).render(<TguiSay />);
}

setupApp();
