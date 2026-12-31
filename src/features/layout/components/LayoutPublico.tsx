import { Outlet } from "react-router-dom";

/** Casca das telas públicas (links por token): sem sessão e sem menu. */
export function LayoutPublico() {
  return (
    <main className="min-h-full">
      <Outlet />
    </main>
  );
}
