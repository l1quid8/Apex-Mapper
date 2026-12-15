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
