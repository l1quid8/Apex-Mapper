const { _electron } = require("../../web/node_modules/playwright");
const assert = require("node:assert/strict");
const { spawn } = require("node:child_process");
const crypto = require("node:crypto");
const fs = require("node:fs");
const https = require("node:https");
const os = require("node:os");
const path = require("node:path");
const { WebSocket } = require("ws");

async function smoke() {
  const profile = fs.mkdtempSync(path.join(os.tmpdir(), "apex-mapper-"));
  const executable = process.env.MAPPER_EXECUTABLE || require("electron");
  const args = [
    "--user-data-dir=" + profile,
    ...(process.env.MAPPER_EXECUTABLE ? [] : [path.resolve(__dirname, "..")]),
  ];
  const host = await _electron.launch({
    executablePath: executable,
    env: {
      ...process.env,
      MAPPER_REMOTE_PORT: process.env.MAPPER_REMOTE_PORT || "0",
    },
    args,
  });
  try {
    const page = await host.firstWindow();
    page.setDefaultTimeout(20000);
    const errors = [];
    host
      .context()
      .on("weberror", (event) => errors.push(String(event.error())));
    await page.locator("canvas.dtStage").waitFor();
    const brand = page.locator(".dtBrand img");
    const viewport = await page.evaluate(() => ({
      width: innerWidth,
      height: innerHeight,
    }));
    for (const width of [1440, 1024]) {
      await page.setViewportSize({ ...viewport, width });
      await page.waitForFunction((compact) => {
        const logo = document.querySelector(".dtBrand img");
        return (
          logo.naturalWidth > 0 &&
          (compact
            ? logo.naturalWidth === logo.naturalHeight
            : logo.naturalWidth > logo.naturalHeight)
        );
      }, width === 1024);
      assert.ok(await brand.isVisible());
      assert.ok(
        await page
          .locator(".dtTop")
          .evaluate((bar) => bar.scrollWidth <= bar.clientWidth),
      );
    }
    await page.setViewportSize(viewport);
    await page.getByRole("tab", { name: "Map", exact: true }).click();
    await page.waitForFunction(
      () =>
        JSON.parse(localStorage.getItem("aperture.mapping.v1") || "null")
          ?.lastMode === "mapping",
    );
    await page.reload();
    await page
      .locator('main.dtRoot[data-mode="stage"] .drawing')
      .first()
      .waitFor();
    console.log("Restored Stage after reload.");
    for (const name of ["Show", "Deck"])
      await page.getByRole("tab", { name, exact: true }).click();
    for (const selector of [
      'section[data-dock="left"]',
      'section[data-dock="right"]',
      'section[data-dock="bottom"]',
      ".dtStage",
      "#desktop-output",
    ])
      assert.ok(await page.locator(selector).isVisible(), selector);
    assert.equal(await page.locator(".dtClean").count(), 0);
    if (process.env.MAPPER_SCREENSHOT)
      await page.screenshot({ path: process.env.MAPPER_SCREENSHOT });
    const displays = await page.evaluate(() => window.mapperDisplays.list());
    console.log("Displays:", displays.length);
    assert.ok(displays.length);
    assert.equal(await page.locator(".dkTimeline").count(), 1);
    // Settings -> License & About carries the free-tier status, never the
    // debug switches, and the brand footer with the app version.
    await page.getByRole("button", { name: "Apex Mapper menu" }).click();
    await page.getByRole("menuitem", { name: /Free tier/ }).click();
    await page.locator(".dtFreeTier").waitFor();
    assert.equal(await page.locator(".dtFreeTier input").count(), 0);
    assert.ok(await page.locator(".dtBrandFooter img").isVisible());
    assert.match(
      await page.locator(".dtBrandFooter code").textContent(),
      /^Version \d+\.\d+\.\d+/,
    );
    await page.getByRole("button", { name: "Close settings" }).click();
    // Stub only the OS picker. Exercise the real preload, IPC and disk write.
    const exportPath = path.join(profile, "smoke.mapping.json");
    await host.evaluate(({ dialog }, filePath) => {
      let cancel = true;
      dialog.showSaveDialog = async () => {
        if (cancel) {
          cancel = false;
          return { canceled: true };
        }
        return { canceled: false, filePath };
      };
    }, exportPath);
    const save = () =>
      page.evaluate(() =>
        window.mapperDisplays.save("smoke.mapping.json", "{}"),
      );
    assert.equal((await save()).status, "cancelled");
    assert.ok(!fs.existsSync(exportPath));
    assert.equal((await save()).status, "saved");
    assert.equal(fs.readFileSync(exportPath, "utf8"), "{}");
    console.log("Export cancellation and save passed.");
    assert.equal(await page.evaluate(() => typeof require), "undefined");
    const start = page.getByRole("button", {
      name: "Start output",
      exact: true,
    });
    const opened = host.waitForEvent("window", { timeout: 20000 });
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
      { timeout: 20000 },
    );
    assert.equal(await output.locator("button").count(), 0);
    // Projector output window must never receive editor-only bridges.
    assert.equal(
      await output.evaluate(() => typeof window.mapperRemote),
      "undefined",
    );
    assert.equal(
      await output.evaluate(() => typeof window.mapperDisplays),
      "undefined",
    );

    // Exercise the real preload -> IPC -> TLS WebSocket remote flow in editor.
    const initialRemote = await page.evaluate(() =>
      window.mapperRemote.status(),
    );
    assert.equal(initialRemote.enabled, false);
    assert.match(initialRemote.fingerprint, /^[0-9a-f]{64}$/);
    const pairRemote = await page.evaluate(() =>
      window.mapperRemote.manage("pair"),
    );
    assert.equal(pairRemote.enabled, true);
    assert.match(pairRemote.address, /^[^:]+:\d+$/);
    assert.match(pairRemote.pairing?.code || "", /^\d{6}$/);

    const remotePort = pairRemote.address.split(":").pop();
    await new Promise((resolve, reject) => {
      const agent = new https.Agent({ rejectUnauthorized: false });
      const client = new WebSocket(`wss://127.0.0.1:${remotePort}/remote`, {
        agent,
      });
      const timeout = setTimeout(() => {
        client.terminate();
        reject(new Error("Remote nudge timed out"));
      }, 10000);
      let original;
      let acknowledged = false;
      let moved = false;
      client.on("upgrade", (res) => {
        const cert = res.socket.getPeerCertificate();
        const fp = crypto.createHash("sha256").update(cert.raw).digest("hex");
        if (fp !== pairRemote.fingerprint) {
          reject(new Error("Smoke TLS fingerprint mismatch"));
          client.terminate();
        }
      });
      client.on("error", reject);
      client.on("open", () => {
        client.send(
          JSON.stringify({
            type: "pair",
            code: pairRemote.pairing.code,
            name: "Smoke iPhone",
          }),
        );
      });
      client.on("message", async (raw) => {
        try {
          const msg = JSON.parse(raw.toString("utf8"));

          if (msg.type === "pending") {
            await page.evaluate(() => window.mapperRemote.manage("approve"));
          } else if (msg.type === "snapshot") {
            const { revision, surface, surfaces, output } = msg.snapshot;
            const corner = surfaces.find((w) => w.id === surface).points[0];
            if (original === undefined) {
              original = corner.x;
              client.send(
                JSON.stringify({
                  type: "command",
                  id: "smoke-cmd-1",
                  command: {
                    type: "nudge",
                    revision,
                    surface,
                    corner: 0,
                    x: 1,
                    y: 0,
                  },
                }),
              );
            } else if (Math.abs(corner.x - original - 1 / output.x) < 1e-8)
              moved = true;
          } else if (msg.type === "ack" && msg.id === "smoke-cmd-1") {
            assert.equal(msg.ok, true, msg.error);
            acknowledged = true;
          }
          if (acknowledged && moved) {
            clearTimeout(timeout);
            client.close();
            resolve();
          }
        } catch (err) {
          reject(err);
        }
      });
    });
    await page.evaluate(() => window.mapperRemote.manage("disable"));
    assert.equal(await output.locator("button").count(), 0);
    console.log("Editor-only TLS remote bridge passed.");
    // Change the source while live. A static snapshot cannot pass this check.
    const png = await page.evaluate(() => {
      const source = document.createElement("canvas");
      const ctx = source.getContext("2d");
      ctx.fillStyle = "#ff2020";
      ctx.fillRect(0, 0, source.width, source.height);
      return source.toDataURL().split(",")[1];
    });
    // Opening Settings never displaced the active Media tab in the left dock.
    assert.equal(
      await page
        .getByRole("tab", { name: "Media", exact: true })
        .getAttribute("aria-selected"),
      "true",
    );
    await page
      .locator(".dtImport input[type=file][accept*='video']")
      .setInputFiles({
        name: "smoke-wall.png",
        mimeType: "image/png",
        buffer: Buffer.from(png, "base64"),
      });
    const hasPhoto = () => {
      const canvas = document.querySelector("canvas");
      if (!canvas) return false;
      const [r, g] = canvas
        .getContext("2d")
        .getImageData(canvas.width / 2, canvas.height * 0.41, 1, 1).data;
      return r - g > 100;
    };
    await output.waitForFunction(hasPhoto);
    console.log("Imported photo reached the running projector.");
    // The editor paints the projector, and Windows drops a minimized window to
    // about 1 fps. The projector must keep moving through that.
    await output.evaluate(() => {
      const ctx = document.querySelector("canvas").getContext("2d");
      const draw = ctx.drawImage;
      window.paints = 0;
      ctx.drawImage = function (...args) {
        window.paints++;
        return draw.apply(this, args);
      };
    });
    const editor = (action) =>
      host.evaluate(({ BrowserWindow }, action) => {
        BrowserWindow.getAllWindows()
          .find((w) => w.webContents.getURL().startsWith("mapper:"))
          [action]();
      }, action);
    await editor("minimize");
    await page.waitForTimeout(1500);
    const before = await output.evaluate(() => window.paints);
    await page.waitForTimeout(3000);
    const paints = (await output.evaluate(() => window.paints)) - before;
    console.log("Projector paints in 3 s, editor minimized:", paints);
    assert.ok(paints > 8, "The projector froze while the editor was minimized");
    // Opening the app again must hand over to the running copy, not start a
    // second one on the same project storage.
    const again = spawn(executable, args, { stdio: "ignore" });
    const exited = await Promise.race([
      new Promise((resolve) => again.once("exit", () => resolve(true))),
      page.waitForTimeout(15000).then(() => false),
    ]);
    if (!exited) again.kill();
    assert.ok(exited, "A second copy started on the same profile");
    assert.equal(
      await host.evaluate(({ BrowserWindow }) =>
        BrowserWindow.getAllWindows().some((w) => w.isMinimized()),
      ),
      false,
    );
    console.log("Second launch restored the running editor.");
    const closed = output.waitForEvent("close", { timeout: 15000 });
    await page
      .getByRole("button", { name: "Stop output", exact: true })
      .click();
    await closed;
    await start.waitFor();
    await page.locator(".dtProject").click();
    await page.getByRole("menuitem", { name: "Rename project" }).click();
    const name = page.getByRole("textbox", { name: "Project name" });
    await name.fill("Smoke project");
    await name.press("Enter");
    await page.locator(".dtProject").getByText("Smoke project").waitFor();
    await page.keyboard.press("Escape");
    const reopened = host.waitForEvent("window", { timeout: 20000 });
    await start.click();
    const second = await reopened;
    const escaped = second.waitForEvent("close", { timeout: 15000 });
    await host.evaluate(({ BrowserWindow }) => {
      const output = BrowserWindow.getAllWindows().find(
        (w) => w.webContents.getURL() === "about:blank",
      );
      output.focus();
      output.webContents.sendInputEvent({ type: "keyDown", keyCode: "Escape" });
    });
    await escaped;
    await start.waitFor();
    async function openPreview() {
      const [preview] = await Promise.all([
        host.waitForEvent("window", { timeout: 20000 }),
        start.click(),
      ]);
      await preview.waitForFunction(
        () => document.querySelector("canvas")?.width === 1920,
      );
      return preview;
    }
    const live = await openPreview();
    await Promise.all([
      live.waitForEvent("close", { timeout: 15000 }),
      page.reload(),
    ]);
    const afterReload = await openPreview();
    await afterReload.waitForFunction(hasPhoto, null, { timeout: 15000 });
    await page
      .getByRole("button", { name: "Stop output", exact: true })
      .click();
    const immediate = await openPreview();
    assert.ok(afterReload.isClosed());
    await immediate.close();
    await start.waitFor();
    assert.deepEqual(errors, []);
    console.log("Reload, rapid restart and native close passed.");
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
