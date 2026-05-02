//
//  StageConfiguration.swift
//  ColorFlood
//
//  Created by Hades on 2026/3/16.
//

import Foundation

// MARK: - Stage Configuration
struct StageConfiguration {
    let stageNumber: Int
    let difficultyTier: DifficultyTier
    let gridDimension: Int
    let hueVariety: Int
    let maximumMoves: Int
    var isUnlocked: Bool
    var achievedStars: Int
    var optimalMoves: Int

    init(stageNumber: Int, difficultyTier: DifficultyTier) {
        self.stageNumber = stageNumber
        self.difficultyTier = difficultyTier
        self.gridDimension = difficultyTier.gridDimension
        self.hueVariety = difficultyTier.hueVariety
        self.maximumMoves = difficultyTier.maximumMoves
        self.isUnlocked = stageNumber == 1
        self.achievedStars = 0
        self.optimalMoves = Int(Double(difficultyTier.maximumMoves) * 0.7)
    }

    func calculateStarRating(movesUsed: Int) -> Int {
        if movesUsed <= optimalMoves {
            return 3
        } else if movesUsed <= Int(Double(maximumMoves) * 0.85) {
            return 2
        } else {
            return 1
        }
    }
}
