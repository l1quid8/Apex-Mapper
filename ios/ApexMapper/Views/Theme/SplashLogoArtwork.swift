import SwiftUI

/// The stacked Apex Mapper logo building itself, drawn as a function of time.
///
/// Every frame is the real `ApexMapperLogo` image seen through moving masks, so the motion can
/// never drift from the brand art: once the build is over the image is drawn whole. The masks
/// use the brand kit's 1280 x 1240 logo canvas (`LogoStackedDark.svg`), which the image fills.
///
/// The build, in order: the prism edges sweep clockwise from the top apex behind a spark; the
/// grid unfolds from the centre of the diamond; then the wordmark rises in a letter at a time.
enum SplashLogoArtwork {
    static let imageName = "ApexMapperLogo"
    static let canvasSize = CGSize(width: 1280, height: 1240)

    /// Seconds from the first frame to the finished logo.
    static let buildDuration: TimeInterval = 1.2

    // MARK: Timeline (seconds)

    static let edgeSweep: ClosedRange<TimeInterval> = 0...0.65
    static let gridUnfold: ClosedRange<TimeInterval> = 0.35...0.9
    static let wordmarkStart: TimeInterval = 0.7
    static let letterStagger: TimeInterval = 0.03
    static let letterDuration: TimeInterval = 0.23
    /// How far below its resting place each letter starts, in canvas units.
    static let letterRise: CGFloat = 18

    // MARK: Geometry (canvas units)

    /// The centre of the diamond.
    static let centre = CGPoint(x: 640, y: 532)
    /// Centre-to-apex distance where the coloured edges meet the grid.
    static let innerRadius: CGFloat = 325
    /// Centre-to-apex distance of the middle of the coloured edges, which the spark follows.
    static let edgeMidRadius: CGFloat = 357
    /// Further than the edges and their soft outline reach from the centre.
    static let sweepReach: CGFloat = 800
    /// The edge mask and the grid mask overlap by this much so no seam shows between them.
    static let maskOverlap: CGFloat = 3
    static let sparkRadius: CGFloat = 46

    /// Everything below this line is wordmark; everything above it is the diamond.
    static let wordmarkTop: CGFloat = 1040
    /// The left and right edge of each letter of "APEX MAPPER", measured from the image.
    static let letterSpans: [ClosedRange<CGFloat>] = [
        113.3...191.7, 220.0...288.3, 316.7...381.7, 410.0...490.0,
        585.0...675.0, 701.7...781.7, 808.3...878.3, 905.0...975.0, 1001.7...1068.3, 1095.0...1166.7,
    ]
    /// Room left round each letter's span for its soft edge. Less than half the tightest gap.
    static let letterPadding: CGFloat = 12

    // MARK: Progress

    /// How far round the diamond the edge sweep has got, 0 to 1.
    static func edgeProgress(at time: TimeInterval) -> Double {
        easeInOut(phase(time, edgeSweep))
    }

    /// How far the grid has unfolded from the centre, 0 to 1.
    static func gridProgress(at time: TimeInterval) -> Double {
        easeOut(phase(time, gridUnfold))
    }

    /// How far letter `index` of the wordmark has arrived, 0 to 1.
    static func letterProgress(_ index: Int, at time: TimeInterval) -> Double {
        let start = wordmarkStart + Double(index) * letterStagger
        return easeOut(phase(time, start...(start + letterDuration)))
    }

    /// How bright the spark at the front of the sweep is, 0 to 1. It fades in as the sweep
    /// leaves the top apex and is gone by the time the sweep closes.
    static func sparkOpacity(edgeProgress progress: Double) -> Double {
        guard progress > 0, progress < 1 else { return 0 }
        return min(progress / 0.08, 1) * min((1 - progress) / 0.15, 1)
    }

    /// Whether the build is over, so the logo is simply the whole image.
    static func isComplete(at time: TimeInterval) -> Bool {
        time >= buildDuration
    }

    // MARK: Drawing

