//
//  SheetGeometry.swift
//  ImageForge
//
//  Created by David Sherlock on 2026.
//
//  Where a contact sheet's tiles go — arithmetic only, so it is tested
//  without drawing. Top-left origin, like every rectangle this library
//  reports.
//

import CoreGraphics

/// A contact sheet's layout.
enum SheetGeometry {

    /// The planned sheet.
    struct Layout: Equatable {
        /// The canvas, in pixels.
        let size: CGSize
        /// Each tile's cell, in order.
        let cells: [CGRect]
        /// Each tile's label band, under its cell.
        let labels: [CGRect]
    }

    /// The band a label sits in: the type size and room for descenders.
    static func labelHeight(_ spec: SheetSpec) -> Int {
        spec.labelSize * 7 / 4
    }

    /// Lays out `count` tiles.
    ///
    /// - Parameters:
    ///   - count: How many tiles.
    ///   - aspect: Width over height of every cell.
    ///   - spec: The sheet.
    ///   - labelled: Whether any tile has a label; without one there is no band.
    static func layout(count: Int, aspect: Double, spec: SheetSpec, labelled: Bool) -> Layout {
        let columns = max(1, min(spec.columns, count))
        let rows = (count + columns - 1) / columns
        let cellWidth = spec.cellWidth
        let cellHeight = max(1, Int((Double(cellWidth) / max(aspect, 0.01)).rounded()))
        let band = labelled ? labelHeight(spec) : 0
        let width = columns * cellWidth + (columns + 1) * spec.gap
        let height = rows * (cellHeight + band) + (rows + 1) * spec.gap
        var cells: [CGRect] = []
        var labels: [CGRect] = []
        for index in 0..<count {
            let x = spec.gap + (index % columns) * (cellWidth + spec.gap)
            let y = spec.gap + (index / columns) * (cellHeight + band + spec.gap)
            cells.append(CGRect(x: x, y: y, width: cellWidth, height: cellHeight))
            labels.append(CGRect(x: x, y: y + cellHeight, width: cellWidth, height: band))
        }
        return Layout(size: CGSize(width: width, height: height), cells: cells, labels: labels)
    }

    /// A picture fitted whole inside a cell, centred.
    static func fit(_ size: CGSize, in cell: CGRect) -> CGRect {
        guard size.width > 0, size.height > 0 else { return cell }
        let scale = min(cell.width / size.width, cell.height / size.height)
        let drawn = CGSize(width: size.width * scale, height: size.height * scale)
        return CGRect(x: cell.minX + (cell.width - drawn.width) / 2,
                      y: cell.minY + (cell.height - drawn.height) / 2,
                      width: drawn.width, height: drawn.height)
    }
}
