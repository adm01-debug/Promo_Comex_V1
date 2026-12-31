import {
  createContext,
  useContext,
  useCallback,
  useEffect,
  useMemo,
  useState,
  type ReactNode,
} from "react";
import { clienteSupabase } from "../../lib/supabase/cliente";

export type Perfil = {
  usuario_id: string | null;
  nome: string | null;
  email: string | null;
  papeis: string[];
};

type Sessao =
  | { estado: "carregando" }
  | { estado: "sem-configuracao" }
  | { estado: "anonimo" }
  | { estado: "erro"; mensagem: string }
  | { estado: "autenticado"; perfil: Perfil; recarregar: () => Promise<void> };

const Contexto = createContext<Sessao>({ estado: "carregando" });

export function SessaoProvider({ children }: { children: ReactNode }) {
  const [sessao, setSessao] = useState<Sessao>({ estado: "carregando" });

  const carregar = useCallback(async () => {
    const supabase = clienteSupabase();
    if (!supabase) {
      setSessao({ estado: "sem-configuracao" });
      return;
    }
    const { data: sessaoAuth, error: erroAuth } = await supabase.auth.getSession();
    if (erroAuth) {
      setSessao({
        estado: "erro",
        mensagem: "Não foi possível verificar a sua sessão. Tente de novo.",
      });
      return;
    }
    if (!sessaoAuth.session) {
      setSessao({ estado: "anonimo" });
      return;
    }
    const { data, error } = await supabase.rpc("perfil_atual");
    if (error) {
      setSessao({
        estado: "erro",
        mensagem: "Não foi possível carregar o seu perfil. Tente de novo.",
      });
      return;
    }
    const perfil = (data ?? {}) as Partial<Perfil>;
    setSessao({
      estado: "autenticado",
      perfil: {
        usuario_id: perfil.usuario_id ?? null,
        nome: perfil.nome ?? null,
        email: perfil.email ?? null,
        papeis: perfil.papeis ?? [],
      },
      recarregar: carregar,
    });
  }, []);

  useEffect(() => {
    void carregar();
    const supabase = clienteSupabase();
    if (!supabase) return;
    const { data } = supabase.auth.onAuthStateChange(() => {
      void carregar();
    });
    return () => data.subscription.unsubscribe();
  }, [carregar]);

  const valor = useMemo(() => sessao, [sessao]);
  return <Contexto.Provider value={valor}>{children}</Contexto.Provider>;
}

export function useSessao(): Sessao {
  return useContext(Contexto);
}
