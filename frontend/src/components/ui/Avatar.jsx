// Círculo com a inicial do nome (no lugar de foto)
export default function Avatar({ nome, tamanho = 40 }) {
  const inicial = (nome || '?').trim().charAt(0).toUpperCase() || '?';
  return (
    <span className="avatar" style={{ width: tamanho, height: tamanho, fontSize: tamanho * 0.44 }} aria-hidden="true">
      {inicial}
    </span>
  );
}
