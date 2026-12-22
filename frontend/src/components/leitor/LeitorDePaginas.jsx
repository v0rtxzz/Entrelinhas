// =====================================================================
// PÁGINAS ORIGINAIS — mostra o PDF igual ao arquivo que a pessoa enviou
// ---------------------------------------------------------------------
// É assim que mangá, HQ e livro escaneado abrem: cada página é desenhada
// com os desenhos, balões e letras do próprio arquivo. As HQs em domínio
// público abrem aqui também, com uma imagem por página. Livro com texto
// também pode ser visto assim, pelo botão "Páginas" do leitor.
// * Uma página ou duas lado a lado; página larga (dupla) fica sozinha.
// * Mangá começa no sentido da direita para a esquerda (dá para trocar).
// * Teclado: setas seguem o sentido da leitura; + e - mudam o tamanho.
// =====================================================================
import { useCallback, useEffect, useLayoutEffect, useMemo, useRef, useState } from 'react';
import { Link } from 'react-router-dom';
import AjudaLeitor, { BotaoAjuda } from './AjudaLeitor.jsx';
import { pessoaisApi } from '../../services/api.js';
import { abrirImagens } from '../../utils/paginasPublicas.js';
import { guardarPreferenciaPaginas, lerPreferenciaPaginas } from '../../utils/leitor.js';

const LARGURA_DUAS_PAGINAS = 1000;
const VAO = 4; // entre as duas páginas
const ZOOM_MAXIMO = 4;
const PAGINAS_NA_MEMORIA = 6;
const PONTOS_MAXIMOS = 12_000_000; // tamanho máximo de um canvas (celular tem limite)
const TEMAS = [
  ['papel', 'Claro'],
  ['sepia', 'Sépia'],
  ['cinza', 'Cinza'],
  ['noite', 'Escuro'],
  ['preto', 'Preto'],
];

/** Uma página desenhada. O canvas vem pronto da memória do leitor. */
function Pagina({ numero, total, largura, altura, desenhar }) {
  const caixa = useRef(null);
  const [falhou, setFalhou] = useState(false);
  useEffect(() => {
    let vivo = true;
    setFalhou(false);
    // espera um instante: arrastando a barra, só a página final é desenhada
    const t = setTimeout(() => {
      desenhar(numero, largura)
        .then((canvas) => vivo && caixa.current?.replaceChildren(canvas))
        .catch(() => vivo && setFalhou(true));
    }, 40);
    return () => {
      vivo = false;
      clearTimeout(t);
    };
  }, [numero, largura, desenhar]);
  return (
    <div className="ler-pagina" style={{ width: largura, height: altura }}>
      <div ref={caixa} className="ler-pagina__desenho" role="img" aria-label={`Página ${numero} de ${total}`} />
      {falhou && <p className="ler-pagina__erro">Não foi possível mostrar esta página.</p>}
    </div>
  );
}

