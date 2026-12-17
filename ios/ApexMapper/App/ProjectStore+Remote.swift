import Foundation
import Combine
import CoreGraphics
import ApexCore

/// Remote media source entry published by the paired desktop host.
struct RemoteMediaSource: Identifiable, Equatable, Hashable, Sendable {
    let id: String
    let name: String
    let title: String
    let kind: VisualInputKind

    var ext: String? {
        let pieces = name.split(separator: ".")
        guard pieces.count > 1 else { return nil }
        return String(pieces.last!)
    }
}

/// Tracks an active continuous remote gesture (e.g. corner drag, trackpad, XY pad, opacity/FX slider,
/// clip trim, or curve keyframe drag) so desktop commits one undo step with latest-wins coalescing.
internal struct RemoteGestureState {
    enum Kind: Equatable {
        case warp(String)
        case document
    }

    let id: String
    var kind: Kind?
    var seq: Int
    let implicit: Bool
    var timeline: Bool
    var sentAny: Bool
    var lastPayload: [String: Any]?
}

@MainActor
extension ProjectStore {
    /// Creates a remote-backed `ProjectStore` bound to `session`.
    /// Never writes to local iPhone recovery storage, `UserDefaults`, `OutputMeter`, or local media pools.
    static func makeRemote(session: RemoteSession = .shared) -> ProjectStore {
        ProjectStore(restoreRecovery: false, remoteSession: session)
    }

    var isRemote: Bool {
        remoteSession != nil
    }

    var canEditRemote: Bool {
        guard let session = remoteSession else { return false }
        return session.isRemote && session.canEdit && remoteRevision > 0
    }

    var remoteTargetName: String {
        remoteSession?.selectedMachine?.name ?? "Desktop"
    }

    // MARK: - Binding & Snapshot Synchronization

    internal func bindRemoteSession(_ session: RemoteSession) {
        session.$snapshot
            .sink { [weak self] snap in
                self?.applyRemoteSnapshot(snap)
            }
            .store(in: &remoteCancellables)

        session.$gestureCancelGeneration
            .dropFirst()
            .sink { [weak self] _ in
                self?.cancelLocalRemoteGesture()
            }
            .store(in: &remoteCancellables)

        session.$lastAckError
            .dropFirst()
            .sink { [weak self] err in
                guard let self, err != nil else { return }
                self.remotePendingFinalRevision = nil
            }
            .store(in: &remoteCancellables)

        session.$selectedID
            .dropFirst()
            .sink { [weak self] id in
                guard let self else { return }
                self.cancelLocalRemoteGesture()
                if id == nil {
                    self.resetRemoteState()
                }
            }
            .store(in: &remoteCancellables)

        if let initial = session.snapshot {
            applyRemoteSnapshot(initial)
        }
    }

    private func resetRemoteState() {
        isApplyingRemoteSnapshot = true
        defer { isApplyingRemoteSnapshot = false }
        remoteRevision = 0
        remotePendingFinalRevision = nil
        remoteCanUndo = false
        remoteCanRedo = false
        remoteCanUndoTimeline = false
        remoteCanRedoTimeline = false
        remoteAspectRatio = nil
        remoteMediaSources = []
        isExternalDisplayConnected = false
        externalDisplayResolution = nil
        showsTestPattern = false
        setIsPlaying(false)
        setIsLooping(false)
        setIsTimelinePreviewActive(false)
        setPlayheadTicks(0)
        setEditingReturnTicks(nil)
        lastAppliedRemoteSnapshot = nil
        activeSnapTarget = nil
    }

