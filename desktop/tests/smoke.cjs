const { _electron } = require("../../web/node_modules/playwright");
const assert = require("node:assert/strict");
const fs = require("node:fs");
const os = require("node:os");
const path = require("node:path");

async function smoke() {
  const profile = fs.mkdtempSync(path.join(os.tmpdir(), "apex-mapper-"));
  const host = await _electron.launch({
    executablePath: process.env.MAPPER_EXECUTABLE || require("electron"),
    args: [
      "--user-data-dir=" + profile,
      ...(process.env.MAPPER_EXECUTABLE ? [] : [path.resolve(__dirname, "..")]),
    ],
  });
  try {
    const page = await host.firstWindow();
    page.setDefaultTimeout(8000);
    page.on("pageerror", (e) => console.error(e));
    await page.getByLabel("Editor stage").waitFor();
    const displays = await page.evaluate(() => window.mapperDisplays.list());
    console.log("Displays:", displays.length);
    assert.ok(displays.length);
    assert.equal(await page.evaluate(() => typeof require), "undefined");
    const start = page.getByRole("button", {
      name: "Start output",
      exact: true,
    });
    const opened = host.waitForEvent("window", { timeout: 8000 });
    await start.click();
    const output = await opened;
    await output.waitForFunction(
      () => {
        const c = document.querySelector("canvas");
        return (
          c?.width === 1920 &&
          c.height === 1080 &&
          c
            .getContext("2d")
            .getImageData(0, 0, c.width, c.height)
            .data.some((v, i) => i % 4 !== 3 && v > 32)
        );
      },
      null,
      { timeout: 10000 },
    );
    assert.equal(await output.locator("button").count(), 0);
    const closed = output.waitForEvent("close", { timeout: 5000 });
    await page
      .getByRole("button", { name: "Stop output", exact: true })
      .click();
    await closed;
    await start.waitFor();
    const reopened = host.waitForEvent("window", { timeout: 8000 });
    await start.click();
    const second = await reopened;
    const escaped = second.waitForEvent("close", { timeout: 5000 });
    await host.evaluate(({ BrowserWindow }) => {
      const output = BrowserWindow.getAllWindows().find(
        (w) => w.webContents.getURL() === "about:blank",
      );
      output.focus();
      output.webContents.sendInputEvent({ type: "keyDown", keyCode: "Escape" });
    });
    await escaped;
    await start.waitFor();
    console.log("Clean 1920×1080 preview opened, drew content and closed.");
  } finally {
    await host.close();
    fs.rmSync(profile, { recursive: true, force: true });
  }
}
smoke().catch((e) => {
  console.error(e);
  process.exitCode = 1;
});
