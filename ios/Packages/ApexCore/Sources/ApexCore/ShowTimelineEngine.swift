import Foundation

/// Pure, deterministic show timeline and scene engine operating on `ShowSection` and `MappingDocument`.
public enum ShowTimelineEngine {
    public static let defaultMigratedSceneID = "scene-1"

    // MARK: - Migration & Bank Synchronization

    public static func makeDefaultShow(from play: PlaySection) -> ShowSection {
        let clampedIndex = clampSlotIndex(play.activeSlotIndex, slotCount: play.slots.count)
        let initialScene = ShowScene(
            id: defaultMigratedSceneID,
            name: "Scene 1",
            color: ShowScenePalette.colorHex(forIndex: 0),
            slots: play.slots,
            activeSlotIndex: clampedIndex
        )
        return ShowSection(
            version: ShowSection.currentSchemaVersion,
            activeSceneID: defaultMigratedSceneID,
            scenes: [initialScene],
            clips: []
        )
    }

    public static func migratingLegacyShowIfNeeded(in document: MappingDocument) -> MappingDocument {
        var migrated = document
        if migrated.play.show == nil {
            migrated.play.show = makeDefaultShow(from: migrated.play)
        }
        synchronizeActiveBankFromShow(&migrated.play)
        return migrated
    }

    public static func synchronizeActiveBankFromShow(_ play: inout PlaySection) {
        guard let show = play.show,
              let activeScene = show.scenes.first(where: { $0.id == show.activeSceneID }) else {
            return
        }
        play.slots = activeScene.slots
        play.activeSlotIndex = activeScene.clampedActiveSlotIndex
    }

    public static func synchronizeShowFromActiveBank(_ play: inout PlaySection) {
        if play.show == nil {
            play.show = makeDefaultShow(from: play)
        }
        guard var show = play.show else { return }
        let clampedIndex = clampSlotIndex(play.activeSlotIndex, slotCount: play.slots.count)
        play.activeSlotIndex = clampedIndex
        if let index = show.scenes.firstIndex(where: { $0.id == show.activeSceneID }) {
            show.scenes[index].slots = play.slots
            show.scenes[index].activeSlotIndex = clampedIndex
            play.show = show
        }
    }

    // MARK: - Validation

    public static func validate(show: ShowSection) throws {
        guard show.version >= 1 && show.version <= ShowSection.currentSchemaVersion else {
            throw ShowValidationError.unsupportedSchemaVersion(show.version)
        }
        guard !show.scenes.isEmpty else {
            throw ShowValidationError.noScenes
        }

        var sceneIDs = Set<String>()
        sceneIDs.reserveCapacity(show.scenes.count)

        for scene in show.scenes {
            let trimmedSceneID = scene.id.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmedSceneID.isEmpty else {
                throw ShowValidationError.emptySceneID
            }
            guard sceneIDs.insert(scene.id).inserted else {
                throw ShowValidationError.duplicateSceneID(scene.id)
            }

            var slotIDs = Set<String>()
            slotIDs.reserveCapacity(scene.slots.count)
            for slot in scene.slots {
                let trimmedSlotID = slot.slotID.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !trimmedSlotID.isEmpty else {
                    throw ShowValidationError.emptySlotID(sceneID: scene.id)
                }
                guard slotIDs.insert(slot.slotID).inserted else {
                    throw ShowValidationError.duplicateSlotID(sceneID: scene.id, slotID: slot.slotID)
                }
            }
        }

        guard sceneIDs.contains(show.activeSceneID) else {
            throw ShowValidationError.missingActiveScene(show.activeSceneID)
        }

        var clipIDs = Set<String>()
        clipIDs.reserveCapacity(show.clips.count)
        var runningTotal: Int64 = 0

        for clip in show.clips {
            let trimmedClipID = clip.id.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmedClipID.isEmpty else {
                throw ShowValidationError.emptyClipID
            }
            guard clipIDs.insert(clip.id).inserted else {
                throw ShowValidationError.duplicateClipID(clip.id)
            }
            guard sceneIDs.contains(clip.sceneID) else {
                throw ShowValidationError.danglingClipSceneReference(clipID: clip.id, sceneID: clip.sceneID)
            }
            guard clip.durationTicks > 0 else {
                throw ShowValidationError.nonPositiveClipDuration(clipID: clip.id, durationTicks: clip.durationTicks)
            }
            guard clip.sourceStartTicks >= 0 else {
                throw ShowValidationError.negativeSourceStart(clipID: clip.id, sourceStartTicks: clip.sourceStartTicks)
            }
            let (_, clipOverflow) = clip.sourceStartTicks.addingReportingOverflow(clip.durationTicks)
            if clipOverflow {
                throw ShowValidationError.clipTimeOverflow(clipID: clip.id)
            }
            let (nextTotal, totalOverflow) = runningTotal.addingReportingOverflow(clip.durationTicks)
            if totalOverflow {
                throw ShowValidationError.timelineDurationOverflow
            }
            runningTotal = nextTotal
        }
    }

    public static func validate(document: MappingDocument) throws {
        var warpIDs = Set<String>()
        warpIDs.reserveCapacity(document.mapping.warpViews.count)
        for warp in document.mapping.warpViews {
            let trimmedWarpID = warp.warpID.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmedWarpID.isEmpty else {
                throw ShowValidationError.emptyWarpID
            }
            guard warpIDs.insert(warp.warpID).inserted else {
                throw ShowValidationError.duplicateWarpID(warp.warpID)
            }
        }

        let legacySceneLabel = document.play.show?.activeSceneID ?? defaultMigratedSceneID
        var bankSlotIDs = Set<String>()
        bankSlotIDs.reserveCapacity(document.play.slots.count)
        for slot in document.play.slots {
            let trimmedSlotID = slot.slotID.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmedSlotID.isEmpty else {
                throw ShowValidationError.emptySlotID(sceneID: legacySceneLabel)
            }
            guard bankSlotIDs.insert(slot.slotID).inserted else {
                throw ShowValidationError.duplicateSlotID(sceneID: legacySceneLabel, slotID: slot.slotID)
            }
        }

        if let show = document.play.show {
            try validate(show: show)
        }
    }

