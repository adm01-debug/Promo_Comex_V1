import { render, screen } from "@testing-library/react";
import { describe, expect, it } from "vitest";
import App from "./App";

describe("App", () => {
  it("mostra um título de nível 1 com o nome do produto", () => {
    render(<App />);
    const titulo = screen.getByRole("heading", { level: 1 });
    expect(titulo).toHaveTextContent("Promo Comex");
  });

  it("avisa que o Supabase não está configurado quando faltam variáveis", () => {
    render(<App />);
    expect(screen.getByText("Supabase: não configurado")).toBeInTheDocument();
  });
});
