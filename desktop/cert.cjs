"use strict";

const crypto = require("node:crypto");
const fs = require("node:fs");
const path = require("node:path");

function derLen(length) {
  if (length < 0x80) return Buffer.from([length]);
  const bytes = [];
  let remaining = length;
  while (remaining > 0) {
    bytes.unshift(remaining & 0xff);
    remaining >>>= 8;
  }
  return Buffer.from([0x80 | bytes.length, ...bytes]);
}

function derTag(tag, content) {
  return Buffer.concat([Buffer.from([tag]), derLen(content.length), content]);
}

function derSeq(...items) {
  return derTag(0x30, Buffer.concat(items));
}

function derSet(...items) {
  return derTag(0x31, Buffer.concat(items));
}

function derExplicit(contextTag, inner) {
  return derTag(0xa0 | contextTag, inner);
}

function derBool(value) {
  return derTag(0x01, Buffer.from([value ? 0xff : 0x00]));
}

function derInt(value) {
  let buf;
  if (typeof value === "number") {
    if (value === 0) {
      buf = Buffer.from([0]);
    } else {
      const bytes = [];
      let n = value;
      while (n > 0) {
        bytes.unshift(n & 0xff);
        n >>>= 8;
      }
      buf = Buffer.from(bytes);
    }
  } else {
    buf = Buffer.from(value);
    let start = 0;
    while (start < buf.length - 1 && buf[start] === 0) start++;
    buf = buf.subarray(start);
  }
  if (buf[0] & 0x80) {
    buf = Buffer.concat([Buffer.from([0x00]), buf]);
  }
  return derTag(0x02, buf);
}

function derBitString(content, unusedBits = 0) {
  return derTag(0x03, Buffer.concat([Buffer.from([unusedBits]), content]));
}

function derOctetString(content) {
  return derTag(0x04, content);
}

function derUtf8String(text) {
  return derTag(0x0c, Buffer.from(text, "utf8"));
}

function derOid(oid) {
  const parts = oid.split(".").map(Number);
  const out = [parts[0] * 40 + parts[1]];
  for (let i = 2; i < parts.length; i++) {
    let v = parts[i];
    if (v === 0) {
      out.push(0);
      continue;
    }
    const stack = [];
    while (v > 0) {
      stack.unshift(v & 0x7f);
      v = Math.floor(v / 128);
    }
    for (let j = 0; j < stack.length - 1; j++) stack[j] |= 0x80;
    out.push(...stack);
  }
  return derTag(0x06, Buffer.from(out));
}

function derTime(date) {
  const pad = (n) => String(n).padStart(2, "0");
  const year = date.getUTCFullYear();
  const rest =
    pad(date.getUTCMonth() + 1) +
    pad(date.getUTCDate()) +
    pad(date.getUTCHours()) +
    pad(date.getUTCMinutes()) +
    pad(date.getUTCSeconds()) +
    "Z";
  if (year >= 2050) {
    return derTag(0x18, Buffer.from(String(year) + rest, "ascii"));
  }
  return derTag(0x17, Buffer.from(pad(year % 100) + rest, "ascii"));
}

function derName(commonName) {
  const safe =
    String(commonName || "Apex Mapper")
      .replace(/[\u0000-\u001f\u007f]/g, "")
      .trim()
      .slice(0, 64) || "Apex Mapper";
  return derSeq(derSet(derSeq(derOid("2.5.4.3"), derUtf8String(safe))));
}

function derExtension(oid, critical, valueDer) {
  return critical
    ? derSeq(derOid(oid), derBool(true), derOctetString(valueDer))
    : derSeq(derOid(oid), derOctetString(valueDer));
}

function ipv4Bytes(ip) {
  const parts = String(ip).split(".");
  if (parts.length !== 4) return null;
  const nums = parts.map((p) => (/^\d+$/.test(p) ? Number(p) : -1));
  if (nums.some((n) => n < 0 || n > 255)) return null;
  return Buffer.from(nums);
}

function toPem(label, der) {
  const b64 = der.toString("base64");
  const lines = b64.match(/.{1,64}/g) || [];
  return `-----BEGIN ${label}-----\n${lines.join("\n")}\n-----END ${label}-----\n`;
}

function fingerprintFromDer(certDer) {
  return crypto.createHash("sha256").update(certDer).digest("hex");
}

