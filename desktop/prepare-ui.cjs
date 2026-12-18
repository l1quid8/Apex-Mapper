const path = require("node:path");
const fs = require("node:fs");
const { createHash } = require("node:crypto");
const { execSync } = require("node:child_process");

function newestMtime(target) {
  if (!fs.existsSync(target)) return 0;
  const stat = fs.statSync(target);
  if (!stat.isDirectory()) return stat.mtimeMs;
  let newest = 0;
  for (const entry of fs.readdirSync(target, { withFileTypes: true })) {
    if (entry.name === "node_modules" || entry.name === "dist") continue;
    const mtime = newestMtime(path.join(target, entry.name));
    if (mtime > newest) newest = mtime;
  }
  return newest;
}

/** True when the single-file web bundle is missing or older than any input. */
function needsWebBuild(distFile, inputs) {
  if (!fs.existsSync(distFile)) return true;
  const builtAt = fs.statSync(distFile).mtimeMs;
  return inputs.some((input) => newestMtime(input) > builtAt);
}

function webInputs(repoRoot) {
  return [
    path.join(repoRoot, "web/src"),
    path.join(repoRoot, "web/index.html"),
    path.join(repoRoot, "web/shaders.mjs"),
    path.join(repoRoot, "web/vite.config.ts"),
    path.join(repoRoot, "web/package.json"),
    path.join(repoRoot, "web/package-lock.json"),
    path.join(repoRoot, "ios/Packages/ApexRender/Sources/ApexRender/Shaders"),
  ];
}

function prepareUI(desktopDir = __dirname) {
  const repoRoot = path.resolve(desktopDir, "..");
  const webDir = path.join(repoRoot, "web");
  const distFile = path.join(webDir, "dist/index.html");

  if (needsWebBuild(distFile, webInputs(repoRoot))) {
    console.log("Web bundle is missing or stale; rebuilding web/...");
    execSync("npm run build", { cwd: webDir, stdio: "inherit" });
  }

  // The Vite single-file build has one inline module. Allow only that exact code.
  const html = fs.readFileSync(distFile, "utf8");
  const scripts = [...html.matchAll(/<script\b[^>]*>([\s\S]*?)<\/script>/gi)];
  if (!html.includes("<head>") || scripts.length !== 1 || !scripts[0][1])
    throw new Error("Expected the single-file web build");
  const hash = createHash("sha256")
    .update(scripts[0][1].replace(/\r\n?/g, "\n"))
    .digest("base64");
  const policy = `default-src 'none'; script-src 'sha256-${hash}'; style-src 'unsafe-inline'; img-src data: blob:; media-src data: blob:; font-src data:; base-uri 'none'; form-action 'none'`;
  fs.writeFileSync(
    path.join(desktopDir, "studio.html"),
    html
      .replace(
        "<head>",
        `<head><meta http-equiv="Content-Security-Policy" content="${policy}">`,
      )
      .replace(/<title>.*?<\/title>/, "<title>Apex Mapper</title>"),
  );
}

if (require.main === module) prepareUI();

module.exports = { needsWebBuild, newestMtime, prepareUI, webInputs };
