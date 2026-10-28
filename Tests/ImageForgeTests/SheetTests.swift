//
//  SheetTests.swift
//  ImageForge
//
//  Created by David Sherlock on 2026.
//
//  The contact sheet's arithmetic — cells that never overlap, exact gaps,
//  a short sheet for few tiles — and one sheet read back pixel by pixel,
//  which is how an upside-down tile or a stretched one gets caught.
//

import CoreGraphics
import XCTest
@testable import ImageForge

final class SheetTests: XCTestCase {

    func testCellsKeepExactGapsAndNeverOverlap() {
        let spec = SheetSpec(columns: 3, cellWidth: 100, gap: 10, labelSize: 16)
        let layout = SheetGeometry.layout(count: 7, aspect: 2, spec: spec, labelled: true)
        XCTAssertEqual(layout.cells.count, 7)
        XCTAssertEqual(layout.cells[0], CGRect(x: 10, y: 10, width: 100, height: 50))
        XCTAssertEqual(layout.cells[1].minX - layout.cells[0].maxX, 10)
        // The next row starts a label band and a gap below the first.
        XCTAssertEqual(layout.cells[3].minY, 10 + 50 + 28 + 10)
        XCTAssertEqual(layout.size, CGSize(width: 3 * 100 + 4 * 10, height: 3 * (50 + 28) + 4 * 10))
        for (i, a) in layout.cells.enumerated() {
            for b in layout.cells[(i + 1)...] { XCTAssertFalse(a.intersects(b)) }
            XCTAssertFalse(a.intersects(layout.labels[i]))
        }
    }

    func testFewTilesMakeANarrowSheetAndNoLabelsNoBand() {
        let layout = SheetGeometry.layout(count: 2, aspect: 1, spec: SheetSpec(columns: 4, cellWidth: 50, gap: 5),
                                          labelled: false)
        XCTAssertEqual(layout.size, CGSize(width: 2 * 50 + 3 * 5, height: 50 + 2 * 5))
    }

    func testATileIsFittedWholeAndCentred() {
        let rect = SheetGeometry.fit(CGSize(width: 200, height: 100), in: CGRect(x: 0, y: 0, width: 100, height: 100))
        XCTAssertEqual(rect, CGRect(x: 0, y: 25, width: 100, height: 50))
    }

    func testTilesAreDrawnUprightInReadingOrder() throws {
        // Red over blue: an upside-down tile would read blue at the top.
        let tile = TestImages.make([[.red, .red], [.blue, .blue]])
        let green = TestImages.solid(.green, width: 2, height: 2)
        let spec = SheetSpec(columns: 2, cellWidth: 40, cellAspect: 1, gap: 10)
        let sheet = try ImageForge.contactSheet([SheetTile(image: tile), SheetTile(image: green)], spec: spec)
        XCTAssertEqual(sheet.width, 2 * 40 + 3 * 10)
        XCTAssertEqual(sheet.height, 40 + 2 * 10)
        XCTAssertTrue(TestImages.pixel(sheet, x: 30, y: 15).isClose(to: .red, tolerance: 30))
        XCTAssertTrue(TestImages.pixel(sheet, x: 30, y: 45).isClose(to: .blue, tolerance: 30))
        XCTAssertTrue(TestImages.pixel(sheet, x: 80, y: 30).isClose(to: .green, tolerance: 30))
        XCTAssertFalse(TestImages.pixel(sheet, x: 5, y: 5).isClose(to: .red, tolerance: 30), "the gap is background")
    }

    func testNothingToDrawIsRefused() {
        XCTAssertThrowsError(try ImageForge.contactSheet([]))
    }
}
