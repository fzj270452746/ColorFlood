//
//  DifficultyTier.swift
//  ColorFlood
//
//  Created by Hades on 2026/3/16.
//

import Foundation

// MARK: - Difficulty Tier Configuration
enum DifficultyTier: Int, CaseIterable {
    case novice = 0
    case intermediate = 1
    case advanced = 2
    case virtuoso = 3

    var gridDimension: Int {
        switch self {
        case .novice: return 6
        case .intermediate: return 8
        case .advanced: return 10
        case .virtuoso: return 12
        }
    }

    var maximumMoves: Int {
        switch self {
        case .novice: return 20
        case .intermediate: return 25
        case .advanced: return 30
        case .virtuoso: return 35
        }
    }

    var hueVariety: Int {
        switch self {
        case .novice: return 4
        case .intermediate: return 5
        case .advanced: return 6
        case .virtuoso: return 6
        }
    }

    var displayLabel: String {
        switch self {
        case .novice: return "Novice"
        case .intermediate: return "Intermediate"
        case .advanced: return "Advanced"
        case .virtuoso: return "Virtuoso"
        }
    }
}
