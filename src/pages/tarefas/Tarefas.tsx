import { TasksModule } from "../../vendor/promo-tarefas";
import { registrarTarefasDoComex } from "../../features/tarefas/registrarTarefas";

// Antes do primeiro desenho do módulo: sem adaptador, o kit lança erro de montagem.
registrarTarefasDoComex();

/** /tarefas — quadro do kit promo-tarefas, no vocabulário do sistema `comex`. */
export default function Tarefas() {
  return <TasksModule />;
}