export default function LeitorDePaginas({
  livro,
  id,
  chave,
  imagens, // só nas HQs do acervo: { pasta, medidas }
  volume,
  percentualInicial,
  ajustes,
  aoMudarAjuste,
  aoMudarPosicao,
  aoVerTexto,
  voltarPara,
  telaCheia,
  aoAlternarTelaCheia,
}) {
  const [pdf, setPdf] = useState(null);
  const [erro, setErro] = useState('');
  const [medidas, setMedidas] = useState([]); // [{ l, a }] de cada página
  const [pagina, setPagina] = useState(1); // primeira página à mostra
  const [zoom, setZoom] = useState(1);
  const [painel, setPainel] = useState(false);
  const [barrasVisiveis, setBarrasVisiveis] = useState(true);
  const [area, setArea] = useState({ l: 0, a: 0 });
  const [invertido, setInvertido] = useState(
    () => lerPreferenciaPaginas(chave).invertido ?? /mang[aá]/i.test(livro.genero || ''),
  );
  const mesa = useRef(null);
  const memoria = useRef(new Map());
  const inicio = useRef(percentualInicial);
  const total = pdf?.numPages || 0;

  // ---------- abrir o arquivo ----------
  useEffect(() => {
    let vivo = true;
    let aberto = null;
    (async () => {
      try {
        if (imagens) {
          aberto = abrirImagens(imagens);
        } else {
          const [bytes, { abrirPdf }] = await Promise.all([pessoaisApi.baixarPaginas(chave), import('../../utils/pdf.js')]);
          if (!vivo) return;
          aberto = await abrirPdf(bytes);
        }
        const primeira = (await aberto.getPage(1)).getViewport({ scale: 1 });
        if (!vivo) return void aberto.destroy();
        const n = aberto.numPages;
        const padrao = { l: primeira.width, a: primeira.height };
        setMedidas(Array(n).fill(padrao));
        setPagina(Math.min(n, 1 + Math.round(((inicio.current || 0) / 100) * (n - 1))));
        setPdf(aberto);
        // o tamanho de cada página (as duplas são mais largas) chega logo em seguida
        const todas = [];
        for (let i = 1; i <= n && vivo; i++) {
          const v = await aberto.getPage(i).then(
            (p) => p.getViewport({ scale: 1 }),
            () => null, // página com defeito: usa o tamanho padrão
          );
          todas.push(v ? { l: v.width, a: v.height } : padrao);
        }
        if (vivo) setMedidas(todas);
      } catch (e) {
        // os erros do pdf.js vêm em inglês: só os do site são mostrados como estão
        if (vivo) setErro(e.name === 'ErroRequisicao' || e.status ? e.message : 'O arquivo guardado não abriu. Envie o PDF de novo na página do livro.');
      }
    })();
    const guardadas = memoria.current;
    return () => {
      vivo = false;
      guardadas.clear();
      aberto?.destroy().catch(() => {});
    };
  }, [chave, imagens]);

  // ---------- tamanho da tela ----------
  useLayoutEffect(() => {
    const el = mesa.current;
    if (!el) return undefined;
    const medir = () => setArea({ l: el.offsetWidth, a: el.offsetHeight });
    medir();
    const obs = new ResizeObserver(medir);
    obs.observe(el);
    return () => obs.disconnect();
  }, [pdf]);

  const cabemDuas = area.l >= LARGURA_DUAS_PAGINAS;
  const deitada = useCallback((n) => (medidas[n - 1]?.l || 0) > (medidas[n - 1]?.a || 1), [medidas]);
  const formamPar = useCallback(
    (n) => ajustes.duasPaginas && cabemDuas && n > 1 && n + 1 <= total && !deitada(n) && !deitada(n + 1),
    [ajustes.duasPaginas, cabemDuas, total, deitada],
  );
  const visiveis = useMemo(() => (formamPar(pagina) ? [pagina, pagina + 1] : [pagina]), [formamPar, pagina]);
  const ultima = visiveis[visiveis.length - 1];

  // HQ com página larga no celular em pé: ocupa a altura toda e anda para o lado
  const tira = Boolean(imagens) && visiveis.length === 1 && area.l < 700 && area.l < area.a && deitada(pagina);

  // Cabe inteira na tela; o zoom aumenta a partir daí
  const escala = useMemo(() => {
    if (!medidas.length || !area.l) return 0;
    const l = visiveis.reduce((t, n) => t + medidas[n - 1].l, 0);
    const a = Math.max(...visiveis.map((n) => medidas[n - 1].a));
    const cabeLargura = (area.l - 16 - VAO) / l;
    if (tira) return ((area.a - 8) / a) * zoom;
    // tira comprida (webtoon): ajusta pela largura e rola para baixo
    if (visiveis.length === 1 && a > l * 2.5) return Math.min(cabeLargura, 720 / l) * zoom;
    return Math.min(cabeLargura, (area.a - 8) / a) * zoom;
  }, [medidas, area, visiveis, zoom, tira]);

  // ---------- desenhar, com as vizinhas já prontas ----------
  const desenhar = useCallback(
    (n, largura) => {
      const chave = `${n}@${Math.round(largura)}`;
      const guardadas = memoria.current;
      let feita = guardadas.get(chave);
      if (!feita) {
        feita = (async () => {
          const p = await pdf.getPage(n);
          if (p.desenhar) return p.desenhar();
          const { desenharPagina } = await import('../../utils/pdf.js');
          const v = p.getViewport({ scale: 1 });
          const nitida = (largura / v.width) * Math.min(window.devicePixelRatio || 1, 2.5);
          return desenharPagina(p, Math.min(nitida, Math.sqrt(PONTOS_MAXIMOS / (v.width * v.height))));
        })();
        feita.catch(() => guardadas.delete(chave));
      }
      // a usada por último vai para o fim da fila; as mais antigas saem
      guardadas.delete(chave);
      guardadas.set(chave, feita);
      while (guardadas.size > PAGINAS_NA_MEMORIA) guardadas.delete(guardadas.keys().next().value);
      return feita;
    },
    [pdf],
  );

  useEffect(() => {
    if (!pdf || !escala || zoom > 1) return undefined;
    const t = setTimeout(() => {
      for (let n = ultima + 1; n <= Math.min(total, ultima + 2); n++)
        desenhar(n, medidas[n - 1].l * escala).catch(() => {});
    }, 250);
    return () => clearTimeout(t);
  }, [pdf, escala, zoom, ultima, total, medidas, desenhar]);

  // ---------- posição ----------
  useEffect(() => {
    if (!pdf) return;
    aoMudarPosicao(ultima >= total ? 100 : ((pagina - 1) / Math.max(1, total - 1)) * 100);
    mesa.current?.scrollTo(0, 0);
  }, [pdf, pagina, ultima, total, aoMudarPosicao]);

  const avancar = useCallback(() => ultima < total && setPagina(ultima + 1), [ultima, total]);
  const voltar = useCallback(() => {
    if (pagina <= 1) return;
    setPagina(formamPar(pagina - 2) ? pagina - 2 : pagina - 1);
  }, [pagina, formamPar]);
  const mudarZoom = useCallback(
    (d) => setZoom((z) => Math.min(ZOOM_MAXIMO, Math.max(1, Math.round((z + d) * 100) / 100))),
    [],
  );
  const paraEsquerda = invertido ? avancar : voltar;
  const paraDireita = invertido ? voltar : avancar;

  useEffect(() => {
    const tecla = (e) => {
      if (e.ctrlKey || e.metaKey || e.altKey) return;
      if (e.key === 'Escape') return setPainel(false);
      if (e.target.closest?.('input, [role="dialog"]')) return undefined;
      const acao = {
        ArrowLeft: paraEsquerda,
        ArrowRight: paraDireita,
        PageDown: avancar,
        PageUp: voltar,
        '+': () => mudarZoom(0.5),
        '=': () => mudarZoom(0.5),
        '-': () => mudarZoom(-0.5),
        // espaço num botão é clicar nele
        ' ': e.target.closest?.('button, a') ? null : avancar,
      }[e.key];
      if (!acao) return undefined;
      e.preventDefault();
      return acao();
    };
    window.addEventListener('keydown', tecla);
    return () => window.removeEventListener('keydown', tecla);
  }, [paraEsquerda, paraDireita, avancar, voltar, mudarZoom]);

  // Toque: desliza para virar. Com zoom, o dedo só passeia pela página.
  const toque = useRef(null);
  const deslizou = useRef(false);
  // Na tira, a borda anda quase uma tela para o lado; no fim dela, vira a página.
  const andarNaTira = (sentido) => {
    const el = mesa.current;
    const sobra = sentido > 0 ? el.scrollWidth - el.clientWidth - el.scrollLeft : el.scrollLeft;
    if (sobra <= 4) return false;
    const calmo = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    el.scrollBy({ left: sentido * el.clientWidth * 0.85, behavior: calmo ? 'auto' : 'smooth' });
    return true;
  };
  const dedo = useRef(null);
  const aoEncostar = (e) => {
    const el = mesa.current;
    dedo.current =
      tira && zoom === 1 && e.touches.length === 1
        ? { x: e.touches[0].clientX, inicio: el.scrollLeft <= 4, fim: el.scrollWidth - el.clientWidth - el.scrollLeft <= 4 }
        : null;
  };
  const aoLevantar = (e) => {
    const d = dedo.current;
    dedo.current = null;
    if (!d) return;
    const dx = e.changedTouches[0].clientX - d.x;
    if (dx < -50 && d.fim) paraDireita();
    else if (dx > 50 && d.inicio) paraEsquerda();
  };
  const aoTocar = (e) => {
    deslizou.current = false;
    if (e.pointerType !== 'mouse') toque.current = { x: e.clientX, y: e.clientY };
  };
  const aoSoltar = (e) => {
    const ini = toque.current;
    toque.current = null;
    if (!ini || zoom > 1 || tira) return;
    const dx = e.clientX - ini.x;
    if (Math.abs(dx) < 50 || Math.abs(dx) < Math.abs(e.clientY - ini.y) * 1.5) return;
    deslizou.current = true;
    if (dx < 0) paraDireita();
    else paraEsquerda();
  };
  const aoClicar = (e) => {
    if (deslizou.current || e.target.closest('button, a')) return;
    const x = e.clientX / window.innerWidth;
    if (zoom === 1 && x < 0.22) return void ((tira && andarNaTira(-1)) || paraEsquerda());
    if (zoom === 1 && x > 0.78) return void ((tira && andarNaTira(1)) || paraDireita());
    setBarrasVisiveis((v) => !v);
  };

  function mudarSentido(valor) {
    setInvertido(valor);
    guardarPreferenciaPaginas(chave, { invertido: valor });
  }

  if (erro || !pdf) {
    return (
      <div className="ler ler--status" data-tema-leitor={ajustes.tema}>
        <div className="ler__aviso" role={erro ? 'alert' : 'status'}>
          {erro ? (
            <>
              <p className="ler__aviso-titulo">Não conseguimos abrir as páginas</p>
              <p>{erro}</p>
              <Link to={`/livros/${id}`} className="botao botao--primario">
                Voltar para o livro
              </Link>
            </>
          ) : (
            <>
              <div className="ler__girando" aria-hidden="true" />
              <p>Abrindo as páginas…</p>
            </>
          )}
        </div>
      </div>
    );
  }

  const emOrdem = invertido ? [...visiveis].reverse() : visiveis;
  const rotulo = visiveis.length > 1 ? `Páginas ${pagina} e ${ultima} de ${total}` : `Página ${pagina} de ${total}`;
  const noFim = ultima >= total;

  return (
    <div className={`ler ler--paginas ${barrasVisiveis ? '' : 'ler--imersivo'}`} data-tema-leitor={ajustes.tema}>
      <header className="ler__topo">
        <Link to={voltarPara} className="ler__icone" aria-label="Fechar o livro">
          ←<small className="ler__rotulo">Sair</small>
        </Link>
        <div className="ler__titulos">
          <strong>{livro.titulo}</strong>
          <span>Páginas originais</span>
        </div>
        <div className="ler__acoes">
          <button type="button" className="ler__icone" onClick={() => mudarZoom(-0.5)} disabled={zoom <= 1} aria-label="Diminuir a página">
            −<small className="ler__rotulo">Menor</small>
          </button>
          <button type="button" className="ler__icone" onClick={() => mudarZoom(0.5)} disabled={zoom >= ZOOM_MAXIMO} aria-label="Aumentar a página">
            +<small className="ler__rotulo">Maior</small>
          </button>
          {aoVerTexto && (
            <button type="button" className="ler__icone" onClick={aoVerTexto} aria-label="Ler só o texto, com letra ajustável e grifos">
              ¶<small className="ler__rotulo">Texto</small>
            </button>
          )}
          <button
            type="button"
            className={`ler__icone ${painel ? 'ativo' : ''}`}
            onClick={() => setPainel((v) => !v)}
            aria-expanded={painel}
            aria-label="Ajustes das páginas"
          >
            ☰<small className="ler__rotulo">Ajustes</small>
          </button>
          <BotaoAjuda />
        </div>
      </header>

      <AjudaLeitor tipo="paginas" temTexto={Boolean(aoVerTexto)} />

      <main className="ler__mesa ler__mesa--paginas">
        <button type="button" className="ler__seta ler__seta--esq" onClick={paraEsquerda} aria-label={invertido ? 'Próxima página' : 'Página anterior'} disabled={invertido ? noFim : pagina === 1}>
          ‹
        </button>
        {/* tabIndex: com zoom, quem usa teclado rola a página pelas setas para cima e para baixo */}
        <div
          ref={mesa}
          className={`ler-paginas ${zoom > 1 || tira ? 'ler-paginas--zoom' : ''}`}
          tabIndex={0}
          role="group"
          aria-label="Páginas do arquivo"
          onTouchStart={aoEncostar}
          onTouchEnd={aoLevantar}
          onPointerDown={aoTocar}
          onPointerUp={aoSoltar}
          onPointerCancel={() => (toque.current = null)}
          onClick={aoClicar}
        >
          <div className="ler-paginas__par" style={{ gap: VAO }}>
            {escala > 0 &&
              emOrdem.map((n) => (
                <Pagina
                  key={n}
                  numero={n}
                  total={total}
                  largura={medidas[n - 1].l * escala}
                  altura={medidas[n - 1].a * escala}
                  desenhar={desenhar}
                />
              ))}
          </div>
        </div>
        <button type="button" className="ler__seta ler__seta--dir" onClick={paraDireita} aria-label={invertido ? 'Página anterior' : 'Próxima página'} disabled={invertido ? pagina === 1 : noFim}>
          ›
        </button>
      </main>

      <footer className="ler__rodape">
        {noFim ? (
          <div className="ler__fim">
            <span>Fim · você terminou {livro.titulo}</span>
            <Link to={`/livros/${id}`} state={{ registrar: !volume }} className="botao botao--primario botao--p">
              {volume ? 'Voltar para a série' : 'Avaliar e registrar no diário'}
            </Link>
          </div>
        ) : (
          <div className="ler__progresso-texto">
            <span aria-live="polite">{rotulo}</span>
            <span>{Math.round((ultima / total) * 100)}%</span>
          </div>
        )}
        <input
          type="range"
          className="ler__barra"
          min={1}
          max={total}
          step={1}
          value={pagina}
          onChange={(e) => setPagina(Number(e.target.value))}
          aria-label="Ir para a página"
          aria-valuetext={rotulo}
          style={{ '--preenchido': `${((pagina - 1) / Math.max(1, total - 1)) * 100}%` }}
        />
      </footer>

      {painel && <div className="ler__fundo-painel" onClick={() => setPainel(false)} aria-hidden="true" />}
      {painel && (
        <div className="ler__painel ler__painel--ajustes" role="dialog" aria-label="Ajustes das páginas">
          <div className="ler__ajuste">
            <span id="paginas-sentido">Sentido da leitura</span>
            <div className="ler__grupo" role="group" aria-labelledby="paginas-sentido">
              <button type="button" className={invertido ? '' : 'ativo'} aria-pressed={!invertido} onClick={() => mudarSentido(false)}>
                Esquerda → direita
              </button>
              <button type="button" className={invertido ? 'ativo' : ''} aria-pressed={invertido} onClick={() => mudarSentido(true)}>
                Direita → esquerda
              </button>
            </div>
          </div>
          {cabemDuas && (
            <div className="ler__ajuste">
              <span id="paginas-quantas">Páginas na tela</span>
              <div className="ler__grupo" role="group" aria-labelledby="paginas-quantas">
                <button type="button" className={ajustes.duasPaginas ? '' : 'ativo'} aria-pressed={!ajustes.duasPaginas} onClick={() => aoMudarAjuste('duasPaginas', false)}>
                  Uma
                </button>
                <button type="button" className={ajustes.duasPaginas ? 'ativo' : ''} aria-pressed={ajustes.duasPaginas} onClick={() => aoMudarAjuste('duasPaginas', true)}>
                  Duas
                </button>
              </div>
            </div>
          )}
          <div className="ler__ajuste">
            <span id="paginas-fundo">Fundo</span>
            <div className="ler__grupo ler__grupo--temas" role="group" aria-labelledby="paginas-fundo">
              {TEMAS.map(([valor, nome]) => (
                <button key={valor} type="button" className={`ler__tema--${valor} ${ajustes.tema === valor ? 'ativo' : ''}`} aria-pressed={ajustes.tema === valor} onClick={() => aoMudarAjuste('tema', valor)}>
                  {nome}
                </button>
              ))}
            </div>
          </div>
          {aoAlternarTelaCheia && (
            <div className="ler__ajuste--rodape">
              <button type="button" className="ler__botao-texto" onClick={aoAlternarTelaCheia}>
                {telaCheia ? 'Sair da tela cheia' : 'Tela cheia'}
              </button>
            </div>
          )}
        </div>
      )}
    </div>
  );
}
