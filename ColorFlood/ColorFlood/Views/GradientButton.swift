//
//  GradientButton.swift
//  ColorFlood
//
//  Created by Hades on 2026/3/16.
//

import SpriteKit

// MARK: - Gradient Button
class GradientButton: SKNode {
    private let backgroundShape: SKShapeNode
    private let titleLabel: SKLabelNode
    private let buttonWidth: CGFloat
    private let buttonHeight: CGFloat

    var actionHandler: (() -> Void)?
    var isEnabled: Bool = true {
        didSet {
            updateEnabledState()
        }
    }

    init(title: String, width: CGFloat, height: CGFloat, isPrimary: Bool = true) {
        self.buttonWidth = width
        self.buttonHeight = height

        // Create rounded rectangle
        let rect = CGRect(x: -width/2, y: -height/2, width: width, height: height)
        let path = CGPath(roundedRect: rect, cornerWidth: height * 0.3, cornerHeight: height * 0.3, transform: nil)
        backgroundShape = SKShapeNode(path: path)

        // Set gradient colors
        if isPrimary {
            backgroundShape.fillColor = PaletteRepository.shared.buttonPrimaryStart
        } else {
            backgroundShape.fillColor = PaletteRepository.shared.buttonSecondaryStart
        }

        backgroundShape.strokeColor = .clear
        backgroundShape.lineWidth = 0

        // Create title label
        titleLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        titleLabel.text = title
        titleLabel.fontSize = AdaptiveLayoutCalculator.shared.buttonFontSize()
        titleLabel.fontColor = .white
        titleLabel.verticalAlignmentMode = .center
        titleLabel.horizontalAlignmentMode = .center
        titleLabel.position = CGPoint(x: 0, y: 0)

        super.init()

        self.addChild(backgroundShape)
        self.addChild(titleLabel)

        self.isUserInteractionEnabled = true

        // Add glow effect
        addGlowEffect()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func addGlowEffect() {
        let glowShape = SKShapeNode(path: backgroundShape.path!)
        glowShape.fillColor = .clear
        glowShape.strokeColor = .white
        glowShape.lineWidth = 2.0
        glowShape.alpha = 0.3
        glowShape.setScale(1.05)
        glowShape.zPosition = -1
        backgroundShape.addChild(glowShape)
    }

    private func updateEnabledState() {
        if isEnabled {
            self.alpha = 1.0
            self.isUserInteractionEnabled = true
        } else {
            self.alpha = 0.5
            self.isUserInteractionEnabled = false
        }
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard isEnabled else { return }
        animateTapDown()
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard isEnabled else { return }
        animateTapUp()

        if let touch = touches.first {
            let location = touch.location(in: self)
            if backgroundShape.contains(location) {
                actionHandler?()
            }
        }
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard isEnabled else { return }
        animateTapUp()
    }

    private func animateTapDown() {
        let scaleDown = SKAction.scale(to: 0.95, duration: 0.1)
        self.run(scaleDown)
    }

    private func animateTapUp() {
        let scaleUp = SKAction.scale(to: 1.0, duration: 0.1)
        self.run(scaleUp)
    }

    func updateTitle(_ newTitle: String) {
        titleLabel.text = newTitle
    }
}
