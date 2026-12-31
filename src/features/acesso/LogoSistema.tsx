export function LogoSistema({ nome }: { nome: string }) {
  return (
    <div aria-label="Promo Comex">
      <span aria-hidden="true">◆</span> <strong>{nome}</strong>
    </div>
  );
}
