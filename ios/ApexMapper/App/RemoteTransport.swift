import Foundation
import CryptoKit
import Security
import OSLog

private let remoteNetLog = Logger(subsystem: "com.apexmapper.ios", category: "RemoteTransport")

/// Validated `host:port` (or `[ipv6]:port`) endpoint for `wss://address/remote`.
struct RemoteAddress: Equatable, Sendable {
    let normalized: String
    let hostDisplay: String
    let port: Int
    let webSocketURL: URL
    let httpsProbeURL: URL

    static func parse(_ raw: String) -> RemoteAddress? {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        // Reject embedded schemes, paths, queries, fragments, credentials, or whitespace.
        if trimmed.contains("/") || trimmed.contains("?") || trimmed.contains("#") || trimmed.contains("@") {
            return nil
        }
        if trimmed.unicodeScalars.contains(where: { CharacterSet.whitespacesAndNewlines.contains($0) || CharacterSet.controlCharacters.contains($0) }) {
            return nil
        }

        let hostPart: String
        let hostDisplay: String
        let portPart: String

        if trimmed.hasPrefix("[") {
            guard let closingBracket = trimmed.firstIndex(of: "]") else { return nil }
            let inside = String(trimmed[trimmed.index(after: trimmed.startIndex)..<closingBracket])
            guard !inside.isEmpty, inside.contains(":") else { return nil }
            let remainder = trimmed[trimmed.index(after: closingBracket)...]
            guard remainder.hasPrefix(":") else { return nil }
            portPart = String(remainder.dropFirst())
            let loweredInside = inside.lowercased()
            hostPart = "[\(loweredInside)]"
            hostDisplay = loweredInside
        } else {
            let pieces = trimmed.split(separator: ":", omittingEmptySubsequences: false)
            guard pieces.count == 2 else { return nil }
            let rawHost = String(pieces[0]).lowercased()
            guard !rawHost.isEmpty else { return nil }
            let allowedHostScalars = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: ".-_"))
            guard rawHost.unicodeScalars.allSatisfy({ allowedHostScalars.contains($0) }),
                  !rawHost.hasPrefix("."),
                  !rawHost.hasSuffix("-") else {
                return nil
            }
            hostPart = rawHost
            hostDisplay = rawHost
            portPart = String(pieces[1])
        }

        guard !portPart.isEmpty,
              portPart.allSatisfy(\.isNumber),
              let port = Int(portPart),
              (1...65535).contains(port) else {
            return nil
        }

        let normalized = "\(hostPart):\(port)"
        guard let wsURL = URL(string: "wss://\(normalized)/remote"),
              let httpsURL = URL(string: "https://\(normalized)/remote"),
              wsURL.host != nil else {
            return nil
        }

        return RemoteAddress(
            normalized: normalized,
            hostDisplay: hostDisplay,
            port: port,
            webSocketURL: wsURL,
            httpsProbeURL: httpsURL
        )
    }

    var isLikelyLocalNetwork: Bool {
        let h = hostDisplay.lowercased()
        if h == "localhost" || h == "::1" || h.hasSuffix(".local") || h.hasPrefix("127.") {
            return true
        }
        if h.hasPrefix("10.") || h.hasPrefix("192.168.") || h.hasPrefix("169.254.") || h.hasPrefix("fe80:") || h.hasPrefix("fc") || h.hasPrefix("fd") {
            return true
        }
        if h.hasPrefix("172.") {
            let octets = h.split(separator: ".")
            if octets.count == 4, let second = Int(octets[1]), (16...31).contains(second) {
                return true
            }
        }
        return false
    }
}