    // MARK: - Timeline Queries & Resolution

    public static func totalDurationTicks(for clips: [ShowClip]) throws -> Int64 {
        var total: Int64 = 0
        for clip in clips {
            guard clip.durationTicks > 0 else {
                throw ShowValidationError.nonPositiveClipDuration(clipID: clip.id, durationTicks: clip.durationTicks)
            }
            let (next, overflow) = total.addingReportingOverflow(clip.durationTicks)
            if overflow {
                throw ShowValidationError.timelineDurationOverflow
            }
            total = next
        }
        return total
    }

    public static func safeTotalDurationTicks(for clips: [ShowClip]) -> Int64 {
        var total: Int64 = 0
        for clip in clips {
            let duration = max(Int64(0), clip.durationTicks)
            let (next, overflow) = total.addingReportingOverflow(duration)
            if overflow {
                return Int64.max
            }
            total = next
        }
        return total
    }

    public static func clipIntervals(for clips: [ShowClip]) -> [ClipInterval] {
        var intervals: [ClipInterval] = []
        intervals.reserveCapacity(clips.count)
        var cursor: Int64 = 0
        for (index, clip) in clips.enumerated() {
            let duration = max(Int64(0), clip.durationTicks)
            let (end, overflow) = cursor.addingReportingOverflow(duration)
            let safeEnd = overflow ? Int64.max : end
            intervals.append(ClipInterval(index: index, clip: clip, startTicks: cursor, endTicks: safeEnd))
            cursor = safeEnd
        }
        return intervals
    }

    public static func resolve(ticks: Int64, in show: ShowSection) -> ResolvedTimelinePosition? {
        guard !show.clips.isEmpty else { return nil }
        let intervals = clipIntervals(for: show.clips)
        guard let first = intervals.first, let last = intervals.last else { return nil }

        let total = last.endTicks

        if ticks <= 0 {
            guard let scene = show.scenes.first(where: { $0.id == first.clip.sceneID }) else {
                return nil
            }
            let sourceTicks = clampedMediaSourceTicks(sourceStart: first.clip.sourceStartTicks, localTicks: 0)
            return ResolvedTimelinePosition(
                clipIndex: first.index,
                clip: first.clip,
                scene: scene,
                clipStartTicks: first.startTicks,
                clipEndTicks: first.endTicks,
                clipLocalTicks: 0,
                mediaSourceTicks: sourceTicks,
                isHoldingLastFrame: false
            )
        }

        if ticks >= total {
            guard let scene = show.scenes.first(where: { $0.id == last.clip.sceneID }) else {
                return nil
            }
            let localTicks = max(Int64(0), last.clip.durationTicks)
            let sourceTicks = clampedMediaSourceTicks(sourceStart: last.clip.sourceStartTicks, localTicks: localTicks)
            return ResolvedTimelinePosition(
                clipIndex: last.index,
                clip: last.clip,
                scene: scene,
                clipStartTicks: last.startTicks,
                clipEndTicks: last.endTicks,
                clipLocalTicks: localTicks,
                mediaSourceTicks: sourceTicks,
                isHoldingLastFrame: true
            )
        }

        for interval in intervals where interval.startTicks <= ticks && ticks < interval.endTicks {
            guard let scene = show.scenes.first(where: { $0.id == interval.clip.sceneID }) else {
                return nil
            }
            let localTicks = ticks - interval.startTicks
            let sourceTicks = clampedMediaSourceTicks(sourceStart: interval.clip.sourceStartTicks, localTicks: localTicks)
            return ResolvedTimelinePosition(
                clipIndex: interval.index,
                clip: interval.clip,
                scene: scene,
                clipStartTicks: interval.startTicks,
                clipEndTicks: interval.endTicks,
                clipLocalTicks: localTicks,
                mediaSourceTicks: sourceTicks,
                isHoldingLastFrame: false
            )
        }

        return nil
    }

    public static func advancePlayhead(
        currentTicks: Int64,
        deltaTicks: Int64,
        totalDurationTicks: Int64,
        isLooping: Bool
    ) -> (ticks: Int64, reachedEnd: Bool) {
        guard totalDurationTicks > 0 else {
            return (0, true)
        }

        let base = max(Int64(0), currentTicks)
        guard deltaTicks > 0 else {
            if isLooping {
                return (base % totalDurationTicks, false)
            }
            let clamped = min(base, totalDurationTicks)
            return (clamped, clamped >= totalDurationTicks)
        }

        if isLooping {
            let a = base % totalDurationTicks
            let b = deltaTicks % totalDurationTicks
            let wrapped = (b >= totalDurationTicks - a) ? (b - (totalDurationTicks - a)) : (a + b)
            return (wrapped, false)
        } else {
            let (rawNext, overflow) = base.addingReportingOverflow(deltaTicks)
            if overflow || rawNext >= totalDurationTicks {
                return (totalDurationTicks, true)
            }
            return (rawNext, false)
        }
    }

    public static func presentationDocument(
        from document: MappingDocument,
        at ticks: Int64?,
        useTimeline: Bool
    ) -> MappingDocument {
        guard useTimeline,
              let ticks,
              let show = document.play.show,
              let resolved = resolve(ticks: ticks, in: show) else {
            return document
        }

        let automatedScene = resolved.clip.applyingAutomation(
            to: resolved.scene,
            localTicks: resolved.clipLocalTicks
        )
        var presented = document
        presented.play.slots = automatedScene.slots
        presented.play.activeSlotIndex = automatedScene.clampedActiveSlotIndex
        return presented
    }

    public static func usageCount(ofSceneID sceneID: String, in show: ShowSection) -> Int {
        show.clips.reduce(0) { $0 + ($1.sceneID == sceneID ? 1 : 0) }
    }

    // MARK: - Scene Operations

