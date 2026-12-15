const {
  app,
  BrowserWindow,
  ipcMain,
  screen,
  session,
  powerSaveBlocker,
} = require("electron");
const path = require("node:path");
const { target, choices } = require("./output.cjs");

function restrict(contents) {
  contents.on("will-navigate", (event) => event.preventDefault());
  contents.setWindowOpenHandler(() => ({ action: "deny" }));
}

app.whenReady().then(async () => {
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
  ipcMain.handle("mapper:displays", (event) =>
    event.sender === ui && event.senderFrame === ui.mainFrame
      ? choices(screen.getAllDisplays())
      : [],
  );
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
    });
    child.webContents.on("before-input-event", (_, input) => {
      if (input.key === "Escape") child.close();
    });
    if (frameName !== "mapper-preview") {
      if (process.platform === "darwin") child.setSimpleFullScreen(true);
      else child.setFullScreen(true);
    }
    if (frameName !== "mapper-preview" && screen.getAllDisplays().length === 1)
      child.show();
    else child.showInactive();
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
      if (event !== "display-added") output?.close();
      if (!ui.isDestroyed()) ui.send("mapper:change");
    });
  }
  editor.on("closed", () => app.quit());
  ui.on("render-process-gone", () => output?.close());
  await editor.loadFile(path.join(__dirname, "studio.html"), {
    query: { desktop: "1" },
  });
});