/// Lowercase SHA-256 hex leaf-DER pinning utilities.
enum RemoteFingerprint {
    /// Normalizes a 64-character hex SHA-256 digest (accepting optional colon/space separators and uppercase hex).
    static func normalize(_ raw: String) -> String? {
        let compact = raw
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: ":", with: "")
            .replacingOccurrences(of: " ", with: "")
            .lowercased()
        guard compact.count == 64 else { return nil }
        for byte in compact.utf8 {
            let isDigit = byte >= 0x30 && byte <= 0x39
            let isLowerHex = byte >= 0x61 && byte <= 0x66
            if !isDigit && !isLowerHex {
                return nil
            }
        }
        return compact
    }

    /// Computes lowercase 64-char SHA-256 hex over raw X.509 leaf DER bytes.
    static func sha256Hex(of derData: Data) -> String {
        let digest = SHA256.hash(data: derData)
        return digest.map { String(format: "%02x", $0) }.joined()
    }

    /// Extracts the leaf certificate's DER SHA-256 hex and subject summary from `SecTrust`.
    static func extractLeaf(from serverTrust: SecTrust) -> (fingerprint: String, commonName: String?)? {
        guard let chain = SecTrustCopyCertificateChain(serverTrust) as? [SecCertificate],
              let leaf = chain.first else {
            return nil
        }
        let derData = SecCertificateCopyData(leaf) as Data
        guard !derData.isEmpty else { return nil }
        let fingerprint = sha256Hex(of: derData)
        let summary = (SecCertificateCopySubjectSummary(leaf) as String?)?
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return (fingerprint, (summary?.isEmpty == false) ? summary : nil)
    }

    /// Constant-time comparison between two normalized 64-char hex strings.
    static func constantTimeEquals(_ lhs: String, _ rhs: String) -> Bool {
        let a = Array(lhs.utf8)
        let b = Array(rhs.utf8)
        guard a.count == 64, b.count == 64 else { return false }
        var diff: UInt8 = 0
        for i in 0..<64 {
            diff |= a[i] ^ b[i]
        }
        return diff == 0
    }

    /// Evaluates `SecTrust` against an expected leaf DER SHA-256 fingerprint.
    static func verify(serverTrust: SecTrust, expectedFingerprint: String) -> Result<String, RemoteTransportError> {
        guard let normalizedExpected = normalize(expectedFingerprint) else {
            return .failure(.pinMismatch(expected: expectedFingerprint, actual: nil))
        }
        guard let leaf = extractLeaf(from: serverTrust) else {
            return .failure(.invalidCertificate)
        }
        guard constantTimeEquals(leaf.fingerprint, normalizedExpected) else {
            return .failure(.pinMismatch(expected: normalizedExpected, actual: leaf.fingerprint))
        }
        return .success(leaf.fingerprint)
    }
}

/// QR JSON payload `{v:1, address, fingerprint, code, name}`.
struct RemoteQRPayload: Equatable, Sendable {
    let address: RemoteAddress
    let fingerprint: String
    let code: String
    let name: String

    private struct Wire: Decodable {
        let v: Int
        let address: String
        let fingerprint: String
        let code: String
        let name: String?
    }

