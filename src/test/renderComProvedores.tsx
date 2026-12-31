import type { ReactNode } from "react";
import { render, type RenderOptions } from "@testing-library/react";
import { MemoryRouter } from "react-router-dom";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";

/** Desenho de teste: cache novo por teste (sem dado vazando entre casos) e rota em memória. */
export function renderComProvedores(
  ui: ReactNode,
  { rota = "/", ...opcoes }: { rota?: string } & Omit<RenderOptions, "wrapper"> = {},
) {
  const cliente = new QueryClient({
    defaultOptions: { queries: { retry: false, gcTime: 0 }, mutations: { retry: false } },
  });
  return render(
    <QueryClientProvider client={cliente}>
      <MemoryRouter initialEntries={[rota]}>{ui}</MemoryRouter>
    </QueryClientProvider>,
    opcoes,
  );
}

/** Mesmo desenho, com o provedor de sessão por fora (quando o caso precisa dele). */
export function renderComSessao(
  ui: ReactNode,
  { rota = "/", ...opcoes }: { rota?: string } & Omit<RenderOptions, "wrapper"> = {},
) {
  return renderComProvedores(ui, { rota, ...opcoes });
}
