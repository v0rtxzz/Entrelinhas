// Foto da pessoa em um círculo. Sem foto (ou se ela não abrir), a inicial do nome.
import { useEffect, useState } from 'react';
import { urlImagem } from '../../services/imagensPerfil.js';

export default function Avatar({ nome, foto, tamanho = 40, className = '' }) {
  const [falhou, setFalhou] = useState(false);
  useEffect(() => setFalhou(false), [foto]);

  const inicial = (nome || '?').trim().charAt(0).toUpperCase() || '?';
  return (
    <span className={`avatar ${className}`} style={{ width: tamanho, height: tamanho, fontSize: tamanho * 0.44 }} aria-hidden="true">
      {foto && !falhou ? <img src={urlImagem(foto)} alt="" onError={() => setFalhou(true)} /> : inicial}
    </span>
  );
}
