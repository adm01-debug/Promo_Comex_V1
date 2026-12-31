import { Outlet } from "react-router-dom";

/** Casca da área autenticada. A E309 põe aqui o menu, o cabeçalho e o rodapé. */
export function LayoutAutenticado() {
  return (
    <main className="min-h-full">
      <Outlet />
    </main>
  );
}
