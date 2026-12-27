/// <reference types="vitest/config" />
import { defineConfig } from "vite";
import react from "@vitejs/plugin-react-swc";
import pkg from "./package.json" with { type: "json" };

export default defineConfig({
  plugins: [react()],
  // A porta 8080 é a do projeto. Se estiver ocupada na máquina, use `npm run dev -- --port 8090`.
  server: {
    port: 8080,
    strictPort: true,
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
