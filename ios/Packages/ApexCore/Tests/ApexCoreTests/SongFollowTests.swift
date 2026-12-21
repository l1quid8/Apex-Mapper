import XCTest
@testable import ApexCore

/// Mirrors web `tests/desk-song-follow.test.ts` and the peaks cases of `tests/desk-waveform.test.ts`.
final class SongFollowTests: XCTestCase {
    /// 10 s track, 10 bins per second: silent first half, loud second half.
    private let step: [Double] = (0..<100).map { $0 < 50 ? 0 : 1 }

    private func range(_ low: Double, _ high: Double) -> SongFollow.Range {
        SongFollow.Range(low: low, high: high)
    }

    // MARK: - Peaks (waveform.ts)

    func testPeaksKeepLoudestSampleInEachSliceAcrossChannels() {
        let left: [Float] = [0, 0.2, 0.8, 0.1, 0, 0, 0, 0]
        let right: [Float] = [0.1, 0, 0.3, 0.5, 0, 0, 0.4, 0]
        // Four slices of two frames: 0.2, 0.8, 0, 0.4, scaled to a loudest bin of 1.
        XCTAssertEqual(SongFollow.peaks(channels: [left, right], bins: 4), [0.25, 1, 0, 0.5])
    }

    func testPeaksHandleSilenceMissingChannelsAndBadSamples() {
        XCTAssertEqual(SongFollow.peaks(channels: [[Float](repeating: 0, count: 8)], bins: 4), [0, 0, 0, 0])
        XCTAssertEqual(SongFollow.peaks(channels: [], bins: 4), [0, 0, 0, 0])
        XCTAssertEqual(SongFollow.peaks(channels: [[Float](repeating: 0, count: 8)], bins: 0), [])
        XCTAssertEqual(SongFollow.peaks(channels: [[.nan, .infinity, 0.5, -0.25]], bins: 2), [0, 1])
        // A shorter channel stops at its own end instead of reading past it.
        XCTAssertEqual(SongFollow.peaks(channels: [[1, 0, 1, 0], [0]], bins: 2), [1, 1])
    }

    func testChunkedPeaksMatchWholeTrack() {
        let left: [Float] = (0..<1003).map { Float(sin(Double($0) * 0.13) * Double($0 % 17) / 17) }
        let right: [Float] = (0..<997).map { Float(cos(Double($0) * 0.07)) * 0.6 }
        // More bins than frames (overlapping one-frame slices) and fewer.
        for bins in [5, 64, 333, 1500] {
            let whole = SongFollow.peaks(channels: [left, right], bins: bins)
            for chunk in [1, 7, 256, 5000] {
                var acc = SongFollow.PeakAccumulator(bins: bins, frames: 1003)
                for channel in [left, right] {
                    var offset = 0
                    while offset < channel.count {
                        let part = Array(channel[offset..<min(channel.count, offset + chunk)])
                        part.withUnsafeBufferPointer { acc.add($0, at: offset) }
                        offset += chunk
                    }
                }
                XCTAssertEqual(acc.peaks(), whole, "bins \(bins) chunk \(chunk)")
            }
        }
    }

    func testBinsScaleWithDurationWithinLimits() {
        XCTAssertEqual(SongFollow.bins(forDuration: 0), 64)
        XCTAssertEqual(SongFollow.bins(forDuration: -3), 64)
        XCTAssertEqual(SongFollow.bins(forDuration: .nan), 64)
        XCTAssertEqual(SongFollow.bins(forDuration: 1), 160)
        XCTAssertEqual(SongFollow.bins(forDuration: 600), 32768)
    }

    // MARK: - songFollow.ts