    static func parse(_ jsonString: String) -> RemoteQRPayload? {
        let trimmed = jsonString.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let data = trimmed.data(using: .utf8),
              let wire = try? JSONDecoder().decode(Wire.self, from: data),
              wire.v == 1,
              let parsedAddress = RemoteAddress.parse(wire.address),
              let normalizedFingerprint = RemoteFingerprint.normalize(wire.fingerprint) else {
            return nil
        }
        let cleanedCode = wire.code.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanedCode.isEmpty else { return nil }
        let cleanedName = (wire.name ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let resolvedName = cleanedName.isEmpty ? parsedAddress.hostDisplay : cleanedName
        return RemoteQRPayload(
            address: parsedAddress,
            fingerprint: normalizedFingerprint,
            code: cleanedCode,
            name: resolvedName
        )
    }
}

enum RemoteTransportError: Error, Equatable, Sendable {
    case pinMismatch(expected: String, actual: String?)
    case invalidCertificate
    case localNetworkDenied
    case unreachable(String)
    case timedOut
    case closed(code: Int, reason: String?)
    case protocolError(String)
}

enum RemoteNetworkErrorClassifier {
    static func classify(_ error: Error, address: RemoteAddress) -> RemoteTransportError {
        if let transportError = error as? RemoteTransportError {
            return transportError
        }
        let nsError = error as NSError
        if nsError.domain == NSURLErrorDomain {
            switch nsError.code {
            case NSURLErrorTimedOut:
                return .timedOut
            case NSURLErrorServerCertificateUntrusted,
                 NSURLErrorServerCertificateHasBadDate,
                 NSURLErrorServerCertificateHasUnknownRoot,
                 NSURLErrorServerCertificateNotYetValid,
                 NSURLErrorClientCertificateRejected:
                return .invalidCertificate
            case NSURLErrorNotConnectedToInternet:
                if address.isLikelyLocalNetwork {
                    return .localNetworkDenied
                }
                return .unreachable("No Wi-Fi connection.")
            default:
                break
            }
        }

        if hasPOSIXPermissionOrLocalRouteBlock(nsError), address.isLikelyLocalNetwork {
            return .localNetworkDenied
        }

        return .unreachable(nsError.localizedDescription)
    }

    private static func hasPOSIXPermissionOrLocalRouteBlock(_ error: NSError) -> Bool {
        var current: NSError? = error
        var depth = 0
        while let err = current, depth < 6 {
            if err.domain == NSPOSIXErrorDomain {
                // EPERM (1), EACCES (13), or EHOSTUNREACH (65) on iOS Local Network Privacy block.
                if err.code == Int(EPERM) || err.code == Int(EACCES) || err.code == Int(EHOSTUNREACH) {
                    return true
                }
            }
            // iOS NWPath / NECP local network denied reason key if present in userInfo.
            if let reason = err.userInfo["_NSURLErrorNWPathKey"] {
                let desc = String(describing: reason).lowercased()
                if desc.contains("unsatisfied") && (desc.contains("local network") || desc.contains("prohibited") || desc.contains("policy")) {
                    return true
                }
            }
            current = err.userInfo[NSUnderlyingErrorKey] as? NSError
            depth += 1
        }
        return false
    }

    static func userMessage(for error: RemoteTransportError, machineName: String, isPairing: Bool) -> String {
        switch error {
        case .pinMismatch:
            return "Security check failed: \(machineName)’s certificate fingerprint did not match. Pair again if the desktop was reset."
        case .invalidCertificate:
            return "Could not verify \(machineName)’s TLS certificate."
        case .localNetworkDenied:
            return "Allow Local Network for Apex Mapper in iPhone Settings and ensure both devices are on the same Wi-Fi."
        case .timedOut:
            if isPairing {
                return "\(machineName) did not respond. Connect both devices to the same Wi-Fi (guest or venue Wi-Fi may block device-to-device traffic)."
            }
            return "\(machineName) timed out. Wake the desktop or check Wi-Fi, then reconnect."
        case .unreachable:
            if isPairing {
                return "\(machineName) is unreachable. Connect both devices to the same network—guest or venue Wi-Fi may isolate devices."
            }
            return "\(machineName) is offline. Wake the desktop or check Wi-Fi, then reconnect."
        case .closed(_, let reason):
            if let reason, !reason.isEmpty {
                return "Disconnected from \(machineName): \(reason)"
            }
            return "Connection to \(machineName) was lost."
        case .protocolError(let detail):
            return detail
        }
    }
}

enum RemoteSocketEvent: Sendable {
    case opened(verifiedFingerprint: String)
    case message(Data)
    case closed(RemoteTransportError?)
}

protocol RemoteSocketConnection: AnyObject {
    func sendJSONData(_ data: Data, coalesceGestureKey: String?)
    func close()
}

extension RemoteSocketConnection {
    func sendJSONData(_ data: Data) {
        sendJSONData(data, coalesceGestureKey: nil)
    }
}

@MainActor
protocol RemoteTransport: AnyObject {
    /// Captures the server leaf certificate DER SHA-256 fingerprint during the TLS challenge without completing an unpinned request or sending any credentials.
    func probeCertificate(
        address: RemoteAddress,
        timeout: TimeInterval
    ) async throws -> (fingerprint: String, commonName: String?)

