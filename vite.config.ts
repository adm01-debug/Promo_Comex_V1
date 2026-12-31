/// <reference types="vitest/config" />
import { fileURLToPath } from "node:url";
import { defineConfig } from "vite";
import react from "@vitejs/plugin-react-swc";
import tailwindcss from "@tailwindcss/vite";
import pkg from "./package.json" with { type: "json" };

export default defineConfig({
  plugins: [react(), tailwindcss()],
  // A porta 8080 é a do projeto. Se estiver ocupada na máquina, use `npm run dev -- --port 8090`.
  server: {
    port: 8080,
    strictPort: true,
  },
  resolve: {
    // E304: alias de importacao do projeto.
    alias: { "@": fileURLToPath(new URL("./src", import.meta.url)) },
  },
  define: {
    __APP_VERSION__: JSON.stringify(pkg.version),
  },
  test: {
    environment: "jsdom",
    globals: true,
    setupFiles: ["./vitest.setup.ts"],
    include: ["src/**/*.test.{ts,tsx}", "scripts/**/*.test.mjs", "packages/**/*.test.ts"],
    exclude: ["node_modules", "dist", "src/vendor/**", "supabase/**"],
  },
});
