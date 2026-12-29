/**
 * Log estruturado de toda função de borda: uma linha JSON por registro.
 *
 * Cada linha carrega mensagem, nível, carimbo, `requestId` e `functionName`; o
 * contexto passa por `clampContext` (redação e teto de tamanho) antes de sair.
 * Nível abaixo do `LOG_LEVEL` do ambiente não é emitido.
 */
import { clampContext, nivelDoAmbiente, normalizeLevel, safeTruncate } from "./logLevel.ts";
import { resolveRequestId } from "./request_id.ts";

const MAX_MENSAGEM = 45000;

export type LogLevel = "info" | "warn" | "error" | "debug";

const PESOS: Record<LogLevel, number> = { debug: 10, info: 20, warn: 30, error: 40 };

export interface LogEntry {
  message: string;
  level: LogLevel;
  timestamp: string;
  requestId: string;
  functionName: string;
  context?: Record<string, unknown>;
}

export class EdgeLogger {
  private readonly requestId: string;
  private readonly functionName: string;
  private readonly minimo: LogLevel;

  constructor(functionName: string, requestId?: string, nivelMinimo?: LogLevel) {
    this.functionName = functionName;
    this.requestId = requestId || crypto.randomUUID();
    this.minimo = nivelMinimo ?? (nivelDoAmbiente() as LogLevel);
  }

  /** Logger já amarrado ao `x-request-id` da requisição (ou a um novo). */
  static fromRequest(functionName: string, req: Request, nivelMinimo?: LogLevel): EdgeLogger {
    return new EdgeLogger(functionName, resolveRequestId(req), nivelMinimo);
  }

  /** Sai do logger quando o nível é menor que o mínimo do ambiente. */
  habilitado(level: LogLevel): boolean {
    return PESOS[normalizeLevel(level)] >= PESOS[this.minimo];
  }

  /** Linha JSON do registro, já redigida e truncada. */
  montar(level: LogLevel, message: string, context?: Record<string, unknown>): LogEntry {
    return {
      message: safeTruncate(typeof message === "string" ? message : String(message), MAX_MENSAGEM),
      level: normalizeLevel(level),
      timestamp: new Date().toISOString(),
      requestId: this.requestId,
      functionName: this.functionName,
      ...(context ? { context: clampContext(context) } : {}),
    };
  }

  private emitir(level: LogLevel, message: string, context?: Record<string, unknown>): void {
    if (!this.habilitado(level)) return;
    const linha = JSON.stringify(this.montar(level, message, context));
    switch (normalizeLevel(level)) {
      case "error":
        console.error(linha);
        break;
      case "warn":
        console.warn(linha);
        break;
      default:
        console.log(linha);
    }
  }

  info(message: string, context?: Record<string, unknown>): void {
    this.emitir("info", message, context);
  }

  warn(message: string, context?: Record<string, unknown>): void {
    this.emitir("warn", message, context);
  }

  error(message: string, context?: Record<string, unknown>): void {
    this.emitir("error", message, context);
  }

  debug(message: string, context?: Record<string, unknown>): void {
    this.emitir("debug", message, context);
  }

  getRequestId(): string {
    return this.requestId;
  }
}