    /// Opens `wss://address/remote` with no `Origin` header, strictly pinned to `expectedFingerprint`.
    func connectPinned(
        address: RemoteAddress,
        expectedFingerprint: String,
        timeout: TimeInterval,
        onEvent: @escaping @MainActor (RemoteSocketEvent) -> Void
    ) -> RemoteSocketConnection
}

/// Production `URLSession` HTTPS/WebSocket transport enforcing leaf DER SHA-256 pinning.
@MainActor
final class URLSessionRemoteTransport: RemoteTransport {
    nonisolated init() {}
    nonisolated static func makeWebSocketRequest(for address: RemoteAddress, timeout: TimeInterval) -> URLRequest {
        var request = URLRequest(url: address.webSocketURL, cachePolicy: .reloadIgnoringLocalAndRemoteCacheData, timeoutInterval: timeout)
        // Explicitly ensure no browser Origin header is ever attached.
        request.setValue(nil, forHTTPHeaderField: "Origin")
        return request
    }

    static func makeWebSocketConfiguration(timeout: TimeInterval) -> URLSessionConfiguration {
        let config = URLSessionConfiguration.ephemeral
        config.waitsForConnectivity = false
        config.networkServiceType = .responsiveData
        config.timeoutIntervalForRequest = timeout
        // The resource lifetime covers the entire upgraded WebSocket, including
        // active shows. Keep the system default. Heartbeats detect dead peers.
        config.urlCache = nil
        config.urlCredentialStorage = nil
        config.httpCookieAcceptPolicy = .never
        config.httpShouldSetCookies = false
        return config
    }

    func probeCertificate(
        address: RemoteAddress,
        timeout: TimeInterval
    ) async throws -> (fingerprint: String, commonName: String?) {
        let delegate = ProbeSessionDelegate()
        let config = Self.makeWebSocketConfiguration(timeout: timeout)
        config.timeoutIntervalForResource = max(timeout * 2, 30)
        let session = URLSession(configuration: config, delegate: delegate, delegateQueue: nil)
        defer {
            session.invalidateAndCancel()
        }

        var request = URLRequest(url: address.httpsProbeURL, cachePolicy: .reloadIgnoringLocalAndRemoteCacheData, timeoutInterval: timeout)
        request.httpMethod = "HEAD"
        request.setValue(nil, forHTTPHeaderField: "Origin")

        let task = session.dataTask(with: request)
        return try await withTaskCancellationHandler {
            try await withCheckedThrowingContinuation { continuation in
                delegate.installContinuation(continuation, address: address)
                task.resume()
            }
        } onCancel: {
            task.cancel()
        }
    }

    func connectPinned(
        address: RemoteAddress,
        expectedFingerprint: String,
        timeout: TimeInterval,
        onEvent: @escaping @MainActor (RemoteSocketEvent) -> Void
    ) -> RemoteSocketConnection {
        guard let normalizedExpected = RemoteFingerprint.normalize(expectedFingerprint) else {
            let dead = RejectingSocketConnection()
            Task { @MainActor in
                onEvent(.closed(.pinMismatch(expected: expectedFingerprint, actual: nil)))
            }
            return dead
        }

        let config = Self.makeWebSocketConfiguration(timeout: timeout)
        let connection = PinnedURLSessionSocketConnection(
            address: address,
            expectedFingerprint: normalizedExpected,
            configuration: config,
            timeout: timeout,
            onEvent: onEvent
        )
        connection.start()
        return connection
    }
}

private final class RejectingSocketConnection: RemoteSocketConnection {
    func sendJSONData(_ data: Data, coalesceGestureKey: String?) {}
    func close() {}
}

/// Captures the server leaf certificate during TLS handshake and immediately cancels the challenge so zero HTTP/WS payload is ever sent unpinned.
private final class ProbeSessionDelegate: NSObject, URLSessionDataDelegate, @unchecked Sendable {
    private let lock = NSLock()
    private var probed: (fingerprint: String, commonName: String?)?
    private var probeError: RemoteTransportError?
    private var address: RemoteAddress?
    private var continuation: CheckedContinuation<(fingerprint: String, commonName: String?), Error>?

