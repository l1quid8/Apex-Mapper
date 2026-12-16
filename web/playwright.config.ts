import { defineConfig } from "@playwright/test";
// PW_PORT lets several checkouts run the browser suite at the same time.
const port = process.env.PW_PORT ?? "5193";
export default defineConfig({
  testDir: "tests",
  testMatch: "**/*.spec.ts",
  workers: 1,
  timeout: 45000,
  use: {
    baseURL: "http://127.0.0.1:" + port,
    viewport: { width: 1360, height: 960 },
    channel: process.env.PW_CHANNEL ?? "chrome",
    launchOptions: { args: ["--enable-unsafe-swiftshader"] },
    trace: "retain-on-failure",
  },
  webServer: {
    command: "npm run dev -- --host 127.0.0.1 --port " + port + " --strictPort",
    url: "http://127.0.0.1:" + port,
    reuseExistingServer: false,
  },
});
