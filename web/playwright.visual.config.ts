import { defineConfig } from "@playwright/test";

// Visual snapshots of the Storybook stories. Baselines are stored without a platform suffix so CI (Linux) and this PC (Windows) share them.
export default defineConfig({
  testDir: "tests/visual",
  snapshotPathTemplate: "{testDir}/__snapshots__/{arg}{ext}",
  timeout: 30_000,
  expect: { toHaveScreenshot: { maxDiffPixelRatio: 0.03 } },
  reporter: [["list"], ["junit", { outputFile: process.env.JUNIT_OUT ?? "test-results/visual-junit.xml" }]],
  webServer: { command: "npx http-server storybook-static -p 6006 -s", url: "http://localhost:6006", reuseExistingServer: true, timeout: 30_000 },
  use: { baseURL: "http://localhost:6006", channel: process.env.PW_CHANNEL || undefined, viewport: { width: 800, height: 400 } },
});
