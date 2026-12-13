import Foundation
import Metal
import OSLog

/// Shared, lazily built render pipeline for `ApexVisualLibrary.metal`.
///
/// The library holds many patterns and takes several times longer to compile than the core
/// shaders, so it is built once per GPU on a background queue instead of during renderer start-up.
/// Live rendering asks without waiting and leaves a slot dark until the pipeline exists.
/// Offscreen rendering (thumbnails, tests) waits for it, so a still is never captured half-built.
final class VisualLibraryPipeline: @unchecked Sendable {
    private enum State {
        case idle
        case building
        case ready(MTLRenderPipelineState)
        case failed(Error)
    }

    private static let log = Logger(subsystem: "com.apexmapper.ios", category: "VisualLibrary")
    private static let registryLock = NSLock()
    private static var registry: [UInt64: VisualLibraryPipeline] = [:]

    /// One pipeline per GPU, shared by every renderer on that device.
    static func shared(for device: MTLDevice) -> VisualLibraryPipeline {
        registryLock.lock()
        defer { registryLock.unlock() }
        if let existing = registry[device.registryID] {
            return existing
        }
        let created = VisualLibraryPipeline(device: device)
        registry[device.registryID] = created
        return created
    }

    /// The text of `ApexVisualLibrary.metal` from the package bundle.
    static func shaderSource() throws -> String {
        guard let url = Bundle.module.url(forResource: "ApexVisualLibrary", withExtension: "metal") else {
            throw NSError(
                domain: "ApexRender",
                code: 2,
                userInfo: [NSLocalizedDescriptionKey: "Missing ApexVisualLibrary.metal in ApexRender bundle"]
            )
        }
        return try String(contentsOf: url, encoding: .utf8)
    }

    /// Compiles `ApexVisualLibrary.metal` for a given Metal device.
    static func makeLibrary(device: MTLDevice) throws -> MTLLibrary {
        try device.makeLibrary(source: shaderSource(), options: MTLCompileOptions())
    }

    private let build: () throws -> MTLRenderPipelineState
    private let condition = NSCondition()
    private var state: State = .idle

    /// - Parameter build: Replaces the real compile. Tests use it to hold a build open or fail it.
    init(device: MTLDevice, build: (() throws -> MTLRenderPipelineState)? = nil) {
        self.build = build ?? { try Self.makePipeline(device: device) }
    }

    /// Starts the background build after `delay` seconds unless something already asked for it.
    /// Renderers call this at start-up so the library is ready before a visual from it is chosen.
    func prewarm(after delay: TimeInterval) {
        DispatchQueue.global(qos: .utility).asyncAfter(deadline: .now() + delay) { [weak self] in
            self?.startBuildIfIdle()
        }
    }

    /// Returns the pipeline once it is built, starting the build on first use.
    /// A failed build is not retried: the same source would fail the same way.
    /// - Parameter wait: `true` blocks until the build finishes. `false` returns `nil` while it runs.
    func pipeline(wait: Bool) -> MTLRenderPipelineState? {
        startBuildIfIdle()
        condition.lock()
        defer { condition.unlock() }
        if wait {
            while case .building = state {
                condition.wait()
            }
        }
        if case .ready(let pipeline) = state {
            return pipeline
        }
        return nil
    }

    /// The error from a failed build, or `nil` while idle, building or ready.
    var buildError: Error? {
        condition.lock()
        defer { condition.unlock() }
        if case .failed(let error) = state {
            return error
        }
        return nil
    }

    private func startBuildIfIdle() {
        condition.lock()
        guard case .idle = state else {
            condition.unlock()
            return
        }
        state = .building
        condition.unlock()

        // Offscreen callers wait on this at user-initiated priority, so the build runs there too.
        DispatchQueue.global(qos: .userInitiated).async { [self] in
            let started = ProcessInfo.processInfo.systemUptime
            let built: State
            do {
                built = .ready(try build())
                let milliseconds = Int(((ProcessInfo.processInfo.systemUptime - started) * 1000).rounded())
                Self.log.notice("Visual library ready after \(milliseconds) ms")
            } catch {
                // The only other sign of a failed build is a slot that never lights up.
                Self.log.error(
                    "Visual library build failed, so its visuals stay dark: \(error.localizedDescription, privacy: .public)"
                )
                built = .failed(error)
            }
            condition.lock()
            state = built
            condition.broadcast()
            condition.unlock()
        }
    }

    private static func makePipeline(device: MTLDevice) throws -> MTLRenderPipelineState {
        let library = try makeLibrary(device: device)
        guard let vertex = library.makeFunction(name: "apex_library_vertex"),
              let fragment = library.makeFunction(name: "apex_library_fragment") else {
            throw NSError(
                domain: "ApexRender",
                code: 3,
                userInfo: [NSLocalizedDescriptionKey: "ApexVisualLibrary.metal is missing its entry points"]
            )
        }
        // Matches the offscreen source textures the procedural pass renders into.
        let descriptor = MTLRenderPipelineDescriptor()
        descriptor.vertexFunction = vertex
        descriptor.fragmentFunction = fragment
        descriptor.colorAttachments[0].pixelFormat = .bgra8Unorm
        return try device.makeRenderPipelineState(descriptor: descriptor)
    }
}
