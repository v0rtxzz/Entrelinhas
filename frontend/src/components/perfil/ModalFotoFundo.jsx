// =====================================================================
// EDITAR FOTO E FUNDO — RF47
// Montar este componente abre a janela; desmontar fecha.
// Nada é enviado antes de "Salvar". Se salvar falhar, o que já tinha
// sido enviado é apagado e o perfil continua como estava.
// =====================================================================
import { useEffect, useLayoutEffect, useRef, useState } from 'react';
import { perfilApi } from '../../services/api.js';
import { abrirFoto, descartarImagens, desenhar, enviarImagem, prepararFundo, urlImagem } from '../../services/imagensPerfil.js';
import Avatar from '../ui/Avatar.jsx';
import FundoPerfil from './FundoPerfil.jsx';
import { CENAS } from './fundos.js';
import RecorteFoto, { LADO, aproximar, corteCentral } from './RecorteFoto.jsx';

const GRUPOS = [
  { titulo: 'Com movimento', cenas: Object.entries(CENAS).filter(([, c]) => c.move) },
  { titulo: 'Parados', cenas: Object.entries(CENAS).filter(([, c]) => !c.move) },
];

const descreverLuz = (luz) => (luz === 0 ? 'Original' : `${Math.abs(luz)}% mais ${luz < 0 ? 'escuro' : 'claro'}`);

function OpcaoFundo({ id, nome, escolhido, aoEscolher, children }) {
  return (
    <label className="opcao-fundo">
      <input type="radio" name="fundo-perfil" value={id} checked={escolhido} onChange={() => aoEscolher(id)} />
      <span className="opcao-fundo__amostra">{children}</span>
      <span className="opcao-fundo__nome">{nome}</span>
    </label>
  );
}

