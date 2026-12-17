import React from 'react'; import ReactDOM from 'react-dom/client'; import { BrowserRouter, MemoryRouter } from 'react-router-dom'; import App from './App'; import './styles.css'; import './serra.css';
// Em prévias hospedadas fora do domínio final (window.__PREVIEW), as rotas ficam em memória.
const Router=(window as any).__PREVIEW?MemoryRouter:BrowserRouter;
ReactDOM.createRoot(document.getElementById('root')!).render(<React.StrictMode><Router basename={import.meta.env.BASE_URL.replace(/\/$/,"")||undefined}><App /></Router></React.StrictMode>);
