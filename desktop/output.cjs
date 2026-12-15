// Only named, empty windows can host the editor's clean canvas.
function target(url, name, displays) {
  if (url !== "about:blank") return null;
  if (name === "mapper-preview") return { width: 800, height: 450 };
  const display = displays.find((d) => name === "mapper-display-" + d.id);
  if (!display || display.id === -1) return null;
  return {
    ...display.bounds,
    frame: false,
    movable: false,
    resizable: false,
    alwaysOnTop: true,
    skipTaskbar: true,
  };
}

function choices(displays) {
  return displays
    .filter((d) => d.id !== -1)
    .map(({ id, label, bounds, scaleFactor }, i) => ({
      name: "mapper-display-" + id,
      label: label || "Display " + (i + 1),
      width: Math.round(bounds.width * scaleFactor),
      height: Math.round(bounds.height * scaleFactor),
    }));
}
module.exports = { target, choices };
