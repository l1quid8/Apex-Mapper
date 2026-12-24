# Apex Mapper desktop

Electron loads a local, single-file build of the web editor. The renderer draws
directly into a second window's canvas, so both views share one timeline, media
library and WebGL renderer. The display bridge lists connected displays and
reports changes. Window placement stays in the main process.

An opt-in LAN remote service (`remote.cjs`) runs a pinned self-signed HTTPS
WebSocket endpoint (`wss://<host>:<port>/remote`) in the main process and
exposes `window.mapperRemote` exclusively to the editor window. Pairing codes
are single-use and expire after 120 seconds in memory. TLS identity and hashed
device tokens persist under the Electron profile's `remote/` folder.

## Connect a phone

In the desktop editor open Project → Phones, turn on Phones and choose Pair a
phone. In iPhone Focus, tap the Apex mark → General Settings → Remote
Connections. Scan the QR code or enter the desktop address, port and code.
Compare the identity and approve the phone on the desktop. A second phone
joins view only until the editor transfers control.

Use the chevron beneath Play to switch between paired desktops and This
iPhone. If venue Wi-Fi isolates clients, move both devices to a shared
network where they can reach each other. Re-pair if the host address changes.
See [protocol and physical checks](../docs/remote-protocol.md) for validation.

## Run from the repository root

Use Node 24 and npm. The web build reads shader and catalog sources in `ios/`.
No running web server or LFS reference bundle is required.

```sh
npm --prefix web ci
npm --prefix web run build
npm --prefix web test
npm --prefix desktop ci
npm --prefix desktop test
node scripts/remote-roundtrip.cjs
npm --prefix desktop run smoke
npm --prefix desktop start
```

Rebuild `web/` after editor or shader changes. The smoke test uses a temporary
profile and a graphical session. It checks that a separate preview gets a
nonblack 1920×1080 frame, updates on photo import, stops, reopens and closes
on Escape. It also checks project rename, reload during projection, rapid restart
and native window closure. Renderer errors fail the test.

## Install on Windows

Run `Apex-Mapper-Setup-<version>.exe`. It installs for the current user, needs
no administrator rights and adds Start menu and desktop shortcuts. SmartScreen
may warn first: choose **More info**, then **Run anyway**. Signed builds can
show this too until enough people have downloaded them. Uninstalling keeps your
projects, which live in `%APPDATA%\Apex Mapper`.

To run without installing, unzip `Apex-Mapper-Windows-<version>.zip` and open
`Apex Mapper.exe`. Both use the same projects.

The first time you turn on Phones, Windows may ask about network access. Choose
**Allow**. If you dismissed it, open Windows Security → Firewall & network
protection → Allow an app through firewall and tick Apex Mapper for the network
you are on.

You can minimize the editor during a show; the projector keeps running.

## Project a show

Start with **Window preview**. For a projector, configure the OS to extend the
desktop, select the display by name and resolution and click **Start output**.
Use **Stop output** in the editor or Escape in the focused output window.
Display removal or a change to display geometry closes the output. Check the
target before starting again. On Wayland the compositor may control placement.
Verify the calibration grid on the intended screen before a live performance.

## Build for testing

Run `npm --prefix desktop run package` on the target OS after building the web
app. Look in `desktop/release/` for a macOS ZIP, Windows installer and ZIP, or
Linux AppImage. These are local test artifacts without distribution signing or
notarization. Set `MAPPER_EXECUTABLE` to an absolute path to the packaged
binary to run the smoke test against that build.

For hardware acceptance, check the calibration grid, corner edits, scene
changes, video playback, reconnect and sleep behavior on a real extended
display. Test representative files and sustained playback at the actual
output resolution. A preview smoke test does not establish frame rate or
codec compatibility.

## Sign the Windows app

GitHub Actions signs the Windows installer and app on every push to `main`,
using [Azure Artifact Signing](https://learn.microsoft.com/en-us/azure/artifact-signing/).
Download it from the run's `apex-mapper-windows-signed` artifact. Until
`AZURE_SIGNING_ACCOUNT` is set, the signing job is skipped. After that, a signing
problem fails the run. Pull request builds are never signed.

In Azure, create a signing account, a Public Trust certificate profile and an
app registration. Give the app registration the **Artifact Signing Certificate
Profile Signer** role on the signing account, and a federated credential with
this exact subject (GitHub includes this repository's numeric IDs):

```text
repo:l1quid8@101296448/Apex-Mapper@1494601169:ref:refs/heads/main
```

Then set these repository variables. None of them is a password.

| Variable | Value |
| --- | --- |
| `AZURE_CLIENT_ID` | The app registration's application ID |
| `AZURE_TENANT_ID` | Its directory (tenant) ID |
| `AZURE_SIGNING_ENDPOINT` | The account's region, such as `https://eus.codesigning.azure.net` |
| `AZURE_SIGNING_ACCOUNT` | The signing account's name |
| `AZURE_SIGNING_PROFILE` | The certificate profile's name |
