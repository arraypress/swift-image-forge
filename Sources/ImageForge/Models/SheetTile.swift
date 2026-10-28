//
//  SheetTile.swift
//  ImageForge
//
//  Created by David Sherlock on 2026.
//

import CoreGraphics

/// One picture on a contact sheet, with the line written under it.
public struct SheetTile: @unchecked Sendable {
    /// The picture, drawn whole inside its cell.
    public var image: CGImage
    /// The line under it — a time, a number, a name; nil for none.
    public var label: String?

    /// - Parameters:
    ///   - image: The picture.
    ///   - label: The line under it.
    public init(image: CGImage, label: String? = nil) {
        self.image = image
        self.label = label
    }
}
