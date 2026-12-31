import { useMemo, useState } from "react";
import { addMonths, endOfMonth, format, getDay, startOfMonth } from "date-fns";
import { ptBR, type Locale } from "date-fns/locale";
import { cn } from "../../lib/utils";

export interface CalendarProps {
  mode?: "single";
  locale?: Locale;
  selected?: Date;
  onSelect?: (data: Date | undefined) => void;
  className?: string;
}

const DIAS_DA_SEMANA = ["D", "S", "T", "Q", "Q", "S", "S"];

/** Calendário simples de dia único (substitui o react-day-picker até a E303). */
export function Calendar({ locale = ptBR, selected, onSelect, className }: CalendarProps) {
  const [mesVisivel, setMesVisivel] = useState<Date>(() => startOfMonth(selected ?? new Date()));
  const dias = useMemo(() => {
    const inicio = startOfMonth(mesVisivel);
    const total = endOfMonth(mesVisivel).getDate();
    const vazios = getDay(inicio);
    const celulas: (Date | null)[] = Array.from({ length: vazios }, () => null);
    for (let dia = 1; dia <= total; dia += 1)
      celulas.push(new Date(inicio.getFullYear(), inicio.getMonth(), dia, 12));
    return celulas;
  }, [mesVisivel]);

  return (
    <div className={cn("p-3", className)} role="group" aria-label="Calendário">
      <div className="mb-2 flex items-center justify-between">
        <button
          type="button"
          className="px-2"
          onClick={() => setMesVisivel(addMonths(mesVisivel, -1))}
          aria-label="Mês anterior"
        >
          ‹
        </button>
        <span className="text-sm font-medium capitalize">
          {format(mesVisivel, "LLLL 'de' yyyy", { locale })}
        </span>
        <button
          type="button"
          className="px-2"
          onClick={() => setMesVisivel(addMonths(mesVisivel, 1))}
          aria-label="Próximo mês"
        >
          ›
        </button>
      </div>
      <div className="grid grid-cols-7 gap-1 text-center text-xs text-muted-foreground">
        {DIAS_DA_SEMANA.map((dia, indice) => (
          <span key={`${dia}-${indice}`}>{dia}</span>
        ))}
      </div>
      <div className="grid grid-cols-7 gap-1">
        {dias.map((dia, indice) =>
          dia ? (
            <button
              key={indice}
              type="button"
              onClick={() => onSelect?.(dia)}
              aria-pressed={
                selected ? format(selected, "yyyy-MM-dd") === format(dia, "yyyy-MM-dd") : undefined
              }
              className={cn(
                "h-8 w-8 rounded-md text-sm hover:bg-accent",
                selected &&
                  format(selected, "yyyy-MM-dd") === format(dia, "yyyy-MM-dd") &&
                  "bg-primary text-primary-foreground",
              )}
            >
              {dia.getDate()}
            </button>
          ) : (
            <span key={`vazio-${indice}`} />
          ),
        )}
      </div>
    </div>
  );
}