    /// Draws the logo as it looks `time` seconds into the build, fitted and centred in `size`.
    static func draw(in context: GraphicsContext, size: CGSize, time: TimeInterval, image: Image) {
        let scale = min(size.width / canvasSize.width, size.height / canvasSize.height)
        guard scale > 0, scale.isFinite else { return }

        var canvas = context
        canvas.translateBy(
            x: (size.width - canvasSize.width * scale) / 2,
            y: (size.height - canvasSize.height * scale) / 2
        )
        canvas.scaleBy(x: scale, y: scale)

        let logo = canvas.resolve(image)
        let frame = CGRect(origin: .zero, size: canvasSize)
        guard !isComplete(at: time), !time.isNaN else {
            canvas.draw(logo, in: frame)
            return
        }

        let swept = edgeProgress(at: time)
        let unfolded = gridProgress(at: time)

        if unfolded > 0 {
            var grid = canvas
            grid.clip(to: diamond(radius: (innerRadius + maskOverlap) * unfolded))
            grid.draw(logo, in: frame)
        }

        if swept > 0 {
            var edges = canvas
            edges.clip(to: Path(CGRect(x: 0, y: 0, width: canvasSize.width, height: wordmarkTop)))
            edges.clip(to: diamond(radius: innerRadius - maskOverlap), options: .inverse)
            if swept < 1 {
                edges.clip(to: sweepWedge(progress: swept))
            }
            edges.draw(logo, in: frame)
        }

        let spark = sparkOpacity(edgeProgress: swept)
        if spark > 0 {
            var glow = canvas
            glow.blendMode = .plusLighter
            glow.opacity = spark
            let point = sweepFront(progress: swept)
            let box = CGRect(
                x: point.x - sparkRadius, y: point.y - sparkRadius,
                width: sparkRadius * 2, height: sparkRadius * 2
            )
            glow.fill(
                Path(ellipseIn: box),
                with: .radialGradient(
                    Gradient(colors: [ApexTheme.Palette.stageInk, ApexTheme.Palette.stageWash(0.35), ApexTheme.Palette.stageWash(0)]),
                    center: point,
                    startRadius: 0,
                    endRadius: sparkRadius
                )
            )
        }

        for (index, span) in letterSpans.enumerated() {
            let arrived = letterProgress(index, at: time)
            guard arrived > 0 else { continue }
            var letter = canvas
            letter.opacity = arrived
            letter.translateBy(x: 0, y: letterRise * (1 - arrived))
            letter.clip(to: Path(letterCell(span)))
            letter.draw(logo, in: frame)
        }
    }

    // MARK: Shapes

    /// The part of the canvas that holds one letter of the wordmark.
    static func letterCell(_ span: ClosedRange<CGFloat>) -> CGRect {
        CGRect(
            x: span.lowerBound - letterPadding,
            y: wordmarkTop,
            width: span.upperBound - span.lowerBound + letterPadding * 2,
            height: canvasSize.height - wordmarkTop
        )
    }

    static func diamond(radius: CGFloat) -> Path {
        var path = Path()
        path.addLines([
            CGPoint(x: centre.x, y: centre.y - radius),
            CGPoint(x: centre.x + radius, y: centre.y),
            CGPoint(x: centre.x, y: centre.y + radius),
            CGPoint(x: centre.x - radius, y: centre.y),
        ])
        path.closeSubpath()
        return path
    }

    /// The direction the sweep points at `progress`: straight up at 0, then clockwise.
    static func sweepAngle(progress: Double) -> Double {
        -Double.pi / 2 + 2 * Double.pi * min(max(progress, 0), 1)
    }

    /// A pie slice from the top apex clockwise through `progress` of a full turn, reaching past
    /// the logo, so clipping to it reveals the edges in the order the sweep travels.
    static func sweepWedge(progress: Double) -> Path {
        let start = sweepAngle(progress: 0)
        let turn = sweepAngle(progress: progress) - start
        let steps = max(1, Int((turn / (Double.pi / 36)).rounded(.up)))
        var path = Path()
        path.move(to: centre)
        for step in 0...steps {
            let angle = start + turn * Double(step) / Double(steps)
            path.addLine(to: CGPoint(
                x: centre.x + sweepReach * cos(angle),
                y: centre.y + sweepReach * sin(angle)
            ))
        }
        path.closeSubpath()
        return path
    }

    /// Where the front of the sweep crosses the middle of the coloured edges.
    static func sweepFront(progress: Double) -> CGPoint {
        let angle = sweepAngle(progress: progress)
        let distance = edgeMidRadius / (abs(cos(angle)) + abs(sin(angle)))
        return CGPoint(x: centre.x + distance * cos(angle), y: centre.y + distance * sin(angle))
    }

    // MARK: Easing

    /// Where `time` falls in `range`, clamped to 0...1.
    static func phase(_ time: TimeInterval, _ range: ClosedRange<TimeInterval>) -> Double {
        let span = range.upperBound - range.lowerBound
        guard span > 0, !time.isNaN else { return 0 }
        return min(max((time - range.lowerBound) / span, 0), 1)
    }

    static func easeInOut(_ x: Double) -> Double {
        x < 0.5 ? 4 * x * x * x : 1 - pow(-2 * x + 2, 3) / 2
    }

    static func easeOut(_ x: Double) -> Double {
        1 - pow(1 - x, 3)
    }
}

/// The logo `time` seconds into its build. Pass `.infinity` for the finished logo.
struct SplashLogoFrame: View {
    var time: TimeInterval
    var image = Image(SplashLogoArtwork.imageName)

    var body: some View {
        Canvas { context, size in
            SplashLogoArtwork.draw(
                in: context,
                size: size,
                time: time,
                image: image.interpolation(.high)
            )
        }
    }
}
