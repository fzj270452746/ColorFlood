//
//  ChromaticTile.swift
//  ColorFlood
//
//  Created by Hades on 2026/3/16.
//

import Foundation
import SpriteKit

// MARK: - Chromatic Tile Model
struct ChromaticTile {
    let rowIndex: Int
    let columnIndex: Int
    var hueIdentifier: Int
    var belongsToTerritory: Bool = false

    init(row: Int, column: Int, hue: Int) {
        self.rowIndex = row
        self.columnIndex = column
        self.hueIdentifier = hue
    }
}

// MARK: - Coordinate Position
struct CoordinatePosition: Hashable {
    let row: Int
    let column: Int

    func hash(into hasher: inout Hasher) {
        hasher.combine(row)
        hasher.combine(column)
    }

    static func == (lhs: CoordinatePosition, rhs: CoordinatePosition) -> Bool {
        return lhs.row == rhs.row && lhs.column == rhs.column
    }
}
