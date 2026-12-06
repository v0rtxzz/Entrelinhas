// Copia para public/ocr os arquivos do reconhecimento de texto (OCR):
// o "worker", o motor em WebAssembly e o idioma português. Assim o próprio
// site serve tudo, sem depender de CDN de terceiros. Roda antes do build.
import { copyFileSync, mkdirSync } from 'node:fs';
import { createRequire } from 'node:module';
import { dirname, join } from 'node:path';

const require = createRequire(import.meta.url);
const destino = new URL('../public/ocr/', import.meta.url).pathname;
mkdirSync(destino, { recursive: true });

const tesseract = dirname(require.resolve('tesseract.js/package.json'));
const core = dirname(require.resolve('tesseract.js-core/package.json'));
const por = dirname(require.resolve('@tesseract.js-data/por/package.json'));

const arquivos = [
  [join(tesseract, 'dist/worker.min.js'), 'worker.min.js'],
  [join(core, 'tesseract-core-lstm.wasm.js'), 'tesseract-core-lstm.wasm.js'],
  [join(core, 'tesseract-core-simd-lstm.wasm.js'), 'tesseract-core-simd-lstm.wasm.js'],
  [join(por, '4.0.0_best_int/por.traineddata.gz'), 'por.traineddata.gz'],
];
for (const [de, para] of arquivos) copyFileSync(de, join(destino, para));
console.log('OCR: arquivos copiados para public/ocr');
