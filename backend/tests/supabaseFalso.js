// =====================================================================
// SUPABASE DE MENTIRA (só para os testes)
// ---------------------------------------------------------------------
// Imita o jeito que os controllers usam o cliente do Supabase:
//   db.from('livros').select(...).eq(...).order(...)  -> await -> { data, error, count }
// Cada consulta fica registrada (tabela + métodos chamados) para o teste
// conferir o que a API pediu, e a resposta vem do que o teste combinou
// com responder(). Nada sai da máquina.
// =====================================================================

const estado = { respostas: new Map(), consultas: [], usuarios: new Map() };

/** Combina o que uma tabela devolve. Pode ser um objeto ou uma função (consulta) => resposta. */
export function responder(tabela, resposta) {
  estado.respostas.set(tabela, resposta);
}

/** Cria um "login" válido: o token passa a ser aceito e devolve esse usuário. */
export function entrarComo(token, perfil) {
  estado.usuarios.set(token, perfil);
}

/** Consultas feitas desde o último limpar(), opcionalmente só de uma tabela. */
export function consultas(tabela) {
  return tabela ? estado.consultas.filter((c) => c.tabela === tabela) : estado.consultas;
}

/** Usado em beforeEach: começa cada teste do zero. */
export function limpar() {
  estado.respostas.clear();
  estado.consultas.length = 0;
  estado.usuarios.clear();
}

/** Diz se a consulta chamou um método (ex.: usou('maybeSingle')) e com quais argumentos. */
function criarRegistro(tabela) {
  const registro = {
    tabela,
    passos: [],
    usou: (metodo) => registro.passos.find(([nome]) => nome === metodo)?.slice(1) ?? null,
  };
  estado.consultas.push(registro);
  return registro;
}

function consulta(tabela) {
  const registro = criarRegistro(tabela);
  const resposta = () => {
    const combinada = estado.respostas.get(tabela) ?? { data: [], error: null };
    return typeof combinada === 'function' ? combinada(registro) : combinada;
  };
  // Qualquer método (select, eq, order, range, maybeSingle...) devolve a
  // própria consulta; o "await" no fim entrega a resposta combinada.
  const encadeavel = new Proxy(
    {},
    {
      get(_alvo, nome) {
        if (nome === 'then') return (ok, falha) => Promise.resolve().then(resposta).then(ok, falha);
        return (...args) => {
          registro.passos.push([nome, ...args]);
          return encadeavel;
        };
      },
    },
  );
  return encadeavel;
}

function criarCliente(token = null) {
  return {
    token,
    from: (tabela) => consulta(tabela),
    rpc: (nome) => consulta(`rpc:${nome}`),
    storage: { from: (bucket) => consulta(`storage:${bucket}`) },
    auth: {
      async getUser(tokenRecebido) {
        const perfil = estado.usuarios.get(tokenRecebido);
        return perfil
          ? { data: { user: { id: perfil.id } }, error: null }
          : { data: { user: null }, error: { message: 'invalid JWT' } };
      },
    },
  };
}

// Mesmo formato de src/config/supabase.js
export const supabasePublico = criarCliente();
export function clienteDoUsuario(token) {
  const cliente = criarCliente(token);
  // o perfil de quem fez login sai da tabela "perfis"
  const from = cliente.from;
  cliente.from = (tabela) => {
    if (tabela === 'perfis' && !estado.respostas.has('perfis')) {
      const perfil = estado.usuarios.get(token);
      responder('perfis', { data: perfil ?? null, error: perfil ? null : { message: 'não encontrado' } });
    }
    return from(tabela);
  };
  return cliente;
}