    @discardableResult
    public static func captureScene(
        name: String? = nil,
        color: String? = nil,
        slots: [VisualSlot],
        activeSlotIndex: Int = 0,
        id: String = UUID().uuidString,
        activate: Bool = true,
        in show: inout ShowSection
    ) throws -> ShowScene {
        let trimmedID = id.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedID.isEmpty else {
            throw ShowOperationError.emptyIdentifier(kind: "scene")
        }
        guard !show.scenes.contains(where: { $0.id == id }) else {
            throw ShowOperationError.duplicateIdentifier(kind: "scene", id: id)
        }

        let resolvedName: String
        if let name {
            let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty else {
                throw ShowOperationError.emptySceneName
            }
            resolvedName = trimmed
        } else {
            resolvedName = "Scene \(show.scenes.count + 1)"
        }

        let resolvedColor: String
        if let color {
            let trimmedColor = color.trimmingCharacters(in: .whitespacesAndNewlines)
            resolvedColor = trimmedColor.isEmpty ? ShowScenePalette.colorHex(forIndex: show.scenes.count) : trimmedColor
        } else {
            resolvedColor = ShowScenePalette.colorHex(forIndex: show.scenes.count)
        }

        let clonedSlots = slots.map { slot -> VisualSlot in
            var copy = slot
            copy.slotID = UUID().uuidString
            return copy
        }

        let newScene = ShowScene(
            id: id,
            name: resolvedName,
            color: resolvedColor,
            slots: clonedSlots,
            activeSlotIndex: clampSlotIndex(activeSlotIndex, slotCount: clonedSlots.count)
        )
        show.scenes.append(newScene)
        if activate {
            show.activeSceneID = newScene.id
        }
        return newScene
    }

    @discardableResult
    public static func captureScene(
        name: String? = nil,
        color: String? = nil,
        id: String = UUID().uuidString,
        activate: Bool = true,
        in document: inout MappingDocument
    ) throws -> ShowScene {
        var working = migratingLegacyShowIfNeeded(in: document)
        guard var show = working.play.show else {
            throw ShowOperationError.sceneNotFound(defaultMigratedSceneID)
        }
        let scene = try captureScene(
            name: name,
            color: color,
            slots: document.play.slots,
            activeSlotIndex: document.play.activeSlotIndex,
            id: id,
            activate: activate,
            in: &show
        )
        working.play.show = show
        synchronizeActiveBankFromShow(&working.play)
        document = working
        return scene
    }

    @discardableResult
    public static func recallScene(
        id sceneID: String,
        in show: inout ShowSection
    ) throws -> ShowScene {
        guard let scene = show.scenes.first(where: { $0.id == sceneID }) else {
            throw ShowOperationError.sceneNotFound(sceneID)
        }
        show.activeSceneID = sceneID
        return scene
    }

    @discardableResult
    public static func recallScene(
        id sceneID: String,
        in document: inout MappingDocument
    ) throws -> ShowScene {
        var working = migratingLegacyShowIfNeeded(in: document)
        guard var show = working.play.show else {
            throw ShowOperationError.sceneNotFound(sceneID)
        }
        let scene = try recallScene(id: sceneID, in: &show)
        working.play.show = show
        synchronizeActiveBankFromShow(&working.play)
        document = working
        return scene
    }

    @discardableResult
    public static func updateScene(
        id sceneID: String,
        name: String? = nil,
        color: String? = nil,
        in show: inout ShowSection
    ) throws -> ShowScene {
        guard let index = show.scenes.firstIndex(where: { $0.id == sceneID }) else {
            throw ShowOperationError.sceneNotFound(sceneID)
        }
        if let name {
            let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty else {
                throw ShowOperationError.emptySceneName
            }
            show.scenes[index].name = trimmed
        }
        if let color {
            let trimmedColor = color.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmedColor.isEmpty {
                show.scenes[index].color = trimmedColor
            }
        }
        return show.scenes[index]
    }

    @discardableResult
    public static func updateScene(
        id sceneID: String,
        name: String? = nil,
        color: String? = nil,
        in document: inout MappingDocument
    ) throws -> ShowScene {
        var working = migratingLegacyShowIfNeeded(in: document)
        guard var show = working.play.show else {
            throw ShowOperationError.sceneNotFound(sceneID)
        }
        let updated = try updateScene(id: sceneID, name: name, color: color, in: &show)
        working.play.show = show
        document = working
        return updated
    }

    @discardableResult
    public static func duplicateScene(
        id sceneID: String,
        newID: String = UUID().uuidString,
        name: String? = nil,
        color: String? = nil,
        activate: Bool = false,
        in show: inout ShowSection
    ) throws -> ShowScene {
        guard let index = show.scenes.firstIndex(where: { $0.id == sceneID }) else {
            throw ShowOperationError.sceneNotFound(sceneID)
        }
        let trimmedNewID = newID.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedNewID.isEmpty else {
            throw ShowOperationError.emptyIdentifier(kind: "scene")
        }
        guard !show.scenes.contains(where: { $0.id == newID }) else {
            throw ShowOperationError.duplicateIdentifier(kind: "scene", id: newID)
        }
        let resolvedName: String?
        if let name {
            let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty else {
                throw ShowOperationError.emptySceneName
            }
            resolvedName = trimmed
        } else {
            resolvedName = nil
        }

        let copy = show.scenes[index].duplicated(newID: newID, name: resolvedName, color: color)
        show.scenes.insert(copy, at: index + 1)
        if activate {
            show.activeSceneID = copy.id
        }
        return copy
    }

    @discardableResult
    public static func duplicateScene(
        id sceneID: String,
        newID: String = UUID().uuidString,
        name: String? = nil,
        color: String? = nil,
        activate: Bool = false,
        in document: inout MappingDocument
    ) throws -> ShowScene {
        var working = migratingLegacyShowIfNeeded(in: document)
        guard var show = working.play.show else {
            throw ShowOperationError.sceneNotFound(sceneID)
        }
        let copy = try duplicateScene(
            id: sceneID,
            newID: newID,
            name: name,
            color: color,
            activate: activate,
            in: &show
        )
        working.play.show = show
        if activate {
            synchronizeActiveBankFromShow(&working.play)
        }
        document = working
        return copy
    }

