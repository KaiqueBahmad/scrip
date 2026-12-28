import { StrictMode } from 'react';
import { createRoot } from 'react-dom/client';
import { BrowserRouter } from 'react-router-dom';

import { App } from './App';
import './index.css';
import './lib/i18n';
import { SessionProvider } from './lib/session';

// The router's root is the <base href> the container wrote ("/" or e.g. "/scrip/"), without its trailing slash.
const basename = new URL(document.baseURI).pathname.replace(/\/$/, '');

const container = document.getElementById('root');
if (!container) throw new Error('#root not found');

createRoot(container).render(
  <StrictMode>
    <BrowserRouter basename={basename}>
      <SessionProvider>
        <App />
      </SessionProvider>
    </BrowserRouter>
  </StrictMode>,
);
