import { useAuth } from "../acesso/hooks/useAuth";

/**
 * Identidade usada pelo kit: `perfil_atual()` já devolve em `usuario_id` o id
 * que as tarefas do Comex gravam em `tarefas.criado_por_id`/`responsavel_id`.
 * Sem sessão a tela fica sem dados; nada de chamada extra ao banco.
 */
export function useUsuarioTarefasId(): string {
  const { perfil } = useAuth();
  return perfil?.usuario_id ?? "";
}