function generateIdentity({ commonName = "Apex Mapper", hosts = [] } = {}) {
  const { publicKey, privateKey } = crypto.generateKeyPairSync("ec", {
    namedCurve: "prime256v1",
  });

  const serial = crypto.randomBytes(16);
  serial[0] = (serial[0] & 0x7f) | 0x01;

  // RFC 5758: ecdsa-with-SHA256 MUST omit parameters field.
  const sigAlg = derSeq(derOid("1.2.840.10045.4.3.2"));
  const now = Date.now();
  const notBefore = new Date(now - 24 * 60 * 60 * 1000);
  // Stay well within Apple's 398-day maximum TLS leaf certificate lifetime.
  const notAfter = new Date(now + 365 * 24 * 60 * 60 * 1000);
  const nameDer = derName(commonName);
  const spkiDer = publicKey.export({ type: "spki", format: "der" });

  const sanEntries = [
    derTag(0x82, Buffer.from("localhost", "ascii")),
    derTag(0x87, Buffer.from([127, 0, 0, 1])),
  ];
  const seenIps = new Set(["127.0.0.1"]);
  for (const host of hosts) {
    const ipBuf = ipv4Bytes(host);
    if (ipBuf && !seenIps.has(host)) {
      seenIps.add(host);
      sanEntries.push(derTag(0x87, ipBuf));
    }
  }

  const extensions = derSeq(
    // BasicConstraints: CA=FALSE (DEFAULT FALSE omitted per strict DER).
    derExtension("2.5.29.19", true, derSeq()),
    // KeyUsage: digitalSignature (bit 0).
    derExtension("2.5.29.15", true, derBitString(Buffer.from([0x80]), 7)),
    // ExtendedKeyUsage: serverAuth.
    derExtension("2.5.29.37", false, derSeq(derOid("1.3.6.1.5.5.7.3.1"))),
    // SubjectAltName.
    derExtension("2.5.29.17", false, derSeq(...sanEntries)),
  );

  const tbs = derSeq(
    derExplicit(0, derInt(2)),
    derInt(serial),
    sigAlg,
    nameDer,
    derSeq(derTime(notBefore), derTime(notAfter)),
    nameDer,
    spkiDer,
    derExplicit(3, extensions),
  );

  const signature = crypto.sign("sha256", tbs, privateKey);
  const certDer = derSeq(tbs, sigAlg, derBitString(signature, 0));
  const x509 = new crypto.X509Certificate(certDer);
  if (!x509.verify(publicKey)) {
    throw new Error("Generated TLS certificate failed self-verification");
  }

  const certPem = toPem("CERTIFICATE", certDer);
  const keyPem = privateKey.export({ type: "pkcs8", format: "pem" });
  const fingerprint = fingerprintFromDer(certDer);

  return {
    keyPem,
    certPem,
    certDer,
    fingerprint,
  };
}

function loadOrCreateIdentity(storageDir, options = {}) {
  fs.mkdirSync(storageDir, { recursive: true, mode: 0o700 });
  const filePath = path.join(storageDir, "identity.json");
  try {
    if (fs.existsSync(filePath)) {
      const data = JSON.parse(fs.readFileSync(filePath, "utf8"));
      if (
        typeof data?.keyPem === "string" &&
        typeof data?.certPem === "string" &&
        typeof data?.certDerBase64 === "string"
      ) {
        const certDer = Buffer.from(data.certDerBase64, "base64");
        const x509 = new crypto.X509Certificate(certDer);
        const privateKey = crypto.createPrivateKey(data.keyPem);
        const validToMs = Date.parse(x509.validTo);
        const minRemainingMs = 7 * 24 * 60 * 60 * 1000;
        if (
          x509.checkPrivateKey(privateKey) &&
          x509.verify(x509.publicKey) &&
          Number.isFinite(validToMs) &&
          validToMs > Date.now() + minRemainingMs
        ) {
          return {
            keyPem: data.keyPem,
            certPem: data.certPem,
            certDer,
            fingerprint: fingerprintFromDer(certDer),
          };
        }
      }
    }
  } catch {
    // Regenerate on corrupt or unreadable identity file.
  }

  const identity = generateIdentity(options);
  const tmpPath = `${filePath}.${process.pid}.${Date.now()}.tmp`;
  fs.writeFileSync(
    tmpPath,
    JSON.stringify(
      {
        version: 1,
        keyPem: identity.keyPem,
        certPem: identity.certPem,
        certDerBase64: identity.certDer.toString("base64"),
        fingerprint: identity.fingerprint,
        createdAt: Date.now(),
      },
      null,
      2,
    ),
    { encoding: "utf8", mode: 0o600 },
  );
  fs.renameSync(tmpPath, filePath);
  return identity;
}

module.exports = {
  generateIdentity,
  loadOrCreateIdentity,
  fingerprintFromDer,
};