    func installContinuation(
        _ continuation: CheckedContinuation<(fingerprint: String, commonName: String?), Error>,
        address: RemoteAddress
    ) {
        lock.lock()
        self.continuation = continuation
        self.address = address
        lock.unlock()
    }

    func urlSession(
        _ session: URLSession,
        didReceive challenge: URLAuthenticationChallenge,
        completionHandler: @escaping (URLSession.AuthChallengeDisposition, URLCredential?) -> Void
    ) {
        handleChallenge(challenge, completionHandler: completionHandler)
    }

    func urlSession(
        _ session: URLSession,
        task: URLSessionTask,
        didReceive challenge: URLAuthenticationChallenge,
        completionHandler: @escaping (URLSession.AuthChallengeDisposition, URLCredential?) -> Void
    ) {
        handleChallenge(challenge, completionHandler: completionHandler)
    }

    private func handleChallenge(
        _ challenge: URLAuthenticationChallenge,
        completionHandler: @escaping (URLSession.AuthChallengeDisposition, URLCredential?) -> Void
    ) {
        guard challenge.protectionSpace.authenticationMethod == NSURLAuthenticationMethodServerTrust else {
            completionHandler(.cancelAuthenticationChallenge, nil)
            return
        }
        lock.lock()
        if let trust = challenge.protectionSpace.serverTrust,
           let extracted = RemoteFingerprint.extractLeaf(from: trust) {
            probed = extracted
        } else {
            probeError = .invalidCertificate
        }
        lock.unlock()
        // Always cancel immediately after inspecting the leaf cert: zero HTTP/WebSocket bytes leave unpinned.
        completionHandler(.cancelAuthenticationChallenge, nil)
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        lock.lock()
        guard let cont = continuation else {
            lock.unlock()
            return
        }
        continuation = nil
        let captured = probed
        let capturedError = probeError
        let addr = address
        lock.unlock()

        if let captured {
            cont.resume(returning: captured)
        } else if let capturedError {
            cont.resume(throwing: capturedError)
        } else if let error, let addr {
            cont.resume(throwing: RemoteNetworkErrorClassifier.classify(error, address: addr))
        } else {
            cont.resume(throwing: RemoteTransportError.invalidCertificate)
        }
    }
}

/// Pinned `URLSessionWebSocketTask` connection ensuring no WebSocket payload or saved token is ever sent unless leaf DER SHA-256 matches.
private final class PinnedURLSessionSocketConnection: NSObject, RemoteSocketConnection, URLSessionWebSocketDelegate, @unchecked Sendable {
    private let address: RemoteAddress
    private let expectedFingerprint: String
    private let configuration: URLSessionConfiguration
    private let timeout: TimeInterval
    private let onEvent: @MainActor (RemoteSocketEvent) -> Void

    private struct OutboundFrame {
        let text: String
        let coalesceGestureKey: String?
    }

    private let lock = NSLock()
    private var session: URLSession?
    private var task: URLSessionWebSocketTask?
    private var verifiedFingerprint: String?
    private var pinError: RemoteTransportError?
    private var isOpened = false
    private var isClosed = false
    private var isWriteInFlight = false
    private var pendingOutbound: [OutboundFrame] = []

    init(
        address: RemoteAddress,
        expectedFingerprint: String,
        configuration: URLSessionConfiguration,
        timeout: TimeInterval,
        onEvent: @escaping @MainActor (RemoteSocketEvent) -> Void
    ) {
        self.address = address
        self.expectedFingerprint = expectedFingerprint
        self.configuration = configuration
        self.timeout = timeout
        self.onEvent = onEvent
        super.init()
    }

