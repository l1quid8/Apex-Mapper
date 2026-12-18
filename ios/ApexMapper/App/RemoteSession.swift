import Foundation
import Combine
import OSLog
#if canImport(UIKit)
import UIKit
import ImageIO
#endif

private let remoteSessionLog = Logger(subsystem: "com.apexmapper.ios", category: "RemoteSession")

/// Decoded live low-latency preview frame streamed from the desktop host (`"APXF"` binary packet).
struct RemotePreviewFrame: Equatable {
    /// Matches desktop host `MAX_PREVIEW_FRAME_BYTES` (512 KB).
    static let maxPayloadBytes = 512 * 1024
    static let maxDimension = 4096

    let sequence: UInt64
    let width: Int
    let height: Int
    #if canImport(UIKit)
    let image: UIImage
    #endif
    let byteCount: Int

    static func == (lhs: RemotePreviewFrame, rhs: RemotePreviewFrame) -> Bool {
        lhs.sequence == rhs.sequence &&
            lhs.width == rhs.width &&
            lhs.height == rhs.height &&
            lhs.byteCount == rhs.byteCount
    }

    static func parsePacket(_ data: Data) -> (width: Int, height: Int, payload: Data)? {
        guard data.count > 8, data.count <= 8 + maxPayloadBytes else { return nil }
        let b0 = data[data.startIndex]
        let b1 = data[data.startIndex + 1]
        let b2 = data[data.startIndex + 2]
        let b3 = data[data.startIndex + 3]
        // "APXF"
        guard b0 == 0x41, b1 == 0x50, b2 == 0x58, b3 == 0x46 else { return nil }
        let width = (Int(data[data.startIndex + 4]) << 8) | Int(data[data.startIndex + 5])
        let height = (Int(data[data.startIndex + 6]) << 8) | Int(data[data.startIndex + 7])
        guard (1...maxDimension).contains(width), (1...maxDimension).contains(height) else { return nil }
        let payload = data.subdata(in: (data.startIndex + 8)..<data.endIndex)
        guard !payload.isEmpty, payload.count <= maxPayloadBytes else { return nil }
        return (width, height, payload)
    }

    #if canImport(UIKit)
    nonisolated static func decodeImage(from payload: Data) -> UIImage? {
        guard !payload.isEmpty, payload.count <= maxPayloadBytes else { return nil }
        if let source = CGImageSourceCreateWithData(payload as CFData, nil),
           let props = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
           let pixelWidth = props[kCGImagePropertyPixelWidth] as? Int,
           let pixelHeight = props[kCGImagePropertyPixelHeight] as? Int {
            guard (1...maxDimension).contains(pixelWidth),
                  (1...maxDimension).contains(pixelHeight) else {
                return nil
            }
        }
        guard let image = UIImage(data: payload) else { return nil }
        let pixelW = Int((image.size.width * image.scale).rounded())
        let pixelH = Int((image.size.height * image.scale).rounded())
        guard (1...maxDimension).contains(pixelW),
              (1...maxDimension).contains(pixelH) else {
            return nil
        }
        return image.preparingForDisplay() ?? image
    }
    #endif
}

/// Manages paired desktop machines, TLS-pinned WebSocket transport, pairing/confirmation,
/// heartbeat RTT, app lifecycle resync, and edit-arming invariants for Apex Mapper LAN Remote v1.
@MainActor
final class RemoteSession: ObservableObject {
    static let shared = RemoteSession()

    // MARK: - Contract Observable State (docs/remote-protocol.md)

    /// Nil strictly when in explicit local mode (`"This iPhone"`). Never cleared automatically on connection loss, error, or revocation.
    @Published private(set) var selectedID: String? = nil

    /// Paired desktop machines persisted in Keychain (excludes secret resume tokens).
    @Published private(set) var machines: [RemoteMachine] = []

    /// One of: `"local"`, `"confirm"`, `"connecting"`, `"pending"`, `"syncing"`, `"connected"`, `"watching"`, `"offline"`, `"revoked"`, `"error"`.
    @Published private(set) var state: String = "local"

    /// Human-readable status or error explanation for the operator.
    @Published private(set) var message: String = ""

    /// Round-trip heartbeat latency in milliseconds while connected/watching/syncing, or nil otherwise.
    @Published private(set) var ping: Int? = nil

    /// Armed strictly when an active pinned socket owns control (`role.controlling == true`) AND a fresh `snapshot` arrived after ownership.
    @Published private(set) var canEdit: Bool = false

    /// Latest desktop state snapshot dictionary.
    @Published private(set) var snapshot: [String: Any]? = nil

    /// Populated in `"confirm"` during manual `pair(address:code:)` before any pairing code is sent.
    @Published private(set) var confirmation: RemoteConfirmation? = nil

    // MARK: - Helpful Supplementary Read-Only State

    /// Monotonically increments whenever edit capability is disarmed so active drag gestures can immediately cancel.
    @Published private(set) var gestureCancelGeneration: UInt64 = 0

    /// True while a `"watching"` client has sent `{type:"control"}` and awaits desktop approval/denial.
    @Published private(set) var isControlRequestPending: Bool = false

    /// Last non-fatal command acknowledgement error reported by `{type:"ack", ok:false, error}`, if any.
    @Published private(set) var lastAckError: String? = nil

    /// Latest decoded live desktop preview frame received over the pinned WebSocket.
    @Published private(set) var previewFrame: RemotePreviewFrame? = nil

    /// Returns the currently selected machine metadata (retained even if just revoked so status UI can display its name).
    var selectedMachine: RemoteMachine? {
        guard let selectedID else { return nil }
        if let found = machines.first(where: { $0.id == selectedID }) {
            return found
        }
        if retainedSelectedMachine?.id == selectedID {
            return retainedSelectedMachine
        }
        return nil
    }

