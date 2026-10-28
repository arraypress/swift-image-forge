//
//  SheetSpec.swift
//  ImageForge
//
//  Created by David Sherlock on 2026.
//

/// How a contact sheet is laid out.
public struct SheetSpec: Sendable, Equatable {
    /// Tiles across; fewer tiles than this make a narrower sheet.
    public var columns: Int
    /// The width of one cell, in pixels.
    public var cellWidth: Int
    /// Width over height of every cell; nil takes the first tile's shape.
    public var cellAspect: Double?
    /// The space between and around cells, in pixels.
    public var gap: Int
    /// The label's type size, in pixels.
    public var labelSize: Int
    /// What sits behind the tiles. Dark by default: stills are usually
    /// lighter than the page, and a pale page runs them into each other.
    public var background: ForgeColor

    /// - Parameters:
    ///   - columns: Tiles across.
    ///   - cellWidth: The width of one cell, in pixels.
    ///   - cellAspect: Width over height of every cell; nil takes the first tile's.
    ///   - gap: The space between and around cells, in pixels.
    ///   - labelSize: The label's type size, in pixels.
    ///   - background: What sits behind the tiles.
    public init(columns: Int = 4, cellWidth: Int = 360, cellAspect: Double? = nil, gap: Int = 12,
                labelSize: Int = 16, background: ForgeColor = ForgeColor(red: 0.12, green: 0.12, blue: 0.125)) {
        self.columns = columns
        self.cellWidth = cellWidth
        self.cellAspect = cellAspect
        self.gap = gap
        self.labelSize = labelSize
        self.background = background
    }
}
