//
//  TerritoryExpansionEngine.swift
//  ColorFlood
//
//  Created by Hades on 2026/3/16.
//

import Foundation

// MARK: - Territory Expansion Engine
class TerritoryExpansionEngine {

    // Flood fill algorithm to expand territory
    func executeExpansion(
        grid: inout [[ChromaticTile]],
        targetHue: Int
    ) -> (allChanged: Set<CoordinatePosition>, newlyExpanded: Set<CoordinatePosition>) {
        let gridRows = grid.count
        let gridColumns = grid[0].count

        var allChangedPositions = Set<CoordinatePosition>()
        var newlyExpandedPositions = Set<CoordinatePosition>()
        var explorationQueue: [CoordinatePosition] = []
        var visitedPositions = Set<CoordinatePosition>()

        // Find all current territory tiles
        for row in 0..<gridRows {
            for col in 0..<gridColumns {
                if grid[row][col].belongsToTerritory {
                    let position = CoordinatePosition(row: row, column: col)
                    explorationQueue.append(position)
                    visitedPositions.insert(position)
                    allChangedPositions.insert(position)
                }
            }
        }

        // Change all territory tiles to target hue
        for row in 0..<gridRows {
            for col in 0..<gridColumns {
                if grid[row][col].belongsToTerritory {
                    grid[row][col].hueIdentifier = targetHue
                }
            }
        }

        // BFS to find adjacent tiles with target hue
        while !explorationQueue.isEmpty {
            let currentPosition = explorationQueue.removeFirst()
            let adjacentPositions = retrieveAdjacentPositions(
                position: currentPosition,
                gridRows: gridRows,
                gridColumns: gridColumns
            )

            for adjacentPos in adjacentPositions {
                if !visitedPositions.contains(adjacentPos) {
                    visitedPositions.insert(adjacentPos)

                    let tile = grid[adjacentPos.row][adjacentPos.column]
                    if tile.hueIdentifier == targetHue {
                        grid[adjacentPos.row][adjacentPos.column].belongsToTerritory = true
                        explorationQueue.append(adjacentPos)
                        allChangedPositions.insert(adjacentPos)
                        newlyExpandedPositions.insert(adjacentPos)
                    }
                }
            }
        }

        return (allChangedPositions, newlyExpandedPositions)
    }

    // Check if entire grid is conquered
    func validateVictoryCondition(grid: [[ChromaticTile]]) -> Bool {
        for row in grid {
            for tile in row {
                if !tile.belongsToTerritory {
                    return false
                }
            }
        }
        return true
    }

    // Get adjacent positions (up, down, left, right)
    private func retrieveAdjacentPositions(
        position: CoordinatePosition,
        gridRows: Int,
        gridColumns: Int
    ) -> [CoordinatePosition] {
        var adjacentList: [CoordinatePosition] = []

        let directions = [(-1, 0), (1, 0), (0, -1), (0, 1)]

        for (deltaRow, deltaCol) in directions {
            let newRow = position.row + deltaRow
            let newCol = position.column + deltaCol

            if newRow >= 0 && newRow < gridRows && newCol >= 0 && newCol < gridColumns {
                adjacentList.append(CoordinatePosition(row: newRow, column: newCol))
            }
        }

        return adjacentList
    }
}
