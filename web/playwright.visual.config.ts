import { defineConfig } from "@playwright/test";

// Visual snapshots of the Storybook stories. Fonts render differently per OS, so baselines carry the platform (-win32, -linux).
export default defineConfig({
  testDir: "tests/visual",
  snapshotPathTemplate: "{testDir}/__snapshots__/{arg}-{platform}{ext}",
  timeout: 30_000,
  expect: { toHaveScreenshot: { maxDiffPixelRatio: 0.01 } },
  reporter: [["list"], ["junit", { outputFile: process.env.JUNIT_OUT ?? "test-results/visual-junit.xml" }]],
  webServer: { command: "npx http-server storybook-static -p 6006 -s", url: "http://localhost:6006", reuseExistingServer: true, timeout: 30_000 },
  use: { baseURL: "http://localhost:6006", channel: process.env.PW_CHANNEL || undefined, viewport: { width: 800, height: 400 } },
});