    // MARK: - Dependencies & Configuration

    private let credentialStore: RemoteCredentialPersisting
    private let transport: RemoteTransport
    private let deviceNameProvider: () -> String
    private let connectTimeout: TimeInterval
    private let heartbeatInterval: TimeInterval
    private let heartbeatTimeout: TimeInterval
    private let uptimeNanoseconds: () -> UInt64
    #if canImport(UIKit)
    private let previewImageDecoder: @Sendable (Data) -> UIImage?
    #else
    private let previewImageDecoder: @Sendable (Data) -> Bool
    #endif

    // MARK: - Internal Session State

    private enum ConnectionPurpose {
        case pair(address: RemoteAddress, fingerprint: String, code: String, targetName: String)
        case resume(credential: StoredRemoteCredential)
        case authenticated(machineID: String, address: RemoteAddress, fingerprint: String, targetName: String)

        var targetName: String {
            switch self {
            case .pair(_, _, _, let name): return name
            case .resume(let cred): return cred.name
            case .authenticated(_, _, _, let name): return name
            }
        }

        var address: RemoteAddress? {
            switch self {
            case .pair(let addr, _, _, _): return addr
            case .resume(let cred): return RemoteAddress.parse(cred.address)
            case .authenticated(_, let addr, _, _): return addr
            }
        }

        var expectedFingerprint: String {
            switch self {
            case .pair(_, let fp, _, _): return fp
            case .resume(let cred): return cred.fingerprint
            case .authenticated(_, _, let fp, _): return fp
            }
        }

        var machineID: String? {
            switch self {
            case .pair: return nil
            case .resume(let cred): return cred.id
            case .authenticated(let id, _, _, _): return id
            }
        }

        var isPairing: Bool {
            if case .pair = self { return true }
            return false
        }
    }

    private struct PendingManualPair {
        let address: RemoteAddress
        let code: String
        let fingerprint: String
        let name: String
    }

    private var credentials: [StoredRemoteCredential] = []
    private var retainedSelectedMachine: RemoteMachine?
    private var pendingManualPair: PendingManualPair?

    private var connectionGeneration: UInt64 = 0
    private var activeSocket: RemoteSocketConnection?
    private var activePurpose: ConnectionPurpose?
    private var probeTask: Task<Void, Never>?
    private var connectTimeoutTask: Task<Void, Never>?
    private var heartbeatTask: Task<Void, Never>?

    private var hasReceivedRole = false
    private var isControllingRole = false
    private var hasFreshSnapshotSinceRole = false
    private var hasReceivedAnySnapshotOnSocket = false

    private static let maxTrackedInFlightCommands = 512
    private var inFlightCommandIDs = Set<String>()
    private var inFlightCommandOrder: [String] = []
    // A socket write can complete long before a busy editor processes it.
    // Bound intermediate deliveries and keep a slot available for release.
    private var outstandingMoves: [String] = []
    private var deferredMove: [String: Any]?
    private var inFlightPings: [Int64: UInt64] = [:]
    private var pingOrder: [Int64] = []
    private var lastPingSequenceMs: Int64 = 0
    private var oldestUnansweredPingNs: UInt64?

    private var shouldAutoResyncOnForeground = false
    private var lifecycleObservers: [NSObjectProtocol] = []
    private var previewDecodeGeneration: UInt64 = 0
    private var previewFrameSequence: UInt64 = 0
    private var nextPreviewDecodeToken: UInt64 = 0
    private var activePreviewDecodeToken: UInt64? = nil
    private var pendingPreviewPacket: (width: Int, height: Int, payload: Data)?

    // MARK: - Initialization

    #if canImport(UIKit)
    init(
        credentialStore: RemoteCredentialPersisting = KeychainRemoteCredentialStore(),
        transport: RemoteTransport = URLSessionRemoteTransport(),
        deviceName: (() -> String)? = nil,
        connectTimeout: TimeInterval = 8.0,
        heartbeatInterval: TimeInterval = 2.0,
        heartbeatTimeout: TimeInterval = 6.0,
        observeAppLifecycle: Bool = true,
        uptimeNanoseconds: @escaping () -> UInt64 = { DispatchTime.now().uptimeNanoseconds },
        previewImageDecoder: @escaping @Sendable (Data) -> UIImage? = { RemotePreviewFrame.decodeImage(from: $0) }
    ) {
        self.credentialStore = credentialStore
        self.transport = transport
        self.deviceNameProvider = deviceName ?? Self.defaultDeviceName
        self.connectTimeout = connectTimeout
        self.heartbeatInterval = heartbeatInterval
        self.heartbeatTimeout = heartbeatTimeout
        self.uptimeNanoseconds = uptimeNanoseconds
        self.previewImageDecoder = previewImageDecoder

        let loaded = credentialStore.load()
        self.credentials = loaded
        self.machines = loaded.map(\.machine)

        if observeAppLifecycle {
            registerLifecycleObservers()
        }
    }
    #else
    init(
        credentialStore: RemoteCredentialPersisting = KeychainRemoteCredentialStore(),
        transport: RemoteTransport = URLSessionRemoteTransport(),
        deviceName: (() -> String)? = nil,
        connectTimeout: TimeInterval = 8.0,
        heartbeatInterval: TimeInterval = 2.0,
        heartbeatTimeout: TimeInterval = 6.0,
        observeAppLifecycle: Bool = true,
        uptimeNanoseconds: @escaping () -> UInt64 = { DispatchTime.now().uptimeNanoseconds },
        previewImageDecoder: @escaping @Sendable (Data) -> Bool = { !$0.isEmpty }
    ) {
        self.credentialStore = credentialStore
        self.transport = transport
        self.deviceNameProvider = deviceName ?? Self.defaultDeviceName
        self.connectTimeout = connectTimeout
        self.heartbeatInterval = heartbeatInterval
        self.heartbeatTimeout = heartbeatTimeout
        self.uptimeNanoseconds = uptimeNanoseconds
        self.previewImageDecoder = previewImageDecoder

        let loaded = credentialStore.load()
        self.credentials = loaded
        self.machines = loaded.map(\.machine)

        if observeAppLifecycle {
            registerLifecycleObservers()
        }
    }
    #endif