    func testLoudnessAveragesBinsAroundMomentAndIsSilentOutsideTrack() {
        XCTAssertEqual(SongFollow.loudness(peaks: step, trackSeconds: 10, at: 2), 0)
        XCTAssertEqual(SongFollow.loudness(peaks: step, trackSeconds: 10, at: 8), 1)
        // Window 0.2 s centred on the step edge covers two silent and two loud bins.
        XCTAssertEqual(SongFollow.loudness(peaks: step, trackSeconds: 10, at: 5), 0.5)
        XCTAssertEqual(SongFollow.loudness(peaks: step, trackSeconds: 10, at: -1), 0)
        XCTAssertEqual(SongFollow.loudness(peaks: step, trackSeconds: 10, at: 10), 0)
        XCTAssertEqual(SongFollow.loudness(peaks: [], trackSeconds: 10, at: 1), 0)
        XCTAssertEqual(
            SongFollow.loudness(peaks: [.nan, 2, -1, 0.5], trackSeconds: 4, at: 1.5, window: 4),
            (0 + 1 + 0 + 0.5) / 4
        )
    }

    func testRangeKeepsCurveTopStartsAtZeroAndSpeedRestsAtStopped() {
        XCTAssertEqual(SongFollow.range(values: [0.4, 0.8], param: nil), range(0, 0.8))
        XCTAssertEqual(SongFollow.range(values: [0.02, 0.02], param: nil), range(0, 1))
        XCTAssertEqual(SongFollow.range(values: [], param: nil), range(0, 1))
        XCTAssertEqual(SongFollow.range(values: [0.9], param: .speed), range(0.5, 0.9))
        XCTAssertEqual(SongFollow.range(values: [0.5], param: .speed), range(0.5, 1))
        XCTAssertEqual(SongFollow.range(values: [0.4, 0.8], param: .opacity), range(0, 0.8))
    }

    func testRangeForLaneIgnoresParamOnEffectLanes() {
        let keys = [ParamKeyframe(time: 0, value: 0.9), ParamKeyframe(time: 1, value: 0.3)]
        let speed = ClipParamLane(slotID: "s", param: .speed, keyframes: keys)
        XCTAssertEqual(SongFollow.range(for: speed), range(0.5, 0.9))
        let effect = ClipParamLane(
            slotID: "s",
            param: .speed,
            effect: EffectCurveTarget(kind: PostFXKind.allCases[0], key: EffectDial.intensityKey),
            keyframes: keys
        )
        XCTAssertEqual(SongFollow.range(for: effect), range(0, 0.9))
    }

    func testThinKeepsEndsAndCornersAndDropsPointsOnStraightRuns() {
        let pts = [0, 0.25, 0.5, 0.75, 1].map { t in
            SongFollow.Point(time: t, value: t <= 0.5 ? t * 2 : 1)
        }
        XCTAssertEqual(SongFollow.thin(pts, tolerance: 0.01).map(\.time), [0, 0.5, 1])
        XCTAssertEqual(SongFollow.thin(Array(pts.prefix(2)), tolerance: 0.01).count, 2)
    }

    func testTraceMapsSilenceToLowAndClipsLoudestMomentToHigh() {
        let keys = SongFollow.trace(peaks: step, trackSeconds: 10, clipStart: 0, clipSeconds: 10, range: range(0.1, 0.9))
        XCTAssertEqual(keys.first?.time, 0)
        XCTAssertEqual(keys.last?.time, 1)
        for i in 1..<keys.count {
            XCTAssertGreaterThan(keys[i].time, keys[i - 1].time)
        }
        XCTAssertTrue(keys.allSatisfy { $0.value >= 0.1 && $0.value <= 0.9 })
        XCTAssertEqual(keys.first?.value, 0.1)
        // A long flat stretch is thinned to its ends, and the step survives.
        XCTAssertLessThan(keys.count, 12, "thinned to \(keys.count)")
        XCTAssertTrue(keys.contains { $0.time > 0.45 && $0.time < 0.55 })
        let at08 = keys.first { abs($0.time - 0.8) < 0.05 }
        XCTAssertEqual(at08?.value ?? 0.9, 0.9)
    }

