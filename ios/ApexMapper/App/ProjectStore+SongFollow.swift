import Foundation
#if canImport(AVFoundation)
import AVFoundation
#endif
import ApexCore

/// Loudness peaks of a decoded song and the length they cover.
struct SongPeaks: Sendable {
    var peaks: [Double]
    var seconds: Double
}

/// Decoded song peaks kept in memory for the session, so repeated "Follow song" taps are instant.
@MainActor
enum SongPeaksCache {
    static var entries: [String: SongPeaks] = [:]
    static var failed: Set<String> = []
    static var pending: [String: Task<SongPeaks?, Never>] = [:]

    /// A track is identified by its file name and length, as on web (`waveformKey`).
    static func key(for track: ShowAudioTrack) -> String {
        track.fileName + "\u{0}" + String(format: "%.3f", track.durationSeconds)
    }
}

/// "Follow song": replaces a curve's keyframes with ones traced from the song's loudness over
/// the clip's span (see `SongFollow`). The result is ordinary keyframes in one undoable edit.
@MainActor
extension ProjectStore {

    private func songURL(for track: ShowAudioTrack) -> URL {
        mediaStore.mediaDirectory.appendingPathComponent(track.fileName)
    }

    /// True when the show has an audio track whose file is on this device and readable.
    var canFollowSong: Bool {
        guard let track = document.play.show?.audioTrack, !track.fileName.isEmpty else { return false }
        if SongPeaksCache.entries[SongPeaksCache.key(for: track)] != nil { return true }
        if SongPeaksCache.failed.contains(SongPeaksCache.key(for: track)) { return false }
        return FileManager.default.isReadableFile(atPath: songURL(for: track).path)
    }

    func followSongClipParamLane(clipID: String, laneID: String) {
        guard let track = document.play.show?.audioTrack else {
            statusMessage = "Add a song to the timeline first."
            return
        }
        let key = SongPeaksCache.key(for: track)
        if let peaks = SongPeaksCache.entries[key] {
            applySongFollow(peaks, clipID: clipID, laneID: laneID)
            return
        }
        let task = SongPeaksCache.pending[key] ?? {
            let url = songURL(for: track)
            let task = Task.detached(priority: .userInitiated) { Self.decodeSongPeaks(url: url) }
            SongPeaksCache.pending[key] = task
            return task
        }()
        Task { @MainActor [weak self] in
            let peaks = await task.value
            SongPeaksCache.pending[key] = nil
            guard let self else { return }
            guard let peaks else {
                SongPeaksCache.failed.insert(key)
                self.lastOperationError = "Could not read the song \(track.displayName)."
                return
            }
            SongPeaksCache.entries[key] = peaks
            // The song may have been swapped while it was decoding.
            guard self.document.play.show?.audioTrack.map(SongPeaksCache.key(for:)) == key else { return }
            self.applySongFollow(peaks, clipID: clipID, laneID: laneID)
        }
    }

    private func applySongFollow(_ song: SongPeaks, clipID: String, laneID: String) {
        var working = Self.synchronizedSnapshot(document)
        guard var show = working.play.show,
              let interval = ShowTimelineEngine.clipIntervals(for: show.clips).first(where: { $0.clip.id == clipID }) else { return }
        let clipIdx = interval.index
        var lanes = show.clips[clipIdx].paramLanes
        guard let laneIdx = lanes.firstIndex(where: { $0.id == laneID }) else { return }
        // Matches web: a silent span leaves the hand-made curve alone instead of flattening it.
        guard SongFollow.clipLoudness(
            peaks: song.peaks,
            trackSeconds: song.seconds,
            clipStart: ShowTime.seconds(for: interval.startTicks),
            clipSeconds: ShowTime.seconds(for: show.clips[clipIdx].durationTicks)
        ) > 1e-6 else {
            statusMessage = "The song is silent under this curve."
            return
        }
        let keyframes = SongFollow.keyframes(
            for: lanes[laneIdx],
            peaks: song.peaks,
            trackSeconds: song.seconds,
            clipStartTicks: interval.startTicks,
            clipDurationTicks: show.clips[clipIdx].durationTicks
        )
        guard !keyframes.isEmpty else { return }
        lanes[laneIdx].keyframes = keyframes
        show.clips[clipIdx].paramLanes = lanes
        working.play.show = show
        pushUndoSnapshot(timeline: true)
        document = working
        commitDocumentMutation(syncShowFromActiveBank: false, scheduleImmediateRecovery: true)
    }

    /// Reads the song a chunk at a time and folds it into peaks, so a long track never sits in
    /// memory whole. Runs off the main thread.
    nonisolated static func decodeSongPeaks(url: URL) -> SongPeaks? {
        #if canImport(AVFoundation)
        guard let file = try? AVAudioFile(forReading: url) else { return nil }
        let format = file.processingFormat
        let frames = Int(file.length)
        guard frames > 0, format.sampleRate > 0 else { return nil }
        let seconds = Double(frames) / format.sampleRate
        let chunk: AVAudioFrameCount = 1 << 16
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: chunk) else { return nil }
        var accumulator = SongFollow.PeakAccumulator(bins: SongFollow.bins(forDuration: seconds), frames: frames)
        var offset = 0
        while offset < frames {
            let want = AVAudioFrameCount(min(Int(chunk), frames - offset))
            do {
                try file.read(into: buffer, frameCount: want)
            } catch {
                return offset > 0 ? SongPeaks(peaks: accumulator.peaks(), seconds: seconds) : nil
            }
            let got = Int(buffer.frameLength)
            guard got > 0, let data = buffer.floatChannelData else { break }
            for channel in 0..<Int(format.channelCount) {
                accumulator.add(UnsafeBufferPointer(start: data[channel], count: got), at: offset)
            }
            offset += got
        }
        return SongPeaks(peaks: accumulator.peaks(), seconds: seconds)
        #else
        return nil
        #endif
    }
}
