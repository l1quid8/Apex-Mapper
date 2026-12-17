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

## Project a show

Start with **Window preview**. For a projector, configure the OS to extend the
desktop, select the display by name and resolution and click **Start output**.
Use **Stop output** in the editor or Escape in the focused output window.
Display removal or a change to display geometry closes the output. Check the
target before starting again. On Wayland the compositor may control placement.
Verify the calibration grid on the intended screen before a live performance.

## Build for testing

Run `npm --prefix desktop run package` on the target OS after building the web
app. Look in `desktop/release/` for a macOS ZIP, Windows portable executable
or Linux AppImage. These are local test artifacts without distribution signing
or notarization. Set `MAPPER_EXECUTABLE` to an absolute path to the packaged
binary to run the smoke test against that build.

For hardware acceptance, check the calibration grid, corner edits, scene
changes, video playback, reconnect and sleep behavior on a real extended
display. Test representative files and sustained playback at the actual
output resolution. A preview smoke test does not establish frame rate or
codec compatibility.
