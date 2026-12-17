const { contextBridge, ipcRenderer } = require("electron");
contextBridge.exposeInMainWorld("mapperDisplays", {
  save: (name, text) => ipcRenderer.invoke("mapper:save", name, text),
  list: () => ipcRenderer.invoke("mapper:displays"),
  onClosed(callback) {
    const closed = () => callback();
    ipcRenderer.on("mapper:output-closed", closed);
    return () => {
      ipcRenderer.off("mapper:output-closed", closed);
    };
  },
  subscribe(callback) {
    const update = () => callback();
    ipcRenderer.on("mapper:change", update);
    return () => ipcRenderer.off("mapper:change", update);
  },
});
contextBridge.exposeInMainWorld("mapperRemote", {
  status: () => ipcRenderer.invoke("mapper:remote:status"),
  manage: (action, id) =>
    ipcRenderer.invoke("mapper:remote:manage", action, id),
  onStatus(callback) {
    const update = (_event, status) => callback(status);
    ipcRenderer.on("mapper:remote:status-changed", update);
    return () => {
      ipcRenderer.off("mapper:remote:status-changed", update);
    };
  },
  publish: (snapshot) => {
    ipcRenderer.send("mapper:remote:publish", snapshot);
  },
  publishFrame: (bytes, width, height) => {
    ipcRenderer.send("mapper:remote:frame", bytes, width, height);
  },
  onCommand(callback) {
    const receive = (_event, payload) => callback(payload);
    ipcRenderer.on("mapper:remote:command", receive);
    return () => {
      ipcRenderer.off("mapper:remote:command", receive);
    };
  },
  ack: (id, ok, error) => {
    ipcRenderer.send("mapper:remote:ack", id, ok, error);
  },
});
