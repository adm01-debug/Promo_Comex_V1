import {
  criarFonteDeAvisos,
  criarFonteDeRegras,
  criarFonteDeRobos,
  criarFonteTarefas,
  registrarAdaptadorTarefas,
  type ClienteSupabase,
} from "../../vendor/promo-tarefas";
import { clienteSupabase } from "../../lib/supabase/cliente";
import { useUsuarioTarefasId } from "./useUsuarioTarefasId";

/** `sistema` que as tarefas do Comex gravam em `tarefas.sistema`. */
export const SISTEMA_TAREFAS = "comex";

let registrado = false;

/**
 * Liga o kit promo-tarefas ao banco do Comex uma única vez (E020): fonte na
 * tabela `tarefas` com `sistema = 'comex'`, a identidade pelo `colaborador_id`
 * e as abas opcionais de regras, robôs e modelos de aviso. As RPCs do motor
 * (`tarefas_pode_configurar*`) já barram quem não é dono do quadro.
 */
export function registrarTarefasDoComex(): void {
  if (registrado) return;
  const supabase = clienteSupabase();
  if (!supabase) return;
  registrado = true;
  const cliente = supabase as unknown as ClienteSupabase;
  registrarAdaptadorTarefas({
    fonte: criarFonteTarefas(cliente, { sistema: SISTEMA_TAREFAS }),
    useUsuarioId: useUsuarioTarefasId,
    regras: criarFonteDeRegras(cliente),
    robos: criarFonteDeRobos(cliente),
    avisos: criarFonteDeAvisos(cliente),
    log: { error: (...args: unknown[]) => console.error("[tarefas]", ...args) },
  });
}