    public static func moveScene(
        id sceneID: String,
        toIndex destinationIndex: Int,
        in show: inout ShowSection
    ) throws {
        guard let sourceIndex = show.scenes.firstIndex(where: { $0.id == sceneID }) else {
            throw ShowOperationError.sceneNotFound(sceneID)
        }
        guard destinationIndex >= 0 && destinationIndex < show.scenes.count else {
            throw ShowOperationError.invalidDestinationIndex(destinationIndex)
        }
        guard sourceIndex != destinationIndex else { return }
        let scene = show.scenes.remove(at: sourceIndex)
        show.scenes.insert(scene, at: destinationIndex)
    }

    public static func moveScene(
        id sceneID: String,
        toIndex destinationIndex: Int,
        in document: inout MappingDocument
    ) throws {
        var working = migratingLegacyShowIfNeeded(in: document)
        guard var show = working.play.show else {
            throw ShowOperationError.sceneNotFound(sceneID)
        }
        try moveScene(id: sceneID, toIndex: destinationIndex, in: &show)
        working.play.show = show
        document = working
    }

    public static func removeScene(
        id sceneID: String,
        in show: inout ShowSection
    ) throws {
        guard let index = show.scenes.firstIndex(where: { $0.id == sceneID }) else {
            throw ShowOperationError.sceneNotFound(sceneID)
        }
        guard show.scenes.count > 1 else {
            throw ShowOperationError.cannotDeleteLastScene
        }
        let refs = usageCount(ofSceneID: sceneID, in: show)
        if refs > 0 {
            throw ShowOperationError.sceneReferencedByTimeline(sceneID: sceneID, clipCount: refs)
        }

        show.scenes.remove(at: index)
        if show.activeSceneID == sceneID {
            let fallbackIndex = min(index, show.scenes.count - 1)
            show.activeSceneID = show.scenes[fallbackIndex].id
        }
    }

    public static func removeScene(
        id sceneID: String,
        in document: inout MappingDocument
    ) throws {
        var working = migratingLegacyShowIfNeeded(in: document)
        guard var show = working.play.show else {
            throw ShowOperationError.sceneNotFound(sceneID)
        }
        try removeScene(id: sceneID, in: &show)
        working.play.show = show
        synchronizeActiveBankFromShow(&working.play)
        document = working
    }

    // MARK: - Clip Operations

    @discardableResult
    public static func appendClip(
        sceneID: String,
        durationTicks: Int64 = ShowTime.defaultClipDurationTicks,
        sourceStartTicks: Int64 = 0,
        id: String = UUID().uuidString,
        in show: inout ShowSection
    ) throws -> ShowClip {
        let trimmedClipID = id.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedClipID.isEmpty else {
            throw ShowOperationError.emptyIdentifier(kind: "clip")
        }
        guard !show.clips.contains(where: { $0.id == id }) else {
            throw ShowOperationError.duplicateIdentifier(kind: "clip", id: id)
        }
        guard show.scenes.contains(where: { $0.id == sceneID }) else {
            throw ShowOperationError.sceneNotFound(sceneID)
        }
        guard durationTicks > 0 else {
            throw ShowOperationError.invalidClipDuration(durationTicks)
        }
        guard sourceStartTicks >= 0 else {
            throw ShowOperationError.invalidSourceStart(sourceStartTicks)
        }
        let (_, sourceOverflow) = sourceStartTicks.addingReportingOverflow(durationTicks)
        if sourceOverflow {
            throw ShowOperationError.timelineOverflow
        }

        let currentTotal = try checkedTotalDuration(for: show.clips)
        let (_, totalOverflow) = currentTotal.addingReportingOverflow(durationTicks)
        if totalOverflow {
            throw ShowOperationError.timelineOverflow
        }

        let clip = ShowClip(
            id: id,
            sceneID: sceneID,
            sourceStartTicks: sourceStartTicks,
            durationTicks: durationTicks
        )
        show.clips.append(clip)
        return clip
    }

    @discardableResult
    public static func appendClip(
        sceneID: String,
        durationTicks: Int64 = ShowTime.defaultClipDurationTicks,
        sourceStartTicks: Int64 = 0,
        id: String = UUID().uuidString,
        in document: inout MappingDocument
    ) throws -> ShowClip {
        var working = migratingLegacyShowIfNeeded(in: document)
        guard var show = working.play.show else {
            throw ShowOperationError.sceneNotFound(sceneID)
        }
        let clip = try appendClip(
            sceneID: sceneID,
            durationTicks: durationTicks,
            sourceStartTicks: sourceStartTicks,
            id: id,
            in: &show
        )
        working.play.show = show
        document = working
        return clip
    }

    public static func moveClip(
        id clipID: String,
        toIndex destinationIndex: Int,
        in show: inout ShowSection
    ) throws {
        guard let sourceIndex = show.clips.firstIndex(where: { $0.id == clipID }) else {
            throw ShowOperationError.clipNotFound(clipID)
        }
        guard destinationIndex >= 0 && destinationIndex < show.clips.count else {
            throw ShowOperationError.invalidDestinationIndex(destinationIndex)
        }
        guard sourceIndex != destinationIndex else { return }
        let clip = show.clips.remove(at: sourceIndex)
        show.clips.insert(clip, at: destinationIndex)
    }

    public static func moveClip(
        id clipID: String,
        toIndex destinationIndex: Int,
        in document: inout MappingDocument
    ) throws {
        var working = migratingLegacyShowIfNeeded(in: document)
        guard var show = working.play.show else {
            throw ShowOperationError.clipNotFound(clipID)
        }
        try moveClip(id: clipID, toIndex: destinationIndex, in: &show)
        working.play.show = show
        document = working
    }

