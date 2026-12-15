const {
  app,
  BrowserWindow,
  ipcMain,
  screen,
  session,
  protocol,
  powerSaveBlocker,
  dialog,
} = require("electron");
const path = require("node:path");
const { target, choices } = require("./output.cjs");

const MAX_EXPORT_BYTES = 32 * 1024 * 1024;

// Keep storage independent of the portable executable's extraction path.
const studio = "mapper://studio/index.html?desktop=1";
protocol.registerSchemesAsPrivileged([
  { scheme: "mapper", privileges: { standard: true, secure: true } },
]);

function restrict(contents) {
  contents.on("will-navigate", (event) => event.preventDefault());
  contents.setWindowOpenHandler(() => ({ action: "deny" }));
}

app.whenReady().then(async () => {
  const html = await require("node:fs/promises").readFile(
    path.join(__dirname, "studio.html"),
  );
  protocol.handle("mapper", ({ url }) =>
    url === studio
      ? new Response(html, {
          headers: { "Content-Type": "text/html; charset=utf-8" },
        })
      : new Response(null, { status: 404 }),
  );
  session.defaultSession.setPermissionRequestHandler(
    (_contents, _permission, reply) => reply(false),
  );
  const editor = new BrowserWindow({
    width: 1440,
    height: 900,
    minWidth: 1024,
    minHeight: 680,
    backgroundColor: "#080a0e",
    autoHideMenuBar: true,
    webPreferences: {
      preload: path.join(__dirname, "preload.cjs"),
      sandbox: true,
      contextIsolation: true,
      nodeIntegration: false,
      backgroundThrottling: false,
    },
  });
  const ui = editor.webContents;
  restrict(ui);
  let output;
  function closeOutput() {
    if (output && !output.isDestroyed()) output.destroy();
  }
  ipcMain.handle("mapper:displays", (event) =>
    event.sender === ui && event.senderFrame === ui.mainFrame
      ? choices(screen.getAllDisplays())
      : [],
  );
  ipcMain.handle("mapper:save", async (event, name, text) => {
    if (event.sender !== ui || event.senderFrame !== ui.mainFrame)
      throw new Error("Save refused");
    if (typeof name !== "string" || typeof text !== "string")
      throw new Error("Invalid export");
    if (Buffer.byteLength(text) > MAX_EXPORT_BYTES)
      throw new Error("Export too large");
    const suggested =
      path
        .basename(name)
        .replace(/[\\/:*?"<>|\u0000-\u001f]/g, "_")
        .slice(0, 120) || "export.mapping.json";
    const { canceled, filePath } = await dialog.showSaveDialog(editor, {
      defaultPath: suggested,
      filters: [{ name: "Apex Mapper mapping", extensions: ["json"] }],
    });
    if (canceled || !filePath) return { status: "cancelled" };
    await require("node:fs/promises").writeFile(filePath, text, "utf8");
    return { status: "saved", name: path.basename(filePath) };
  });
  ui.setWindowOpenHandler(({ url, frameName }) => {
    const bounds = target(url, frameName, screen.getAllDisplays());
    if (output || !bounds) return { action: "deny" };
    return {
      action: "allow",
      overrideBrowserWindowOptions: {
        ...bounds,
        show: false,
        backgroundColor: "#000000",
        autoHideMenuBar: true,
        title: "Apex Mapper Output",
        webPreferences: {
          sandbox: true,
          contextIsolation: true,
          nodeIntegration: false,
        },
      },
    };
  });
  ui.on("did-create-window", (child, { frameName }) => {
    output = child;
    restrict(child.webContents);
    child.setMenuBarVisibility(false);
    const blocker = powerSaveBlocker.start("prevent-display-sleep");
    child.once("closed", () => {
      powerSaveBlocker.stop(blocker);
      output = undefined;
      if (!ui.isDestroyed()) ui.send("mapper:output-closed");
    });
    child.webContents.on("before-input-event", (_, input) => {
      if (
        input.type === "keyDown" &&
        input.key === "Escape" &&
        !child.isDestroyed()
      )
        child.close();
    });
    if (frameName !== "mapper-preview") {
      const display = screen
        .getAllDisplays()
        .find((d) => frameName === "mapper-display-" + d.id);
      if (!display) return closeOutput();
      child.setBounds(display.bounds);
    }
    if (frameName !== "mapper-preview" && screen.getAllDisplays().length === 1)
      child.show();
    else child.showInactive();
    if (frameName !== "mapper-preview") {
      if (process.platform === "darwin") child.setSimpleFullScreen(true);
      else child.setFullScreen(true);
    }
  });
  for (const event of [
    "display-added",
    "display-removed",
    "display-metrics-changed",
  ]) {
    screen.on(event, (_event, _display, metrics) => {
      if (
        event === "display-metrics-changed" &&
        !metrics.some((k) => ["bounds", "rotation", "scaleFactor"].includes(k))
      )
        return;
      if (event !== "display-added") closeOutput();
      if (!ui.isDestroyed()) ui.send("mapper:change");
    });
  }
  editor.on("closed", () => app.quit());
  ui.on("render-process-gone", closeOutput);
  ui.on("did-start-navigation", (details) => {
    if (details.isMainFrame && !details.isSameDocument) closeOutput();
  });
  await editor.loadURL(studio);
});