    internal func applyRemoteSnapshot(_ snap: [String: Any]?) {
        guard let snap else {
            cancelLocalRemoteGesture()
            remoteRevision = 0
            return
        }

        let incomingRevision = Self.extractInt(snap["revision"]) ?? 0
        guard incomingRevision > 0 else { return }
        lastAppliedRemoteSnapshot = snap

        let sameRevisionGestureActive = (remoteGesture?.sentAny == true && incomingRevision == remoteRevision)
        let awaitingFinalRevisionBump = (remotePendingFinalRevision != nil && incomingRevision == remotePendingFinalRevision)
        let suppressSameRevisionDoc = sameRevisionGestureActive || awaitingFinalRevisionBump
        if !suppressSameRevisionDoc && incomingRevision != remoteRevision {
            // Desktop superseded our revision (or finished our previous gesture).
            cancelLocalRemoteGesture()
        } else if remotePendingFinalRevision != nil && incomingRevision != remotePendingFinalRevision {
            remotePendingFinalRevision = nil
        }

        isApplyingRemoteSnapshot = true
        defer { isApplyingRemoteSnapshot = false }

        remoteRevision = incomingRevision
        remoteCanUndo = Self.extractBool(snap["undo"]) ?? false
        remoteCanRedo = Self.extractBool(snap["redo"]) ?? false
        remoteCanUndoTimeline = Self.extractBool(snap["undoTimeline"]) ?? false
        remoteCanRedoTimeline = Self.extractBool(snap["redoTimeline"]) ?? false
        isExternalDisplayConnected = Self.extractBool(snap["connected"]) ?? false

        if let output = snap["output"] as? [String: Any],
           let w = Self.extractDouble(output["x"]),
           let h = Self.extractDouble(output["y"]),
           w > 0, h > 0 {
            externalDisplayResolution = CGSize(width: w, height: h)
        } else {
            externalDisplayResolution = nil
        }

        if let aspect = Self.extractDouble(snap["aspect"]), aspect.isFinite, aspect > 0 {
            remoteAspectRatio = aspect
        }
        if let grid = Self.extractBool(snap["grid"]) {
            showsTestPattern = grid
        }
        if let showBorder = Self.extractBool(snap["showBorder"]) {
            preferences.showBorder = showBorder
        }
        if let playing = Self.extractBool(snap["playing"]) {
            setIsPlaying(playing)
        }
        if let loop = Self.extractBool(snap["loop"]) {
            setIsLooping(loop)
        }
        if let timelinePreview = Self.extractBool(snap["timelinePreview"]) {
            setIsTimelinePreviewActive(timelinePreview)
            remoteLastTimelinePreviewActive = timelinePreview
        }
        if let ticks = Self.extractInt64(snap["ticks"]) {
            setPlayheadTicks(ticks)
        }
        if let rawReturn = snap["editingReturnTicks"] {
            if rawReturn is NSNull {
                setEditingReturnTicks(nil)
            } else if let rt = Self.extractInt64(rawReturn) {
                setEditingReturnTicks(rt)
            }
        } else {
            setEditingReturnTicks(nil)
        }

        if let rawSources = snap["sources"] as? [[String: Any]] {
            remoteMediaSources = rawSources.compactMap { entry in
                guard let name = entry["name"] as? String,
                      let kindRaw = entry["kind"] as? String,
                      kindRaw == "video" || kindRaw == "image" else {
                    return nil
                }
                let title = (entry["title"] as? String) ?? name
                let kind: VisualInputKind = kindRaw == "image" ? .image : .video
                return RemoteMediaSource(
                    id: "\(kindRaw):\(name)",
                    name: name,
                    title: title,
                    kind: kind
                )
            }
        }

        // Preserve optimistic local drag geometry while the same revision is in flight (including
        // after sending `final: true` until desktop publishes the bumped post-gesture revision) so
        // 50ms desktop snapshot echoes never snap the user's finger or released geometry back.
        if !suppressSameRevisionDoc,
           let rawDoc = snap["document"],
           JSONSerialization.isValidJSONObject(rawDoc),
           let data = try? JSONSerialization.data(withJSONObject: rawDoc, options: []),
           let decoded = try? JSONDecoder().decode(MappingDocument.self, from: data) {
            let normalized = Self.normalizedDocument(decoded)
            let prevWarpID = selectedWarpID
            let resolvedWarpID = (snap["surface"] as? String)
                .flatMap { id in normalized.warpView(id: id) != nil ? id : nil }
                ?? normalized.mapping.warpViews.first(where: \.isSelected)?.warpID
                ?? normalized.mapping.warpViews.first?.warpID

            document = normalized
            selectedWarpID = resolvedWarpID
            if resolvedWarpID != prevWarpID {
                selectedCornerIndex = nil
            } else if let corner = selectedCornerIndex,
                      let warpID = resolvedWarpID,
                      let warp = normalized.warpView(id: warpID),
                      !warp.points.indices.contains(corner) {
                selectedCornerIndex = nil
            }
        }

        let nextPresentation = ShowTimelineEngine.presentationDocument(
            from: document,
            at: playheadTicks,
            useTimeline: isTimelinePreviewActive
        )
        setPresentationDocument(nextPresentation)
    }

