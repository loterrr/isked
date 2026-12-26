import { StrictMode } from 'react';
import { createRoot } from 'react-dom/client';
import '@fontsource/fredoka/latin-400.css';
import '@fontsource/fredoka/latin-600.css';
import '@fontsource/fredoka/latin-700.css';
import '@fontsource/plus-jakarta-sans/latin-400.css';
import '@fontsource/plus-jakarta-sans/latin-500.css';
import '@fontsource/plus-jakarta-sans/latin-600.css';
import '@fontsource/plus-jakarta-sans/latin-700.css';
import './styles/theme.css';
import App from './App';
import { LandingPage } from './landing/LandingPage';

const isApp = window.location.pathname === '/app' || window.location.pathname.startsWith('/app/');

createRoot(document.getElementById('root')!).render(
  <StrictMode>{isApp ? <App /> : <LandingPage />}</StrictMode>,
);
