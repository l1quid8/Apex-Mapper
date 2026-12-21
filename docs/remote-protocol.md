# Apex Mapper LAN remote v1

The desktop owns the document, clock, undo and projector. Only the editor gets
the following preload API via window.mapperRemote. All values are JSON.
Optional fields can be omitted.

```ts
type RemoteStatus = {
  enabled: boolean; name: string; address: string; fingerprint: string;
  pairing?: { qr: string; code: string; expiresAt: number };
  pending?: { id: string; name: string };
  devices: { id: string; name: string; online: boolean; controlling: boolean; ping?: number }[];
  error?: string;
}
interface MapperRemote {
  status(): Promise<RemoteStatus>;
  manage(action: "enable"|"disable"|"pair"|"cancel"|"approve"|"deny"|"transfer"|"revoke", id?: string): Promise<RemoteStatus>;
  onStatus(callback: (status: RemoteStatus) => void): () => void;
  publish(snapshot: object): void;
  publishFrame?(bytes: Uint8Array, width: number, height: number): void;
  onCommand(callback: (event: {id: string; command: Record<string, unknown>}) => void): () => void;
  ack(id: string, ok: boolean, error?: string): void;
}
```

address is host:port, fingerprint is lowercase SHA256 hex of leaf DER, expiresAt
is Unix milliseconds. QR encodes JSON {v:1,address,fingerprint,code,name}.
Open wss://address/remote, no browser origins. Manual entry requires the user to
verify the fingerprint on the editor before sending a code. Never transmit a
saved token without a matching pin. The server stays off until enabled.
JSON messages have a type field. Client to server

- {type:"pair",code,name} or {type:"resume",id,token}
- {type:"ping",time} (echo time for RTT)
- {type:"control"} to request ownership
- {type:"command",id,command} unique UUID string per discrete request. Never
  replay across sockets. Server deduplicates ids, authorizes only current owner.

Server to client

- {type:"pending"} then {type:"paired",id,token,name} on approval
- {type:"role",controlling:boolean} on connect and transfer, followed by a fresh
  {type:"snapshot",snapshot} before control is armed. Also send snapshots for
  all desktop changes. On owner loss or transfer send the editor a synthetic
  command {type:"cancel"} to finish open gesture and invalidate outstanding work.
- {type:"pong",time}, {type:"ack",id,ok,error?}, {type:"error",error:string}
  errors include "revoked", "denied", "expired", "invalid", "busy".
  Persist pairing credentials separately from short-lived codes.
- Binary WebSocket frames for live low-latency preview: 4-byte ASCII magic
  `"APXF"`, uint16 big-endian `width`, uint16 big-endian `height`, followed by
  JPEG bytes. Best-effort latest-wins: frames are dropped under socket
  backpressure so control traffic is never stalled.

## Swift interface

@MainActor final class RemoteSession: ObservableObject with static let shared,
observable selectedID: String? (nil only for explicit local mode),
machines: [RemoteMachine] (Identifiable, id, name, address strings),
state: String ("local", "confirm", "connecting", "pending", "syncing",
"connected", "watching", "offline", "revoked", "error"),
message: String, ping: Int?, canEdit: Bool, snapshot: [String:Any]?,
confirmation: RemoteConfirmation? (name,address,fingerprint strings).
Synchronous entrypoints pair(qr: String), pair(address: String, code: String),
confirm(), cancel(), select(_ id: String?), reconnect(), requestControl(),
forget(_ id: String), send(_ command: [String:Any]). Only send after fresh
snapshot + ownership. Never auto-fallback to local after connection loss.
`previewFrame: RemotePreviewFrame?` publishes the latest decoded desktop
preview frame. Focus workspaces bind to the unified `ProjectStore` (local or
remote-backed) with no forked remote UI.

## Editing

