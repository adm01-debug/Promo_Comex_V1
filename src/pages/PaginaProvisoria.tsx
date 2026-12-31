import { useEffect } from "react";
import { useLocation, useNavigate, useSearchParams } from "react-router-dom";
import { tituloDaAba, tituloDaRota } from "../routes/tituloDaRota";
import { EstadoCarregando, EstadoErro, EstadoVazio } from "../components/estado";
import { TEXTOS_PROVISORIA, texto } from "../components/estado/textos";

/**
 * Página das rotas que ainda não têm tela (E308/E310). Mostra o título vindo do
 * contrato e, por `?estado=`, o carregando, o erro e o vazio de verdade.
 */
export function PaginaProvisoria({ rota }: { rota: string }) {
  const [parametros] = useSearchParams();
  const navegar = useNavigate();
  const localizacao = useLocation();
  const titulo = tituloDaRota(rota);
  const estado = parametros.get("estado");

  useEffect(() => {
    document.title = tituloDaAba(localizacao.pathname);
  }, [localizacao.pathname]);

  function tentarDeNovo() {
    const proximos = new URLSearchParams(parametros);
    proximos.delete("estado");
    const busca = proximos.toString();
    navegar(busca ? `?${busca}` : "?", { replace: true });
  }

  return (
    <section className="mx-auto max-w-5xl space-y-4 p-4 md:p-6" aria-labelledby="titulo-da-tela">
      <h1 id="titulo-da-tela" className="text-xl font-semibold">
        {titulo}
      </h1>
      {estado === "carregando" ? (
        <EstadoCarregando formato="tabela" oQue={titulo} />
      ) : estado === "erro" ? (
        <EstadoErro
          erro={{
            mensagem: "O sistema não conseguiu concluir a operação. Tente de novo.",
            requestId: "provisorio",
          }}
          oQueFalhou={titulo}
          aoTentarDeNovo={tentarDeNovo}
        />
      ) : (
        <EstadoVazio
          titulo={texto(TEXTOS_PROVISORIA.naoConstruida, { titulo })}
          descricao="Quando esta etapa do plano for implementada, o conteúdo aparece aqui."
          acao={{ rotulo: TEXTOS_PROVISORIA.voltarAoPainel, para: "/" }}
        />
      )}
    </section>
  );
}