    func start() {
        let urlSession = URLSession(configuration: configuration, delegate: self, delegateQueue: nil)
        let request = URLSessionRemoteTransport.makeWebSocketRequest(for: address, timeout: timeout)
        let wsTask = urlSession.webSocketTask(with: request)

        lock.lock()
        self.session = urlSession
        self.task = wsTask
        lock.unlock()

        wsTask.resume()
    }

    func sendJSONData(_ data: Data, coalesceGestureKey: String?) {
        let text = String(decoding: data, as: UTF8.self)

        lock.lock()
        let activeTask = task
        let opened = isOpened && !isClosed
        let verified = verifiedFingerprint
        // Hard pin invariant: never transmit a single frame unless the leaf DER pin matched.
        guard opened,
              let activeTask,
              let verified,
              RemoteFingerprint.constantTimeEquals(verified, expectedFingerprint) else {
            lock.unlock()
            return
        }

        if isWriteInFlight {
            // During write backpressure, supersede only an unsent intermediate drag move for the same gesture UUID.
            // seq == 0, final == true, and discrete commands have coalesceGestureKey == nil and are never dropped.
            if let key = coalesceGestureKey,
               let lastIndex = pendingOutbound.indices.last,
               pendingOutbound[lastIndex].coalesceGestureKey == key {
                pendingOutbound[lastIndex] = OutboundFrame(text: text, coalesceGestureKey: key)
            } else {
                pendingOutbound.append(OutboundFrame(text: text, coalesceGestureKey: coalesceGestureKey))
            }
            lock.unlock()
            return
        }

        isWriteInFlight = true
        lock.unlock()

        transmit(text: text, on: activeTask)
    }

    private func transmit(text: String, on activeTask: URLSessionWebSocketTask) {
        activeTask.send(.string(text)) { [weak self] error in
            guard let self else { return }
            if let error {
                remoteNetLog.debug("WebSocket send failed: \(error.localizedDescription, privacy: .public)")
                self.finishWithError(error)
                return
            }

            self.lock.lock()
            if self.isClosed || !self.isOpened || self.task == nil || self.pendingOutbound.isEmpty {
                self.isWriteInFlight = false
                self.lock.unlock()
                return
            }
            let next = self.pendingOutbound.removeFirst()
            let currentTask = self.task
            self.lock.unlock()

            if let currentTask {
                self.transmit(text: next.text, on: currentTask)
            }
        }
    }

    func close() {
        let (wsTask, urlSession) = markClosed()
        wsTask?.cancel(with: .normalClosure, reason: nil)
        urlSession?.invalidateAndCancel()
    }

    private func markClosed() -> (URLSessionWebSocketTask?, URLSession?) {
        lock.lock()
        defer { lock.unlock() }
        if isClosed {
            return (nil, nil)
        }
        isClosed = true
        isOpened = false
        isWriteInFlight = false
        pendingOutbound.removeAll()
        let t = task
        let s = session
        task = nil
        session = nil
        return (t, s)
    }

    // MARK: - TLS Pinning Delegate

    func urlSession(
        _ session: URLSession,
        didReceive challenge: URLAuthenticationChallenge,
        completionHandler: @escaping (URLSession.AuthChallengeDisposition, URLCredential?) -> Void
    ) {
        evaluateTrustChallenge(challenge, completionHandler: completionHandler)
    }

    func urlSession(
        _ session: URLSession,
        task: URLSessionTask,
        didReceive challenge: URLAuthenticationChallenge,
        completionHandler: @escaping (URLSession.AuthChallengeDisposition, URLCredential?) -> Void
    ) {
        evaluateTrustChallenge(challenge, completionHandler: completionHandler)
    }

