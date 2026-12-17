import XCTest
import CryptoKit
import Network
import Security
import ApexCore
#if canImport(UIKit)
import UIKit
#endif
@testable import ApexMapper

// MARK: - Deterministic Mock Transport

private final class MockSocketConnection: RemoteSocketConnection, @unchecked Sendable {
    private let lock = NSLock()
    var sentPayloads: [[String: Any]] = []
    var sentCoalesceKeys: [String?] = []
    var isClosed = false
    var onEvent: (@MainActor (RemoteSocketEvent) -> Void)?

    init(onEvent: @escaping @MainActor (RemoteSocketEvent) -> Void) {
        self.onEvent = onEvent
    }

    func sendJSONData(_ data: Data, coalesceGestureKey: String?) {
        lock.lock()
        defer { lock.unlock() }
        guard !isClosed else { return }
        if let obj = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] {
            sentPayloads.append(obj)
            sentCoalesceKeys.append(coalesceGestureKey)
        }
    }

    func close() {
        lock.lock()
        isClosed = true
        onEvent = nil
        lock.unlock()
    }

    @MainActor
    func deliverOpen(verifiedFingerprint: String) {
        lock.lock()
        let closed = isClosed
        let cb = onEvent
        lock.unlock()
        guard !closed else { return }
        cb?(.opened(verifiedFingerprint: verifiedFingerprint))
    }

    @MainActor
    func deliverServerJSON(_ object: [String: Any]) {
        lock.lock()
        let closed = isClosed
        let cb = onEvent
        lock.unlock()
        guard !closed, let data = try? JSONSerialization.data(withJSONObject: object) else { return }
        cb?(.message(data))
    }

    @MainActor
    func deliverBinaryData(_ data: Data) {
        lock.lock()
        let closed = isClosed
        let cb = onEvent
        lock.unlock()
        guard !closed else { return }
        cb?(.message(data))
    }

    @MainActor
    func deliverClose(_ error: RemoteTransportError? = nil) {
        lock.lock()
        guard !isClosed else {
            lock.unlock()
            return
        }
        isClosed = true
        let cb = onEvent
        onEvent = nil
        lock.unlock()
        cb?(.closed(error))
    }
}

@MainActor
private final class MockRemoteTransport: RemoteTransport {
    nonisolated init() {}
    var probeResult: Result<(fingerprint: String, commonName: String?), Error> = .failure(RemoteTransportError.unreachable("unconfigured"))
    var serverPresentedFingerprintOverride: String?
    var autoFailPinMismatch = false

    private(set) var probeCalls: [RemoteAddress] = []
    private(set) var connectCalls: [(address: RemoteAddress, expectedFingerprint: String)] = []
    private(set) var sockets: [MockSocketConnection] = []

    var latestSocket: MockSocketConnection? { sockets.last }

    func probeCertificate(
        address: RemoteAddress,
        timeout: TimeInterval
    ) async throws -> (fingerprint: String, commonName: String?) {
        probeCalls.append(address)
        return try probeResult.get()
    }

    func connectPinned(
        address: RemoteAddress,
        expectedFingerprint: String,
        timeout: TimeInterval,
        onEvent: @escaping @MainActor (RemoteSocketEvent) -> Void
    ) -> RemoteSocketConnection {
        connectCalls.append((address, expectedFingerprint))
        let socket = MockSocketConnection(onEvent: onEvent)
        sockets.append(socket)

        if autoFailPinMismatch {
            let actual = serverPresentedFingerprintOverride
            Task { @MainActor in
                socket.deliverClose(.pinMismatch(expected: expectedFingerprint, actual: actual))
            }
        }
        return socket
    }
}

// MARK: - Test Fixtures

private enum RemoteTestCerts {
    static let certASHA256 = "b19fa79710d16b93d3e2125ca9e4b9dd18e5a6386e01b018181eca156a1f6ed0"
    static let certADERBase64 =
        "MIIBbTCCARSgAwIBAgIUdD5bsF/Ykgzufa5+DCBkteaysa8wCgYIKoZIzj0EAwIwHTEbMBkGA1UEAwwSU3R1ZGlvIE1hY0Jvb2sgUHJvMB4XDTI2MTIxNzA2Mzg0NloXDTM2MTIxNDA2Mzg0NlowHTEbMBkGA1UEAwwSU3R1ZGlvIE1hY0Jvb2sgUHJvMFkwEwYHKoZIzj0CAQYIKoZIzj0DAQcDQgAEarw8O6T5+ypJxBrcqucxgf0mXapUJx515GrcvLoN9NqIBP3SXQV6jT7a/GoLVzI9fzpnBARmhoK35NSEeRPpRaMyMDAwHQYDVR0OBBYEFP8ReY8wCtamfe2qABKGzYY16m00MA8GA1UdEwEB/wQFMAMBAf8wCgYIKoZIzj0EAwIDRwAwRAIgBqCGWGRrRUty6JrFEMY2lzsJmr6R0mw/qWWjsSB90IwCIGneJqqVb0+1fl0L/1CSUWnRH6bE5eb8HRzzVXIbHGIq"
    static let certAP12Base64 =
        "MIIDegIBAzCCAzgGCSqGSIb3DQEHAaCCAykEggMlMIIDITCCAhcGCSqGSIb3DQEHBqCCAggwggIEAgEAMIIB/QYJKoZIhvcNAQcBMBwGCiqGSIb3DQEMAQYwDgQI63YJCNt21ugCAggAgIIB0PIaGil06E6NkCVplBUXJcMVZ1Gc7c7qaHHeO3v2w7SJNVV/ab3AoiresGQ73hHLZR9K9vvA7brZBAqjPhea/nrCUZd2v5/5acqCPC2YS2gsLC9Cp/Y/LQu4zvPpxzmn1n9UsMb0hyh4RMc3XApM2nX1v/Jzn833pO39pGVtfsPM2+uZEeJ3ATFdF4hApibYjUoDBNoLqJRP8KCOi4lUlUwUv/aW75QeVJB/QUBBmRW7hdids/oxnZZb2kEujsRwnamhBoGgt+aaHxpHSXQhmtbQa/kDlfz5tvdcZ/i+HUdTv4LeHy7gXVADSwc9zn/vJIY+EbLmylbrmDEnatSySZP8nYbhChTBh7gnJ6PrPWLSoEC93hSA4lPmdOJe4crZBD138bYmXD79AbeP8DYmHC+ydiTW/6CvUlZf/BhKNnO/y0cxUlemnQQGOSfar+RWXlrnwt5bvBjzIHvIIouoAf+a/ODKc07lwVuUA+tYCz8vMiYnefmq+5cvmj3yrUG5a/yMzaQVwAQwXx/zLLNr1YVCkHhlC4yprcZtoTj8FINfpg+3cA9kSZoY9Vpysb/VZ6M+CIRAfJqfeMMDRXZvuhgWaWrmHW8fpTZ/jiYtbhPTMIIBAgYJKoZIhvcNAQcBoIH0BIHxMIHuMIHrBgsqhkiG9w0BDAoBAqCBtDCBsTAcBgoqhkiG9w0BDAEDMA4ECCYu0uoy922LAgIIAASBkKx26F11dV6GXM8f8V/Bnaq7vxo2qKNy0Djcnb+KRuefMO4pXRpirf1nVFIsJ9cBszwITdVSwqBxdlPr3HCo9TN1Dg8iQpwLSq42IJ2oI1mkqh0JL4d8QraZaX23WhST3rQ+w6oKnXMRUDwnOa9RD2o5NE3MLIW46McEhuiq1Y3+UB9w7pmgUlzsdiRphqhKPTElMCMGCSqGSIb3DQEJFTEWBBRIoYA4gxr0in28gEY8Ea0fCnP8aDA5MCEwCQYFKw4DAhoFAAQUu8PrK8Lfc62YWTJbowocaTg99TYEEPjLuvtgThcdP/8iQoYH56ICAggA"
    static let certAP12Password = "testpass"

