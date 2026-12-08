import vue from "@vitejs/plugin-vue";
import { defineConfig } from "vite";

// One self-contained script that registers <incident-panel>; the Next.js app loads it from /incident-panel.js.
export default defineConfig({
  plugins: [vue({ customElement: true })],
  define: { "process.env.NODE_ENV": '"production"' },
  build: {
    lib: { entry: "src/main.ts", name: "IncidentPanel", formats: ["iife"], fileName: () => "incident-panel.js" },
    cssCodeSplit: false,
  },
});
