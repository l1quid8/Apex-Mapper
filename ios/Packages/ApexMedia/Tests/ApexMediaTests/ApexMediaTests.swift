import XCTest
import ApexCore
@testable import ApexMedia

final class ApexMediaTests: XCTestCase {
    func testStarterShadersResolveAndHaveValidParameterBounds() {
        for shader in StarterShaderID.allCases {
            let input = VisualInput(kind: .shader, name: shader.rawValue)
            XCTAssertEqual(VisualCatalog.resolve(input), .starterShader(shader))

            for param in shader.parameters {
                XCTAssertLessThan(param.minValue, param.maxValue)
                XCTAssertGreaterThanOrEqual(param.defaultValue, param.minValue)
                XCTAssertLessThanOrEqual(param.defaultValue, param.maxValue)
            }
        }
    }

    func testVideoInputNamesArePreservedVerbatim() {
        let quirkyNames = [
            "xmas-illustrated-pattern-forest-down-12s-16x91",
            "xmas-illustrated-pattern-berry-left-12s-16xs9"
        ]
        for name in quirkyNames {
            let input = VisualInput(kind: .video, name: name, ext: "mp4")
            XCTAssertEqual(VisualCatalog.resolve(input), .videoAsset(name: name, ext: "mp4"))
        }
    }

    func testUnknownShaderResolvesGracefully() {
        let input = VisualInput(kind: .shader, name: "futureShader99")
        XCTAssertEqual(VisualCatalog.resolve(input), .unresolved(kind: .shader, name: "futureShader99"))
    }
}
