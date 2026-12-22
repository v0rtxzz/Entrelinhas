// Logo do site: o "E" é um livro visto de lado, com o marcador saindo do meio.
// O desenho oficial está em docs/marca/simbolo.svg.
export default function Logo({ claro = false }) {
  return (
    <span className={`logo ${claro ? 'logo--claro' : ''}`} role="img" aria-label="Entrelinhas">
      <svg className="logo__simbolo" viewBox="0 0 48 48" aria-hidden="true">
        <path d="M4 4h32v9H14v22h22v9H4z" fill="currentColor" />
        <path d="M17 18.5h29L41 24l5 5.5H17z" className="logo__marcador" />
      </svg>
      <span className="logo__texto" aria-hidden="true">
        ntrelinhas
      </span>
    </span>
  );
}