    internal func restoreFromLastRemoteSnapshot() {
        guard let snap = lastAppliedRemoteSnapshot else { return }
        cancelLocalRemoteGesture()
        applyRemoteSnapshot(snap)
    }

    // MARK: - Outbound Remote Commands & Gesture Lifecycle

    internal func sendRemoteCommand(_ fields: [String: Any]) {
        guard let session = remoteSession,
              !isApplyingRemoteSnapshot,
              canEditRemote else {
            return
        }
        var payload = fields
        payload["revision"] = remoteRevision
        session.send(payload)
    }

    internal func startRemoteGesture(implicit: Bool, timeline: Bool) {
        guard isRemote, !isApplyingRemoteSnapshot else { return }
        if remoteGesture == nil {
            remoteGesture = RemoteGestureState(
                id: UUID().uuidString.lowercased(),
                kind: nil,
                seq: 0,
                implicit: implicit,
                timeline: timeline,
                sentAny: false,
                lastPayload: nil
            )
        } else if timeline {
            remoteGesture?.timeline = true
        }
    }

    internal func finishRemoteGesture() {
        guard let gesture = remoteGesture else { return }
        remoteGesture = nil
        remotePendingUndoIsTimeline = false
        guard gesture.sentAny, var finalPayload = gesture.lastPayload else { return }
        let revisionForFinal = remoteRevision
        finalPayload["gesture"] = gesture.id
        finalPayload["seq"] = gesture.seq
        finalPayload["final"] = true
        if canEditRemote {
            remotePendingFinalRevision = revisionForFinal
        }
        sendRemoteCommand(finalPayload)
    }

    internal func cancelLocalRemoteGesture() {
        remoteGesture = nil
        remotePendingFinalRevision = nil
        remotePendingUndoIsTimeline = false
        resetUndoGroupDepthForRemote()
    }

