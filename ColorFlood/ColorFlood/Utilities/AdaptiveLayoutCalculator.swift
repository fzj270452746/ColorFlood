//
//  AdaptiveLayoutCalculator.swift
//  ColorFlood
//
//  Created by Hades on 2026/3/16.
//

import UIKit

// MARK: - Adaptive Layout Calculator
class AdaptiveLayoutCalculator {
    static let shared = AdaptiveLayoutCalculator()

    private init() {}

    var screenWidth: CGFloat {
        return UIScreen.main.bounds.width
    }

    var screenHeight: CGFloat {
        return UIScreen.main.bounds.height
    }

    var isIPad: Bool {
        return UIDevice.current.userInterfaceIdiom == .pad
    }

    var safeAreaInsets: UIEdgeInsets {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first {
            return window.safeAreaInsets
        }
        return .zero
    }

    // Calculate tile size based on screen and grid dimension
    func calculateTileDimension(gridSize: Int) -> CGFloat {
        let availableWidth = screenWidth * 0.9
        let availableHeight = screenHeight * 0.5

        let maxTileWidth = availableWidth / CGFloat(gridSize)
        let maxTileHeight = availableHeight / CGFloat(gridSize)

        let tileSize = min(maxTileWidth, maxTileHeight) - 2.0

        return max(tileSize, 20.0)
    }

    // Calculate grid position
    func calculateGridPosition(gridSize: Int, tileDimension: CGFloat) -> CGPoint {
        let totalGridWidth = CGFloat(gridSize) * tileDimension
        let totalGridHeight = CGFloat(gridSize) * tileDimension

        // Reserve space for top bar and bottom color buttons
        let topReserved: CGFloat = 140 + safeAreaInsets.top
        let bottomReserved: CGFloat = 160 + safeAreaInsets.bottom
        let availableHeight = screenHeight - topReserved - bottomReserved

        let x = (screenWidth - totalGridWidth) / 2.0
        let y = bottomReserved + (availableHeight - totalGridHeight) / 2.0

        return CGPoint(x: x, y: y)
    }

    // Font sizes
    func titleFontSize() -> CGFloat {
        return isIPad ? 48.0 : 36.0
    }

    func headingFontSize() -> CGFloat {
        return isIPad ? 30.0 : 22.0
    }

    func bodyFontSize() -> CGFloat {
        return isIPad ? 22.0 : 16.0
    }

    func buttonFontSize() -> CGFloat {
        return isIPad ? 24.0 : 18.0
    }

    // Button dimensions
    func buttonWidth() -> CGFloat {
        return isIPad ? 280.0 : 200.0
    }

    func buttonHeight() -> CGFloat {
        return isIPad ? 70.0 : 50.0
    }

    // Color selector button size
    func colorSelectorButtonSize() -> CGFloat {
        return isIPad ? 70.0 : 50.0
    }
}