    private func evaluateTrustChallenge(
        _ challenge: URLAuthenticationChallenge,
        completionHandler: @escaping (URLSession.AuthChallengeDisposition, URLCredential?) -> Void
    ) {
        guard challenge.protectionSpace.authenticationMethod == NSURLAuthenticationMethodServerTrust else {
            completionHandler(.cancelAuthenticationChallenge, nil)
            return
        }
        guard let serverTrust = challenge.protectionSpace.serverTrust else {
            lock.lock()
            pinError = .invalidCertificate
            lock.unlock()
            completionHandler(.cancelAuthenticationChallenge, nil)
            return
        }

        switch RemoteFingerprint.verify(serverTrust: serverTrust, expectedFingerprint: expectedFingerprint) {
        case .success(let matchedFingerprint):
            lock.lock()
            verifiedFingerprint = matchedFingerprint
            lock.unlock()
            completionHandler(.useCredential, URLCredential(trust: serverTrust))
        case .failure(let err):
            lock.lock()
            verifiedFingerprint = nil
            pinError = err
            lock.unlock()
            remoteNetLog.error("Blocked remote connection due to TLS pin verification failure.")
            completionHandler(.cancelAuthenticationChallenge, nil)
        }
    }

    // MARK: - WebSocket Lifecycle

    func urlSession(
        _ session: URLSession,
        webSocketTask: URLSessionWebSocketTask,
        didOpenWithProtocol protocol: String?
    ) {
        lock.lock()
        if isClosed {
            lock.unlock()
            return
        }
        guard let verified = verifiedFingerprint,
              RemoteFingerprint.constantTimeEquals(verified, expectedFingerprint) else {
            pinError = .pinMismatch(expected: expectedFingerprint, actual: verifiedFingerprint)
            lock.unlock()
            finishWithError(RemoteTransportError.pinMismatch(expected: expectedFingerprint, actual: nil))
            return
        }
        isOpened = true
        lock.unlock()

        receiveNext(on: webSocketTask)
        let callback = onEvent
        Task { @MainActor in
            callback(.opened(verifiedFingerprint: verified))
        }
    }

    private func receiveNext(on webSocketTask: URLSessionWebSocketTask) {
        webSocketTask.receive { [weak self] result in
            guard let self else { return }
            self.lock.lock()
            let closed = self.isClosed
            self.lock.unlock()
            guard !closed else { return }

            switch result {
            case .success(let message):
                let payload: Data
                switch message {
                case .string(let text):
                    payload = Data(text.utf8)
                case .data(let data):
                    payload = data
                @unknown default:
                    payload = Data()
                }
                let callback = self.onEvent
                Task { @MainActor in
                    callback(.message(payload))
                }
                self.receiveNext(on: webSocketTask)
            case .failure(let error):
                self.finishWithError(error)
            }
        }
    }

    func urlSession(
        _ session: URLSession,
        webSocketTask: URLSessionWebSocketTask,
        didCloseWith closeCode: URLSessionWebSocketTask.CloseCode,
        reason: Data?
    ) {
        let reasonText = reason.flatMap { String(data: $0, encoding: .utf8) }
        finish(with: .closed(code: closeCode.rawValue, reason: reasonText))
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        if let error {
            finishWithError(error)
        } else {
            finish(with: .closed(code: URLSessionWebSocketTask.CloseCode.normalClosure.rawValue, reason: nil))
        }
    }

    private func finishWithError(_ error: Error) {
        lock.lock()
        let capturedPinError = pinError
        lock.unlock()

        if let capturedPinError {
            finish(with: capturedPinError)
        } else {
            finish(with: RemoteNetworkErrorClassifier.classify(error, address: address))
        }
    }

    private func finish(with transportError: RemoteTransportError?) {
        let (wsTask, urlSession) = markClosed()
        guard wsTask != nil || urlSession != nil else { return }
        wsTask?.cancel()
        urlSession?.invalidateAndCancel()
        let callback = onEvent
        Task { @MainActor in
            callback(.closed(transportError))
        }
    }
}