    @discardableResult
    public static func trimClip(
        id clipID: String,
        sourceStartTicks: Int64? = nil,
        durationTicks: Int64? = nil,
        in show: inout ShowSection
    ) throws -> ShowClip {
        guard let index = show.clips.firstIndex(where: { $0.id == clipID }) else {
            throw ShowOperationError.clipNotFound(clipID)
        }
        let newSourceStart = sourceStartTicks ?? show.clips[index].sourceStartTicks
        let newDuration = durationTicks ?? show.clips[index].durationTicks

        guard newDuration > 0 else {
            throw ShowOperationError.invalidClipDuration(newDuration)
        }
        guard newSourceStart >= 0 else {
            throw ShowOperationError.invalidSourceStart(newSourceStart)
        }
        let (_, clipOverflow) = newSourceStart.addingReportingOverflow(newDuration)
        if clipOverflow {
            throw ShowOperationError.timelineOverflow
        }

        var candidateTotal: Int64 = 0
        for (i, clip) in show.clips.enumerated() {
            let dur = (i == index) ? newDuration : clip.durationTicks
            guard dur > 0 else {
                throw ShowOperationError.invalidClipDuration(dur)
            }
            let (next, overflow) = candidateTotal.addingReportingOverflow(dur)
            if overflow {
                throw ShowOperationError.timelineOverflow
            }
            candidateTotal = next
        }

        show.clips[index].sourceStartTicks = newSourceStart
        show.clips[index].durationTicks = newDuration
        return show.clips[index]
    }

    @discardableResult
    public static func trimClip(
        id clipID: String,
        sourceStartTicks: Int64? = nil,
        durationTicks: Int64? = nil,
        in document: inout MappingDocument
    ) throws -> ShowClip {
        var working = migratingLegacyShowIfNeeded(in: document)
        guard var show = working.play.show else {
            throw ShowOperationError.clipNotFound(clipID)
        }
        let trimmed = try trimClip(
            id: clipID,
            sourceStartTicks: sourceStartTicks,
            durationTicks: durationTicks,
            in: &show
        )
        working.play.show = show
        document = working
        return trimmed
    }

    @discardableResult
    public static func splitClip(
        at timelineTicks: Int64,
        rightClipID: String = UUID().uuidString,
        in show: inout ShowSection
    ) throws -> (left: ShowClip, right: ShowClip) {
        let trimmedRightID = rightClipID.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedRightID.isEmpty else {
            throw ShowOperationError.emptyIdentifier(kind: "clip")
        }
        guard !show.clips.contains(where: { $0.id == rightClipID }) else {
            throw ShowOperationError.duplicateIdentifier(kind: "clip", id: rightClipID)
        }

        let total = try checkedTotalDuration(for: show.clips)
        let intervals = clipIntervals(for: show.clips)
        guard !intervals.isEmpty else {
            throw ShowOperationError.splitOutOfBounds(ticks: timelineTicks)
        }

        if timelineTicks < 0 || timelineTicks > total {
            throw ShowOperationError.splitOutOfBounds(ticks: timelineTicks)
        }
        if timelineTicks == 0 || timelineTicks == total {
            throw ShowOperationError.splitAtBoundary(ticks: timelineTicks)
        }

        guard let target = intervals.first(where: { $0.startTicks <= timelineTicks && timelineTicks < $0.endTicks }) else {
            throw ShowOperationError.splitOutOfBounds(ticks: timelineTicks)
        }
        if timelineTicks == target.startTicks {
            throw ShowOperationError.splitAtBoundary(ticks: timelineTicks)
        }
        guard target.clip.sourceStartTicks >= 0 else {
            throw ShowOperationError.invalidSourceStart(target.clip.sourceStartTicks)
        }
        guard target.clip.durationTicks > 0 else {
            throw ShowOperationError.invalidClipDuration(target.clip.durationTicks)
        }

        let leftDuration = timelineTicks - target.startTicks
        let rightDuration = target.endTicks - timelineTicks
        guard leftDuration > 0, rightDuration > 0 else {
            throw ShowOperationError.splitAtBoundary(ticks: timelineTicks)
        }

        var left = target.clip
        left.durationTicks = leftDuration

        let (rightSourceStart, startOverflow) = left.sourceStartTicks.addingReportingOverflow(leftDuration)
        if startOverflow {
            throw ShowOperationError.timelineOverflow
        }
        let (_, endOverflow) = rightSourceStart.addingReportingOverflow(rightDuration)
        if endOverflow {
            throw ShowOperationError.timelineOverflow
        }

        var right = target.clip
        right.id = rightClipID
        right.sourceStartTicks = rightSourceStart
        right.durationTicks = rightDuration

        // Cut each automation lane at the split, as web `split` does, so each half keeps
        // only its own part of the curve instead of replaying the whole curve.
        let lanes = target.clip.paramLanes
        if !lanes.isEmpty {
            let ratio = Double(leftDuration) / Double(target.clip.durationTicks)
            var leftLanes: [ClipParamLane] = []
            var rightLanes: [ClipParamLane] = []
            for lane in lanes {
                if let cut = lane.splitting(at: ratio) {
                    leftLanes.append(cut.left)
                    rightLanes.append(cut.right)
                } else {
                    var copy = lane
                    copy.id = UUID().uuidString
                    leftLanes.append(lane)
                    rightLanes.append(copy)
                }
            }
            left.paramLanes = leftLanes
            right.paramLanes = rightLanes
        }

        show.clips[target.index] = left
        show.clips.insert(right, at: target.index + 1)
        return (left, right)
    }

    @discardableResult
    public static func splitClip(
        at timelineTicks: Int64,
        rightClipID: String = UUID().uuidString,
        in document: inout MappingDocument
    ) throws -> (left: ShowClip, right: ShowClip) {
        var working = migratingLegacyShowIfNeeded(in: document)
        guard var show = working.play.show else {
            throw ShowOperationError.splitOutOfBounds(ticks: timelineTicks)
        }
        let result = try splitClip(at: timelineTicks, rightClipID: rightClipID, in: &show)
        working.play.show = show
        document = working
        return result
    }

