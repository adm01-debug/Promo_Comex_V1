import {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useMemo,
  useRef,
  useState,
  type ReactNode,
} from "react";
import type { Session, User } from "@supabase/supabase-js";
import { useQuery, useQueryClient } from "@tanstack/react-query";
import { clienteSupabase } from "../../../lib/supabase/cliente";
import { chaves, limparCacheDeConsultas } from "../../../lib/consultas/cliente";
import { empresaValida, useEmpresaAtual, type Empresa } from "../../../stores/empresaAtual";
import { esquemaPerfilAtual, type PerfilAtual } from "../schemas/perfilAtual";
import type { AppRole } from "../types/authRoles";

export type ResultadoEntrar = { ok: true } | { ok: false; mensagem: string };

export type ContextoAutenticacao = {
  /** Ainda resolvendo a sessão do navegador. */
  loading: boolean;
  /** Sessão com `perfil_atual()` ainda voltando: não é "conta sem papel". */
  perfilCarregando: boolean;
  /** A leitura de `perfil_atual()` falhou; a tela mostra o erro com o `requestId`. */
  erroPerfil: string | null;
  /** `requestId` devolvido pelo banco quando a leitura falhou. */
  requestIdPerfil: string | null;
  session: Session | null;
  user: User | null;
  perfil: PerfilAtual | null;
  papeis: AppRole[];
  empresas: Empresa[];
  empresaAtual: Empresa | null;
  hasRole: (papeis: AppRole | AppRole[]) => boolean;
  trocarEmpresa: (tenantId: string) => void;
  entrar: (email: string, senha: string) => Promise<ResultadoEntrar>;
  sair: () => Promise<void>;
  recarregarPerfil: () => void;
};

const Contexto = createContext<ContextoAutenticacao | null>(null);

const MENSAGEM_PERFIL = "Não foi possível carregar o seu perfil. Tente de novo.";

function idDaRequisicao(mensagem: string | undefined): string | null {
  const casamento = /requestId=([0-9a-fA-F-]+)/.exec(mensagem ?? "");
  return casamento?.[1] ?? null;
}

/**
 * E307 — sessão, perfil, papéis e empresa atual. O `perfil_atual()` do banco
 * substitui as quatro leituras do molde (`profiles`, `user_roles`,
 * `current_tenant_id`, `user_tenants`); papéis nunca são deduzidos no front.
 */
