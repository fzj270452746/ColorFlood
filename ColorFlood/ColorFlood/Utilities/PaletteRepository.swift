//
//  PaletteRepository.swift
//  ColorFlood
//
//  Created by Hades on 2026/3/16.
//

import UIKit

// MARK: - Palette Repository
class PaletteRepository {
    static let shared = PaletteRepository()

    private init() {}

    // Vibrant gradient color palette
    let chromaticSpectrum: [UIColor] = [
        UIColor(red: 1.0, green: 0.23, blue: 0.19, alpha: 1.0),      // Crimson
        UIColor(red: 0.20, green: 0.60, blue: 0.86, alpha: 1.0),     // Azure
        UIColor(red: 1.0, green: 0.80, blue: 0.0, alpha: 1.0),       // Amber
        UIColor(red: 0.30, green: 0.85, blue: 0.39, alpha: 1.0),     // Emerald
        UIColor(red: 0.61, green: 0.35, blue: 0.71, alpha: 1.0),     // Violet
        UIColor(red: 1.0, green: 0.50, blue: 0.0, alpha: 1.0)        // Tangerine
    ]

    // Background gradients
    let backgroundGradientTop = UIColor(red: 0.95, green: 0.85, blue: 1.0, alpha: 1.0)
    let backgroundGradientBottom = UIColor(red: 0.85, green: 0.95, blue: 1.0, alpha: 1.0)

    // UI element colors
    let buttonPrimaryStart = UIColor(red: 0.40, green: 0.70, blue: 1.0, alpha: 1.0)
    let buttonPrimaryEnd = UIColor(red: 0.20, green: 0.50, blue: 0.90, alpha: 1.0)

    let buttonSecondaryStart = UIColor(red: 0.90, green: 0.50, blue: 0.90, alpha: 1.0)
    let buttonSecondaryEnd = UIColor(red: 0.70, green: 0.30, blue: 0.80, alpha: 1.0)

    let panelBackground = UIColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 0.95)
    let textPrimary = UIColor(red: 0.2, green: 0.2, blue: 0.3, alpha: 1.0)
    let textSecondary = UIColor(red: 0.5, green: 0.5, blue: 0.6, alpha: 1.0)

    func retrieveHue(at index: Int) -> UIColor {
        guard index >= 0 && index < chromaticSpectrum.count else {
            return chromaticSpectrum[0]
        }
        return chromaticSpectrum[index]
    }
}
