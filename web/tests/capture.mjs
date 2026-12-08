// Screenshot sequence for the proof. Usage: node tests/capture.mjs <outdir> <prefix> <webUrl> <storybookUrl>
import { chromium } from "@playwright/test";

const [out, prefix, web, storybook] = process.argv.slice(2);
const browser = await chromium.launch({ channel: process.env.PW_CHANNEL || undefined });
const page = await browser.newPage({ viewport: { width: 1100, height: 900 } });
const shot = (n) => page.screenshot({ path: `${out}/${n}.png`, fullPage: true });

await page.goto(web);
await page.getByTestId("total").filter({ hasNotText: "..." }).waitFor();
await page.getByTestId("events-chart").waitFor();
await page.waitForTimeout(1500);
await shot(`01-${prefix}dashboard`); // seeded data, no incident yet

await page.getByRole("button", { name: "Send 1,000 error events" }).click();
await page.getByTestId("incident-card").first().waitFor({ timeout: 15000 });
await page.waitForTimeout(2500);
await shot(`02-${prefix}incidents`); // chart jumped, the Vue panel shows the incident card

await page.getByLabel("Event", { exact: true }).selectOption("error");
await page.waitForTimeout(3000);
await shot(`04-${prefix}filter-error`); // Redux filter changed the TanStack Query key and the chart

await page.setViewportSize({ width: 1300, height: 800 });
await page.goto(`${storybook}/?path=/story/components-eventschart--default`);
await page.frameLocator("#storybook-preview-iframe").locator("[data-testid=events-chart]").waitFor();
await page.waitForTimeout(1000);
await shot(`03-${prefix}storybook`);
await browser.close();