    @discardableResult
    public static func duplicateClip(
        id clipID: String,
        newID: String = UUID().uuidString,
        in show: inout ShowSection
    ) throws -> ShowClip {
        guard let index = show.clips.firstIndex(where: { $0.id == clipID }) else {
            throw ShowOperationError.clipNotFound(clipID)
        }
        let trimmedNewID = newID.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedNewID.isEmpty else {
            throw ShowOperationError.emptyIdentifier(kind: "clip")
        }
        guard !show.clips.contains(where: { $0.id == newID }) else {
            throw ShowOperationError.duplicateIdentifier(kind: "clip", id: newID)
        }
        let original = show.clips[index]
        guard original.durationTicks > 0 else {
            throw ShowOperationError.invalidClipDuration(original.durationTicks)
        }
        guard original.sourceStartTicks >= 0 else {
            throw ShowOperationError.invalidSourceStart(original.sourceStartTicks)
        }
        let (_, sourceOverflow) = original.sourceStartTicks.addingReportingOverflow(original.durationTicks)
        if sourceOverflow {
            throw ShowOperationError.timelineOverflow
        }
        let currentTotal = try checkedTotalDuration(for: show.clips)
        let (_, overflow) = currentTotal.addingReportingOverflow(original.durationTicks)
        if overflow {
            throw ShowOperationError.timelineOverflow
        }

        var copy = original
        copy.id = newID
        show.clips.insert(copy, at: index + 1)
        return copy
    }

    @discardableResult
    public static func duplicateClip(
        id clipID: String,
        newID: String = UUID().uuidString,
        in document: inout MappingDocument
    ) throws -> ShowClip {
        var working = migratingLegacyShowIfNeeded(in: document)
        guard var show = working.play.show else {
            throw ShowOperationError.clipNotFound(clipID)
        }
        let copy = try duplicateClip(id: clipID, newID: newID, in: &show)
        working.play.show = show
        document = working
        return copy
    }

    @discardableResult
    public static func removeClip(
        id clipID: String,
        in show: inout ShowSection
    ) throws -> ShowClip {
        guard let index = show.clips.firstIndex(where: { $0.id == clipID }) else {
            throw ShowOperationError.clipNotFound(clipID)
        }
        return show.clips.remove(at: index)
    }

    @discardableResult
    public static func removeClip(
        id clipID: String,
        in document: inout MappingDocument
    ) throws -> ShowClip {
        var working = migratingLegacyShowIfNeeded(in: document)
        guard var show = working.play.show else {
            throw ShowOperationError.clipNotFound(clipID)
        }
        let removed = try removeClip(id: clipID, in: &show)
        working.play.show = show
        document = working
        return removed
    }

    @discardableResult
    public static func makeClipUnique(
        clipID: String,
        newSceneName: String? = nil,
        newSceneID: String = UUID().uuidString,
        newSceneColor: String? = nil,
        in show: inout ShowSection
    ) throws -> (clip: ShowClip, scene: ShowScene) {
        guard let clipIndex = show.clips.firstIndex(where: { $0.id == clipID }) else {
            throw ShowOperationError.clipNotFound(clipID)
        }
        let trimmedNewSceneID = newSceneID.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedNewSceneID.isEmpty else {
            throw ShowOperationError.emptyIdentifier(kind: "scene")
        }
        guard !show.scenes.contains(where: { $0.id == newSceneID }) else {
            throw ShowOperationError.duplicateIdentifier(kind: "scene", id: newSceneID)
        }
        let originalSceneID = show.clips[clipIndex].sceneID
        guard let sceneIndex = show.scenes.firstIndex(where: { $0.id == originalSceneID }) else {
            throw ShowOperationError.sceneNotFound(originalSceneID)
        }

        let resolvedName: String
        if let newSceneName {
            let trimmed = newSceneName.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty else {
                throw ShowOperationError.emptySceneName
            }
            resolvedName = trimmed
        } else {
            resolvedName = "\(show.scenes[sceneIndex].name) (Unique)"
        }

        let resolvedColor: String
        if let newSceneColor {
            let trimmedColor = newSceneColor.trimmingCharacters(in: .whitespacesAndNewlines)
            resolvedColor = trimmedColor.isEmpty ? ShowScenePalette.colorHex(forIndex: show.scenes.count) : trimmedColor
        } else {
            resolvedColor = ShowScenePalette.colorHex(forIndex: show.scenes.count)
        }

        let uniqueScene = show.scenes[sceneIndex].duplicated(
            newID: newSceneID,
            name: resolvedName,
            color: resolvedColor
        )
        show.scenes.insert(uniqueScene, at: sceneIndex + 1)
        show.clips[clipIndex].sceneID = uniqueScene.id
        // The copy's slots get new IDs; point this clip's curves at them so they keep driving
        // the same visuals (matches web `fork`).
        let slotMap = Dictionary(
            zip(show.scenes[sceneIndex].slots.map(\.slotID), uniqueScene.slots.map(\.slotID)),
            uniquingKeysWith: { first, _ in first }
        )
        show.clips[clipIndex].paramLanes = show.clips[clipIndex].paramLanes.map { lane in
            var lane = lane
            lane.slotID = slotMap[lane.slotID] ?? lane.slotID
            return lane
        }
        return (show.clips[clipIndex], uniqueScene)
    }

    @discardableResult
    public static func makeClipUnique(
        clipID: String,
        newSceneName: String? = nil,
        newSceneID: String = UUID().uuidString,
        newSceneColor: String? = nil,
        in document: inout MappingDocument
    ) throws -> (clip: ShowClip, scene: ShowScene) {
        var working = migratingLegacyShowIfNeeded(in: document)
        guard var show = working.play.show else {
            throw ShowOperationError.clipNotFound(clipID)
        }
        let result = try makeClipUnique(
            clipID: clipID,
            newSceneName: newSceneName,
            newSceneID: newSceneID,
            newSceneColor: newSceneColor,
            in: &show
        )
        working.play.show = show
        document = working
        return result
    }

