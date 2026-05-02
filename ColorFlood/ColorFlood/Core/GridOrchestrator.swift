//
//  GridOrchestrator.swift
//  ColorFlood
//
//  Created by Hades on 2026/3/16.
//

import Foundation

// MARK: - Grid Orchestrator
class GridOrchestrator {
    private let expansionEngine = TerritoryExpansionEngine()

    var chromaticGrid: [[ChromaticTile]] = []
    var gridDimension: Int = 0
    var hueVariety: Int = 0
    var remainingMoves: Int = 0
    var maximumMoves: Int = 0
    var movesExecuted: Int = 0

    // Initialize grid with random colors
    func initializeGrid(dimension: Int, hueCount: Int, maxMoves: Int) {
        self.gridDimension = dimension
        self.hueVariety = hueCount
        self.maximumMoves = maxMoves
        self.remainingMoves = maxMoves
        self.movesExecuted = 0

        chromaticGrid = []

        for row in 0..<dimension {
            var rowTiles: [ChromaticTile] = []
            for col in 0..<dimension {
                let randomHue = Int.random(in: 0..<hueCount)
                var tile = ChromaticTile(row: row, column: col, hue: randomHue)

                // Top-left corner is initial territory
                if row == 0 && col == 0 {
                    tile.belongsToTerritory = true
                }

                rowTiles.append(tile)
            }
            chromaticGrid.append(rowTiles)
        }

        // Expand initial territory
        let initialHue = chromaticGrid[0][0].hueIdentifier
        _ = expansionEngine.executeExpansion(grid: &chromaticGrid, targetHue: initialHue)
    }

    // Execute color selection
    func executeColorSelection(hueIndex: Int) -> (allChanged: Set<CoordinatePosition>, victory: Bool) {
        guard remainingMoves > 0 else {
            return (Set<CoordinatePosition>(), false)
        }

        // Don't allow selecting current territory color
        let currentHue = chromaticGrid[0][0].hueIdentifier
        if hueIndex == currentHue {
            return (Set<CoordinatePosition>(), false)
        }

        remainingMoves -= 1
        movesExecuted += 1

        let result = expansionEngine.executeExpansion(
            grid: &chromaticGrid,
            targetHue: hueIndex
        )

        let isVictory = expansionEngine.validateVictoryCondition(grid: chromaticGrid)

        return (result.allChanged, isVictory)
    }

    // Get current territory color
    func retrieveCurrentTerritoryHue() -> Int {
        return chromaticGrid[0][0].hueIdentifier
    }

    // Check if game is over
    func isGameTerminated() -> Bool {
        return remainingMoves <= 0 || expansionEngine.validateVictoryCondition(grid: chromaticGrid)
    }
}
