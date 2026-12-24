const { build } = require("./package.json");

const settings = {
  endpoint: "AZURE_SIGNING_ENDPOINT",
  codeSigningAccountName: "AZURE_SIGNING_ACCOUNT",
  certificateProfileName: "AZURE_SIGNING_PROFILE",
};

/** The normal build, plus Azure signing that fails the build instead of skipping. */
function signConfig(env) {
  const missing = Object.values(settings).filter((name) => !env[name]);
  if (missing.length)
    throw new Error(`Set ${missing.join(", ")} to build a signed app`);
  const azureSignOptions = {
    // Only an auto-updater reads this, and there isn't one. If you add one, this must
    // match the name on the certificate.
    publisherName: "Apex Mapper",
  };
  for (const [option, name] of Object.entries(settings))
    azureSignOptions[option] = env[name];
  return {
    ...build,
    forceCodeSigning: true,
    win: { ...build.win, azureSignOptions },
  };
}

// electron-builder calls this when it loads the file.
module.exports = () => signConfig(process.env);
module.exports.signConfig = signConfig;