    static let certBSHA256 = "e8ae97cd6318aa922c2479af0fbd8eb2477383a7744b5da43e2ba73e8b14ea48"
    static let certBDERBase64 =
        "MIIBYzCCAQigAwIBAgIUWi05SzVVG+5wcjauI8JkSHWwEqwwCgYIKoZIzj0EAwIwFzEVMBMGA1UEAwwMUm9ndWUgTGFwdG9wMB4XDTI2MTIxNzA2Mzg0NloXDTM2MTIxNDA2Mzg0NlowFzEVMBMGA1UEAwwMUm9ndWUgTGFwdG9wMFkwEwYHKoZIzj0CAQYIKoZIzj0DAQcDQgAE0Pa+rOFvq2ZE2YIfX1RIHMSN97bET+w7bp7XvvwGuVHoeYYoUqMn0RryOGJ1pobD/IAhju9FRYLBbBDWqgYK0qMyMDAwHQYDVR0OBBYEFPCOtfEeV3l4BYoL+C8678VupP+KMA8GA1UdEwEB/wQFMAMBAf8wCgYIKoZIzj0EAwIDSQAwRgIhALZX9nj86ERtEZNGRXX9gPVFWMpmebOsWhmKyy/AsUffAiEAlct9oOq5QsKc5JcUuYmScSRUx0nltB58RCuka8xUh08="

    static func makeTrust(derBase64: String) throws -> SecTrust {
        guard let der = Data(base64Encoded: derBase64),
              let cert = SecCertificateCreateWithData(nil, der as CFData) else {
            throw NSError(domain: "RemoteTestCerts", code: 1)
        }
        var trust: SecTrust?
        let status = SecTrustCreateWithCertificates(cert, SecPolicyCreateSSL(true, nil), &trust)
        guard status == errSecSuccess, let trust else {
            throw NSError(domain: "RemoteTestCerts", code: Int(status))
        }
        return trust
    }
}

// MARK: - Unit & Integration Tests

@MainActor
final class RemoteSessionTests: XCTestCase {
    private let pinA = RemoteTestCerts.certASHA256
    private let pinB = RemoteTestCerts.certBSHA256

    private func makeSession(
        store: RemoteCredentialPersisting = InMemoryRemoteCredentialStore(),
        transport: MockRemoteTransport = MockRemoteTransport(),
        connectTimeout: TimeInterval = 5.0,
        heartbeatInterval: TimeInterval = 30.0,
        heartbeatTimeout: TimeInterval = 90.0,
        uptime: @escaping () -> UInt64 = { DispatchTime.now().uptimeNanoseconds }
    ) -> RemoteSession {
        RemoteSession(
            credentialStore: store,
            transport: transport,
            deviceName: { "My iPhone" },
            connectTimeout: connectTimeout,
            heartbeatInterval: heartbeatInterval,
            heartbeatTimeout: heartbeatTimeout,
            observeAppLifecycle: false,
            uptimeNanoseconds: uptime
        )
    }

    // MARK: - Address, Fingerprint & QR Validation

    func testAddressParsingAndNoOriginRequest() {
        let ipv4 = RemoteAddress.parse(" 192.168.1.25:8443 ")
        XCTAssertEqual(ipv4?.normalized, "192.168.1.25:8443")
        XCTAssertEqual(ipv4?.webSocketURL.absoluteString, "wss://192.168.1.25:8443/remote")
        XCTAssertTrue(ipv4?.isLikelyLocalNetwork == true)

        let mdns = RemoteAddress.parse("MacBook-Pro.local:9001")
        XCTAssertEqual(mdns?.normalized, "macbook-pro.local:9001")
        XCTAssertEqual(mdns?.webSocketURL.absoluteString, "wss://macbook-pro.local:9001/remote")
        XCTAssertTrue(mdns?.isLikelyLocalNetwork == true)

        let ipv6 = RemoteAddress.parse("[::1]:8443")
        XCTAssertEqual(ipv6?.normalized, "[::1]:8443")
        XCTAssertEqual(ipv6?.hostDisplay, "::1")
        XCTAssertEqual(ipv6?.webSocketURL.absoluteString, "wss://[::1]:8443/remote")

        XCTAssertNil(RemoteAddress.parse("192.168.1.25"))
        XCTAssertNil(RemoteAddress.parse("wss://192.168.1.25:8443/remote"))
        XCTAssertNil(RemoteAddress.parse("192.168.1.25:0"))
        XCTAssertNil(RemoteAddress.parse("192.168.1.25:70000"))
        XCTAssertNil(RemoteAddress.parse("user@192.168.1.25:8443"))

        if let ipv4 {
            let request = URLSessionRemoteTransport.makeWebSocketRequest(for: ipv4, timeout: 5)
            XCTAssertNil(request.value(forHTTPHeaderField: "Origin"))
            XCTAssertEqual(request.url?.absoluteString, "wss://192.168.1.25:8443/remote")
        }
    }

    func testConnectTimeoutDoesNotLimitShowDuration() {
        let config = URLSessionRemoteTransport.makeWebSocketConfiguration(timeout: 8)
        XCTAssertEqual(config.timeoutIntervalForRequest, 8)
        XCTAssertEqual(config.timeoutIntervalForResource, URLSessionConfiguration.ephemeral.timeoutIntervalForResource)
        XCTAssertGreaterThan(config.timeoutIntervalForResource, 24 * 3600)
    }

    func testSecTrustLeafDERFingerprintVerification() throws {
        let trustA = try RemoteTestCerts.makeTrust(derBase64: RemoteTestCerts.certADERBase64)
        let extracted = RemoteFingerprint.extractLeaf(from: trustA)
        XCTAssertEqual(extracted?.fingerprint, pinA)
        XCTAssertEqual(extracted?.commonName, "Studio MacBook Pro")

        // Matching pin (case/colon-insensitive input normalized to lowercase 64-hex) succeeds.
        let upperWithColons = stride(from: 0, to: pinA.count, by: 2).map { idx -> String in
            let start = pinA.index(pinA.startIndex, offsetBy: idx)
            let end = pinA.index(start, offsetBy: 2)
            return String(pinA[start..<end]).uppercased()
        }.joined(separator: ":")
        XCTAssertEqual(RemoteFingerprint.verify(serverTrust: trustA, expectedFingerprint: upperWithColons), .success(pinA))

        // Different certificate DER pin fails closed.
        XCTAssertEqual(
            RemoteFingerprint.verify(serverTrust: trustA, expectedFingerprint: pinB),
            .failure(.pinMismatch(expected: pinB, actual: pinA))
        )
        XCTAssertEqual(
            RemoteFingerprint.verify(serverTrust: trustA, expectedFingerprint: "not-a-sha256"),
            .failure(.pinMismatch(expected: "not-a-sha256", actual: nil))
        )
    }