    // MARK: - Cross-Scene Warp Cleanup

    public static func removeWarpReferences(warpID: String, in document: inout MappingDocument) {
        for slotIndex in document.play.slots.indices {
            document.play.slots[slotIndex].removeAssignment(warpID)
        }
        if var show = document.play.show {
            for sceneIndex in show.scenes.indices {
                for slotIndex in show.scenes[sceneIndex].slots.indices {
                    show.scenes[sceneIndex].slots[slotIndex].removeAssignment(warpID)
                }
            }
            document.play.show = show
        }
    }

    // MARK: - Layer Reorder, Same-Side Effect Reorder, and Slot Operations

    /// Safely moves elements at `fromOffsets` to `toOffset` (matching SwiftUI `List.onMove` semantics)
    /// without crashing on out-of-bounds indices.
    @discardableResult
    public static func safeMove<T: Equatable>(
        in array: inout [T],
        fromOffsets: IndexSet,
        toOffset: Int
    ) -> Bool {
        guard !fromOffsets.isEmpty, array.count > 1 else { return false }
        guard toOffset >= 0 && toOffset <= array.count else { return false }
        guard fromOffsets.allSatisfy({ array.indices.contains($0) }) else { return false }

        let sortedIndices = fromOffsets.sorted()
        let moving = sortedIndices.map { array[$0] }
        let removedBeforeDestination = sortedIndices.reduce(0) { $0 + ($1 < toOffset ? 1 : 0) }
        let adjustedDestination = min(max(toOffset - removedBeforeDestination, 0), array.count - moving.count)

        var updated = array
        for index in sortedIndices.reversed() {
            updated.remove(at: index)
        }
        updated.insert(contentsOf: moving, at: adjustedDestination)
        guard updated != array else { return false }
        array = updated
        return true
    }

    @discardableResult
    public static func moveWarp(
        from sourceIndex: Int,
        to destinationIndex: Int,
        in document: inout MappingDocument
    ) -> Bool {
        guard document.mapping.warpViews.indices.contains(sourceIndex),
              document.mapping.warpViews.indices.contains(destinationIndex),
              sourceIndex != destinationIndex else {
            return false
        }
        let moved = document.mapping.warpViews.remove(at: sourceIndex)
        document.mapping.warpViews.insert(moved, at: destinationIndex)
        return true
    }

    @discardableResult
    public static func moveWarp(
        id warpID: String,
        toIndex destinationIndex: Int,
        in document: inout MappingDocument
    ) -> Bool {
        guard let sourceIndex = document.mapping.warpViews.firstIndex(where: { $0.warpID == warpID }),
              document.mapping.warpViews.indices.contains(destinationIndex),
              sourceIndex != destinationIndex else {
            return false
        }
        let moved = document.mapping.warpViews.remove(at: sourceIndex)
        document.mapping.warpViews.insert(moved, at: destinationIndex)
        return true
    }

    @discardableResult
    public static func moveWarps(
        fromOffsets: IndexSet,
        toOffset: Int,
        in document: inout MappingDocument
    ) -> Bool {
        safeMove(in: &document.mapping.warpViews, fromOffsets: fromOffsets, toOffset: toOffset)
    }

    /// Reorders an effect strictly within the same side of `fxCropSplitIndex` (either both pre-crop or both post-crop).
    /// Returns `false` if indices are out of bounds, identical, or cross the crop boundary.
    @discardableResult
    public static func moveFXWithinSameSide(
        in slot: inout VisualSlot,
        from sourceIndex: Int,
        to destinationIndex: Int
    ) -> Bool {
        guard slot.fxStack.indices.contains(sourceIndex),
              slot.fxStack.indices.contains(destinationIndex),
              sourceIndex != destinationIndex else {
            return false
        }
        let split = min(max(slot.fxCropSplitIndex, 0), slot.fxStack.count)
        let sourceIsPreCrop = sourceIndex < split
        let destinationIsPreCrop = destinationIndex < split
        guard sourceIsPreCrop == destinationIsPreCrop else {
            return false
        }
        let item = slot.fxStack.remove(at: sourceIndex)
        slot.fxStack.insert(item, at: destinationIndex)
        slot.fxCropSplitIndex = split
        return true
    }

    /// Reorders an effect using side-local indices (`0..<preCropFX.count` or `0..<postCropFX.count`),
    /// leaving `fxCropSplitIndex` invariant.
    @discardableResult
    public static func moveFX(
        in slot: inout VisualSlot,
        fromLocalIndex sourceLocal: Int,
        toLocalIndex destinationLocal: Int,
        preCrop: Bool
    ) -> Bool {
        let split = min(max(slot.fxCropSplitIndex, 0), slot.fxStack.count)
        let baseOffset = preCrop ? 0 : split
        let sideCount = preCrop ? split : (slot.fxStack.count - split)
        guard sideCount > 1,
              (0..<sideCount).contains(sourceLocal),
              (0..<sideCount).contains(destinationLocal),
              sourceLocal != destinationLocal else {
            return false
        }
        return moveFXWithinSameSide(
            in: &slot,
            from: baseOffset + sourceLocal,
            to: baseOffset + destinationLocal
        )
    }

    /// Reorders effects within the pre-crop or post-crop section using SwiftUI `IndexSet` + `toOffset` semantics.
    @discardableResult
    public static func moveFX(
        in slot: inout VisualSlot,
        fromOffsets: IndexSet,
        toOffset: Int,
        preCrop: Bool
    ) -> Bool {
        let split = min(max(slot.fxCropSplitIndex, 0), slot.fxStack.count)
        var sliceArray = preCrop ? Array(slot.fxStack[..<split]) : Array(slot.fxStack[split...])
        guard safeMove(in: &sliceArray, fromOffsets: fromOffsets, toOffset: toOffset) else {
            return false
        }
        if preCrop {
            slot.fxStack.replaceSubrange(0..<split, with: sliceArray)
        } else {
            slot.fxStack.replaceSubrange(split..<slot.fxStack.count, with: sliceArray)
        }
        slot.fxCropSplitIndex = split
        return true
    }