    deinit {
        for observer in lifecycleObservers {
            NotificationCenter.default.removeObserver(observer)
        }
    }

    private static func defaultDeviceName() -> String {
        #if canImport(UIKit)
        let raw = UIDevice.current.name.trimmingCharacters(in: .whitespacesAndNewlines)
        return raw.isEmpty ? "iPhone" : raw
        #else
        let raw = (Host.current().localizedName ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        return raw.isEmpty ? "Apex Remote" : raw
        #endif
    }

    // MARK: - Synchronous Entrypoints (docs/remote-protocol.md)

    /// Begins QR pairing using `{v:1, address, fingerprint, code, name}`. Connects with strict leaf-DER SHA-256 pinning.
    func pair(qr: String) {
        shouldAutoResyncOnForeground = false
        tearDownActiveTransport()

        guard let payload = RemoteQRPayload.parse(qr) else {
            state = "error"
            message = "Invalid QR code. Scan the single-use code from Project → Phones on the desktop."
            return
        }

        let generation = connectionGeneration
        let purpose = ConnectionPurpose.pair(
            address: payload.address,
            fingerprint: payload.fingerprint,
            code: payload.code,
            targetName: payload.name
        )
        activePurpose = purpose
        state = "connecting"
        message = "Connecting to \(payload.name)…"

        openPinnedSocket(purpose: purpose, generation: generation)
    }

    /// Probes the desktop TLS certificate so the operator can verify its SHA-256 leaf-DER fingerprint on the desktop editor before sending `code`.
    func pair(address: String, code: String) {
        shouldAutoResyncOnForeground = false
        tearDownActiveTransport()

        let trimmedCode = code.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let parsedAddress = RemoteAddress.parse(address), !trimmedCode.isEmpty else {
            state = "error"
            message = "Enter a valid host:port address and pairing code."
            return
        }

        let generation = connectionGeneration
        state = "connecting"
        message = "Connecting to \(parsedAddress.hostDisplay)…"

        let timeout = connectTimeout
        let activeTransport = transport
        probeTask = Task { @MainActor [weak self] in
            do {
                let probed = try await activeTransport.probeCertificate(address: parsedAddress, timeout: timeout)
                guard let self, self.connectionGeneration == generation else { return }
                guard let normalizedFingerprint = RemoteFingerprint.normalize(probed.fingerprint) else {
                    self.state = "error"
                    self.message = "Desktop presented an invalid certificate fingerprint."
                    return
                }
                let resolvedName: String = {
                    let cn = (probed.commonName ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                    return cn.isEmpty ? parsedAddress.hostDisplay : cn
                }()
                self.pendingManualPair = PendingManualPair(
                    address: parsedAddress,
                    code: trimmedCode,
                    fingerprint: normalizedFingerprint,
                    name: resolvedName
                )
                self.confirmation = RemoteConfirmation(
                    name: resolvedName,
                    address: parsedAddress.normalized,
                    fingerprint: normalizedFingerprint
                )
                self.state = "confirm"
                self.message = "Confirm this fingerprint matches \(resolvedName) on the desktop editor before sending your code."
            } catch is CancellationError {
                return
            } catch {
                guard let self, self.connectionGeneration == generation else { return }
                let classified = RemoteNetworkErrorClassifier.classify(error, address: parsedAddress)
                self.confirmation = nil
                self.pendingManualPair = nil
                self.state = "error"
                self.message = RemoteNetworkErrorClassifier.userMessage(
                    for: classified,
                    machineName: parsedAddress.hostDisplay,
                    isPairing: true
                )
            }
        }
    }

    /// Confirms the manual-entry TLS fingerprint and opens a strictly pinned WebSocket to transmit the one-use pairing code.
    func confirm() {
        guard state == "confirm",
              let manual = pendingManualPair,
              let confirmed = confirmation,
              RemoteFingerprint.constantTimeEquals(manual.fingerprint, confirmed.fingerprint) else {
            return
        }

        tearDownActiveTransport()
        let generation = connectionGeneration
        let purpose = ConnectionPurpose.pair(
            address: manual.address,
            fingerprint: manual.fingerprint,
            code: manual.code,
            targetName: manual.name
        )
        activePurpose = purpose
        state = "connecting"
        message = "Connecting to \(manual.name)…"

        openPinnedSocket(purpose: purpose, generation: generation)
    }

    /// Cancels an active fingerprint confirmation, pairing attempt, or pending control-transfer request.
    func cancel() {
        if state == "watching", isControlRequestPending {
            isControlRequestPending = false
            message = "View only. Request control to edit."
            return
        }

        if state == "error", selectedID == nil {
            tearDownActiveTransport()
            snapshot = nil
            state = "local"
            message = ""
            return
        }

        guard state == "confirm" || state == "connecting" || state == "pending" else {
            return
        }

        shouldAutoResyncOnForeground = false
        tearDownActiveTransport()

        if selectedID == nil {
            snapshot = nil
            state = "local"
            message = ""
        } else {
            state = "offline"
            let name = selectedMachine?.name ?? "Desktop"
            message = "Disconnected from \(name)."
        }
    }

    /// Selects a paired machine ID to control/watch, or `nil` for explicit local mode (`"This iPhone"`).
    func select(_ id: String?) {
        shouldAutoResyncOnForeground = false

        guard let id else {
            // Explicit transition back to local iPhone editing.
            tearDownActiveTransport()
            selectedID = nil
            retainedSelectedMachine = nil
            snapshot = nil
            lastAckError = nil
            state = "local"
            message = ""
            return
        }

        if selectedID == id {
            if state == "connected" || state == "watching" || state == "syncing" || state == "connecting" {
                return
            }
            reconnect()
            return
        }

        tearDownActiveTransport()
        snapshot = nil
        lastAckError = nil
        selectedID = id

        guard let credential = credentials.first(where: { $0.id == id }) else {
            state = "error"
            message = "Unknown machine. Pair this computer from Remote Connections."
            return
        }
        retainedSelectedMachine = credential.machine
        startResumeConnection(with: credential)
    }

    /// Reconnects and resyncs the currently selected remote machine. Never replays stale commands.
    func reconnect() {
        guard let selectedID else { return }
        shouldAutoResyncOnForeground = false

        if state == "revoked", !credentials.contains(where: { $0.id == selectedID }) {
            let name = selectedMachine?.name ?? "Desktop"
            message = "\(name) removed this phone. Pair again from Remote Connections."
            return
        }

        tearDownActiveTransport()
        lastAckError = nil

        guard let credential = credentials.first(where: { $0.id == selectedID }) else {
            state = "error"
            message = "Saved pairing credential is missing. Pair again from Remote Connections."
            return
        }
        retainedSelectedMachine = credential.machine
        startResumeConnection(with: credential)
    }

    /// Sends `{type:"control"}` over an authenticated view-only session to request active editing ownership.
    func requestControl() {
        guard activeSocket != nil,
              selectedID != nil,
              (state == "watching" || (state == "syncing" && hasReceivedRole && !isControllingRole)) else {
            return
        }
        isControlRequestPending = true
        let name = selectedMachine?.name ?? activePurpose?.targetName ?? "desktop"
        message = "Requesting control from \(name)…"
        sendWireObject(["type": "control"])
    }

    /// Deletes a paired machine's credentials from Keychain and removes it from `machines`.
    func forget(_ id: String) {
        credentials.removeAll { $0.id == id }
        credentialStore.save(credentials)
        machines = credentials.map(\.machine)

        if selectedID == id {
            shouldAutoResyncOnForeground = false
            tearDownActiveTransport()
            selectedID = nil
            retainedSelectedMachine = nil
            snapshot = nil
            lastAckError = nil
            state = "local"
            message = ""
        }
    }

    /// Sends `{type:"command", id: UUID, command}` strictly when `canEdit == true` (active pinned socket + controlling role + fresh snapshot).
    /// Never queues or replays commands across disconnects or socket generations.
    func send(_ command: [String: Any]) {
        guard canEdit,
              state == "connected",
              selectedID != nil,
              hasReceivedRole,
              isControllingRole,
              hasFreshSnapshotSinceRole,
              activeSocket != nil else {
            return
        }
        guard JSONSerialization.isValidJSONObject(command) else {
            remoteSessionLog.error("Dropped remote command because payload is not valid JSON.")
            return
        }

        let moveKey = Self.intermediateGestureCoalesceKey(for: command)
        if moveKey == nil {
            deferredMove = nil
            outstandingMoves.removeAll()
        } else if outstandingMoves.count >= 8 {
            deferredMove = command
            return
        }
        // The envelope identifies one delivery. Only the nested gesture ID
        // spans multiple moves, so a release cannot hit a cached move ack.
        let deliveryID = UUID().uuidString.lowercased()
        let envelope: [String: Any] = [
            "type": "command",
            "id": deliveryID,
            "command": command,
        ]
        trackInFlightCommand(deliveryID)
        if moveKey != nil { outstandingMoves.append(deliveryID) }
        sendWireObject(envelope, coalesceGestureKey: moveKey)
    }

    // MARK: - App Lifecycle (Background / Lock Disconnect & Foreground Resync)

    func handleAppDidEnterBackground() {
        if selectedID == nil {
            if state == "confirm" || state == "connecting" || state == "pending" {
                tearDownActiveTransport()
                state = "local"
                message = ""
            }
            return
        }

        let wasLiveOrConnecting = (activeSocket != nil || probeTask != nil || ["connecting", "syncing", "connected", "watching"].contains(state))
        if wasLiveOrConnecting {
            shouldAutoResyncOnForeground = true
            let name = selectedMachine?.name ?? activePurpose?.targetName ?? "desktop"
            tearDownActiveTransport()
            state = "offline"
            message = "Paused while iPhone was locked. Sync required before editing \(name)."
        }
    }

    func handleAppWillEnterForeground() {
        guard shouldAutoResyncOnForeground, selectedID != nil else { return }
        shouldAutoResyncOnForeground = false
        reconnect()
    }

    private func registerLifecycleObservers() {
        #if canImport(UIKit)
        let center = NotificationCenter.default
        let bg = center.addObserver(
            forName: UIApplication.didEnterBackgroundNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.handleAppDidEnterBackground()
            }
        }
        lifecycleObservers.append(bg)

        let fg = center.addObserver(
            forName: UIApplication.willEnterForegroundNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.handleAppWillEnterForeground()
            }
        }
        lifecycleObservers.append(fg)
        #endif
    }

