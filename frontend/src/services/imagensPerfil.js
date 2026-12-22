// Foto e fundo do perfil: prepara a imagem no navegador e envia para a
// pasta da própria conta no Supabase Storage (bucket "perfis").
// Redesenhar a imagem também tira dela os dados escondidos da câmera
// (local e horário da foto). O GIF vai como está, para não perder o movimento.
import { supabase } from '../config/supabase.js';

const MB = 1024 * 1024;
const FOTOS = ['image/jpeg', 'image/png', 'image/webp'];

export const LIMITES = { foto: 5 * MB, fundo: 8 * MB, gif: 4 * MB };

/** Endereço público de uma imagem de perfil (ou null). */
export function urlImagem(caminho) {
  return caminho ? supabase.storage.from('perfis').getPublicUrl(caminho).data.publicUrl : null;
}

function abrir(arquivo) {
  return new Promise((ok, falha) => {
    const url = URL.createObjectURL(arquivo);
    const imagem = new Image();
    imagem.onload = () => ok({ imagem, url });
    imagem.onerror = () => {
      URL.revokeObjectURL(url);
      falha(new Error('Não deu para abrir esse arquivo. Tente um JPG ou PNG.'));
    };
    imagem.src = url;
  });
}

/** Confere e abre a foto escolhida. */
export async function abrirFoto(arquivo) {
  if (!FOTOS.includes(arquivo.type)) throw new Error('Escolha uma foto JPG, PNG ou WebP.');
  if (arquivo.size > LIMITES.foto) throw new Error('Essa foto passa de 5 MB. Escolha uma menor.');
  return abrir(arquivo);
}

/** Confere e prepara a imagem de fundo. No GIF, guarda também o primeiro quadro. */
export async function prepararFundo(arquivo) {
  const gif = arquivo.type === 'image/gif';
  if (!gif && !FOTOS.includes(arquivo.type)) throw new Error('Escolha uma imagem JPG, PNG, WebP ou GIF.');
  if (gif && arquivo.size > LIMITES.gif) throw new Error('Esse GIF passa de 4 MB. Escolha um menor.');
  if (arquivo.size > LIMITES.fundo) throw new Error('Essa imagem passa de 8 MB. Escolha uma menor.');

  const { imagem, url } = await abrir(arquivo);
  const escala = Math.min(1, 1600 / Math.max(imagem.naturalWidth, imagem.naturalHeight));
  const largura = Math.max(1, Math.round(imagem.naturalWidth * escala));
  const altura = Math.max(1, Math.round(imagem.naturalHeight * escala));
  const parada = await desenhar(largura, altura, (c) => c.drawImage(imagem, 0, 0, largura, altura));
  if (!gif) {
    URL.revokeObjectURL(url);
    return { arquivo: parada, url: URL.createObjectURL(parada), quadro: null, urlQuadro: null };
  }
  return { arquivo, url, quadro: parada, urlQuadro: URL.createObjectURL(parada) };
}

/** Desenha em um quadro novo e devolve o JPG. */
export function desenhar(largura, altura, pintar) {
  const quadro = document.createElement('canvas');
  quadro.width = largura;
  quadro.height = altura;
  const c = quadro.getContext('2d');
  c.fillStyle = '#ffffff'; // partes transparentes do PNG
  c.fillRect(0, 0, largura, altura);
  pintar(c);
  return new Promise((ok, falha) => {
    quadro.toBlob((b) => (b ? ok(b) : falha(new Error('Não deu para preparar a imagem. Tente outra.'))), 'image/jpeg', 0.86);
  });
}

/** Envia e devolve o caminho guardado no perfil. tipo: foto | fundo | quadro */
export async function enviarImagem(usuarioId, tipo, arquivo) {
  const codigo = Date.now().toString(36) + Math.random().toString(36).slice(2, 8);
  const caminho = `${usuarioId}/${tipo}-${codigo}.${arquivo.type === 'image/gif' ? 'gif' : 'jpg'}`;
  const { error } = await supabase.storage.from('perfis').upload(caminho, arquivo, {
    contentType: arquivo.type,
    cacheControl: '3600', // curto: uma imagem removida pela equipe some logo
    upsert: false,
  });
  if (error) throw new Error('Não foi possível enviar a imagem. Tente novamente.');
  return caminho;
}

/** Desfaz um envio que não chegou a ser salvo no perfil. */
export async function descartarImagens(caminhos) {
  if (caminhos.length) await supabase.storage.from('perfis').remove(caminhos).catch(() => {});
}
