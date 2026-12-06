// Configuração dos testes automáticos (npm test).
// As variáveis abaixo só existem para a API conseguir iniciar: nos testes o
// Supabase é simulado (tests/supabaseFalso.js) e nada vai para o banco real.
import { defineConfig } from 'vitest/config';

export default defineConfig({
  test: {
    environment: 'node',
    restoreMocks: true, // desfaz os spyOn (ex.: console.error) depois de cada teste
    include: ['tests/**/*.test.js'],
    env: {
      SUPABASE_URL: 'http://supabase.teste.invalid',
      SUPABASE_ANON_KEY: 'chave-de-teste',
      FRONTEND_URL: 'http://localhost:5173',
    },
  },
});