    // MARK: - Connection & Protocol Engine

    private func startResumeConnection(with credential: StoredRemoteCredential) {
        // Hard security invariant: never transmit a saved token without a valid 64-hex pin and valid address.
        guard let validCredential = credential.validated,
              RemoteAddress.parse(validCredential.address) != nil,
              RemoteFingerprint.normalize(validCredential.fingerprint) != nil else {
            state = "error"
            message = "Invalid pinned certificate for \(credential.name). Pair again from Remote Connections."
            return
        }

        let generation = connectionGeneration
        let purpose = ConnectionPurpose.resume(credential: validCredential)
        activePurpose = purpose
        state = "connecting"
        message = "Connecting to \(validCredential.name)…"

        openPinnedSocket(purpose: purpose, generation: generation)
    }

    private func openPinnedSocket(purpose: ConnectionPurpose, generation: UInt64) {
        guard let address = purpose.address else {
            state = "error"
            message = "Invalid desktop address."
            return
        }

        let expectedPin = purpose.expectedFingerprint
        guard let normalizedPin = RemoteFingerprint.normalize(expectedPin) else {
            state = "error"
            message = "Invalid certificate fingerprint."
            return
        }

        let timeout = connectTimeout
        connectTimeoutTask = Task { @MainActor [weak self] in
            do {
                try await Task.sleep(nanoseconds: Self.nanoseconds(for: timeout))
            } catch {
                return
            }
            guard let self, self.connectionGeneration == generation else { return }
            self.handleSocketClosed(error: .timedOut, generation: generation)
        }

        activeSocket = transport.connectPinned(
            address: address,
            expectedFingerprint: normalizedPin,
            timeout: timeout
        ) { [weak self] event in
            guard let self, self.connectionGeneration == generation else { return }
            switch event {
            case .opened(let verifiedFingerprint):
                self.handleSocketOpened(verifiedFingerprint: verifiedFingerprint, generation: generation)
            case .message(let data):
                self.handleIncomingData(data, generation: generation)
            case .closed(let error):
                self.handleSocketClosed(error: error, generation: generation)
            }
        }
    }