    func testQRPayloadValidation() {
        // Also verify gesture coalescing classification preserves seq 0, final true, and discrete commands.
        XCTAssertNil(RemoteSession.intermediateGestureCoalesceKey(for: ["action": "nudge", "dx": 1]))
        XCTAssertNil(RemoteSession.intermediateGestureCoalesceKey(for: ["gesture": "g-1", "seq": 0, "final": false]))
        XCTAssertEqual(RemoteSession.intermediateGestureCoalesceKey(for: ["gesture": "g-1", "seq": 1, "final": false]), "g-1")
        XCTAssertEqual(RemoteSession.intermediateGestureCoalesceKey(for: ["gesture": "g-1", "seq": 2]), "g-1")
        XCTAssertNil(RemoteSession.intermediateGestureCoalesceKey(for: ["gesture": "g-1", "seq": 3, "final": true]))

        let validJSON = """
        {"v":1,"address":"192.168.1.50:8443","fingerprint":"\(pinA.uppercased())","code":"482195","name":"MacBook Pro"}
        """
        let parsed = RemoteQRPayload.parse(validJSON)
        XCTAssertEqual(parsed?.address.normalized, "192.168.1.50:8443")
        XCTAssertEqual(parsed?.fingerprint, pinA)
        XCTAssertEqual(parsed?.code, "482195")
        XCTAssertEqual(parsed?.name, "MacBook Pro")

        // Wrong schema version or missing/invalid fields fail.
        XCTAssertNil(RemoteQRPayload.parse(#"{"v":2,"address":"192.168.1.50:8443","fingerprint":"\#(pinA)","code":"482195","name":"Mac"}"#))
        XCTAssertNil(RemoteQRPayload.parse(#"{"v":1,"address":"bad","fingerprint":"\#(pinA)","code":"482195","name":"Mac"}"#))
        XCTAssertNil(RemoteQRPayload.parse(#"{"v":1,"address":"192.168.1.50:8443","fingerprint":"1234","code":"482195","name":"Mac"}"#))
        XCTAssertNil(RemoteQRPayload.parse(#"{"v":1,"address":"192.168.1.50:8443","fingerprint":"\#(pinA)","code":"","name":"Mac"}"#))
    }

    // MARK: - QR Pairing & Edit Arming Only After Role + Fresh Snapshot

    func testQRPairingPersistsTokenWithoutShortLivedCodeAndArmsOnlyAfterSnapshot() {
        let store = InMemoryRemoteCredentialStore()
        let transport = MockRemoteTransport()
        let session = makeSession(store: store, transport: transport)

        XCTAssertEqual(session.state, "local")
        XCTAssertNil(session.selectedID)
        XCTAssertFalse(session.canEdit)

        let qr = #"{"v":1,"address":"192.168.1.10:8443","fingerprint":"\#(pinA)","code":"482195","name":"MacBook Pro"}"#
        session.pair(qr: qr)

        XCTAssertEqual(session.state, "connecting")
        XCTAssertEqual(transport.connectCalls.count, 1)
        XCTAssertEqual(transport.connectCalls.first?.expectedFingerprint, pinA)

        guard let socket = transport.latestSocket else { return XCTFail("Expected socket") }
        socket.deliverOpen(verifiedFingerprint: pinA)

        XCTAssertEqual(socket.sentPayloads.count, 1)
        XCTAssertEqual(socket.sentPayloads.first?["type"] as? String, "pair")
        XCTAssertEqual(socket.sentPayloads.first?["code"] as? String, "482195")
        XCTAssertEqual(socket.sentPayloads.first?["name"] as? String, "My iPhone")

        socket.deliverServerJSON(["type": "pending"])
        XCTAssertEqual(session.state, "pending")
        XCTAssertFalse(session.canEdit)

        socket.deliverServerJSON([
            "type": "paired",
            "id": "desk-1",
            "token": "secret-resume-token-1",
            "name": "MacBook Pro",
        ])
        XCTAssertEqual(session.selectedID, "desk-1")
        XCTAssertEqual(session.state, "syncing")
        XCTAssertFalse(session.canEdit)
        XCTAssertEqual(session.machines, [RemoteMachine(id: "desk-1", name: "MacBook Pro", address: "192.168.1.10:8443", fingerprint: pinA)])

        // Persisted credential holds long-lived token + pin, never the 6-digit pairing code.
        let persisted = store.load()
        XCTAssertEqual(persisted.count, 1)
        XCTAssertEqual(persisted.first?.token, "secret-resume-token-1")
        XCTAssertEqual(persisted.first?.fingerprint, pinA)
        let serializedStore = String(data: (try? JSONEncoder().encode(persisted)) ?? Data(), encoding: .utf8) ?? ""
        XCTAssertFalse(serializedStore.contains("482195"))

        // Role arrives with controlling: true -> must STILL remain syncing & disarmed until fresh snapshot arrives!
        socket.deliverServerJSON(["type": "role", "controlling": true])
        XCTAssertEqual(session.state, "syncing")
        XCTAssertFalse(session.canEdit)

        let countBeforeArmed = socket.sentPayloads.count
        session.send(["action": "nudge", "dx": 1])
        XCTAssertEqual(socket.sentPayloads.count, countBeforeArmed, "Must drop commands before fresh snapshot arrives")

        // Fresh snapshot arms control!
        socket.deliverServerJSON(["type": "snapshot", "snapshot": ["project": "Folded Light", "surfaces": 3]])
        XCTAssertEqual(session.state, "connected")
        XCTAssertTrue(session.canEdit)
        XCTAssertEqual(session.snapshot?["project"] as? String, "Folded Light")

        session.send(["action": "nudge", "dx": 1])
        guard let cmdFrame1 = socket.sentPayloads.last else { return XCTFail("Expected command frame 1") }
        let discreteID1 = cmdFrame1["id"] as? String
        XCTAssertEqual(cmdFrame1["type"] as? String, "command")
        XCTAssertNotNil(UUID(uuidString: discreteID1 ?? ""))
        XCTAssertEqual((cmdFrame1["command"] as? [String: Any])?["action"] as? String, "nudge")

        session.send(["action": "nudge", "dx": 1])
        let discreteID2 = socket.sentPayloads.last?["id"] as? String
        XCTAssertNotEqual(discreteID1, discreteID2, "Discrete commands must each use a unique UUID")

        let gesture = UUID().uuidString
        var deliveries = Set<String>()
        for seq in 0...2 {
            session.send(["type": "move", "gesture": gesture, "seq": seq, "x": 0.5, "final": seq == 2])
            guard let delivery = socket.sentPayloads.last?["id"] as? String else {
                return XCTFail("Missing delivery ID")
            }
            XCTAssertTrue(deliveries.insert(delivery).inserted)
            XCTAssertEqual(socket.sentCoalesceKeys.last ?? nil, seq == 1 ? gesture : nil)
        }
    }

    func testPreviewFrameBinaryPacketParsingAndSessionDecode() async throws {
        // Reject malformed headers, wrong magic, zero dimensions, and payloads over MAX_PREVIEW_FRAME_BYTES.
        XCTAssertNil(RemotePreviewFrame.parsePacket(Data("BAD!000011".utf8)))
        XCTAssertNil(RemotePreviewFrame.parsePacket(Data("APXF".utf8)))
        var zeroDim = Data("APXF".utf8)
        zeroDim.append(contentsOf: [0, 0, 1, 0, 0xFF, 0xD8])
        XCTAssertNil(RemotePreviewFrame.parsePacket(zeroDim))
        var oversized = Data("APXF".utf8)
        oversized.append(contentsOf: [0x02, 0x80, 0x01, 0x68])
        oversized.append(Data(repeating: 0xAA, count: RemotePreviewFrame.maxPayloadBytes + 1))
        XCTAssertNil(RemotePreviewFrame.parsePacket(oversized))

        // Build a valid 16x16 JPEG payload wrapped in APXF header.
        #if canImport(UIKit)
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 16, height: 16))
        let img = renderer.image { ctx in
            UIColor.cyan.setFill()
            ctx.fill(CGRect(x: 0, y: 0, width: 16, height: 16))
        }
        let jpeg = try XCTUnwrap(img.jpegData(compressionQuality: 0.7))
        #else
        let jpeg = Data([0xFF, 0xD8, 0xFF, 0xD9])
        #endif

        var packet = Data("APXF".utf8)
        packet.append(contentsOf: [0x02, 0x80, 0x01, 0x68]) // 640 x 360 big-endian
        packet.append(jpeg)

        let parsed = try XCTUnwrap(RemotePreviewFrame.parsePacket(packet))
        XCTAssertEqual(parsed.width, 640)
        XCTAssertEqual(parsed.height, 360)
        XCTAssertEqual(parsed.payload, jpeg)

        // Live authenticated session decodes and publishes previewFrame; clears on local switch.
        let cred = StoredRemoteCredential(
            id: "desk-preview",
            name: "Studio Mac",
            address: "192.168.1.10:8443",
            fingerprint: pinA,
            token: "tok-preview"
        )
        let transport = MockRemoteTransport()
        let session = makeSession(store: InMemoryRemoteCredentialStore(initial: [cred]), transport: transport)
        session.select("desk-preview")
        let socket = try XCTUnwrap(transport.latestSocket)
        socket.deliverOpen(verifiedFingerprint: pinA)
        socket.deliverBinaryData(packet)

        // Wait briefly for detached decode to publish on MainActor.
        for _ in 0..<40 where session.previewFrame == nil {
            try await Task.sleep(nanoseconds: 10_000_000)
        }
        XCTAssertEqual(session.previewFrame?.width, 640)
        XCTAssertEqual(session.previewFrame?.height, 360)
        XCTAssertEqual(session.previewFrame?.byteCount, jpeg.count)

        session.select(nil)
        XCTAssertNil(session.previewFrame)
    }

    func testPreviewDecodeStaleTaskCannotClobberReconnectOrRunConcurrently() async throws {
        final class DecodeCoordinator: @unchecked Sendable {
            let lock = NSLock()
            let startedA = DispatchSemaphore(value: 0)
            let releaseA = DispatchSemaphore(value: 0)
            let startedB = DispatchSemaphore(value: 0)
            let releaseB = DispatchSemaphore(value: 0)
            var startedC = false
            var activeConn2Count = 0
            var maxConn2Concurrency = 0
            #if canImport(UIKit)
            let image: UIImage
            init() {
                let renderer = UIGraphicsImageRenderer(size: CGSize(width: 8, height: 8))
                self.image = renderer.image { ctx in
                    UIColor.cyan.setFill()
                    ctx.fill(CGRect(x: 0, y: 0, width: 8, height: 8))
                }
            }
            func decode(_ payload: Data) -> UIImage? {
                let tag = payload.first ?? 0
                if tag == 0x01 {
                    startedA.signal()
                    _ = releaseA.wait(timeout: .now() + 5)
                    return image
                }
                lock.lock()
                activeConn2Count += 1
                maxConn2Concurrency = max(maxConn2Concurrency, activeConn2Count)
                if tag == 0x03 { startedC = true }
                lock.unlock()
                if tag == 0x02 {
                    startedB.signal()
                    _ = releaseB.wait(timeout: .now() + 5)
                }
                lock.lock()
                activeConn2Count -= 1
                lock.unlock()
                return image
            }
            #else
            func decode(_ payload: Data) -> Bool {
                let tag = payload.first ?? 0
                if tag == 0x01 {
                    startedA.signal()
                    _ = releaseA.wait(timeout: .now() + 5)
                    return true
                }
                lock.lock()
                activeConn2Count += 1
                maxConn2Concurrency = max(maxConn2Concurrency, activeConn2Count)
                if tag == 0x03 { startedC = true }
                lock.unlock()
                if tag == 0x02 {
                    startedB.signal()
                    _ = releaseB.wait(timeout: .now() + 5)
                }
                lock.lock()
                activeConn2Count -= 1
                lock.unlock()
                return true
            }
            #endif
        }

        func makePacket(width: Int, height: Int, tag: UInt8) -> Data {
            var data = Data("APXF".utf8)
            data.append(UInt8((width >> 8) & 0xFF))
            data.append(UInt8(width & 0xFF))
            data.append(UInt8((height >> 8) & 0xFF))
            data.append(UInt8(height & 0xFF))
            data.append(contentsOf: [tag, 0xD8, 0xFF, 0xD9])
            return data
        }

        let coordinator = DecodeCoordinator()
        let cred = StoredRemoteCredential(
            id: "desk-race",
            name: "Race Mac",
            address: "192.168.1.30:8443",
            fingerprint: pinA,
            token: "tok-race"
        )
        let transport = MockRemoteTransport()
        let session = RemoteSession(
            credentialStore: InMemoryRemoteCredentialStore(initial: [cred]),
            transport: transport,
            deviceName: { "Test iPhone" },
            connectTimeout: 5.0,
            heartbeatInterval: 60.0,
            heartbeatTimeout: 180.0,
            observeAppLifecycle: false,
            previewImageDecoder: { coordinator.decode($0) }
        )

        // Connection 1 starts decoding packet A (paused at gate A).
        session.select("desk-race")
        let socket1 = try XCTUnwrap(transport.latestSocket)
        socket1.deliverOpen(verifiedFingerprint: pinA)
        socket1.deliverBinaryData(makePacket(width: 320, height: 180, tag: 0x01))
        XCTAssertEqual(coordinator.startedA.wait(timeout: .now() + 2), .success)

        // Disconnect + reconnect tears down socket 1, clears preview, and opens socket 2.
        socket1.deliverClose()
        session.reconnect()
        let socket2 = try XCTUnwrap(transport.latestSocket)
        XCTAssertTrue(socket1 !== socket2)
        socket2.deliverOpen(verifiedFingerprint: pinA)

        // Connection 2 starts decoding packet B (paused at gate B).
        socket2.deliverBinaryData(makePacket(width: 640, height: 360, tag: 0x02))
        XCTAssertEqual(coordinator.startedB.wait(timeout: .now() + 2), .success)

        // Stale task A finishes while task B is still in flight.
        coordinator.releaseA.signal()
        try await Task.sleep(nanoseconds: 50_000_000)

        // Packet C arrives on connection 2 while B is still active: must queue behind B, never run concurrently.
        socket2.deliverBinaryData(makePacket(width: 960, height: 540, tag: 0x03))
        try await Task.sleep(nanoseconds: 50_000_000)
        coordinator.lock.lock()
        let startedCWhileBActive = coordinator.startedC
        coordinator.lock.unlock()
        XCTAssertFalse(startedCWhileBActive, "Stale task A must not clear active decode token while task B is in flight")
        XCTAssertNil(session.previewFrame, "Stale task A must not publish frame after reconnect")

        // Release task B -> B finishes, then C drains serially and becomes the final published frame.
        coordinator.releaseB.signal()
        for _ in 0..<60 where session.previewFrame?.width != 960 {
            try await Task.sleep(nanoseconds: 10_000_000)
        }
        XCTAssertEqual(session.previewFrame?.width, 960)
        XCTAssertEqual(session.previewFrame?.height, 540)
        coordinator.lock.lock()
        let peakConcurrency = coordinator.maxConn2Concurrency
        coordinator.lock.unlock()
        XCTAssertEqual(peakConcurrency, 1, "At most one preview decode may run at a time on the active connection")
    }

    func testRemoteProjectStoreUnifiesFullSuiteEditsAndProtectsLocalRecovery() throws {
        let cred = StoredRemoteCredential(
            id: "desk-unified",
            name: "Stage Mac",
            address: "192.168.1.20:8443",
            fingerprint: pinA,
            token: "tok-unified"
        )
        let transport = MockRemoteTransport()
        let session = makeSession(store: InMemoryRemoteCredentialStore(initial: [cred]), transport: transport)

        let tempRecoveryDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("apex-remote-recovery-test-\(UUID().uuidString)", isDirectory: true)
        let recoveryStore = ProjectRecoveryStore(directoryURL: tempRecoveryDir)
        defer { try? FileManager.default.removeItem(at: tempRecoveryDir) }

        let remoteStore = ProjectStore(
            recoveryStore: recoveryStore,
            restoreRecovery: false,
            remoteSession: session
        )
        XCTAssertTrue(remoteStore.isRemote)

        session.select("desk-unified")
        let socket = try XCTUnwrap(transport.latestSocket)
        socket.deliverOpen(verifiedFingerprint: pinA)
        socket.deliverServerJSON(["type": "role", "controlling": true])

        var desktopDoc = PresetLoader.makeBuiltIn(.starterCube)
        desktopDoc.name = "Desktop Show"
        let docData = try JSONEncoder().encode(desktopDoc)
        let docObj = try JSONSerialization.jsonObject(with: docData)
        let firstWarpID = try XCTUnwrap(desktopDoc.mapping.warpViews.first?.warpID)

        let snapPayload: [String: Any] = [
            "revision": 7,
            "project": "Desktop Show",
            "output": ["x": 1920, "y": 1080],
            "aspect": 16.0 / 9.0,
            "connected": true,
            "grid": false,
            "showBorder": false,
            "timelinePreview": false,
            "surface": firstWarpID,
            "corner": 0,
            "undo": true,
            "redo": false,
            "undoTimeline": false,
            "redoTimeline": false,
            "playing": false,
            "loop": false,
            "ticks": 0,
            "sources": [
                ["name": "flowGradient", "title": "Flow Gradient", "kind": "shader"],
                ["name": "stage-loop.mp4", "title": "stage-loop.mp4", "kind": "video"],
            ],
            "document": docObj,
        ]
        socket.deliverServerJSON(["type": "snapshot", "snapshot": snapPayload])

        XCTAssertTrue(session.canEdit)
        XCTAssertEqual(remoteStore.document.name, "Desktop Show")
        XCTAssertEqual(remoteStore.selectedWarpID, firstWarpID)
        XCTAssertTrue(remoteStore.canUndo)
        XCTAssertFalse(remoteStore.canRedo)
        XCTAssertTrue(remoteStore.isExternalDisplayConnected)
        XCTAssertEqual(remoteStore.remoteMediaSources.map(\.name), ["stage-loop.mp4"])

        // 1. Continuous corner drag uses lightweight `warp` packets with seq 0..N and final:true,
        //    and ignores same-revision 50ms snapshot echoes mid-drag.
        let beforeDragCount = socket.sentPayloads.count
        let movedPt = NormalizedPoint(x: 0.22, y: 0.21)
        remoteStore.updateCorner(warpID: firstWarpID, cornerIndex: 0, rawPoint: movedPt, clampToCanvas: false)
        // Deliver stale echo of same revision mid-drag -> local drag position must not snap back!
        socket.deliverServerJSON(["type": "snapshot", "snapshot": snapPayload])
        XCTAssertEqual(remoteStore.selectedWarp?.points[0].x ?? 0, movedPt.x, accuracy: 0.03)
        remoteStore.endInteractiveDrag()

        let dragCommands = socket.sentPayloads.dropFirst(beforeDragCount).compactMap { $0["command"] as? [String: Any] }
        XCTAssertEqual(dragCommands.count, 2)
        XCTAssertEqual(dragCommands[0]["type"] as? String, "warp")
        XCTAssertEqual(dragCommands[0]["seq"] as? Int, 0)
        XCTAssertEqual(dragCommands[0]["final"] as? Bool, false)
        XCTAssertEqual(dragCommands[1]["type"] as? String, "warp")
        XCTAssertEqual(dragCommands[1]["seq"] as? Int, 1)
        XCTAssertEqual(dragCommands[1]["final"] as? Bool, true)
        XCTAssertEqual(dragCommands[0]["gesture"] as? String, dragCommands[1]["gesture"] as? String)

        // Deliver another stale same-revision echo AFTER release before desktop finishes `final: true`:
        // optimistic released geometry must still hold without snapping back!
        socket.deliverServerJSON(["type": "snapshot", "snapshot": snapPayload])
        XCTAssertEqual(remoteStore.selectedWarp?.points[0].x ?? 0, movedPt.x, accuracy: 0.03)
        XCTAssertEqual(remoteStore.remotePendingFinalRevision, 7)

        // Once desktop processes `final: true` and publishes revision 8, authoritative state applies.
        var committedDoc = desktopDoc
        committedDoc.mapping.warpViews[0].points[0] = NormalizedPoint(x: 0.23, y: 0.215)
        let committedDocObj = try JSONSerialization.jsonObject(with: try JSONEncoder().encode(committedDoc))
        var snapRev8 = snapPayload
        snapRev8["revision"] = 8
        snapRev8["document"] = committedDocObj
        socket.deliverServerJSON(["type": "snapshot", "snapshot": snapRev8])
        XCTAssertNil(remoteStore.remotePendingFinalRevision)
        XCTAssertEqual(remoteStore.selectedWarp?.points[0].x ?? 0, 0.23, accuracy: 0.001)

        // Failed ack also clears any pending final tombstone so a same-revision snapshot is never stuck.
        let movedAgain = NormalizedPoint(x: 0.24, y: 0.22)
        remoteStore.updateCorner(warpID: firstWarpID, cornerIndex: 0, rawPoint: movedAgain, clampToCanvas: false)
        remoteStore.endInteractiveDrag()
        XCTAssertEqual(remoteStore.remotePendingFinalRevision, 8)
        let failedCmdID = try XCTUnwrap(socket.sentPayloads.last?["id"] as? String)
        socket.deliverServerJSON(["type": "ack", "id": failedCmdID, "ok": false, "error": "Invalid surface geometry"])
        XCTAssertNil(remoteStore.remotePendingFinalRevision)
        socket.deliverServerJSON(["type": "snapshot", "snapshot": snapRev8])
        XCTAssertEqual(remoteStore.selectedWarp?.points[0].x ?? 0, 0.23, accuracy: 0.001)

        // 2. Full-suite actions (Add Shape, Capture Scene, Test Pattern, Border, Undo) emit expected commands.
        let beforeSuite = socket.sentPayloads.count
        _ = remoteStore.addStudioShape(.square)
        _ = remoteStore.captureScene(name: "Chorus")
        remoteStore.toggleTestPattern()
        remoteStore.preferences.showBorder = true
        remoteStore.undo()

        let suiteTypes = socket.sentPayloads.dropFirst(beforeSuite).compactMap {
            ($0["command"] as? [String: Any])?["type"] as? String
        }
        XCTAssertEqual(suiteTypes, ["document", "document", "testPattern", "showBorder", "undo"])

        // 3. Remote store must NEVER write to local iPhone recovery storage.
        XCTAssertFalse(FileManager.default.fileExists(atPath: tempRecoveryDir.path))

        // 4. Losing control freezes edits immediately with zero outbound commands.
        socket.deliverServerJSON(["type": "role", "controlling": false])
        XCTAssertFalse(session.canEdit)
        let frozenCount = socket.sentPayloads.count
        _ = remoteStore.addStudioShape(.circle)
        remoteStore.undo()
        XCTAssertEqual(socket.sentPayloads.count, frozenCount)
    }

    func testPairingFailureNamesNewMachineAndCannotRevokePreviousMachine() throws {
        let cred = StoredRemoteCredential(id: "a", name: "Studio", address: "192.168.1.10:8443",
                                          fingerprint: pinA, token: "saved")
        let store = InMemoryRemoteCredentialStore(initial: [cred])
        let transport = MockRemoteTransport()
        let session = makeSession(store: store, transport: transport)
        session.select("a")
        let qr = #"{"v":1,"address":"192.168.1.11:8443","fingerprint":"\#(pinB)","code":"482195","name":"Venue"}"#
        for failure in ["closed", "denied", "revoked"] {
            session.pair(qr: qr)
            let socket = try XCTUnwrap(transport.latestSocket)
            socket.deliverOpen(verifiedFingerprint: pinB)
            socket.deliverServerJSON(["type": "role", "controlling": true])
            socket.deliverServerJSON(["type": "snapshot", "snapshot": ["revision": 1]])
            XCTAssertFalse(session.canEdit)
            if failure == "closed" { socket.deliverClose() }
            else { socket.deliverServerJSON(["type": "error", "error": failure]) }
            XCTAssertEqual(session.state, "error")
            XCTAssertTrue(session.message.contains("Venue"))
            XCTAssertEqual(store.load().map(\.id), ["a"])
            XCTAssertEqual(session.selectedID, "a")
            session.select("a")
            XCTAssertEqual(session.state, "connecting")
            XCTAssertEqual(transport.connectCalls.last?.expectedFingerprint, pinA)
        }
    }

    func testBurstBoundsOutstandingMovesAndNeverSendsPastReleaseOrTransfer() throws {
        let cred = StoredRemoteCredential(id: "a", name: "Studio", address: "192.168.1.10:8443",
                                          fingerprint: pinA, token: "saved")
        let transport = MockRemoteTransport()
        let session = makeSession(store: InMemoryRemoteCredentialStore(initial: [cred]), transport: transport)
        session.select("a")
        let socket = try XCTUnwrap(transport.latestSocket)
        socket.deliverOpen(verifiedFingerprint: pinA)
        socket.deliverServerJSON(["type": "role", "controlling": true])
        socket.deliverServerJSON(["type": "snapshot", "snapshot": ["revision": 1]])
        func send(_ seq: Int, final: Bool = false) {
            session.send(["type": "seek", "gesture": "scrub", "seq": seq, "ticks": seq, "final": final])
        }
        func lastSequence() -> Int? { (socket.sentPayloads.last?["command"] as? [String: Any])?["seq"] as? Int }
        let start = socket.sentPayloads.count
        for seq in 0...500 { send(seq) }
        XCTAssertLessThan(socket.sentPayloads.count - start, 20)
        let ack = try XCTUnwrap(socket.sentPayloads.last?["id"] as? String)
        socket.deliverServerJSON(["type": "ack", "id": ack, "ok": true])
        XCTAssertEqual(lastSequence(), 500)
        for seq in 501...1000 { send(seq) }
        let late = try XCTUnwrap(socket.sentPayloads.last?["id"] as? String)
        send(1001, final: true)
        XCTAssertEqual(lastSequence(), 1001)
        socket.deliverServerJSON(["type": "ack", "id": late, "ok": true])
        XCTAssertEqual(lastSequence(), 1001)
        for seq in 0...100 { send(seq) }
        let old = try XCTUnwrap(socket.sentPayloads.last?["id"] as? String)
        let total = socket.sentPayloads.count
        socket.deliverServerJSON(["type": "role", "controlling": false])
        socket.deliverServerJSON(["type": "role", "controlling": true])
        socket.deliverServerJSON(["type": "snapshot", "snapshot": ["revision": 2]])
        socket.deliverServerJSON(["type": "ack", "id": old, "ok": true])
        XCTAssertEqual(socket.sentPayloads.count, total)
    }

    // MARK: - Manual Host + Code Fingerprint Confirmation Before Sending Code

    func testManualPairingRequiresFingerprintConfirmationBeforeSendingCode() async {
        let store = InMemoryRemoteCredentialStore()
        let transport = MockRemoteTransport()
        transport.probeResult = .success((fingerprint: pinA, commonName: "Studio MacBook Pro"))
        let session = makeSession(store: store, transport: transport)

        session.pair(address: "192.168.1.44:8443", code: "918273")
        XCTAssertEqual(session.state, "connecting")
        // Wait one turn for the async probe task to resolve on MainActor.
        await Task.yield()
        await Task.yield()

        XCTAssertEqual(transport.probeCalls.count, 1)
        XCTAssertEqual(transport.connectCalls.count, 0, "No WebSocket or code may be sent before user confirms fingerprint")
        XCTAssertEqual(session.state, "confirm")
        XCTAssertEqual(
            session.confirmation,
            RemoteConfirmation(name: "Studio MacBook Pro", address: "192.168.1.44:8443", fingerprint: pinA)
        )

        // Confirm opens a strictly pinned socket to that exact fingerprint and sends the code.
        session.confirm()
        XCTAssertNil(session.confirmation)
        XCTAssertEqual(session.state, "connecting")
        XCTAssertEqual(transport.connectCalls.count, 1)
        XCTAssertEqual(transport.connectCalls.first?.expectedFingerprint, pinA)

        transport.latestSocket?.deliverOpen(verifiedFingerprint: pinA)
        XCTAssertEqual(transport.latestSocket?.sentPayloads.first?["type"] as? String, "pair")
        XCTAssertEqual(transport.latestSocket?.sentPayloads.first?["code"] as? String, "918273")
    }

    func testManualPairingCancelAbortsWithoutTransmittingCode() async {
        let transport = MockRemoteTransport()
        transport.probeResult = .success((fingerprint: pinA, commonName: "Studio MacBook Pro"))
        let session = makeSession(transport: transport)

        session.pair(address: "192.168.1.44:8443", code: "918273")
        await Task.yield()
        await Task.yield()
        XCTAssertEqual(session.state, "confirm")

        session.cancel()
        XCTAssertEqual(session.state, "local")
        XCTAssertNil(session.confirmation)
        XCTAssertEqual(transport.connectCalls.count, 0)
    }

    // MARK: - Pin Mismatch Never Transmits Saved Token

    func testResumeNeverTransmitsSavedTokenOnPinMismatch() async {
        let cred = StoredRemoteCredential(
            id: "desk-1",
            name: "MacBook Pro",
            address: "192.168.1.10:8443",
            fingerprint: pinA,
            token: "top-secret-token"
        )
        let store = InMemoryRemoteCredentialStore(initial: [cred])
        let transport = MockRemoteTransport()
        transport.autoFailPinMismatch = true
        transport.serverPresentedFingerprintOverride = pinB

        let session = makeSession(store: store, transport: transport)
        session.select("desk-1")
        await Task.yield()
        await Task.yield()

        XCTAssertEqual(transport.latestSocket?.sentPayloads.count ?? 0, 0, "Saved token must NEVER be transmitted on pin mismatch")
        XCTAssertEqual(session.state, "error")
        XCTAssertEqual(session.selectedID, "desk-1", "Must not silently fallback to local mode")
        XCTAssertFalse(session.canEdit)

        // Even if a buggy transport opened with a mismatched fingerprint, session layer still blocks sending token.
        transport.autoFailPinMismatch = false
        session.reconnect()
        transport.latestSocket?.deliverOpen(verifiedFingerprint: pinB)
        XCTAssertEqual(transport.latestSocket?.sentPayloads.count ?? 0, 0, "Session layer must also refuse mismatched verifiedFingerprint")
        XCTAssertEqual(session.state, "error")
    }

    // MARK: - Ownership, Watching, Control Transfer & Denial

    func testWatchingControlRequestDenialAndTransferArming() {
        let cred = StoredRemoteCredential(
            id: "desk-1",
            name: "MacBook Pro",
            address: "192.168.1.10:8443",
            fingerprint: pinA,
            token: "token-1"
        )
        let store = InMemoryRemoteCredentialStore(initial: [cred])
        let transport = MockRemoteTransport()
        let session = makeSession(store: store, transport: transport)

        session.select("desk-1")
        guard let socket = transport.latestSocket else { return XCTFail("Expected socket") }
        socket.deliverOpen(verifiedFingerprint: pinA)

        XCTAssertEqual(session.state, "syncing")
        XCTAssertEqual(socket.sentPayloads.first?["type"] as? String, "resume")
        XCTAssertEqual(socket.sentPayloads.first?["token"] as? String, "token-1")

        // Join as view-only (another device controls Show).
        socket.deliverServerJSON(["type": "role", "controlling": false])
        socket.deliverServerJSON(["type": "snapshot", "snapshot": ["scene": "Intro"]])
        XCTAssertEqual(session.state, "watching")
        XCTAssertFalse(session.canEdit)
        XCTAssertEqual(session.snapshot?["scene"] as? String, "Intro")

        // Commands sent while watching are ignored.
        let beforeSendCount = socket.sentPayloads.count
        session.send(["action": "play"])
        XCTAssertEqual(socket.sentPayloads.count, beforeSendCount)

        // Request control -> desktop denies -> stays watching without dropping connection!
        session.requestControl()
        XCTAssertTrue(session.isControlRequestPending)
        XCTAssertEqual(socket.sentPayloads.last?["type"] as? String, "control")

        socket.deliverServerJSON(["type": "error", "error": "denied"])
        XCTAssertEqual(session.state, "watching")
        XCTAssertFalse(session.isControlRequestPending)
        XCTAssertFalse(session.canEdit)
        XCTAssertFalse(socket.isClosed)

        // Desktop later transfers control -> role(controlling: true) enters syncing until fresh snapshot!
        socket.deliverServerJSON(["type": "role", "controlling": true])
        XCTAssertEqual(session.state, "syncing")
        XCTAssertFalse(session.canEdit)

        socket.deliverServerJSON(["type": "snapshot", "snapshot": ["scene": "Drop"]])
        XCTAssertEqual(session.state, "connected")
        XCTAssertTrue(session.canEdit)
        XCTAssertEqual(session.snapshot?["scene"] as? String, "Drop")

        // Losing ownership mid-drag immediately disarms editing and increments gestureCancelGeneration.
        let cancelGenBefore = session.gestureCancelGeneration
        socket.deliverServerJSON(["type": "role", "controlling": false])
        XCTAssertEqual(session.state, "watching")
        XCTAssertFalse(session.canEdit)
        XCTAssertGreaterThan(session.gestureCancelGeneration, cancelGenBefore)
    }

    // MARK: - Disconnect, Revocation, Lifecycle Lock/Resync & No Stale Command Replay

    func testDisconnectAndLifecycleResyncNeverFallbackToLocalOrReplayStaleCommands() {
        let cred = StoredRemoteCredential(
            id: "desk-1",
            name: "MacBook Pro",
            address: "192.168.1.10:8443",
            fingerprint: pinA,
            token: "token-1"
        )
        let store = InMemoryRemoteCredentialStore(initial: [cred])
        let transport = MockRemoteTransport()
        let session = makeSession(store: store, transport: transport)

        session.select("desk-1")
        guard let socket1 = transport.latestSocket else { return XCTFail("Expected socket1") }
        socket1.deliverOpen(verifiedFingerprint: pinA)
        socket1.deliverServerJSON(["type": "role", "controlling": true])
        socket1.deliverServerJSON(["type": "snapshot", "snapshot": ["v": 1]])
        XCTAssertEqual(session.state, "connected")
        XCTAssertTrue(session.canEdit)

        // Unacknowledged discrete command in flight when phone locks mid-drag:
        session.send(["action": "dragCorner", "x": 120, "y": 80])
        let socket1CommandCount = socket1.sentPayloads.filter { ($0["type"] as? String) == "command" }.count
        XCTAssertEqual(socket1CommandCount, 1)

        // Phone locks / enters background:
        session.handleAppDidEnterBackground()
        XCTAssertTrue(socket1.isClosed)
        XCTAssertEqual(session.state, "offline")
        XCTAssertEqual(session.selectedID, "desk-1", "Must preserve selectedID across lock/disconnect")
        XCTAssertFalse(session.canEdit)

        // Any edit attempted while offline is dropped and NOT queued.
        session.send(["action": "staleWhileLocked"])

        // Phone unlocks / enters foreground -> auto-reconnects & requires fresh snapshot before editing!
        session.handleAppWillEnterForeground()
        XCTAssertEqual(transport.sockets.count, 2)
        guard let socket2 = transport.latestSocket else { return XCTFail("Expected socket2") }
        socket2.deliverOpen(verifiedFingerprint: pinA)
        XCTAssertEqual(session.state, "syncing")
        XCTAssertFalse(session.canEdit)

        // Verify zero stale commands replayed on socket2 (only resume + initial ping).
        let replayedCommands = socket2.sentPayloads.filter { ($0["type"] as? String) == "command" }
        XCTAssertTrue(replayedCommands.isEmpty, "Never replay commands across sockets")

        socket2.deliverServerJSON(["type": "role", "controlling": true])
        XCTAssertFalse(session.canEdit)
        socket2.deliverServerJSON(["type": "snapshot", "snapshot": ["v": 2]])
        XCTAssertEqual(session.state, "connected")
        XCTAssertTrue(session.canEdit)

        // Desktop revokes access mid-show -> freezes in "revoked", removes credential, keeps selectedID != nil!
        socket2.deliverServerJSON(["type": "error", "error": "revoked"])
        XCTAssertEqual(session.state, "revoked")
        XCTAssertEqual(session.selectedID, "desk-1")
        XCTAssertEqual(session.selectedMachine?.name, "MacBook Pro")
        XCTAssertFalse(session.canEdit)
        XCTAssertTrue(session.machines.isEmpty)
        XCTAssertTrue(store.load().isEmpty)

        // Only explicit select(nil) switches back to local mode.
        session.select(nil)
        XCTAssertNil(session.selectedID)
        XCTAssertEqual(session.state, "local")
    }

    // MARK: - Heartbeat RTT & Timeout

    func testHeartbeatMeasuresPingRTTAndTimesOutDeadConnection() async throws {
        var fakeClockNs: UInt64 = 1_000_000_000
        let cred = StoredRemoteCredential(
            id: "desk-1",
            name: "MacBook Pro",
            address: "192.168.1.10:8443",
            fingerprint: pinA,
            token: "token-1"
        )
        let store = InMemoryRemoteCredentialStore(initial: [cred])
        let transport = MockRemoteTransport()
        let session = makeSession(
            store: store,
            transport: transport,
            heartbeatInterval: 0.03,
            heartbeatTimeout: 0.06,
            uptime: { fakeClockNs }
        )

        session.select("desk-1")
        guard let socket = transport.latestSocket else { return XCTFail("Expected socket") }
        socket.deliverOpen(verifiedFingerprint: pinA)
        socket.deliverServerJSON(["type": "role", "controlling": true])
        socket.deliverServerJSON(["type": "snapshot", "snapshot": ["ok": true]])

        guard let pingMsg = socket.sentPayloads.first(where: { ($0["type"] as? String) == "ping" }),
              let pingTime = pingMsg["time"] else {
            return XCTFail("Expected initial ping message")
        }

        // Advance monotonic clock by 18 ms and deliver pong.
        fakeClockNs += 18_000_000
        socket.deliverServerJSON(["type": "pong", "time": pingTime])
        XCTAssertEqual(session.ping, 18)

        // Simulate silent Wi-Fi loss: wait until the next heartbeat ping is sent, then advance clock past heartbeatTimeout.
        try await waitUntil(timeout: 2.0) {
            socket.sentPayloads.filter { ($0["type"] as? String) == "ping" }.count >= 2
        }
        fakeClockNs += 100_000_000
        try await waitUntil(timeout: 2.0) { session.state == "offline" }

        XCTAssertEqual(session.state, "offline")
        XCTAssertEqual(session.selectedID, "desk-1")
        XCTAssertNil(session.ping)
        XCTAssertFalse(session.canEdit)
    }

    // MARK: - Keychain Persistence Round-Trip

    func testKeychainCredentialStoreRoundTripsAndRejectsUnpinnedTokens() {
        let account = "test-remote-\(UUID().uuidString)"
        let store = KeychainRemoteCredentialStore(account: account)
        defer { store.removeAll() }

        XCTAssertTrue(store.load().isEmpty)

        let valid = StoredRemoteCredential(
            id: "mac-studio",
            name: "Studio Mac",
            address: "192.168.1.99:8443",
            fingerprint: pinA,
            token: "persisted-token-abc"
        )
        let unpinned = StoredRemoteCredential(
            id: "unpinned",
            name: "Bad",
            address: "192.168.1.99:8443",
            fingerprint: "",
            token: "should-never-save"
        )
        store.save([valid, unpinned])

        let loaded = store.load()
        XCTAssertEqual(loaded, [valid], "Must persist pinned credentials and strip any unpinned entry")

        // Second session reading from the same store restores machines in local mode.
        let reloadedSession = makeSession(store: store)
        XCTAssertEqual(reloadedSession.machines, [valid.machine])
        XCTAssertNil(reloadedSession.selectedID)
        XCTAssertEqual(reloadedSession.state, "local")

        reloadedSession.forget("mac-studio")
        XCTAssertTrue(reloadedSession.machines.isEmpty)
        XCTAssertTrue(store.load().isEmpty)
    }

    // MARK: - Live URLSession + NWListener TLS 1.3 Pinning Integration Test

    func testLiveURLSessionTLSPinningAndManualProbeAgainstLocalWSSServer() async throws {
        guard let p12Data = Data(base64Encoded: RemoteTestCerts.certAP12Base64) else {
            return XCTFail("Invalid P12 fixture")
        }
        var importedItems: CFArray?
        let importOptions: [String: Any] = [kSecImportExportPassphrase as String: RemoteTestCerts.certAP12Password]
        let importStatus = SecPKCS12Import(p12Data as CFData, importOptions as CFDictionary, &importedItems)
        if importStatus == errSecMissingEntitlement {
            throw XCTSkip("SecPKCS12Import requires signed Keychain entitlement (errSecMissingEntitlement).")
        }
        XCTAssertEqual(importStatus, errSecSuccess)
        guard let items = importedItems as? [[String: Any]],
              let firstItem = items.first,
              let secIdentityRef = firstItem[kSecImportItemIdentity as String],
              CFGetTypeID(secIdentityRef as CFTypeRef) == SecIdentityGetTypeID() else {
            return XCTFail("Failed to extract SecIdentity from P12")
        }
        let identity = secIdentityRef as! SecIdentity
        guard let nwIdentity = sec_identity_create(identity) else {
            return XCTFail("Failed to create sec_identity_t")
        }

        let server = try LocalTLSWebSocketTestServer(identity: nwIdentity)
        try await server.start()
        defer { server.stop() }

        let addressString = "127.0.0.1:\(server.port)"
        let store = InMemoryRemoteCredentialStore()
        let session = RemoteSession(
            credentialStore: store,
            transport: URLSessionRemoteTransport(),
            deviceName: { "Cabron iPhone" },
            connectTimeout: 4.0,
            heartbeatInterval: 10.0,
            heartbeatTimeout: 30.0,
            observeAppLifecycle: false
        )

        // 1. Manual pairing probes the live TLS server certificate WITHOUT sending any WebSocket messages!
        session.pair(address: addressString, code: "654321")
        try await waitUntil(timeout: 3.0) { session.state == "confirm" }
        XCTAssertEqual(session.confirmation?.fingerprint, pinA)
        XCTAssertEqual(session.confirmation?.address, addressString)
        XCTAssertEqual(server.receivedMessagesCount, 0, "Probe must cancel during TLS handshake before sending WS payload")

        // 2. Confirm connects pinned to pinA, upgrades to WSS, pairs, receives role + snapshot, and echoes ping + command!
        session.confirm()
        try await waitUntil(timeout: 3.0) { session.state == "connected" && session.canEdit }
        XCTAssertEqual(session.selectedID, "live-desk-1")
        XCTAssertEqual(session.snapshot?["live"] as? Bool, true)
        try await waitUntil(timeout: 2.0) { session.ping != nil }

        session.send(["op": "moveCorner", "x": 42])
        try await waitUntil(timeout: 2.0) { server.lastCommandOp == "moveCorner" }

        // 3. Mismatched pin against the SAME live TLS server blocks connection before transmitting saved resume token!
        let countBeforeMITM = server.receivedMessagesCount
        let mitmCred = StoredRemoteCredential(
            id: "mitm-desk",
            name: "MITM Desk",
            address: addressString,
            fingerprint: pinB, // Expects Cert B, but server presents Cert A!
            token: "must-never-hit-wire"
        )
        let mitmSession = RemoteSession(
            credentialStore: InMemoryRemoteCredentialStore(initial: [mitmCred]),
            transport: URLSessionRemoteTransport(),
            deviceName: { "Cabron iPhone" },
            connectTimeout: 4.0,
            heartbeatInterval: 10.0,
            heartbeatTimeout: 30.0,
            observeAppLifecycle: false
        )
        mitmSession.select("mitm-desk")
        try await waitUntil(timeout: 3.0) { mitmSession.state == "error" }
        XCTAssertFalse(mitmSession.canEdit)
        XCTAssertEqual(server.receivedMessagesCount, countBeforeMITM, "Zero frames may reach server when leaf DER pin mismatches")
        XCTAssertFalse(server.sawToken("must-never-hit-wire"))
    }

    private func waitUntil(
        timeout: TimeInterval,
        condition: @escaping @MainActor () -> Bool
    ) async throws {
        let deadline = Date().addingTimeInterval(timeout)
        while !condition() {
            if Date() >= deadline {
                XCTFail("Timed out waiting for condition (state waited \(timeout)s)")
                return
            }
            try await Task.sleep(nanoseconds: 15_000_000)
        }
    }
}

// MARK: - Minimal In-Process TLS + WebSocket Test Server (Network.framework)

private final class LocalTLSWebSocketTestServer: @unchecked Sendable {
    private let listener: NWListener
    private let queue = DispatchQueue(label: "com.apexmapper.tests.tls-ws")
    private let lock = NSLock()
    private var connections: [NWConnection] = []
    private var allMessages: [[String: Any]] = []
    private var startContinuation: CheckedContinuation<Void, Error>?
    private(set) var port: UInt16 = 0

    var receivedMessagesCount: Int {
        lock.lock()
        defer { lock.unlock() }
        return allMessages.count
    }

    var lastCommandOp: String? {
        lock.lock()
        defer { lock.unlock() }
        for msg in allMessages.reversed() where (msg["type"] as? String) == "command" {
            if let cmd = msg["command"] as? [String: Any], let op = cmd["op"] as? String {
                return op
            }
        }
        return nil
    }

    func sawToken(_ token: String) -> Bool {
        lock.lock()
        defer { lock.unlock() }
        return allMessages.contains { ($0["token"] as? String) == token }
    }

    init(identity: sec_identity_t) throws {
        let tlsOptions = NWProtocolTLS.Options()
        sec_protocol_options_set_local_identity(tlsOptions.securityProtocolOptions, identity)
        sec_protocol_options_set_min_tls_protocol_version(tlsOptions.securityProtocolOptions, .TLSv12)

        let wsOptions = NWProtocolWebSocket.Options()
        wsOptions.autoReplyPing = true

        let params = NWParameters(tls: tlsOptions, tcp: NWProtocolTCP.Options())
        params.defaultProtocolStack.applicationProtocols.insert(wsOptions, at: 0)
        params.requiredLocalEndpoint = .hostPort(host: .ipv4(.loopback), port: .any)

        self.listener = try NWListener(using: params)
    }

    func start() async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            lock.lock()
            self.startContinuation = continuation
            lock.unlock()

            listener.stateUpdateHandler = { [weak self] state in
                guard let self else { return }
                switch state {
                case .ready:
                    guard let assigned = self.listener.port?.rawValue else { return }
                    self.lock.lock()
                    let cont = self.startContinuation
                    self.startContinuation = nil
                    self.port = assigned
                    self.lock.unlock()
                    cont?.resume()
                case .failed(let err):
                    self.lock.lock()
                    let cont = self.startContinuation
                    self.startContinuation = nil
                    self.lock.unlock()
                    cont?.resume(throwing: err)
                default:
                    break
                }
            }
            listener.newConnectionHandler = { [weak self] conn in
                self?.accept(conn)
            }
            listener.start(queue: queue)
        }
    }

    func stop() {
        listener.cancel()
        lock.lock()
        let active = connections
        connections.removeAll()
        lock.unlock()
        for conn in active {
            conn.cancel()
        }
    }

    private func accept(_ connection: NWConnection) {
        lock.lock()
        connections.append(connection)
        lock.unlock()

        connection.start(queue: queue)
        receiveLoop(on: connection)
    }

    private func receiveLoop(on connection: NWConnection) {
        connection.receiveMessage { [weak self] data, context, _, error in
            guard let self else { return }
            if let data, !data.isEmpty,
               let json = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any],
               let type = json["type"] as? String {
                self.lock.lock()
                self.allMessages.append(json)
                self.lock.unlock()

                switch type {
                case "pair":
                    self.send(["type": "pending"], on: connection)
                    self.send([
                        "type": "paired",
                        "id": "live-desk-1",
                        "token": "live-token-xyz",
                        "name": "Studio MacBook Pro",
                    ], on: connection)
                    self.send(["type": "role", "controlling": true], on: connection)
                    self.send(["type": "snapshot", "snapshot": ["live": true]], on: connection)
                case "ping":
                    if let time = json["time"] {
                        self.send(["type": "pong", "time": time], on: connection)
                    }
                case "command":
                    if let id = json["id"] as? String {
                        self.send(["type": "ack", "id": id, "ok": true], on: connection)
                    }
                default:
                    break
                }
            }
            if error == nil {
                self.receiveLoop(on: connection)
            }
        }
    }

    private func send(_ object: [String: Any], on connection: NWConnection) {
        guard let data = try? JSONSerialization.data(withJSONObject: object) else { return }
        let metadata = NWProtocolWebSocket.Metadata(opcode: .text)
        let context = NWConnection.ContentContext(identifier: "ws-text", metadata: [metadata])
        connection.send(content: data, contentContext: context, isComplete: true, completion: .idempotent)
    }
}
