// Mensagem de quando não há nada para mostrar (RF22)
export default function EstadoVazio({ titulo = 'Nada por aqui', mensagem, children }) {
  return (
    <div className="estado-vazio">
      <h3>{titulo}</h3>
      {mensagem && <p>{mensagem}</p>}
      {children && <div className="estado-vazio__acoes">{children}</div>}
    </div>
  );
}