    func testTraceReadsSongAtClipsOwnPlaceInShow() {
        // A clip from 5 s to 10 s only hears the loud half, so it sits at high.
        XCTAssertEqual(
            SongFollow.trace(peaks: step, trackSeconds: 10, clipStart: 5.5, clipSeconds: 4, range: range(0, 1)).map(\.value),
            [1, 1]
        )
        // A clip after the song ends is silent: one flat line at low.
        XCTAssertEqual(
            SongFollow.trace(peaks: step, trackSeconds: 10, clipStart: 20, clipSeconds: 4, range: range(0.3, 1)).map(\.value),
            [0.3, 0.3]
        )
        XCTAssertEqual(SongFollow.trace(peaks: [], trackSeconds: 10, clipStart: 0, clipSeconds: 4, range: range(0, 1)), [])
        XCTAssertEqual(SongFollow.trace(peaks: step, trackSeconds: 10, clipStart: 0, clipSeconds: 0, range: range(0, 1)), [])
    }

    func testTraceCapsVeryBusyCurvesWhileKeepingEnds() {
        // Alternating loud and quiet every bin across a 10 minute clip.
        let busy: [Double] = (0..<6000).map { $0 % 3 == 0 ? 1 : 0.1 }
        let noisy: [Double] = (0..<6000).map { i in abs(sin(Double(i) * 0.37) * sin(Double(i) * 0.011)) }
        for peaks in [busy, noisy] {
            let keys = SongFollow.trace(peaks: peaks, trackSeconds: 600, clipStart: 0, clipSeconds: 600, range: range(0, 1))
            XCTAssertLessThanOrEqual(keys.count, SongFollow.maxKeys, "\(keys.count)")
            XCTAssertEqual(keys.first?.time, 0)
            XCTAssertEqual(keys.last?.time, 1)
        }
        XCTAssertGreaterThan(SongFollow.tolerance, 0)
    }

    func testPiecesOfASplitRowShareOneLoudnessScaleSoTheyMeetAtTheCut() {
        // Quiet left piece (0.5) and loud right piece (1): on the row scale the quiet piece
        // reaches only half way; on its own it would reach the top.
        let ramp: [Double] = (0..<100).map { $0 < 50 ? 0.5 : 1 }
        let row = max(
            SongFollow.clipLoudness(peaks: ramp, trackSeconds: 10, clipStart: 0, clipSeconds: 4),
            SongFollow.clipLoudness(peaks: ramp, trackSeconds: 10, clipStart: 6, clipSeconds: 4)
        )
        XCTAssertEqual(row, 1)
        XCTAssertEqual(SongFollow.clipLoudness(peaks: ramp, trackSeconds: 10, clipStart: 0, clipSeconds: 4), 0.5)
        XCTAssertEqual(
            SongFollow.trace(peaks: ramp, trackSeconds: 10, clipStart: 0, clipSeconds: 4, range: range(0, 1), loudest: row).map(\.value),
            [0.5, 0.5]
        )
        XCTAssertEqual(
            SongFollow.trace(peaks: ramp, trackSeconds: 10, clipStart: 0, clipSeconds: 4, range: range(0, 1)).map(\.value),
            [1, 1]
        )
        XCTAssertEqual(SongFollow.clipLoudness(peaks: [], trackSeconds: 10, clipStart: 0, clipSeconds: 4), 0)
    }

    // MARK: - Lane keyframes (show ticks → song seconds)

    func testKeyframesUseShowTicksFreshIdsAndNoBends() {
        let old = [
            ParamKeyframe(id: "a", time: 0, value: 0.8, bend: 0.5),
            ParamKeyframe(id: "b", time: 1, value: 0.2)
        ]
        let lane = ClipParamLane(slotID: "s", param: .opacity, keyframes: old)
        // Clip from 5.5 s (3300 ticks) for 4 s (2400 ticks): only the loud half.
        let keys = SongFollow.keyframes(
            for: lane, peaks: step, trackSeconds: 10, clipStartTicks: 3300, clipDurationTicks: 2400
        )
        XCTAssertEqual(keys.map(\.value), [0.8, 0.8])
        XCTAssertEqual(keys.map(\.time), [0, 1])
        XCTAssertTrue(keys.allSatisfy { $0.bend == 0 && $0.id != "a" && $0.id != "b" })
        XCTAssertNotEqual(keys[0].id, keys[1].id)
        XCTAssertEqual(
            SongFollow.keyframes(for: lane, peaks: [], trackSeconds: 10, clipStartTicks: 0, clipDurationTicks: 2400),
            []
        )
    }
}
