import type { StorybookConfig } from "@storybook/react-vite";

const config: StorybookConfig = {
  stories: ["../components/**/*.stories.tsx"],
  framework: "@storybook/react-vite",
  core: { disableTelemetry: true },
  // tsconfig keeps "jsx": "preserve" for Next.js, so tell esbuild to use the automatic runtime.
  viteFinal: async (cfg) => ({ ...cfg, esbuild: { ...cfg.esbuild, jsx: "automatic" } }),
};
export default config;
