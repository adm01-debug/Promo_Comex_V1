import { assertEquals } from "@std/assert";

Deno.test("a soma do ambiente de teste confere", () => {
  assertEquals(1 + 1, 2);
});
