const {
  app,
  BrowserWindow,
  ipcMain,
  screen,
  session,
  protocol,
  powerSaveBlocker,
} = require("electron");
const path = require("node:path");
const { target, choices } = require("./output.cjs");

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
