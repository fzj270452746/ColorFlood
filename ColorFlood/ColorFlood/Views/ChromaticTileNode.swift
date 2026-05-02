//
//  ChromaticTileNode.swift
//  ColorFlood
//
//  Created by Hades on 2026/3/16.
//

import SpriteKit

// MARK: - Chromatic Tile Node
class ChromaticTileNode: SKShapeNode {
    var rowIndex: Int
    var columnIndex: Int
    var hueIdentifier: Int
    var isTerritory: Bool = false
    private let overlayNode: SKSpriteNode

    init(row: Int, column: Int, hue: Int, size: CGFloat) {
        self.rowIndex = row
        self.columnIndex = column
        self.hueIdentifier = hue
        self.overlayNode = SKSpriteNode(imageNamed: "colors")

        super.init()

        let rect = CGRect(x: 0, y: 0, width: size, height: size)
        self.path = CGPath(roundedRect: rect, cornerWidth: size * 0.15, cornerHeight: size * 0.15, transform: nil)

        overlayNode.size = CGSize(width: size * 0.56, height: size * 0.56)
        overlayNode.position = CGPoint(x: size / 2, y: size / 2)
        overlayNode.zPosition = 1
        overlayNode.alpha = 0.9
        overlayNode.isHidden = true
        addChild(overlayNode)

        updateVisualAppearance()

        self.lineWidth = 2
        self.isUserInteractionEnabled = false
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func updateVisualAppearance() {
        let color = PaletteRepository.shared.retrieveHue(at: hueIdentifier)

        if isTerritory {
            // Territory tiles: full color with black border
            self.fillColor = color
            self.strokeColor = .black
            self.alpha = 1.0
            overlayNode.isHidden = false
        } else {
            // Non-territory tiles: semi-transparent with clear border
            self.fillColor = color
            self.strokeColor = .clear
            self.alpha = 0.6
            overlayNode.isHidden = true
        }
    }

    func setTerritoryState(_ territory: Bool) {
        self.isTerritory = territory
        updateVisualAppearance()
    }

    func animateExpansion() {
        let scaleUp = SKAction.scale(to: 1.15, duration: 0.1)
        let scaleDown = SKAction.scale(to: 1.0, duration: 0.1)
        let sequence = SKAction.sequence([scaleUp, scaleDown])

        self.run(sequence)
    }

    func animateColorTransition(to newHue: Int, delay: TimeInterval = 0, isTerritory: Bool = true) {
        self.hueIdentifier = newHue
        self.isTerritory = isTerritory
        let newColor = PaletteRepository.shared.retrieveHue(at: newHue)

        let wait = SKAction.wait(forDuration: delay)
        let colorChange = SKAction.run { [weak self] in
            guard let self = self else { return }
            self.fillColor = newColor
            if self.isTerritory {
                self.strokeColor = .black
                self.alpha = 1.0
                self.overlayNode.isHidden = false
            } else {
                self.strokeColor = .clear
                self.alpha = 0.6
                self.overlayNode.isHidden = true
            }
        }
        let scale = SKAction.scale(to: 1.1, duration: 0.15)
        let scaleBack = SKAction.scale(to: 1.0, duration: 0.15)

        let sequence = SKAction.sequence([wait, colorChange, scale, scaleBack])
        self.run(sequence)
    }
}
