const { contextBridge, ipcRenderer } = require("electron");
contextBridge.exposeInMainWorld("mapperDisplays", {
  list: () => ipcRenderer.invoke("mapper:displays"),
  subscribe(callback) {
    const update = () => callback();
    ipcRenderer.on("mapper:change", update);
    return () => ipcRenderer.off("mapper:change", update);
  },
});
