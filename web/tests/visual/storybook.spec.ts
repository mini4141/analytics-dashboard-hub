import { expect, test } from "@playwright/test";

const stories = ["components-eventschart--default", "components-eventschart--empty", "components-statcard--default", "components-button--primary", "components-button--ghost", "components-filterbar--default"];

for (const id of stories) {
  test(`story ${id} matches its snapshot`, async ({ page }) => {
    await page.goto(`/iframe.html?id=${id}&viewMode=story`);
    await page.locator("#storybook-root > *").first().waitFor();
    await expect(page.locator("#storybook-root")).toHaveScreenshot(`${id}.png`);
  });
}
