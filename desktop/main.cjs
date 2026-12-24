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
const { createRemoteHost } = require("./remote.cjs");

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

// Two copies on one profile would fight over the project and media stores.
const primary = app.requestSingleInstanceLock();
if (!primary) app.quit();
// Match the installer's shortcut so Windows groups and pins one taskbar icon.
app.setAppUserModelId("com.apexmapper.studio");

app.whenReady().then(async () => {
  if (!primary) return;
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
  app.on("second-instance", () => {
    if (editor.isDestroyed()) return;
    if (editor.isMinimized()) editor.restore();
    editor.show();
    editor.focus();
  });
  const ui = editor.webContents;
  restrict(ui);
  const isEditorMain = (event) =>
    event.sender === ui && event.senderFrame === ui.mainFrame;
  const remotePortEnv = process.env.MAPPER_REMOTE_PORT;
  const remote = createRemoteHost({
    storageDir: path.join(app.getPath("userData"), "remote"),
    ...(remotePortEnv !== undefined && /^\d+$/.test(remotePortEnv)
      ? { port: Number(remotePortEnv) }
      : {}),
  });
  remote.onStatus((status) => {
    if (!ui.isDestroyed()) ui.send("mapper:remote:status-changed", status);
  });
  remote.onCommand((payload) => {
    if (!ui.isDestroyed()) ui.send("mapper:remote:command", payload);
  });
  let output;
  function closeOutput() {
    if (output && !output.isDestroyed()) output.destroy();
  }
  ipcMain.handle("mapper:displays", (event) =>
    isEditorMain(event) ? choices(screen.getAllDisplays()) : [],
  );
  ipcMain.handle("mapper:save", async (event, name, text) => {
    if (!isEditorMain(event))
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
  ipcMain.handle("mapper:remote:status", (event) => {
    if (!isEditorMain(event)) throw new Error("Remote refused");
    return remote.status();
  });
  ipcMain.handle("mapper:remote:manage", (event, action, id) => {
    if (!isEditorMain(event)) throw new Error("Remote refused");
    return remote.manage(action, id);
  });
  ipcMain.on("mapper:remote:publish", (event, snapshot) => {
    if (!isEditorMain(event)) return;
    try {
      remote.publish(snapshot);
    } catch {}
  });
  ipcMain.on("mapper:remote:frame", (event, bytes, width, height) => {
    if (!isEditorMain(event)) return;
    try {
      remote.publishFrame({ bytes, width, height });
    } catch {}
  });
  ipcMain.on("mapper:remote:ack", (event, id, ok, error) => {
    if (!isEditorMain(event) || typeof ok !== "boolean") return;
    remote.ack(id, ok, error);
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
  app.on("before-quit", () => {
    remote.close();
  });
  editor.on("closed", () => {
    remote.close().finally(() => app.quit());
  });
  ui.on("render-process-gone", () => {
    closeOutput();
    remote.resetRendererState();
  });
  ui.on("did-start-navigation", (details) => {
    if (details.isMainFrame && !details.isSameDocument) {
      closeOutput();
      remote.resetRendererState();
    }
  });
  await editor.loadURL(studio);
});
