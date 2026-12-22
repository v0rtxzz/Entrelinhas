// Ponto de partida do front-end: liga o React à página e
// envolve o app com rotas, avisos (toasts), login e marcas do leitor.
import React from 'react';
import ReactDOM from 'react-dom/client';
import { BrowserRouter } from 'react-router-dom';
import App from './App.jsx';
import { AuthProvider } from './contexts/AuthContext.jsx';
import { ToastProvider } from './contexts/ToastContext.jsx';
import { MarcasProvider } from './contexts/MarcasContext.jsx';
import './styles/index.css';

// Quem estava com o site aberto quando saiu uma versão nova pode pedir uma tela
// que não existe mais no servidor: recarrega a página, no máximo uma vez por minuto.
window.addEventListener('vite:preloadError', (evento) => {
  const ultima = Number(sessionStorage.getItem('entrelinhas-recarregou') || 0);
  if (Date.now() - ultima < 60000) return;
  evento.preventDefault();
  sessionStorage.setItem('entrelinhas-recarregou', String(Date.now()));
  window.location.reload();
});

ReactDOM.createRoot(document.getElementById('root')).render(
  <React.StrictMode>
    <BrowserRouter>
      <ToastProvider>
        <AuthProvider>
          <MarcasProvider>
            <App />
          </MarcasProvider>
        </AuthProvider>
      </ToastProvider>
    </BrowserRouter>
  </React.StrictMode>,
);
