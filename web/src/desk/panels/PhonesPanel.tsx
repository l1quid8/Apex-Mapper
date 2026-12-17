// Phones dock panel: the editor-only remote pairing and approval surface.
// Everything here talks to the preload bridge in window.mapperRemote; with no
// bridge (a plain browser tab) the panel says so and stays inert. The QR code
// is drawn on a canvas by the qrcode package, never by the projector.
import { useEffect, useRef, useState } from "react";
import QRCode from "qrcode";
import { RefreshCw, Smartphone, Tablet, X } from "lucide-react";
import {
  remoteBridge,
  readStatus,
  type RemoteAction,
  type RemoteStatus,
} from "./remoteBridge";
import {
  addressLabel,
  cleanCode,
  countdown,
  deviceWord,
  errorWord,
  quality,
  shortFingerprint,
} from "./remoteFormat";
import "../panels-a.css";

const QR_SIZE = 168;

export function PhonesPanel() {
  const bridge = remoteBridge();
  const [status, setStatus] = useState<RemoteStatus | null>(null);
  const [now, setNow] = useState(() => Date.now());
  const [address, setAddress] = useState("");
  const [code, setCode] = useState("");
  const [fingerprint, setFingerprint] = useState("");
  const [note, setNote] = useState("");
  const canvas = useRef<HTMLCanvasElement>(null);
  const busy = useRef(false);

  useEffect(() => {
    if (!bridge) return;
    let live = true;
    const apply = (raw: unknown) => {
      const next = readStatus(raw);
      if (live && next) setStatus(next);
    };
    bridge.status().then(apply, () => apply(undefined));
    return bridge.onStatus(apply);
  }, [bridge]);

  const pairing = status?.pairing;
  useEffect(() => {
    if (!pairing) return;
    setNow(Date.now());
    const timer = setInterval(() => setNow(Date.now()), 1000);
    return () => clearInterval(timer);
  }, [pairing?.expiresAt, pairing?.code, !!pairing]);

  // Redraw only when the payload changes, never on every render.
  useEffect(() => {
    const node = canvas.current;
    if (!node || !pairing?.qr) return;
    QRCode.toCanvas(node, pairing.qr, {
      width: QR_SIZE,
      margin: 2,
      color: { dark: "#101418", light: "#ffffff" },
    }).catch(() => setNote("The QR code could not be drawn."));
  }, [pairing?.qr]);

  async function run(action: RemoteAction, id?: string) {
    if (!bridge || busy.current) return;
    busy.current = true;
    setNote("");
    try {
      const next = readStatus(await bridge.manage(action, id));
      if (next) setStatus(next);
    } catch (error) {
      setNote(error instanceof Error ? error.message : String(error));
    } finally {
      busy.current = false;
    }
  }

  function sendManual() {
    const host = address.trim(),
      digits = cleanCode(code);
    if (!host || digits.length !== 6) {
      setNote("Enter the host address and the six-digit code from the phone.");
      return;
    }
    // The bridge takes the manual pair as one argument: address, code and the
    // fingerprint the person read out, so it can pin before sending anything.
    void run(
      "pair",
      JSON.stringify({
        address: host,
        code: digits,
        fingerprint: fingerprint.trim(),
      }),
    );
  }

  if (!bridge)
    return (
      <section className="dkPanel dkPhones" aria-label="Phones">
        <p className="dkPhonesHelp">
          Remote pairing needs the desktop app. This browser tab has no host
          bridge.
        </p>
      </section>
    );

  const devices = status?.devices ?? [];
  const pending = status?.pending;
  const controlling = devices.find((device) => device.controlling);
  return (
    <section className="dkPanel dkPhones" aria-label="Phones">
      <div className="dkPhonesBody">
        <div className="dkPhonesHead">
          <h2 className="dkPhonesTitle">Phones</h2>
          <span className="dtChip">
            <i className={status?.enabled ? "live" : ""} />
            {status?.enabled ? "On" : "Off"}
          </span>
          <button
            className="dkPhonesToggle"
            aria-pressed={!!status?.enabled}
            onClick={() => run(status?.enabled ? "disable" : "enable")}
          >
            {status?.enabled ? "Turn off" : "Turn on"}
          </button>
        </div>

        {status?.error && (
          <p className="dkPhonesError" role="alert">
            {errorWord(status.error)}
          </p>
        )}
        {note && (
          <p className="dkPhonesError" role="alert">
            {note}
          </p>
        )}

        {!status?.enabled ? (
          <p className="dkPhonesHelp">
            Turn Phones on to let your iPhone drive this project over the local
            network. Nothing leaves the machine and the projector stays free of
            prompts.
          </p>
        ) : (
          <>
            <div className="dkPhonesSelf">
              <span>This machine</span>
              <b>{status.name || "Unnamed editor"}</b>
              <code>{addressLabel(status.address)}</code>
              <span className="dkPhonesFingerprint">
                Fingerprint <code>{shortFingerprint(status.fingerprint)}</code>
              </span>
            </div>

            {pending ? (
              <div
                className="dkPhonesAsk"
                role="group"
                aria-label="Pairing request"
              >
                <b>{pending.name} wants to pair</b>
                <p>
                  Match the code shown on the phone before approving. Only one
                  phone can control at a time; the rest watch.
                </p>
                <div className="dkPhonesRow">
                  <button onClick={() => run("deny", pending.id)}>Deny</button>
                  <button onClick={() => run("transfer", pending.id)}>
                    {controlling ? "Take control" : "Approve with control"}
                  </button>
                  <button
                    className="on"
                    onClick={() => run("approve", pending.id)}
                  >
                    Approve view only
                  </button>
                </div>
              </div>
            ) : null}

            {pairing ? (
              <div className="dkPhonesPair">
                <p>
                  Scan with Apex Mapper on the iPhone, or type the code into
                  Enter Pairing Code.
                </p>
                <canvas
                  ref={canvas}
                  className="dkPhonesQr"
                  width={QR_SIZE}
                  height={QR_SIZE}
                  role="img"
                  aria-label="Pairing QR code"
                />
                <code className="dkPhonesCode">{pairing.code}</code>
                <p className="dkPhonesCount">
                  Single use ·{" "}
                  <span role="timer" aria-live="off">
                    {countdown(pairing.expiresAt, now)}
                  </span>
                </p>
                <div className="dkPhonesRow">
                  <button onClick={() => run("cancel")}>Cancel</button>
                  <button className="on" onClick={() => run("pair")}>
                    <RefreshCw /> New code
                  </button>
                </div>
              </div>
            ) : (
              <button className="dkPhonesWide on" onClick={() => run("pair")}>
                <Smartphone /> Pair a phone
              </button>
            )}

            <details className="dkPhonesManual">
              <summary>Enter a code instead</summary>
              <label>
                Host address
                <input
                  value={address}
                  placeholder="192.168.1.20:47800"
                  autoComplete="off"
                  onChange={(e) => setAddress(e.currentTarget.value)}
                />
              </label>
              <label>
                Six-digit code
                <input
                  value={code}
                  inputMode="numeric"
                  placeholder="000000"
                  autoComplete="off"
                  onChange={(e) => setCode(cleanCode(e.currentTarget.value))}
                />
              </label>
              <label>
                Fingerprint on the phone
                <input
                  value={fingerprint}
                  placeholder="Verify before sending"
                  autoComplete="off"
                  onChange={(e) => setFingerprint(e.currentTarget.value)}
                />
              </label>
              <button className="dkPhonesWide" onClick={sendManual}>
                Send code
              </button>
            </details>

            <div className="dkPhonesList">
              <p className="dkPhonesCount">
                {devices.length} paired · {controlling ? 1 : 0} controlling
              </p>
              {devices.length === 0 && (
                <p className="dkPhonesHelp">No phone is paired yet.</p>
              )}
              <ul>
                {devices.map((device) => {
                  const Tabletish = device.name.toLowerCase().includes("ipad");
                  const Icon = Tabletish ? Tablet : Smartphone;
                  return (
                    <li key={device.id} className="dkPhonesDevice">
                      <Icon />
                      <span className="dkPhonesDeviceName">
                        <b>{device.name}</b>
                        <small className={device.controlling ? "live" : ""}>
                          {deviceWord(device)} · {quality(device.ping)}
                        </small>
                      </span>
                      {device.online && !device.controlling && (
                        <button onClick={() => run("transfer", device.id)}>
                          Give control
                        </button>
                      )}
                      <button
                        className="warn"
                        aria-label={"Revoke " + device.name}
                        onClick={() => run("revoke", device.id)}
                      >
                        <X />
                      </button>
                    </li>
                  );
                })}
              </ul>
            </div>

            <p className="dkPhonesHelp">
              The desktop keeps the project, undo and projector. A dropped phone
              never quietly moves your edit back to this machine.
            </p>
          </>
        )}
      </div>
    </section>
  );
}
