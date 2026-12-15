import Foundation
import Metal
import CoreGraphics
import ImageIO

/// The Apex Mapper mark as a premultiplied, mipmapped texture, loaded once per device.
enum WatermarkMarkTexture {
    private static let lock = NSLock()
    private static var cache: [UInt64: MTLTexture] = [:]

    static func texture(for device: MTLDevice) -> MTLTexture? {
        lock.lock()
        defer { lock.unlock() }
        if let cached = cache[device.registryID] { return cached }
        // A missing mark falls back to a solid white square, so the watermark never silently vanishes.
        guard let texture = load(device: device) ?? solidFallback(device: device) else { return nil }
        cache[device.registryID] = texture
        return texture
    }

    private static func load(device: MTLDevice) -> MTLTexture? {
        guard let url = Bundle.module.url(forResource: "WatermarkMark", withExtension: "png"),
              let source = CGImageSourceCreateWithURL(url as CFURL, nil),
              let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else {
            return nil
        }
        let width = image.width
        let height = image.height
        var pixels = [UInt8](repeating: 0, count: width * height * 4)
        // Drawing into a premultipliedLast context gives premultiplied RGBA, whatever the PNG holds.
        let drawn = pixels.withUnsafeMutableBytes { raw -> Bool in
            guard let context = CGContext(
                data: raw.baseAddress,
                width: width,
                height: height,
                bitsPerComponent: 8,
                bytesPerRow: width * 4,
                space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            ) else { return false }
            context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
            return true
        }
        guard drawn else { return nil }
        return makeTexture(device: device, width: width, height: height, pixels: pixels)
    }

    private static func solidFallback(device: MTLDevice) -> MTLTexture? {
        makeTexture(device: device, width: 1, height: 1, pixels: [255, 255, 255, 255])
    }

    private static func makeTexture(device: MTLDevice, width: Int, height: Int, pixels: [UInt8]) -> MTLTexture? {
        let desc = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .rgba8Unorm,
            width: width,
            height: height,
            mipmapped: width > 1 || height > 1
        )
        desc.usage = [.shaderRead]
        guard let texture = device.makeTexture(descriptor: desc) else { return nil }
        pixels.withUnsafeBytes { raw in
            guard let base = raw.baseAddress else { return }
            texture.replace(
                region: MTLRegionMake2D(0, 0, width, height),
                mipmapLevel: 0,
                withBytes: base,
                bytesPerRow: width * 4
            )
        }
        // Mipmaps keep the dark grid from shimmering when the mark is drawn small.
        if texture.mipmapLevelCount > 1,
           let queue = device.makeCommandQueue(),
           let commandBuffer = queue.makeCommandBuffer(),
           let blit = commandBuffer.makeBlitCommandEncoder() {
            blit.generateMipmaps(for: texture)
            blit.endEncoding()
            commandBuffer.commit()
            commandBuffer.waitUntilCompleted()
        }
        return texture
    }
}
