// Os tipos que o @testing-library/jest-dom@8 publica em `./vitest` nÃ£o ampliam a
// interface `Assertion` do vitest 5 (o `skipLibCheck` esconde o erro dentro do .d.ts
// da biblioteca), entÃ£o `toBeInTheDocument` e companhia nÃ£o sÃ£o reconhecidos. Este
// arquivo faz a mesma ampliaÃ§Ã£o usando o tipo exportado pelo prÃ³prio pacote.
import type { TestingLibraryMatchers } from "@testing-library/jest-dom/matchers";

declare module "vitest" {
  interface Assertion<R, T> extends TestingLibraryMatchers<T, R> {}
}