Every controller command carries the desktop snapshot revision. The editor
checks surface, layer and scene IDs as applicable. A desktop edit ends the
phone's undo group and supersedes its revision. Keep one gesture UUID for each
move, XY, opacity, intensity or playhead drag. A tap to seek stays discrete.
Send seq 0 first, increasing seq numbers
and final true with the absolute release position. Intermediate moves may be
superseded before the next animation frame. The final acknowledgement means
the editor accepted the geometry. It does not measure projected light.

Desktop snapshots carry the sanitized project document (no local file paths or
raw media blobs), fitted pixel dimensions, output flags, layer/source lists,
FX, selected scene/clips, and timeline state. Commands include both granular
controls (`surface`, `corner`, `move`, `nudge`, `warp`, `mask`, `inverse`,
`layer`, `visibility`, `source`, `xy`, `opacity`, `fx`, `intensity`, `undo`,
`redo`, `seek`, `playing`, `loop`, `append`, `recall`, `clip`,
`timelinePreview`, `showBorder`, `testPattern`) and full-suite sanitized
`document` edits (continuous or discrete) for shapes, curves, scenes, and
automation lanes. Timeline units are 600 ticks per second. The phone renders
live streamed desktop preview frames on the Focus stage (never importing a
desktop document into its local recovery store).

## Transport evaluation

| Path | Offline operation | Platform work | Latency and jitter considerations |
| --- | --- | --- | --- |
| Direct Wi-Fi, pinned WSS | Yes, on a routable LAN | Electron and [URLSessionWebSocketTask](https://developer.apple.com/documentation/foundation/urlsessionwebsockettask) | No relay hop. TCP loss can delay newer moves behind earlier packets. Measure direction changes under load. |
| Bluetooth LE discovery or GATT control | Yes, in radio range | [Core Bluetooth](https://developer.apple.com/documentation/corebluetooth) on iOS and macOS, separate Windows and Linux peripheral support and adapter checks | Discovery could locate a host but cannot fix LAN isolation. Connection interval, packet size and radio contention can introduce uneven motion. Test discrete transport before considering continuous warp. |
| Explicit QR rendezvous | External service needs internet | Both peers need an authenticated rendezvous and a direct reachable route | Setup only. A successful direct path has no ongoing relay overhead. Rendezvous alone cannot cross every NAT. |
| Explicit live relay | Requires service reachability throughout the show | Separate forwarding service and end-to-end identity verification, e.g. [TURN](https://www.rfc-editor.org/rfc/rfc8656.html) for NAT traversal | Adds a network leg with variable delay and loss. No evidence yet that it meets the projection target. |

Only direct LAN is implemented. No automatic relay or Bluetooth fallback.
No path has been qualified against projection latency yet.

## Hardware release gate

Run separately on macOS, Windows and Linux with a physical iPhone, a projector
and an offline LAN. Record phone and host model, OS and build, Wi-Fi band,
signal and contention, projector model, processing mode, resolution, refresh
rate, scene and GPU load. Disable camera motion smoothing. Film the finger and
projected corner in the same high-speed frame. Compare a local desktop drag
with the phone at identical load. Include repeated starts, reversals, pauses,
and releases. Match visible direction changes and compute delay as frame gap
times 1000 divided by camera fps. Report sample count, median, p95, worst,
dropped frames and any movement after release. Pass requires p95 of
50 ms or less at 60 Hz (agreed 2026-12-21). Do not substitute ping or simulator timing.

For each host, pair by camera and by manual entry. Try expired and reused
codes, wrong identity, denial, an isolated access point and missing local
network permission. Check one-pixel movement, masks, single undo after a long
drag, concurrent desktop edits, visual replacement, layers, FX, cue recall,
transition and scrub. Transfer to a second phone mid-drag. Lock and disconnect,
reconnect, and revoke. Confirm fresh geometry before the first new command,
uninterrupted playback, clean output throughout and an unchanged mobile
project when explicitly switching back to This iPhone.
