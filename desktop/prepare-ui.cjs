const path = require("node:path");
const fs = require("node:fs");
const { createHash } = require("node:crypto");

// The Vite single-file build has one inline module. Allow only that exact code.
const html = fs.readFileSync(
  path.join(__dirname, "../web/dist/index.html"),
  "utf8",
);
const scripts = [...html.matchAll(/<script\b[^>]*>([\s\S]*?)<\/script>/gi)];
if (!html.includes("<head>") || scripts.length !== 1 || !scripts[0][1])
  throw new Error("Expected the single-file web build");
const hash = createHash("sha256")
  .update(scripts[0][1].replace(/\r\n?/g, "\n"))
  .digest("base64");
const policy = `default-src 'none'; script-src 'sha256-${hash}'; style-src 'unsafe-inline'; img-src data: blob:; media-src data: blob:; font-src data:; base-uri 'none'; form-action 'none'`;
fs.writeFileSync(
  path.join(__dirname, "studio.html"),
  html
    .replace(
      "<head>",
      `<head><meta http-equiv="Content-Security-Policy" content="${policy}">`,
    )
    .replace(/<title>.*?<\/title>/, "<title>Apex Mapper</title>"),
);