export function AuthProvider({ children }: { children: ReactNode }) {
  const [session, setSession] = useState<Session | null>(null);
  const [loading, setLoading] = useState(true);
  const renovado = useRef(false);
  const usuarioId = session?.user?.id ?? "";

  const consultaPerfil = useQuery({
    queryKey: chaves.acesso.perfil(usuarioId || "sem-sessao"),
    enabled: !!usuarioId,
    staleTime: Infinity,
    retry: 0,
    queryFn: async (): Promise<PerfilAtual> => {
      const supabase = clienteSupabase();
      if (!supabase) throw new Error("Supabase não configurado.");
      const { data, error } = await supabase.rpc("perfil_atual");
      if (error) {
        const erro = new Error(error.message) as Error & { requestId?: string | null };
        erro.requestId = idDaRequisicao(error.message);
        throw erro;
      }
      const analise = esquemaPerfilAtual.safeParse(data);
      if (!analise.success) {
        // Contrato quebrado: nunca tela em branco, sempre o motivo escrito.
        throw new Error(
          `O perfil veio num formato inesperado (${analise.error.issues.map((i) => i.path.join(".")).join(", ")}).`,
        );
      }
      return analise.data;
    },
  });

  // Um 401 renova a sessão uma vez; se não der, sai guardando a rota.
  useEffect(() => {
    if (consultaPerfil.error && !renovado.current) {
      renovado.current = true;
      void clienteSupabase()?.auth.refreshSession();
    }
  }, [consultaPerfil.error]);

  useEffect(() => {
    const supabase = clienteSupabase();
    let ativo = true;
    if (!supabase) {
      // Sem cliente não há sessão a esperar: o estado muda fora do corpo do efeito.
      void Promise.resolve().then(() => setLoading(false));
      return;
    }
    void supabase.auth.getSession().then(({ data }) => {
      if (!ativo) return;
      setSession(data.session ?? null);
      setLoading(false);
    });
    const { data } = supabase.auth.onAuthStateChange((_evento, novaSessao) => {
      // Só estado aqui: chamar o Supabase dentro do aviso trava o cliente.
      setSession(novaSessao ?? null);
      setLoading(false);
    });
    return () => {
      ativo = false;
      data.subscription.unsubscribe();
    };
  }, []);

  const perfil = consultaPerfil.data ?? null;
  // Direto da consulta: na primeira pintura a guarda não pode mandar para
  // `/sem-acesso` uma conta cuja leitura falhou.
  const erroDoBanco =
    (consultaPerfil.error as (Error & { requestId?: string | null }) | null) ?? null;
  const erroDePerfil = erroDoBanco ? erroDoBanco.message || MENSAGEM_PERFIL : null;
  const requestIdPerfil = erroDoBanco?.requestId ?? null;
  const papeis = useMemo<AppRole[]>(() => (perfil?.papeis ?? []) as AppRole[], [perfil]);
  const empresas = useMemo<Empresa[]>(() => perfil?.empresas ?? [], [perfil]);

  const escolhaSalva = useEmpresaAtual((e) => e.empresa);
  const escolher = useEmpresaAtual((e) => e.escolher);
  const limparEmpresa = useEmpresaAtual((e) => e.limpar);

  useEffect(() => {
    if (!perfil) return;
    const salva = empresaValida(escolhaSalva, empresas);
    if (salva) return;
    const doBanco = perfil.tenant_id
      ? (empresas.find((e) => e.tenant_id === perfil.tenant_id) ?? null)
      : null;
    escolher(doBanco ?? empresas[0] ?? { tenant_id: "", nome: "" });
  }, [perfil, empresas, escolhaSalva, escolher]);

  const empresaAtual = empresaValida(escolhaSalva, empresas) ?? empresas[0] ?? null;

  const hasRole = useCallback(
    (pedidos: AppRole | AppRole[]) => {
      const lista = Array.isArray(pedidos) ? pedidos : [pedidos];
      return papeis.some((papel) => lista.includes(papel));
    },
    [papeis],
  );

  const queryClient = useQueryClient();
  const trocarEmpresa = useCallback(
    (tenantId: string) => {
      const alvo = empresas.find((e) => e.tenant_id === tenantId);
      if (!alvo) return;
      escolher(alvo);
      void queryClient.invalidateQueries();
    },
    [empresas, escolher, queryClient],
  );

  const entrar = useCallback(async (email: string, senha: string): Promise<ResultadoEntrar> => {
    const supabase = clienteSupabase();
    if (!supabase) return { ok: false, mensagem: "Sistema sem configuração do Supabase." };
    const { error } = await supabase.auth.signInWithPassword({ email, password: senha });
    if (error) return { ok: false, mensagem: "E-mail ou senha incorretos." };
    return { ok: true };
  }, []);

  const sair = useCallback(async () => {
    const supabase = clienteSupabase();
    await supabase?.auth.signOut();
    limparCacheDeConsultas();
    limparEmpresa();
    setSession(null);
    window.location.assign("/entrar");
  }, [limparEmpresa]);

  const recarregarPerfil = useCallback(() => {
    renovado.current = false;
    void consultaPerfil.refetch();
  }, [consultaPerfil]);

  const valor = useMemo<ContextoAutenticacao>(
    () => ({
      loading,
      perfilCarregando: !!usuarioId && consultaPerfil.isPending && !consultaPerfil.error,
      erroPerfil: erroDePerfil,
      requestIdPerfil,
      session,
      user: session?.user ?? null,
      perfil,
      papeis,
      empresas,
      empresaAtual,
      hasRole,
      trocarEmpresa,
      entrar,
      sair,
      recarregarPerfil,
    }),
    [
      loading,
      usuarioId,
      consultaPerfil.isPending,
      consultaPerfil.error,
      erroDePerfil,
      requestIdPerfil,
      session,
      perfil,
      papeis,
      empresas,
      empresaAtual,
      hasRole,
      trocarEmpresa,
      entrar,
      sair,
      recarregarPerfil,
    ],
  );

  return <Contexto.Provider value={valor}>{children}</Contexto.Provider>;
}

export function useAuth(): ContextoAutenticacao {
  const contexto = useContext(Contexto);
  if (!contexto) throw new Error("useAuth precisa estar dentro de <AuthProvider>.");
  return contexto;
}
