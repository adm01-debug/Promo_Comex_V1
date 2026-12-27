import { defineConfig } from "vite";
import react from "@vitejs/plugin-react-swc";
import pkg from "./package.json" with { type: "json" };

export default defineConfig({
  plugins: [react()],
  server: {
    port: 8080,
  },
  define: {
    __APP_VERSION__: JSON.stringify(pkg.version),
  },
});