    internal func sendRemoteMutation(
        syncShowFromActiveBank: Bool,
        scheduleImmediateRecovery: Bool,
        warpID: String?
    ) {
        guard isRemote, !isApplyingRemoteSnapshot, canEditRemote else { return }

        let isContinuous = (remoteGesture != nil) || !scheduleImmediateRecovery
        if isContinuous && remoteGesture == nil {
            startRemoteGesture(implicit: true, timeline: remotePendingUndoIsTimeline)
        }

        // Choose lightweight `warp` packet for single-surface drags when the gesture hasn't
        // already bound to a full `document` packet; otherwise send the full sanitized document.
        let useWarpPacket: Bool
        if let warpID, document.warpView(id: warpID) != nil {
            if let existingKind = remoteGesture?.kind {
                useWarpPacket = (existingKind == .warp(warpID))
            } else {
                useWarpPacket = true
            }
        } else {
            useWarpPacket = false
        }

        let basePayload: [String: Any]
        if useWarpPacket,
           let warpID,
           let warp = document.warpView(id: warpID),
           let warpJSON = Self.encodeJSONObject(warp) {
            var dict: [String: Any] = [
                "type": "warp",
                "surface": warpID,
                "warp": warpJSON,
            ]
            if let corner = selectedCornerIndex, (0..<4).contains(corner) {
                dict["corner"] = corner
            }
            basePayload = dict
        } else {
            let synced = Self.synchronizedSnapshot(document)
            guard let docJSON = Self.encodeJSONObject(synced) else { return }
            let isTimeline = remoteGesture?.timeline == true || remotePendingUndoIsTimeline
            let scope: String = isTimelinePreviewActive
                ? "show"
                : (editorMode == .mapping ? "map" : "play")
            var dict: [String: Any] = [
                "type": "document",
                "doc": docJSON,
                "timeline": isTimeline,
                "scope": scope,
            ]
            if let selectedWarpID {
                dict["selectedWarpID"] = selectedWarpID
            }
            if let corner = selectedCornerIndex, (0..<4).contains(corner) {
                dict["corner"] = corner
            }
            if remoteLastTimelinePreviewActive && !isTimelinePreviewActive {
                dict["exitTimeline"] = true
            } else if !remoteLastTimelinePreviewActive && isTimelinePreviewActive {
                dict["enterTimeline"] = true
            }
            remoteLastTimelinePreviewActive = isTimelinePreviewActive
            if let rt = editingReturnTicks {
                dict["editingReturnTicks"] = Int(rt)
            } else {
                dict["editingReturnTicks"] = NSNull()
            }
            basePayload = dict
        }

        if var gesture = remoteGesture {
            if gesture.kind == nil {
                gesture.kind = useWarpPacket && warpID != nil ? .warp(warpID!) : .document
            }
            var packet = basePayload
            packet["gesture"] = gesture.id
            packet["seq"] = gesture.seq
            packet["final"] = false
            gesture.seq += 1
            gesture.sentAny = true
            gesture.lastPayload = basePayload
            remoteGesture = gesture
            sendRemoteCommand(packet)
        } else {
            remotePendingUndoIsTimeline = false
            sendRemoteCommand(basePayload)
        }
    }

    // MARK: - JSON Helpers

    private static func encodeJSONObject<T: Encodable>(_ value: T) -> Any? {
        guard let data = try? JSONEncoder().encode(value),
              let obj = try? JSONSerialization.jsonObject(with: data, options: []) else {
            return nil
        }
        return obj
    }

    private static func extractBool(_ value: Any?) -> Bool? {
        guard let number = value as? NSNumber else { return value as? Bool }
        guard CFGetTypeID(number) == CFBooleanGetTypeID() else { return nil }
        return number.boolValue
    }

    private static func extractInt(_ value: Any?) -> Int? {
        if let i = value as? Int { return i }
        if let num = value as? NSNumber {
            guard CFGetTypeID(num) != CFBooleanGetTypeID() else { return nil }
            let d = num.doubleValue
            guard d.isFinite else { return nil }
            return Int(d)
        }
        return nil
    }

    private static func extractInt64(_ value: Any?) -> Int64? {
        if let i64 = value as? Int64 { return i64 }
        if let i = value as? Int { return Int64(i) }
        if let num = value as? NSNumber {
            guard CFGetTypeID(num) != CFBooleanGetTypeID() else { return nil }
            let d = num.doubleValue
            guard d.isFinite else { return nil }
            return Int64(d)
        }
        return nil
    }

    private static func extractDouble(_ value: Any?) -> Double? {
        if let d = value as? Double { return d.isFinite ? d : nil }
        if let num = value as? NSNumber {
            guard CFGetTypeID(num) != CFBooleanGetTypeID() else { return nil }
            let d = num.doubleValue
            return d.isFinite ? d : nil
        }
        return nil
    }
}
