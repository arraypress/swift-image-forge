//
//  ImageForge+Sheet.swift
//  ImageForge
//
//  Created by David Sherlock on 2026.
//
//  Many stills as one labelled picture — what a person, or an agent handing
//  something to one, looks at instead of twenty files: the frames a render
//  will produce, the people a scan found. Layout is SheetGeometry; the text
//  is the collage's own line drawing.
//

import CoreGraphics
import Foundation

public extension ImageForge {

    /// Draws pictures as one contact sheet, each whole in its cell with its
    /// label underneath.
    ///
    /// ```swift
    /// let sheet = try ImageForge.contactSheet(frames.map { SheetTile(image: $0.image, label: $0.time) })
    /// ```
    ///
    /// - Parameters:
    ///   - tiles: The pictures, in reading order.
    ///   - spec: The layout.
    /// - Returns: The sheet.
    /// - Throws: ``ImageForgeError/emptyResult(_:)`` for no tiles, or when no
    ///   canvas could be made.
    static func contactSheet(_ tiles: [SheetTile], spec: SheetSpec = SheetSpec()) throws -> CGImage {
        guard let first = tiles.first else { throw ImageForgeError.emptyResult("a contact sheet of nothing") }
        let aspect = spec.cellAspect ?? Double(first.image.width) / Double(max(1, first.image.height))
        let layout = SheetGeometry.layout(count: tiles.count, aspect: aspect, spec: spec,
                                          labelled: tiles.contains { $0.label != nil })
        let width = Int(layout.size.width), height = Int(layout.size.height)
        let space = CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB()
        guard let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                      bytesPerRow: 0, space: space,
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else {
            throw ImageForgeError.emptyResult("a \(width)×\(height) contact sheet")
        }
        context.setFillColor(spec.background.cgColor)
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        context.interpolationQuality = .high
        // Top-left origin from here on; each image is flipped back where drawn.
        context.translateBy(x: 0, y: CGFloat(height))
        context.scaleBy(x: 1, y: -1)

        let ink = CGColor(gray: 0.86, alpha: 1)
        for (index, tile) in tiles.enumerated() {
            let rect = SheetGeometry.fit(CGSize(width: tile.image.width, height: tile.image.height),
                                         in: layout.cells[index])
            context.saveGState()
            context.translateBy(x: rect.minX, y: rect.maxY)
            context.scaleBy(x: 1, y: -1)
            context.draw(tile.image, in: CGRect(origin: .zero, size: rect.size))
            context.restoreGState()
            if let label = tile.label {
                CollageRenderer.drawText(label, leadingIn: layout.labels[index].insetBy(dx: 2, dy: 0),
                                         size: CGFloat(spec.labelSize), color: ink, shadow: false, context)
            }
        }
        guard let image = context.makeImage() else { throw ImageForgeError.emptyResult("a contact sheet") }
        return image
    }
}
