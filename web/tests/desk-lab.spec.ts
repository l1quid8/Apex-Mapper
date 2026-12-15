import { expect, test } from "@playwright/test";

test("the module bench mounts a named lab", async ({ page }) => {
  page.on("pageerror", (error) => {
    throw error;
  });
  await page.goto("/?desktop&lab=hello");
  await expect(page.getByTestId("lab-hello")).toContainText("Lab ready");
  await page.goto("/?desktop&lab=missing");
  await expect(page.getByRole("alert")).toHaveText("No lab named missing");
});
