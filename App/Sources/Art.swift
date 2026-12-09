import RaceCore
import SpriteKit
import UIKit

/// Numbers written by `art/compose.py assets` next to the images, so code and art share one palette.
struct ArtInfo: Decodable, Sendable {
    struct Layer: Decodable, Sendable {
        let parallax: Double
        /// Scene points between the bottom of the visible area and the layer's base line, camera at rest.
        let baseAboveBottom: Double
        /// Rows of desert floor baked into the strip image under its base line.
        let floorRows: Double
        let floor: [Int]
    }

    /// The colours of one scenery; its images are named with the scenery, as in `backdrop-night`.
    struct Theme: Decodable, Sendable {
        let sand: [[Int]]
        let rock: [[Int]]
        let sky: [Int]
        let sun: [Int]
        let layers: [String: Layer]
    }

    /// The sunset scenery's colours, which the menus, the dashboard and the builder always use.
    let sand: [[Int]]
    let rock: [[Int]]
    let sky: [Int]
    /// The brightest colour of the palette.
    let sun: [Int]
    let rideFrames: Int
    let standFrames: Int
    /// Dashboard colours by name: cream, sand, orange, plum, hot.
    let dash: [String: [Int]]
    let themes: [String: Theme]

    func theme(_ scenery: Scenery) -> Theme {
        guard let theme = themes[scenery.rawValue] ?? themes[Scenery.sunset.rawValue] else {
            fatalError("art.json has no sceneries; run art/compose.py assets")
        }
        return theme
    }

    static let shared: ArtInfo = {
        guard let url = Bundle.main.url(forResource: "art", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let info = try? JSONDecoder().decode(ArtInfo.self, from: data) else {
            fatalError("art.json is missing from the bundle; run art/compose.py assets")
        }
        return info
    }()
}

enum Art {
    /// A bundled image as a pixel-art texture (no smoothing when scaled).
    @MainActor
    static func texture(_ name: String) -> SKTexture {
        let texture = SKTexture(imageNamed: name)
        texture.filteringMode = .nearest
        return texture
    }

    /// A bundled image's pixels as RGBA bytes, top row first; nil when the image is missing.
    static func pixels(_ name: String) -> (width: Int, height: Int, rgba: [UInt8])? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "png"),
              let image = UIImage(contentsOfFile: url.path)?.cgImage else { return nil }
        let width = image.width, height = image.height
        var rgba = [UInt8](repeating: 0, count: width * height * 4)
        let drawn = rgba.withUnsafeMutableBytes { buffer -> Bool in
            guard let context = CGContext(data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8,
                                          bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(),
                                          bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
            context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
            return true
        }
        return drawn ? (width, height, rgba) : nil
    }

    static func colour(_ rgb: [Int]) -> SKColor {
        SKColor(red: CGFloat(rgb[0]) / 255, green: CGFloat(rgb[1]) / 255, blue: CGFloat(rgb[2]) / 255, alpha: 1)
    }
}

extension Scenery {
    /// The scenery's name as the builder shows it.
    var title: String {
        switch self {
        case .sunset: "SUNSET"
        case .flats: "NOON"
        case .twilight: "TWILIGHT"
        case .mesa: "CANYON"
        case .night: "NIGHT"
        }
    }
}
