import Foundation
import Security
import OSLog

private let remoteStoreLog = Logger(subsystem: "com.apexmapper.ios", category: "RemoteStore")

/// Public view model for a paired desktop machine (contains no secret resume token).
struct RemoteMachine: Identifiable, Codable, Equatable, Sendable {
    let id: String
    var name: String
    var address: String
    var fingerprint: String

    init(id: String, name: String, address: String, fingerprint: String = "") {
        self.id = id
        self.name = name
        self.address = address
        self.fingerprint = fingerprint
    }
}

/// Desktop TLS identity shown for manual host + code pairing before any pairing code is transmitted.
struct RemoteConfirmation: Equatable, Sendable {
    let name: String
    let address: String
    let fingerprint: String

    init(name: String, address: String, fingerprint: String) {
        self.name = name
        self.address = address
        self.fingerprint = fingerprint
    }
}

/// Long-lived pairing credential persisted in Keychain separately from transient 6-digit pairing codes.
struct StoredRemoteCredential: Codable, Equatable, Sendable {
    let id: String
    var name: String
    var address: String
    var fingerprint: String
    var token: String

    var machine: RemoteMachine {
        RemoteMachine(id: id, name: name, address: address, fingerprint: fingerprint)
    }

    /// Ensures we never load or persist a token without a valid pinned SHA-256 leaf DER fingerprint and host:port.
    var validated: StoredRemoteCredential? {
        let trimmedID = id.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedToken = token.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedID.isEmpty,
              !trimmedToken.isEmpty,
              let parsedAddress = RemoteAddress.parse(address),
              let normalizedPin = RemoteFingerprint.normalize(fingerprint) else {
            return nil
        }
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let resolvedName = trimmedName.isEmpty ? parsedAddress.hostDisplay : trimmedName
        return StoredRemoteCredential(
            id: trimmedID,
            name: resolvedName,
            address: parsedAddress.normalized,
            fingerprint: normalizedPin,
            token: trimmedToken
        )
    }
}

protocol RemoteCredentialPersisting: AnyObject {
    func load() -> [StoredRemoteCredential]
    func save(_ credentials: [StoredRemoteCredential])
    func removeAll()
}

/// Stores paired machine credentials (`id`, `name`, `address`, `fingerprint`, `token`) in the device-only Keychain.
/// Short-lived pairing codes are never passed to or persisted by this store.
final class KeychainRemoteCredentialStore: RemoteCredentialPersisting {
    static let defaultService = "com.apexmapper.ios.remote"
    static let defaultAccount = "paired-machines.v1"

    let service: String
    let account: String

    private let lock = NSLock()
    /// Process-local fallback used strictly when running in an unsigned simulator (`errSecMissingEntitlement`).
    private var unsignedFallback: [StoredRemoteCredential] = []

    init(
        service: String = KeychainRemoteCredentialStore.defaultService,
        account: String = KeychainRemoteCredentialStore.defaultAccount
    ) {
        self.service = service
        self.account = account
    }

    private var baseQuery: [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecAttrSynchronizable as String: kCFBooleanFalse as Any,
        ]
    }

    func load() -> [StoredRemoteCredential] {
        lock.lock()
        defer { lock.unlock() }

        var request = baseQuery
        request[kSecReturnData as String] = true
        request[kSecMatchLimit as String] = kSecMatchLimitOne

        var result: CFTypeRef?
        let status = SecItemCopyMatching(request as CFDictionary, &result)
        switch status {
        case errSecSuccess:
            guard let data = result as? Data else { return [] }
            do {
                let decoded = try JSONDecoder().decode([StoredRemoteCredential].self, from: data)
                return Self.sanitize(decoded)
            } catch {
                remoteStoreLog.error("Failed to decode paired remote credentials: \(error.localizedDescription, privacy: .public)")
                return []
            }
        case errSecItemNotFound:
            return []
        case errSecMissingEntitlement:
            return unsignedFallback
        default:
            remoteStoreLog.error("Keychain remote credential load failed with status \(status, privacy: .public)")
            return []
        }
    }

    func save(_ credentials: [StoredRemoteCredential]) {
        let sanitized = Self.sanitize(credentials)
        let data: Data
        do {
            data = try JSONEncoder().encode(sanitized)
        } catch {
            remoteStoreLog.error("Failed to encode paired remote credentials: \(error.localizedDescription, privacy: .public)")
            return
        }

        lock.lock()
        defer { lock.unlock() }

        let attributes: [String: Any] = [
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly,
        ]
        var status = SecItemUpdate(baseQuery as CFDictionary, attributes as CFDictionary)
        if status == errSecItemNotFound {
            var item = baseQuery
            item.merge(attributes) { _, new in new }
            status = SecItemAdd(item as CFDictionary, nil)
        }
        if status == errSecMissingEntitlement {
            unsignedFallback = sanitized
        } else if status != errSecSuccess {
            remoteStoreLog.error("Keychain remote credential save failed with status \(status, privacy: .public)")
        }
    }

    func removeAll() {
        lock.lock()
        defer { lock.unlock() }

        unsignedFallback = []
        let status = SecItemDelete(baseQuery as CFDictionary)
        if status != errSecSuccess, status != errSecItemNotFound, status != errSecMissingEntitlement {
            remoteStoreLog.error("Keychain remote credential delete failed with status \(status, privacy: .public)")
        }
    }

    fileprivate static func sanitize(_ credentials: [StoredRemoteCredential]) -> [StoredRemoteCredential] {
        var seen = Set<String>()
        var output: [StoredRemoteCredential] = []
        for entry in credentials {
            guard let valid = entry.validated, !seen.contains(valid.id) else { continue }
            seen.insert(valid.id)
            output.append(valid)
        }
        return output
    }
}

/// Deterministic in-memory credential store for isolated unit tests.
final class InMemoryRemoteCredentialStore: RemoteCredentialPersisting {
    private var stored: [StoredRemoteCredential] = []

    init(initial: [StoredRemoteCredential] = []) {
        self.stored = KeychainRemoteCredentialStore.sanitize(initial)
    }

    func load() -> [StoredRemoteCredential] {
        stored
    }

    func save(_ credentials: [StoredRemoteCredential]) {
        stored = KeychainRemoteCredentialStore.sanitize(credentials)
    }

    func removeAll() {
        stored = []
    }
}
