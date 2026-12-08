import { defineConfig } from "@playwright/test";

// End-to-end flow against a running stack (local compose or Azure). "chrome" uses the installed Chrome; empty uses bundled Chromium (CI).
export default defineConfig({
  testDir: "tests/e2e",
  timeout: 60_000,
  expect: { timeout: 8_000 },
  reporter: [["list"], ["junit", { outputFile: process.env.JUNIT_OUT ?? "test-results/e2e-junit.xml" }]],
  use: { baseURL: process.env.WEB_URL ?? "http://localhost:3000", channel: process.env.PW_CHANNEL || undefined },
});