export default function ModalFotoFundo({ perfil, aoFechar, aoSalvar }) {
  const dialogo = useRef(null);
  const campoFoto = useRef(null);
  const campoFundo = useRef(null);
  const botaoFoto = useRef(null);
  const regua = useRef(null);
  const enderecos = useRef([]);

  const [fotoNova, setFotoNova] = useState(null); // { imagem, url, corte }
  const [semFoto, setSemFoto] = useState(!perfil.foto);
  const [fundo, setFundo] = useState(perfil.fundo || 'estante');
  const [altura, setAltura] = useState(perfil.fundo_altura ?? 50);
  const [luz, setLuz] = useState(perfil.fundo_luz ?? 0);
  // imagem de fundo: a que já está salva ou a recém-escolhida (com "arquivo")
  const [imagem, setImagem] = useState(
    perfil.fundo_imagem ? { url: urlImagem(perfil.fundo_imagem), urlQuadro: urlImagem(perfil.fundo_quadro) } : null,
  );
  const [erros, setErros] = useState({});
  const [salvando, setSalvando] = useState(false);
  const [parado] = useState(() => window.matchMedia('(prefers-reduced-motion: reduce)').matches);

  // fechar com close() devolve o foco ao botão que abriu a janela
  useLayoutEffect(() => {
    const el = dialogo.current;
    el.showModal();
    return () => el.close();
  }, []);
  useEffect(() => () => enderecos.current.forEach((u) => URL.revokeObjectURL(u)), []);

  const errar = (campo, mensagem) => setErros((e) => ({ ...e, [campo]: mensagem }));

  async function escolherFoto(evento) {
    const [arquivo] = evento.target.files;
    evento.target.value = '';
    if (!arquivo) return;
    errar('foto', null);
    try {
      const aberta = await abrirFoto(arquivo);
      enderecos.current.push(aberta.url);
      setFotoNova({ ...aberta, corte: corteCentral(aberta.imagem) });
    } catch (e) {
      errar('foto', e.message);
    }
  }

  async function escolherFundo(evento) {
    const [arquivo] = evento.target.files;
    evento.target.value = '';
    if (!arquivo) return;
    errar('fundo', null);
    try {
      const pronta = await prepararFundo(arquivo);
      enderecos.current.push(pronta.url, pronta.urlQuadro);
      setImagem(pronta);
      setAltura(50);
      setLuz(0);
      setFundo('imagem');
    } catch (e) {
      errar('fundo', e.message);
    }
  }

  async function salvar(evento) {
    evento.preventDefault();
    setErros({});
    setSalvando(true);
    const enviados = [];
    const enviar = async (tipo, arquivo) => {
      const caminho = await enviarImagem(perfil.id, tipo, arquivo);
      enviados.push(caminho);
      return caminho;
    };
    try {
      const dados = { fundo, fundo_altura: altura, fundo_luz: luz };
      if (fotoNova) {
        const { imagem: foto, corte } = fotoNova;
        const k = 400 / LADO;
        const recorte = await desenhar(400, 400, (c) =>
          c.drawImage(foto, corte.x * k, corte.y * k, foto.naturalWidth * corte.escala * k, foto.naturalHeight * corte.escala * k),
        );
        dados.foto = await enviar('foto', recorte);
      } else if (semFoto && perfil.foto) {
        dados.foto = null;
      }
      if (fundo === 'imagem') {
        dados.fundo_imagem = imagem.arquivo ? await enviar('fundo', imagem.arquivo) : perfil.fundo_imagem;
        if (imagem.arquivo) dados.fundo_quadro = imagem.quadro ? await enviar('quadro', imagem.quadro) : null;
        else dados.fundo_quadro = perfil.fundo_quadro;
      }
      const r = await perfilApi.atualizar(dados);
      aoSalvar(r);
    } catch (e) {
      await descartarImagens(enviados);
      errar('geral', e.message);
      setSalvando(false);
    }
  }

  const temFoto = fotoNova || !semFoto;

  return (
    <dialog
      ref={dialogo}
      className="editar-perfil"
      aria-labelledby="titulo-editar-perfil"
      onCancel={(e) => {
        // o seletor de arquivos também avisa "cancel": só vale o da janela
        if (e.target !== e.currentTarget) return;
        e.preventDefault();
        if (!salvando) aoFechar();
      }}
    >
      <form onSubmit={salvar}>
        <header className="editar-perfil__topo">
          <h2 id="titulo-editar-perfil">Editar foto e fundo</h2>
          <button type="button" className="editar-perfil__fechar" aria-label="Fechar sem salvar" onClick={aoFechar} disabled={salvando}>
            ✕
          </button>
        </header>

        <div className="editar-perfil__corpo">
          <h3>Sua foto</h3>
          <div className="editar-perfil__foto">
            {fotoNova ? (
              <RecorteFoto {...fotoNova} aoMudar={(corte) => setFotoNova((f) => ({ ...f, corte }))} />
            ) : (
              <Avatar nome={perfil.nome} foto={semFoto ? null : perfil.foto} tamanho={LADO} />
            )}
            <div className="editar-perfil__lado">
              <div className="editar-perfil__linha">
                <button ref={botaoFoto} type="button" className="botao botao--fantasma" onClick={() => campoFoto.current.click()}>
                  {temFoto ? 'Trocar foto' : 'Escolher foto'}
                </button>
                {temFoto && (
                  <button
                    type="button"
                    className="botao-link botao-link--perigo"
                    onClick={() => {
                      setFotoNova(null);
                      setSemFoto(true);
                      botaoFoto.current.focus();
                    }}
                  >
                    Tirar foto
                  </button>
                )}
              </div>
              <input ref={campoFoto} type="file" accept="image/jpeg,image/png,image/webp" hidden onChange={escolherFoto} />
              {fotoNova && (
                <label className="editar-perfil__regua">
                  Aproximar
                  <input
                    type="range"
                    min="1"
                    max="3"
                    step="0.01"
                    value={fotoNova.corte.zoom}
                    onChange={(e) => {
                      const zoom = Number(e.target.value);
                      setFotoNova((f) => ({ ...f, corte: aproximar(f.imagem, f.corte, zoom) }));
                    }}
                  />
                </label>
              )}
              <p className="editar-perfil__dica">
                {fotoNova ? 'Arraste a foto para posicionar, ou use as setas do teclado.' : 'JPG, PNG ou WebP, até 5 MB.'}
              </p>
              <p className="editar-perfil__erro" role="alert">
                {erros.foto}
              </p>
            </div>
          </div>

          <h3>Seu fundo</h3>
          <div className="editar-perfil__previa">
            <FundoPerfil fundo={fundo} url={imagem?.url} urlQuadro={imagem?.urlQuadro} altura={altura} luz={luz} parado={parado} />
          </div>
          <div className="editar-perfil__luz">
            <label className="editar-perfil__regua">
              Escurecer ou clarear
              <input
                ref={regua}
                type="range"
                min="-80"
                max="80"
                step="5"
                value={luz}
                aria-valuetext={descreverLuz(luz)}
                onChange={(e) => setLuz(Number(e.target.value))}
              />
              <span className="editar-perfil__pontas" aria-hidden="true">
                <span>Mais escuro</span>
                <span>Mais claro</span>
              </span>
            </label>
            <button
              type="button"
              className="botao-link"
              aria-disabled={luz === 0}
              onClick={() => {
                setLuz(0);
                regua.current.focus(); // o botão some; o foco volta para a régua
              }}
            >
              Voltar ao original
            </button>
          </div>
          {GRUPOS.map(({ titulo, cenas }) => (
            <fieldset key={titulo} className="editar-perfil__grupo">
              <legend>{titulo}</legend>
              <div className="editar-perfil__opcoes">
                {cenas.map(([id, cena]) => (
                  <OpcaoFundo key={id} id={id} nome={cena.nome} escolhido={fundo === id} aoEscolher={setFundo}>
                    <FundoPerfil fundo={id} parado />
                  </OpcaoFundo>
                ))}
              </div>
            </fieldset>
          ))}

          <fieldset className="editar-perfil__grupo">
            <legend>Sua imagem</legend>
            <p className="editar-perfil__dica">JPG, PNG ou WebP até 8 MB, ou GIF animado até 4 MB. Fica melhor uma imagem deitada.</p>
            {imagem && (
              <div className="editar-perfil__opcoes">
                <OpcaoFundo id="imagem" nome="Minha imagem" escolhido={fundo === 'imagem'} aoEscolher={setFundo}>
                  <FundoPerfil fundo="imagem" url={imagem.url} urlQuadro={imagem.urlQuadro} altura={altura} parado />
                </OpcaoFundo>
              </div>
            )}
            <div className="editar-perfil__linha">
              <button type="button" className="botao botao--fantasma" onClick={() => campoFundo.current.click()}>
                {imagem ? 'Trocar imagem' : 'Escolher imagem'}
              </button>
            </div>
            <input ref={campoFundo} type="file" accept="image/jpeg,image/png,image/webp,image/gif" hidden onChange={escolherFundo} />
            {fundo === 'imagem' && (
              <label className="editar-perfil__regua">
                Altura da imagem
                <input type="range" min="0" max="100" value={altura} onChange={(e) => setAltura(Number(e.target.value))} />
              </label>
            )}
            <p className="editar-perfil__erro" role="alert">
              {erros.fundo}
            </p>
          </fieldset>
        </div>

        <div className="editar-perfil__rodape">
          <p className="editar-perfil__erro" role="alert">
            {erros.geral}
          </p>
          <button type="button" className="botao botao--fantasma" onClick={aoFechar} disabled={salvando}>
            Cancelar
          </button>
          <button type="submit" className="botao botao--primario" disabled={salvando}>
            {salvando ? 'Salvando…' : 'Salvar'}
          </button>
        </div>
      </form>
    </dialog>
  );
}
