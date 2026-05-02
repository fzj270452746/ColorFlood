//
//  PersistenceManager.swift
//  ColorFlood
//
//  Created by Hades on 2026/3/16.
//

import Foundation

// MARK: - Persistence Manager
class PersistenceManager {
    static let shared = PersistenceManager()

    private let userDefaults = UserDefaults.standard
    private let stageProgressKey = "stageProgressData"
    private let highestUnlockedKey = "highestUnlockedStage"

    private init() {}

    // Save stage progress
    func saveStageProgress(stageNumber: Int, stars: Int, movesUsed: Int) {
        var progressData = retrieveAllProgress()

        let stageKey = "stage_\(stageNumber)"
        progressData[stageKey] = [
            "stars": stars,
            "movesUsed": movesUsed,
            "completed": true
        ]

        userDefaults.set(progressData, forKey: stageProgressKey)

        // Unlock next stage
        let currentHighest = retrieveHighestUnlockedStage()
        if stageNumber >= currentHighest {
            saveHighestUnlockedStage(stageNumber + 1)
        }
    }

    // Retrieve stage progress
    func retrieveStageProgress(stageNumber: Int) -> (stars: Int, movesUsed: Int, completed: Bool) {
        let progressData = retrieveAllProgress()
        let stageKey = "stage_\(stageNumber)"

        if let stageData = progressData[stageKey] as? [String: Any],
           let stars = stageData["stars"] as? Int,
           let movesUsed = stageData["movesUsed"] as? Int,
           let completed = stageData["completed"] as? Bool {
            return (stars, movesUsed, completed)
        }

        return (0, 0, false)
    }

    // Retrieve all progress
    private func retrieveAllProgress() -> [String: Any] {
        return userDefaults.dictionary(forKey: stageProgressKey) ?? [:]
    }

    // Save highest unlocked stage
    private func saveHighestUnlockedStage(_ stageNumber: Int) {
        userDefaults.set(stageNumber, forKey: highestUnlockedKey)
    }

    // Retrieve highest unlocked stage
    func retrieveHighestUnlockedStage() -> Int {
        let highest = userDefaults.integer(forKey: highestUnlockedKey)
        return highest == 0 ? 1 : highest
    }

    // Check if stage is unlocked
    func isStageUnlocked(_ stageNumber: Int) -> Bool {
        return stageNumber <= retrieveHighestUnlockedStage()
    }

    // Reset all progress
    func resetAllProgress() {
        userDefaults.removeObject(forKey: stageProgressKey)
        userDefaults.removeObject(forKey: highestUnlockedKey)
    }
}