    private func handleSocketOpened(verifiedFingerprint: String, generation: UInt64) {
        guard connectionGeneration == generation, let purpose = activePurpose else { return }
        connectTimeoutTask?.cancel()
        connectTimeoutTask = nil

        // Enforce pin match at the session layer before ANY pairing code or saved resume token is sent.
        guard let expected = RemoteFingerprint.normalize(purpose.expectedFingerprint),
              RemoteFingerprint.constantTimeEquals(verifiedFingerprint, expected) else {
            let mismatch = RemoteTransportError.pinMismatch(expected: purpose.expectedFingerprint, actual: verifiedFingerprint)
            handleSocketClosed(error: mismatch, generation: generation)
            return
        }

        switch purpose {
        case .pair(let address, let fingerprint, let code, let targetName):
            // Wipe the one-use code from activePurpose immediately after formatting the handshake frame.
            activePurpose = .pair(address: address, fingerprint: fingerprint, code: "", targetName: targetName)
            sendWireObject([
                "type": "pair",
                "code": code,
                "name": deviceNameProvider(),
            ])

        case .resume(let credential):
            guard let address = RemoteAddress.parse(credential.address) else {
                handleSocketClosed(error: .protocolError("Invalid saved address."), generation: generation)
                return
            }
            activePurpose = .authenticated(
                machineID: credential.id,
                address: address,
                fingerprint: verifiedFingerprint,
                targetName: credential.name
            )
            hasReceivedRole = false
            isControllingRole = false
            hasFreshSnapshotSinceRole = false
            hasReceivedAnySnapshotOnSocket = false
            disarmEditing()

            state = "syncing"
            message = "Syncing with \(credential.name)…"

            sendWireObject([
                "type": "resume",
                "id": credential.id,
                "token": credential.token,
            ])
            startHeartbeat(generation: generation)

        case .authenticated:
            break
        }
    }

    private func handleIncomingData(_ data: Data, generation: UInt64) {
        guard connectionGeneration == generation, activePurpose != nil else { return }
        if let parsedFrame = RemotePreviewFrame.parsePacket(data) {
            guard activePurpose?.isPairing == false else { return }
            enqueuePreviewDecode(parsedFrame, generation: generation)
            return
        }
        guard let rawObject = try? JSONSerialization.jsonObject(with: data, options: []),
              let json = rawObject as? [String: Any],
              let type = json["type"] as? String else {
            return
        }

        switch type {
        case "pending":
            guard activePurpose?.isPairing == true else { return }
            disarmEditing()
            state = "pending"
            let name = activePurpose?.targetName ?? "desktop"
            message = "Confirm this request on \(name) to finish pairing."

        case "paired":
            guard activePurpose?.isPairing == true else { return }
            handlePairedMessage(json, generation: generation)

        case "role":
            guard activePurpose?.isPairing == false else { return }
            guard let controlling = Self.extractStrictBool(json["controlling"]) else { return }
            handleRoleMessage(controlling: controlling)

        case "snapshot":
            guard activePurpose?.isPairing == false else { return }
            guard let snap = json["snapshot"] as? [String: Any] else { return }
            handleSnapshotMessage(snap)

        case "pong":
            handlePongMessage(json["time"])

        case "ack":
            handleAckMessage(json)

        case "error":
            let code = (json["error"] as? String) ?? "unknown"
            handleServerErrorMessage(code, generation: generation)

        default:
            break
        }
    }

