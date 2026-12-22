// =====================================================================
// DESENHOS PRONTOS PARA O FUNDO DO PERFIL
// Cada desenho é feito na hora em um <canvas>: não pesa como um vídeo e
// fica nítido em qualquer tela. pinta(contexto, largura, altura, tempo)
// usa uma régua de 230 unidades de altura. "move" = tem movimento.
// =====================================================================
const TINTA = '#12161c';
const AMARELO = '#ffd21f';
const PAPEL = '#f4f1e8';

// número "sorteado" sempre igual, para o desenho não pular
const sorte = (n) => {
  const x = Math.sin(n * 127.1 + 311.7) * 43758.5453;
  return x - Math.floor(x);
};

const LOMBADAS = ['#8f2d25', '#1e4b43', '#c89a2b', '#263a5e', '#d8cfb8', '#5a3140', '#3f5a34', '#b4552d', '#1b2129'];
const clara = (h) => {
  const n = parseInt(h.slice(1), 16);
  return (n >> 16) * 0.3 + ((n >> 8) & 255) * 0.59 + (n & 255) * 0.11 > 150;
};
function prateleira(c, L, y, h, desloc, semente) {
  const N = 60,
    ls = [];
  let soma = 0;
  for (let i = 0; i < N; i++) {
    const w = h * (0.13 + sorte(i + semente) * 0.17);
    ls.push(w);
    soma += w;
  }
  let x = -(((desloc % soma) + soma) % soma);
  for (let i = 0; x < L; i++) {
    const k = i % N,
      w = ls[k];
    if (x + w > 0) {
      const a = h * (0.68 + sorte(k * 3 + semente) * 0.27),
        cor = LOMBADAS[Math.floor(sorte(k * 7 + semente) * LOMBADAS.length)],
        t = y + h - a;
      c.fillStyle = cor;
      c.fillRect(x, t, w - 1.2, a);
      c.fillStyle = clara(cor) ? '#12161c99' : '#f4f1e8b0';
      const m = sorte(k * 11 + semente);
      if (m < 0.4) {
        c.fillRect(x + w * 0.2, t + a * 0.12, w * 0.6 - 1.2, 1.6);
        c.fillRect(x + w * 0.2, t + a * 0.85, w * 0.6 - 1.2, 1.6);
      } else if (m < 0.75) {
        c.fillRect(x + w * 0.4, t + a * 0.2, Math.max(1.6, w * 0.18), a * 0.45);
      } else {
        c.fillRect(x + w * 0.18, t + a * 0.16, w * 0.64 - 1.2, a * 0.22);
      }
    }
    x += w;
  }
  c.fillStyle = '#3b2a1f';
  c.fillRect(0, y + h, L, h * 0.07);
}
export const CENAS = {
  estante: {
    nome: 'Estante',
    move: 1,
    pinta(c, L, A, t) {
      c.fillStyle = '#1d1612';
      c.fillRect(0, 0, L, A);
      const h = A * 0.44;
      prateleira(c, L, A * 0.02, h, t * 7 + 40, 1);
      prateleira(c, L, A * 0.52, h, -t * 5 + 300, 90);
    },
  },
  reticula: {
    nome: 'Retícula',
    move: 1,
    pinta(c, L, A, t) {
      c.fillStyle = AMARELO;
      c.fillRect(0, 0, L, A);
      c.fillStyle = TINTA;
      const p = 11;
      c.beginPath();
      for (let j = -1; j * p * 0.87 < A + p; j++)
        for (let i = -1; i * p < L + p; i++) {
          const x = i * p + (j % 2 ? p / 2 : 0),
            y = j * p * 0.87;
          const o = Math.sin(x * 0.012 + t * 0.5) * 0.5 + Math.sin(x * 0.005 - y * 0.02 - t * 0.35) * 0.5,
            r = p * 0.62 * Math.max(0, (y / A) * 1.05 + o * 0.42 - 0.12);
          if (r > 0.35) {
            const q = Math.min(r, p * 0.72);
            c.moveTo(x + q, y);
            c.arc(x, y, q, 0, 7);
          }
        }
      c.fill();
    },
  },
  marcador: {
    nome: 'Marca-texto',
    move: 1,
    pinta(c, L, A, t) {
      c.fillStyle = PAPEL;
      c.fillRect(0, 0, L, A);
      const e = A / 8,
        cols = Math.max(1, Math.round(L / 430)),
        lc = L / cols;
      for (let k = 0; k < cols; k++) {
        const x0 = k * lc + lc * 0.08,
          lar = lc * 0.84;
        for (let l = 0; l < 8; l++) {
          const y = e * (l + 0.5),
            id = k * 8 + l,
            fim = l === 3 || l === 7 ? 0.55 : 1;
          if (sorte(id + 5) > 0.62) {
            const ciclo = 16,
              f = ((t + sorte(id) * ciclo + 7) % ciclo) / ciclo,
              g = Math.min(1, f / 0.18),
              sai = f > 0.88 ? 1 - (f - 0.88) / 0.12 : 1;
            c.globalAlpha = sai;
            c.fillStyle = AMARELO;
            c.fillRect(x0 - 4, y - e * 0.36, (lar * fim * 0.92 + 8) * (1 - Math.pow(1 - g, 3)), e * 0.72);
            c.globalAlpha = 1;
          }
          let x = x0,
            i = 0;
          c.fillStyle = '#12161ccc';
          while (x < x0 + lar * fim - 14) {
            const w = Math.min(12 + sorte(id * 31 + i) * 46, x0 + lar * fim - x);
            c.fillRect(x, y - e * 0.1, w, e * 0.2);
            x += w + 7;
            i++;
          }
        }
      }
    },
  },
  cidade: {
    nome: 'Cidade à noite',
    move: 1,
    pinta(c, L, A, t) {
      c.fillStyle = '#101a2e';
      c.fillRect(0, 0, L, A);
      c.fillStyle = '#f4e7b8';
      c.beginPath();
      c.arc(L * 0.82, A * 0.26, A * 0.11, 0, 7);
      c.fill();
      for (let f = 0; f < 2; f++) {
        let x = -10,
          i = 0;
        while (x < L) {
          const s = i + f * 50,
            w = 44 + sorte(s) * 52,
            h = A * ((f ? 0.3 : 0.48) + sorte(s * 3) * 0.3);
          c.fillStyle = f ? '#080c15' : '#1a2742';
          c.fillRect(x, A - h, w, h);
          if (f) {
            const n = Math.floor((w - 10) / 12);
            for (let a = 0; a < Math.floor(h / 15); a++)
              for (let b = 0; b < n; b++) {
                const id = s * 97 + a * 13 + b,
                  q = sorte(id);
                if (q > 0.52) {
                  const liga = Math.sin(t * (0.12 + q * 0.12) + q * 40);
                  c.globalAlpha = Math.max(0, Math.min(1, liga * 3 + 0.8));
                  c.fillStyle = q > 0.93 ? '#f4f1e8' : AMARELO;
                  c.fillRect(x + 8 + b * 12, A - h + 8 + a * 15, 6, 8);
                }
              }
            c.globalAlpha = 1;
          }
          x += w + (f ? 6 : -4);
          i++;
        }
      }
      c.strokeStyle = '#b9cdf02e';
      c.lineWidth = 1;
      c.beginPath();
      for (let i = 0; i < L / 9; i++) {
        const v = 170 + sorte(i) * 90,
          y = ((sorte(i * 5) * A + t * v) % (A + 30)) - 20,
          x = ((((sorte(i * 9) * (L + 60) - t * v * 0.18) % (L + 60)) + L + 60) % (L + 60)) - 30;
        c.moveTo(x, y);
        c.lineTo(x - 3, y + 16);
      }
      c.stroke();
    },
  },
  quadros: {
    nome: 'Quadrinhos',
    pinta(c, L, A) {
      c.fillStyle = '#fff';
      c.fillRect(0, 0, L, A);
      const cs = [AMARELO, TINTA, '#c43d2f', '#2f5fa8', '#fff', AMARELO, '#c43d2f', TINTA];
      let x = 6,
        i = 0;
      while (x < L) {
        const w = A * (0.38 + sorte(i + 3) * 0.42),
          d = A * 0.12;
        c.save();
        c.beginPath();
        c.moveTo(x + d, 6);
        c.lineTo(x + w + d, 6);
        c.lineTo(x + w - d, A - 6);
        c.lineTo(x - d, A - 6);
        c.closePath();
        c.fillStyle = cs[i % 8];
        c.fill();
        c.clip();
        if (i % 3 === 0) {
          c.strokeStyle = TINTA;
          c.lineWidth = 1.5;
          for (let r = 0; r < 40; r++) {
            const g = (r / 40) * 6.283,
              R = A * (0.3 + sorte(r) * 0.15);
            c.beginPath();
            c.moveTo(x + w / 2 + Math.cos(g) * R, A / 2 + Math.sin(g) * R);
            c.lineTo(x + w / 2 + Math.cos(g) * A * 2, A / 2 + Math.sin(g) * A * 2);
            c.stroke();
          }
        }
        if (i % 3 === 2) {
          c.fillStyle = '#12161c55';
          for (let a = 0; a < A; a += 8)
            for (let b = 0; b < w + d * 2; b += 8) {
              c.beginPath();
              c.arc(x - d + b, a, (2.6 * a) / A, 0, 7);
              c.fill();
            }
        }
        c.restore();
        c.strokeStyle = TINTA;
        c.lineWidth = 3;
        c.beginPath();
        c.moveTo(x + d, 6);
        c.lineTo(x + w + d, 6);
        c.lineTo(x + w - d, A - 6);
        c.lineTo(x - d, A - 6);
        c.closePath();
        c.stroke();
        x += w + 9;
        i++;
      }
    },
  },
  caderno: {
    nome: 'Caderno',
    pinta(c, L, A) {
      c.fillStyle = '#fbfaf5';
      c.fillRect(0, 0, L, A);
      c.fillStyle = '#a9c3dd';
      for (let y = A * 0.16; y < A; y += A * 0.115) c.fillRect(0, y, L, 1.3);
      c.fillStyle = '#d9675c';
      c.fillRect(L * 0.17, 0, 1.6, A);
    },
  },
  simbolo: {
    nome: 'Símbolo',
    pinta(c, L, A) {
      c.fillStyle = AMARELO;
      c.fillRect(0, 0, L, A);
      const p = 74,
        E = new Path2D('M4 4h32v9H14v22h22v9H4z'),
        M = new Path2D('M17 18.5h29L41 24l5 5.5H17z');
      for (let j = 0; j * p < A + p; j++)
        for (let i = -1; i * p < L + p; i++) {
          c.save();
          c.translate(i * p + (j % 2 ? p / 2 : 0) + 12, j * p + 4);
          c.fillStyle = TINTA;
          c.fill(E);
          c.fillStyle = '#fff';
          c.fill(M);
          c.restore();
        }
    },
  },
  tinta: {
    nome: 'Tinta',
    pinta(c, L, A) {
      c.fillStyle = '#232b36';
      c.fillRect(0, 0, L, A);
      c.fillStyle = '#2d3744';
      for (let i = 0; i < L / 26; i++) c.fillRect(i * 26, 0, i % 3 ? 1 : 3, A);
    },
  },
};

/** Pinta o desenho no canvas, no tamanho em que ele aparece na tela. */
export function pintarFundo(canvas, id, tempo) {
  const caixa = canvas.getBoundingClientRect();
  const cena = CENAS[id] || CENAS.estante;
  if (!caixa.width || !caixa.height) return;
  const densidade = Math.min(window.devicePixelRatio || 1, 2);
  const largura = Math.round(caixa.width * densidade);
  const altura = Math.round(caixa.height * densidade);
  if (canvas.width !== largura || canvas.height !== altura) {
    canvas.width = largura;
    canvas.height = altura;
  }
  const c = canvas.getContext('2d');
  const escala = altura / 230;
  c.setTransform(escala, 0, 0, escala, 0, 0);
  c.save();
  cena.pinta(c, largura / escala, 230, tempo);
  c.restore();
}
