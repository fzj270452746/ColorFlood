//
//  AudioManager.swift
//  ColorFlood
//
//  Created by Hades on 2026/3/16.
//

import AVFoundation
import SpriteKit

// MARK: - Audio Manager
class AudioManager {
    static let shared = AudioManager()

    private var isSoundEnabled: Bool = true
    private var isMusicEnabled: Bool = true

    private init() {
        loadSettings()
    }

    // Play sound effect
    func playTapSound() {
        guard isSoundEnabled else { return }
        // Using system sound for tap
        AudioServicesPlaySystemSound(1104)
    }

    func playExpansionSound() {
        guard isSoundEnabled else { return }
        AudioServicesPlaySystemSound(1105)
    }

    func playVictorySound() {
        guard isSoundEnabled else { return }
        AudioServicesPlaySystemSound(1025)
    }

    func playFailureSound() {
        guard isSoundEnabled else { return }
        AudioServicesPlaySystemSound(1053)
    }

    func playButtonSound() {
        guard isSoundEnabled else { return }
        AudioServicesPlaySystemSound(1104)
    }

    // Settings
    func toggleSound() {
        isSoundEnabled.toggle()
        saveSettings()
    }

    func toggleMusic() {
        isMusicEnabled.toggle()
        saveSettings()
    }

    private func saveSettings() {
        UserDefaults.standard.set(isSoundEnabled, forKey: "soundEnabled")
        UserDefaults.standard.set(isMusicEnabled, forKey: "musicEnabled")
    }

    private func loadSettings() {
        isSoundEnabled = UserDefaults.standard.bool(forKey: "soundEnabled")
        isMusicEnabled = UserDefaults.standard.bool(forKey: "musicEnabled")

        // Default to true if first launch
        if !UserDefaults.standard.bool(forKey: "hasLaunchedBefore") {
            isSoundEnabled = true
            isMusicEnabled = true
            UserDefaults.standard.set(true, forKey: "hasLaunchedBefore")
            saveSettings()
        }
    }
}