    private func handlePairedMessage(_ json: [String: Any], generation: UInt64) {
        guard let purpose = activePurpose,
              let address = purpose.address,
              let normalizedPin = RemoteFingerprint.normalize(purpose.expectedFingerprint),
              let rawID = json["id"] as? String,
              let rawToken = json["token"] as? String else {
            return
        }

        let id = rawID.trimmingCharacters(in: .whitespacesAndNewlines)
        let token = rawToken.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !id.isEmpty, !token.isEmpty else { return }

        let serverName = (json["name"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let resolvedName = serverName.isEmpty ? purpose.targetName : serverName

        let newCredential = StoredRemoteCredential(
            id: id,
            name: resolvedName,
            address: address.normalized,
            fingerprint: normalizedPin,
            token: token
        )
        upsertCredential(newCredential)

        activePurpose = .authenticated(
            machineID: id,
            address: address,
            fingerprint: normalizedPin,
            targetName: resolvedName
        )
        selectedID = id
        retainedSelectedMachine = newCredential.machine

        hasReceivedRole = false
        isControllingRole = false
        hasFreshSnapshotSinceRole = false
        hasReceivedAnySnapshotOnSocket = false
        disarmEditing()
        snapshot = nil
        clearPreviewFrame()

        state = "syncing"
        message = "Syncing with \(resolvedName)…"
        startHeartbeat(generation: generation)
    }

    private func handleRoleMessage(controlling: Bool) {
        hasReceivedRole = true
        isControlRequestPending = false

        if controlling {
            isControllingRole = true
            // Contract: {type:"role", controlling:true} on connect and transfer is followed by a fresh
            // {type:"snapshot", snapshot} before control is armed.
            hasFreshSnapshotSinceRole = false
            disarmEditing()
            state = "syncing"
            let name = selectedMachine?.name ?? activePurpose?.targetName ?? "desktop"
            message = "Syncing project from \(name)…"
        } else {
            isControllingRole = false
            hasFreshSnapshotSinceRole = false
            disarmEditing()
            if hasReceivedAnySnapshotOnSocket {
                state = "watching"
                message = "View only. Another device or the desktop has control."
            } else {
                state = "syncing"
                let name = selectedMachine?.name ?? activePurpose?.targetName ?? "desktop"
                message = "Syncing view-only session with \(name)…"
            }
        }
    }

    private func handleSnapshotMessage(_ snap: [String: Any]) {
        if snap["revision"] as? Int != snapshot?["revision"] as? Int {
            deferredMove = nil
            outstandingMoves.removeAll()
        }
        snapshot = snap
        hasReceivedAnySnapshotOnSocket = true

        guard hasReceivedRole else {
            // Remain in "syncing" with canEdit == false until role is established.
            return
        }

        if isControllingRole {
            hasFreshSnapshotSinceRole = true
            canEdit = true
            state = "connected"
            message = ""
        } else {
            canEdit = false
            state = "watching"
            if !isControlRequestPending && (message.isEmpty || message.hasPrefix("Syncing")) {
                message = "View only. Request control to edit."
            }
        }
    }

    private func handlePongMessage(_ rawTime: Any?) {
        guard let tokenMs = Self.extractInt64(rawTime) else { return }
        let nowNs = uptimeNanoseconds()
        oldestUnansweredPingNs = nil

        if let sentNs = inFlightPings.removeValue(forKey: tokenMs) {
            pingOrder.removeAll { $0 == tokenMs }
            let elapsedNs = nowNs >= sentNs ? (nowNs - sentNs) : 0
            let rttMs = Int((elapsedNs + 500_000) / 1_000_000)
            ping = max(0, rttMs)
        } else {
            let wallNowMs = Int64(Date().timeIntervalSince1970 * 1000)
            if wallNowMs >= tokenMs, (wallNowMs - tokenMs) < 60_000 {
                ping = Int(wallNowMs - tokenMs)
            }
        }
    }

    private func handleAckMessage(_ json: [String: Any]) {
        guard let id = json["id"] as? String else { return }
        guard inFlightCommandIDs.remove(id) != nil else { return }
        inFlightCommandOrder.removeAll { $0 == id }
        let ok = Self.extractStrictBool(json["ok"]) ?? false
        if let index = outstandingMoves.firstIndex(of: id) {
            // The ordered socket can supersede older unsent moves without an ack.
            outstandingMoves.removeFirst(index + 1)
            let next = deferredMove
            deferredMove = nil
            if ok, let next { send(next) }
        }
        if ok {
            lastAckError = nil
            return
        }

        let errCode = (json["error"] as? String) ?? "command_failed"
        lastAckError = errCode
        let targetName = activePurpose?.isPairing == true
            ? (activePurpose?.targetName ?? "Desktop")
            : (selectedMachine?.name ?? activePurpose?.targetName ?? "Desktop")

        if errCode == "revoked" {
            handleRevocation(machineID: activePurpose?.machineID ?? selectedID, machineName: targetName)
        } else if errCode == "denied" || errCode == "unauthorized" || errCode == "not_controlling" {
            isControllingRole = false
            hasFreshSnapshotSinceRole = false
            disarmEditing()
            state = hasReceivedAnySnapshotOnSocket ? "watching" : "syncing"
            message = "View only. Request control on \(targetName) to edit."
        } else {
            message = Self.describeServerError(errCode, machineName: targetName)
        }
    }

    private func handleServerErrorMessage(_ errorCode: String, generation: UInt64) {
        guard connectionGeneration == generation else { return }
        let targetName = activePurpose?.targetName ?? selectedMachine?.name ?? "Desktop"

        if errorCode == "revoked", let id = activePurpose?.machineID {
            handleRevocation(machineID: id, machineName: targetName)
            return
        }

        // Control-transfer errors ("denied", "busy", "expired") on an active watching session keep view-only alive.
        if (errorCode == "denied" || errorCode == "busy" || errorCode == "expired"),
           (state == "watching" || (isControlRequestPending && !isControllingRole && selectedID != nil)) {
            isControlRequestPending = false
            canEdit = false
            state = "watching"
            switch errorCode {
            case "denied":
                message = "Control transfer declined on \(targetName). View only."
            case "busy":
                message = "\(targetName) already has a pending request. View only."
            default:
                message = "Control request timed out on \(targetName). View only."
            }
            return
        }

        tearDownActiveTransport()
        state = "error"
        message = Self.describeServerError(errorCode, machineName: targetName)
    }

    private func handleRevocation(machineID: String?, machineName: String) {
        if let machineID {
            if let existing = credentials.first(where: { $0.id == machineID }) {
                retainedSelectedMachine = existing.machine
            }
            credentials.removeAll { $0.id == machineID }
            credentialStore.save(credentials)
            machines = credentials.map(\.machine)
        }
        tearDownActiveTransport()
        // Never clear selectedID on revocation: freeze remote workspace instead of silently editing locally.
        state = "revoked"
        message = "\(machineName) removed this phone. Pair again from Remote Connections."
    }

    private func handleSocketClosed(error: RemoteTransportError?, generation: UInt64) {
        guard connectionGeneration == generation else { return }
        let purpose = activePurpose
        let isPairing = purpose?.isPairing ?? (selectedID == nil)
        // While pairing, the machine being paired names the error, not the one still selected.
        let targetName = isPairing
            ? (purpose?.targetName ?? "Desktop")
            : (selectedMachine?.name ?? purpose?.targetName ?? "Desktop")

        tearDownActiveTransport()

        if let error {
            switch error {
            case .pinMismatch, .invalidCertificate:
                state = "error"
                message = RemoteNetworkErrorClassifier.userMessage(for: error, machineName: targetName, isPairing: isPairing)
                return
            default:
                break
            }
        }

        if selectedID == nil || isPairing {
            state = "error"
            if let error {
                message = RemoteNetworkErrorClassifier.userMessage(for: error, machineName: targetName, isPairing: true)
            } else {
                message = "Connection to \(targetName) closed before pairing finished."
            }
        } else {
            // Never auto-fallback to local after connection loss.
            state = "offline"
            if let error {
                message = RemoteNetworkErrorClassifier.userMessage(for: error, machineName: targetName, isPairing: false)
            } else {
                message = "Disconnected from \(targetName). Reconnect to sync before editing."
            }
        }
    }

    // MARK: - Heartbeat & RTT

    private func startHeartbeat(generation: UInt64) {
        heartbeatTask?.cancel()
        inFlightPings.removeAll()
        pingOrder.removeAll()
        oldestUnansweredPingNs = nil

        sendPing()

        let interval = heartbeatInterval
        let timeout = heartbeatTimeout
        let timeoutNs = Self.nanoseconds(for: timeout)

        heartbeatTask = Task { @MainActor [weak self] in
            while !Task.isCancelled {
                do {
                    try await Task.sleep(nanoseconds: Self.nanoseconds(for: interval))
                } catch {
                    return
                }
                guard let self, self.connectionGeneration == generation else { return }
                if let oldest = self.oldestUnansweredPingNs {
                    let now = self.uptimeNanoseconds()
                    if now >= oldest, (now - oldest) >= timeoutNs {
                        self.handleSocketClosed(error: .timedOut, generation: generation)
                        return
                    }
                }
                self.sendPing()
            }
        }
    }

    private func sendPing() {
        guard activeSocket != nil else { return }
        let nowNs = uptimeNanoseconds()
        let wallMs = Int64(Date().timeIntervalSince1970 * 1000)
        let tokenMs = max(wallMs, lastPingSequenceMs + 1)
        lastPingSequenceMs = tokenMs

        if oldestUnansweredPingNs == nil {
            oldestUnansweredPingNs = nowNs
        }
        inFlightPings[tokenMs] = nowNs
        pingOrder.append(tokenMs)
        while pingOrder.count > 16 {
            let evicted = pingOrder.removeFirst()
            inFlightPings.removeValue(forKey: evicted)
        }

        sendWireObject([
            "type": "ping",
            "time": tokenMs,
        ])
    }

    // MARK: - Helpers

    private func trackInFlightCommand(_ id: String) {
        inFlightCommandIDs.insert(id)
        inFlightCommandOrder.append(id)
        while inFlightCommandOrder.count > Self.maxTrackedInFlightCommands {
            let evicted = inFlightCommandOrder.removeFirst()
            inFlightCommandIDs.remove(evicted)
        }
    }

    /// Returns the gesture UUID strictly for intermediate drag updates (`seq > 0` and `final != true`).
    /// Gesture starts (`seq == 0`), releases (`final == true`), and discrete commands return nil so they are never coalesced.
    static func intermediateGestureCoalesceKey(for command: [String: Any]) -> String? {
        let gesture = ((command["gesture"] as? String)
            ?? (command["gestureId"] as? String)
            ?? (command["gestureID"] as? String))?
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard let gesture, !gesture.isEmpty else { return nil }
        guard let seq = extractInt64(command["seq"]), seq > 0 else { return nil }
        if let rawFinal = command["final"] {
            guard let strictFinal = extractStrictBool(rawFinal), strictFinal == false else {
                return nil
            }
        }
        return gesture
    }

    private func sendWireObject(_ object: [String: Any], coalesceGestureKey: String? = nil) {
        guard let socket = activeSocket,
              JSONSerialization.isValidJSONObject(object),
              let data = try? JSONSerialization.data(withJSONObject: object, options: []) else {
            return
        }
        socket.sendJSONData(data, coalesceGestureKey: coalesceGestureKey)
    }

    private func disarmEditing() {
        if canEdit || !inFlightCommandIDs.isEmpty {
            gestureCancelGeneration &+= 1
        }
        canEdit = false
        inFlightCommandIDs.removeAll()
        inFlightCommandOrder.removeAll()
        outstandingMoves.removeAll()
        deferredMove = nil
    }

    private func tearDownActiveTransport() {
        connectionGeneration &+= 1
        probeTask?.cancel()
        probeTask = nil
        connectTimeoutTask?.cancel()
        connectTimeoutTask = nil
        heartbeatTask?.cancel()
        heartbeatTask = nil

        let socket = activeSocket
        activeSocket = nil
        activePurpose = nil
        socket?.close()

        pendingManualPair = nil
        confirmation = nil
        isControlRequestPending = false
        hasReceivedRole = false
        isControllingRole = false
        hasFreshSnapshotSinceRole = false
        hasReceivedAnySnapshotOnSocket = false
        inFlightPings.removeAll()
        pingOrder.removeAll()
        oldestUnansweredPingNs = nil
        ping = nil
        clearPreviewFrame()
        disarmEditing()
    }

    private func clearPreviewFrame() {
        previewDecodeGeneration &+= 1
        pendingPreviewPacket = nil
        activePreviewDecodeToken = nil
        previewFrame = nil
    }

    private func enqueuePreviewDecode(
        _ packet: (width: Int, height: Int, payload: Data),
        generation: UInt64
    ) {
        guard connectionGeneration == generation else { return }
        pendingPreviewPacket = packet
        guard activePreviewDecodeToken == nil else { return }
        nextPreviewDecodeToken &+= 1
        let token = nextPreviewDecodeToken
        activePreviewDecodeToken = token
        let decodeGen = previewDecodeGeneration
        drainPreviewDecode(connectionGeneration: generation, decodeGeneration: decodeGen, token: token)
    }

    private func drainPreviewDecode(
        connectionGeneration: UInt64,
        decodeGeneration: UInt64,
        token: UInt64
    ) {
        guard self.connectionGeneration == connectionGeneration,
              self.previewDecodeGeneration == decodeGeneration,
              self.activePreviewDecodeToken == token else {
            return
        }
        guard let next = pendingPreviewPacket else {
            self.activePreviewDecodeToken = nil
            return
        }
        pendingPreviewPacket = nil
        let payload = next.payload
        let width = next.width
        let height = next.height
        let decoder = self.previewImageDecoder
        Task.detached(priority: .userInitiated) {
            let decoded = decoder(payload)
            await MainActor.run { [weak self] in
                guard let self else { return }
                guard self.connectionGeneration == connectionGeneration,
                      self.previewDecodeGeneration == decodeGeneration,
                      self.activePreviewDecodeToken == token else {
                    return
                }
                #if canImport(UIKit)
                if let image = decoded {
                    self.previewFrameSequence &+= 1
                    self.previewFrame = RemotePreviewFrame(
                        sequence: self.previewFrameSequence,
                        width: width,
                        height: height,
                        image: image,
                        byteCount: payload.count
                    )
                }
                #else
                if decoded {
                    self.previewFrameSequence &+= 1
                    self.previewFrame = RemotePreviewFrame(
                        sequence: self.previewFrameSequence,
                        width: width,
                        height: height,
                        byteCount: payload.count
                    )
                }
                #endif
                if self.pendingPreviewPacket != nil {
                    self.drainPreviewDecode(
                        connectionGeneration: connectionGeneration,
                        decodeGeneration: decodeGeneration,
                        token: token
                    )
                } else {
                    self.activePreviewDecodeToken = nil
                }
            }
        }
    }

    private func upsertCredential(_ credential: StoredRemoteCredential) {
        guard let valid = credential.validated else { return }
        if let index = credentials.firstIndex(where: { $0.id == valid.id }) {
            credentials[index] = valid
        } else {
            credentials.append(valid)
        }
        credentialStore.save(credentials)
        machines = credentials.map(\.machine)
    }

    private static func extractStrictBool(_ value: Any?) -> Bool? {
        guard let number = value as? NSNumber else {
            return value as? Bool
        }
        guard CFGetTypeID(number) == CFBooleanGetTypeID() else {
            return nil
        }
        return number.boolValue
    }

    private static func extractInt64(_ value: Any?) -> Int64? {
        if let i64 = value as? Int64 { return i64 }
        if let i = value as? Int { return Int64(i) }
        if let num = value as? NSNumber {
            if CFGetTypeID(num) == CFBooleanGetTypeID() { return nil }
            let d = num.doubleValue
            guard d.isFinite else { return nil }
            return Int64(d)
        }
        return nil
    }

    private static func nanoseconds(for seconds: TimeInterval) -> UInt64 {
        let clamped = max(0.001, seconds)
        return UInt64(clamped * 1_000_000_000)
    }

    private static func describeServerError(_ code: String, machineName: String) -> String {
        switch code {
        case "revoked":
            return "\(machineName) removed this phone. Pair again from Remote Connections."
        case "denied":
            return "Pairing declined on \(machineName)."
        case "expired":
            return "Code expired. Generate a new code in Project → Phones on \(machineName)."
        case "used":
            return "Code already used. Generate a new code in Project → Phones on \(machineName)."
        case "invalid":
            return "Code did not match \(machineName). Check the six-digit code and try again."
        case "busy":
            return "\(machineName) is busy with another pairing request. Try again."
        default:
            return code.contains(" ") ? code : "Remote error from \(machineName): \(code)"
        }
    }
}