    @discardableResult
    public static func moveSlot(
        from sourceIndex: Int,
        to destinationIndex: Int,
        in play: inout PlaySection
    ) -> Bool {
        guard play.slots.indices.contains(sourceIndex),
              play.slots.indices.contains(destinationIndex),
              sourceIndex != destinationIndex else {
            return false
        }
        let activeID = play.slots.indices.contains(play.activeSlotIndex)
            ? play.slots[play.activeSlotIndex].slotID
            : nil
        let moved = play.slots.remove(at: sourceIndex)
        play.slots.insert(moved, at: destinationIndex)
        if let activeID, let newActive = play.slots.firstIndex(where: { $0.slotID == activeID }) {
            play.activeSlotIndex = newActive
        } else {
            play.activeSlotIndex = clampSlotIndex(play.activeSlotIndex, slotCount: play.slots.count)
        }
        if play.show != nil {
            synchronizeShowFromActiveBank(&play)
        }
        return true
    }

    @discardableResult
    public static func moveSlot(
        id slotID: String,
        toIndex destinationIndex: Int,
        in play: inout PlaySection
    ) -> Bool {
        guard let sourceIndex = play.slots.firstIndex(where: { $0.slotID == slotID }) else {
            return false
        }
        return moveSlot(from: sourceIndex, to: destinationIndex, in: &play)
    }

    @discardableResult
    public static func moveSlots(
        fromOffsets: IndexSet,
        toOffset: Int,
        in play: inout PlaySection
    ) -> Bool {
        let activeID = play.slots.indices.contains(play.activeSlotIndex)
            ? play.slots[play.activeSlotIndex].slotID
            : nil
        guard safeMove(in: &play.slots, fromOffsets: fromOffsets, toOffset: toOffset) else {
            return false
        }
        if let activeID, let newActive = play.slots.firstIndex(where: { $0.slotID == activeID }) {
            play.activeSlotIndex = newActive
        } else {
            play.activeSlotIndex = clampSlotIndex(play.activeSlotIndex, slotCount: play.slots.count)
        }
        if play.show != nil {
            synchronizeShowFromActiveBank(&play)
        }
        return true
    }

    @discardableResult
    public static func duplicateSlot(
        id slotID: String,
        newID: String = UUID().uuidString,
        in play: inout PlaySection
    ) -> VisualSlot? {
        let trimmedID = newID.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedID.isEmpty,
              !play.slots.contains(where: { $0.slotID == newID }),
              let index = play.slots.firstIndex(where: { $0.slotID == slotID }) else {
            return nil
        }
        var copy = play.slots[index]
        copy.slotID = newID
        copy.name = copy.name.isEmpty
            ? "Slot \(play.slots.count + 1)"
            : "\(copy.name) Copy"
        play.slots.insert(copy, at: index + 1)
        play.activeSlotIndex = index + 1
        if play.show != nil {
            synchronizeShowFromActiveBank(&play)
        }
        return copy
    }

    @discardableResult
    public static func setSlotVisibility(
        id slotID: String,
        isVisible: Bool,
        in play: inout PlaySection
    ) -> Bool {
        guard let index = play.slots.firstIndex(where: { $0.slotID == slotID }),
              play.slots[index].isVisible != isVisible else {
            return false
        }
        play.slots[index].isVisible = isVisible
        if play.show != nil {
            synchronizeShowFromActiveBank(&play)
        }
        return true
    }

    @discardableResult
    public static func toggleSlotVisibility(
        id slotID: String,
        in play: inout PlaySection
    ) -> Bool {
        guard let index = play.slots.firstIndex(where: { $0.slotID == slotID }) else {
            return false
        }
        play.slots[index].isVisible.toggle()
        if play.show != nil {
            synchronizeShowFromActiveBank(&play)
        }
        return true
    }

    @discardableResult
    public static func removeSlot(
        id slotID: String,
        in play: inout PlaySection
    ) -> VisualSlot? {
        guard play.slots.count > 1,
              let index = play.slots.firstIndex(where: { $0.slotID == slotID }) else {
            return nil
        }
        let activeID = play.slots.indices.contains(play.activeSlotIndex)
            ? play.slots[play.activeSlotIndex].slotID
            : nil
        let removed = play.slots.remove(at: index)
        if activeID == slotID {
            play.activeSlotIndex = min(index, play.slots.count - 1)
        } else if let activeID, let newActive = play.slots.firstIndex(where: { $0.slotID == activeID }) {
            play.activeSlotIndex = newActive
        } else {
            play.activeSlotIndex = clampSlotIndex(play.activeSlotIndex, slotCount: play.slots.count)
        }
        if play.show != nil {
            synchronizeShowFromActiveBank(&play)
        }
        return removed
    }

    // MARK: - Private Helpers

    private static func clampSlotIndex(_ index: Int, slotCount: Int) -> Int {
        guard slotCount > 0 else { return 0 }
        return min(max(index, 0), slotCount - 1)
    }

    private static func clampedMediaSourceTicks(sourceStart: Int64, localTicks: Int64) -> Int64 {
        let safeStart = max(Int64(0), sourceStart)
        let safeLocal = max(Int64(0), localTicks)
        let (sum, overflow) = safeStart.addingReportingOverflow(safeLocal)
        return overflow ? Int64.max : sum
    }

    private static func checkedTotalDuration(for clips: [ShowClip]) throws -> Int64 {
        var total: Int64 = 0
        for clip in clips {
            let duration = max(Int64(0), clip.durationTicks)
            let (next, overflow) = total.addingReportingOverflow(duration)
            if overflow {
                throw ShowOperationError.timelineOverflow
            }
            total = next
        }
        return total
    }
}
