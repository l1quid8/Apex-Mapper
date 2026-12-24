const test = require("node:test");
const assert = require("node:assert/strict");
const { build } = require("../package.json");
const { signConfig } = require("../sign-config.cjs");

const env = {
  AZURE_SIGNING_ENDPOINT: "https://eus.codesigning.azure.net",
  AZURE_SIGNING_ACCOUNT: "account",
  AZURE_SIGNING_PROFILE: "profile",
};

test("signConfig signs the normal build and refuses to skip signing", () => {
  const { win, forceCodeSigning, ...rest } = signConfig(env);
  const { win: baseWin, ...base } = build;
  const { azureSignOptions, ...restWin } = win;

  assert.equal(forceCodeSigning, true);
  assert.deepEqual(rest, base);
  assert.deepEqual(restWin, baseWin);
  assert.equal(azureSignOptions.endpoint, env.AZURE_SIGNING_ENDPOINT);
  assert.equal(azureSignOptions.codeSigningAccountName, "account");
  assert.equal(azureSignOptions.certificateProfileName, "profile");
});

test("signConfig names every missing setting", () => {
  assert.throws(
    () => signConfig({ ...env, AZURE_SIGNING_ACCOUNT: "", AZURE_SIGNING_PROFILE: undefined }),
    /AZURE_SIGNING_ACCOUNT, AZURE_SIGNING_PROFILE/,
  );
});
