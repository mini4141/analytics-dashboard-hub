import { expect, test } from "@playwright/test";

const INGEST = process.env.INGEST_URL ?? "http://localhost:8081";

test("1,000 events posted to the Go ingest service show up as a chart update and an incident card", async ({ page, request }) => {
  await page.goto("/");
  const total = page.getByTestId("total");
  await expect(total).not.toHaveText("...");
  const before = Number(await total.innerText());
  expect(before).toBeGreaterThan(0); // seeded data renders

  const events = Array.from({ length: 1000 }, () => ({ source: "e2e", name: "error", value: 1 }));
  const res = await request.post(`${INGEST}/events`, { data: { events } });
  expect(res.ok()).toBeTruthy();

  // (900, not 1000: the oldest minute of the sliding window drops out meanwhile) within 5 seconds of the post, the chart count and the Vue incident panel both update
  await expect(async () => {
    expect(Number(await total.innerText())).toBeGreaterThanOrEqual(before + 900);
  }).toPass({ timeout: 5_000 });
  await expect(page.getByTestId("incident-card").first()).toContainText("error-spike", { timeout: 5_000 });
});

test("changing the filter refetches the series with the new name", async ({ page }) => {
  await page.goto("/");
  await expect(page.getByTestId("total")).not.toHaveText("...");
  const refetch = page.waitForRequest((r) => r.url().includes("/api/series") && r.url().includes("name=signup"));
  await page.getByLabel("Event", { exact: true }).selectOption("signup");
  await refetch;
  await expect(page.getByTestId("events-chart")).toBeVisible();
});
