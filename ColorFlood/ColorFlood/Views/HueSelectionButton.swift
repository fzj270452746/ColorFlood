//
//  HueSelectionButton.swift
//  ColorFlood
//
//  Created by Hades on 2026/3/16.
//

import SpriteKit

// MARK: - Hue Selection Button
class HueSelectionButton: SKNode {
    var hueIdentifier: Int
    private var isCurrentlyActive: Bool = false
    private let buttonShape: SKShapeNode
    private let buttonSize: CGFloat
    var actionHandler: (() -> Void)?

    init(hue: Int, size: CGFloat) {
        self.hueIdentifier = hue
        self.buttonSize = size

        let rect = CGRect(x: -size/2, y: -size/2, width: size, height: size)
        let path = CGPath(roundedRect: rect, cornerWidth: size * 0.2, cornerHeight: size * 0.2, transform: nil)
        buttonShape = SKShapeNode(path: path)

        let color = PaletteRepository.shared.retrieveHue(at: hue)
        buttonShape.fillColor = color
        buttonShape.strokeColor = .white
        buttonShape.lineWidth = 3.0

        super.init()

        self.addChild(buttonShape)
        self.isUserInteractionEnabled = true

        // Add shadow effect
        addGlowEffect()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func addGlowEffect() {
        let glowNode = SKShapeNode(path: buttonShape.path!)
        glowNode.fillColor = .clear
        glowNode.strokeColor = .white
        glowNode.lineWidth = 1.0
        glowNode.alpha = 0.5
        glowNode.setScale(1.1)
        glowNode.zPosition = -1
        buttonShape.addChild(glowNode)
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        animateTapEffect()
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        if let touch = touches.first {
            let location = touch.location(in: self)
            if buttonShape.contains(location) {
                actionHandler?()
            }
        }
    }

    func animateTapEffect() {
        let scaleDown = SKAction.scale(to: 0.85, duration: 0.08)
        let scaleUp = SKAction.scale(to: 1.0, duration: 0.08)
        let sequence = SKAction.sequence([scaleDown, scaleUp])

        self.run(sequence)
    }

    func setActiveState(_ active: Bool) {
        isCurrentlyActive = active

        if active {
            buttonShape.lineWidth = 5.0
            buttonShape.strokeColor = UIColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 1.0)
        } else {
            buttonShape.lineWidth = 3.0
            buttonShape.strokeColor = .white
        }
    }

    func setDisabledState(_ disabled: Bool) {
        if disabled {
            self.alpha = 0.3
            self.isUserInteractionEnabled = false
        } else {
            self.alpha = 1.0
            self.isUserInteractionEnabled = true
        }
    }
}
