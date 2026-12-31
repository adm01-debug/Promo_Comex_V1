import { z } from "zod";

/** Os sete papéis do enum `app_role` (ver `authRoles.ts`). */
export const PAPEIS = z.enum([
  "admin",
  "coordinator",
  "buyer",
  "finance",
  "viewer",
  "diretor",
  "assistente",
]);

const empresa = z.object({ tenant_id: z.string().uuid(), nome: z.string() });

/**
 * Formato exato do JSON de `perfil_atual()` (contrato, "Formatos trocados entre
 * funções"). `usuario_id` é o id do `auth.users`; `tenant_id` é a empresa atual
 * segundo o banco.
 */
export const esquemaPerfilAtual = z.object({
  usuario_id: z.string().uuid(),
  nome: z.string().nullable().default(null),
  email: z.string().nullable().default(null),
  papeis: z.array(PAPEIS).default([]),
  tenant_id: z.string().uuid().nullable().default(null),
  empresas: z.array(empresa).default([]),
});

export type PerfilAtual = z.infer<typeof esquemaPerfilAtual>;
