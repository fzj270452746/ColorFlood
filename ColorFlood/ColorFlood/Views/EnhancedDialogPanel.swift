//
//  EnhancedDialogPanel.swift
//  ColorFlood
//
//  Created by Hades on 2026/3/16.
//

import SpriteKit

// MARK: - Enhanced Dialog Panel
class EnhancedDialogPanel: SKNode {
    private let backgroundPanel: SKShapeNode
    private let titleLabel: SKLabelNode
    private let messageLabel: SKLabelNode
    private var actionButtons: [GradientButton] = []

    private let panelWidth: CGFloat
    private let panelHeight: CGFloat

    init(width: CGFloat, height: CGFloat) {
        self.panelWidth = width
        self.panelHeight = height

        // Create background panel with rounded corners
        let rect = CGRect(x: -width/2, y: -height/2, width: width, height: height)
        let path = CGPath(roundedRect: rect, cornerWidth: 20, cornerHeight: 20, transform: nil)
        backgroundPanel = SKShapeNode(path: path)
        backgroundPanel.fillColor = PaletteRepository.shared.panelBackground
        backgroundPanel.strokeColor = UIColor(white: 0.9, alpha: 1.0)
        backgroundPanel.lineWidth = 2.0

        // Title label
        titleLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        titleLabel.fontSize = AdaptiveLayoutCalculator.shared.headingFontSize()
        titleLabel.fontColor = PaletteRepository.shared.textPrimary
        titleLabel.position = CGPoint(x: 0, y: height/2 - 60)
        titleLabel.verticalAlignmentMode = .center

        // Message label
        messageLabel = SKLabelNode(fontNamed: "AvenirNext-Medium")
        messageLabel.fontSize = AdaptiveLayoutCalculator.shared.bodyFontSize()
        messageLabel.fontColor = PaletteRepository.shared.textSecondary
        messageLabel.position = CGPoint(x: 0, y: 20)
        messageLabel.verticalAlignmentMode = .center
        messageLabel.numberOfLines = 0
        messageLabel.preferredMaxLayoutWidth = width * 0.8

        super.init()

        self.addChild(backgroundPanel)
        self.addChild(titleLabel)
        self.addChild(messageLabel)

        // Add decorative elements
        addDecorativeElements()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func addDecorativeElements() {
        // Top accent bar
        let accentBar = SKShapeNode(rectOf: CGSize(width: panelWidth * 0.3, height: 4), cornerRadius: 2)
        accentBar.fillColor = PaletteRepository.shared.buttonPrimaryStart
        accentBar.strokeColor = .clear
        accentBar.position = CGPoint(x: 0, y: panelHeight/2 - 20)
        backgroundPanel.addChild(accentBar)
    }

    func configureContent(title: String, message: String) {
        titleLabel.text = title
        messageLabel.text = message
    }

    func addActionButton(title: String, isPrimary: Bool = true, action: @escaping () -> Void) {
        let buttonWidth = AdaptiveLayoutCalculator.shared.buttonWidth() * 0.8
        let buttonHeight = AdaptiveLayoutCalculator.shared.buttonHeight() * 0.9

        let button = GradientButton(
            title: title,
            width: buttonWidth,
            height: buttonHeight,
            isPrimary: isPrimary
        )

        button.actionHandler = action

        let buttonSpacing: CGFloat = 20
        let totalButtons = actionButtons.count + 1
        let startY = -panelHeight/2 + 80

        // Position buttons
        if totalButtons == 1 {
            button.position = CGPoint(x: 0, y: startY)
        } else {
            let totalWidth = CGFloat(totalButtons) * buttonWidth + CGFloat(totalButtons - 1) * buttonSpacing
            let startX = -totalWidth / 2 + buttonWidth / 2

            for (index, existingButton) in actionButtons.enumerated() {
                let xPos = startX + CGFloat(index) * (buttonWidth + buttonSpacing)
                existingButton.position = CGPoint(x: xPos, y: startY)
            }

            let xPos = startX + CGFloat(totalButtons - 1) * (buttonWidth + buttonSpacing)
            button.position = CGPoint(x: xPos, y: startY)
        }

        actionButtons.append(button)
        self.addChild(button)
    }

    func presentWithAnimation() {
        self.alpha = 0
        self.setScale(0.8)

        let fadeIn = SKAction.fadeIn(withDuration: 0.2)
        let scaleUp = SKAction.scale(to: 1.0, duration: 0.3)
        scaleUp.timingMode = .easeOut

        let group = SKAction.group([fadeIn, scaleUp])
        self.run(group)
    }

    func dismissWithAnimation(completion: @escaping () -> Void) {
        let fadeOut = SKAction.fadeOut(withDuration: 0.2)
        let scaleDown = SKAction.scale(to: 0.8, duration: 0.2)
        let group = SKAction.group([fadeOut, scaleDown])

        let remove = SKAction.run {
            completion()
            self.removeFromParent()
        }

        let sequence = SKAction.sequence([group, remove])
        self.run(sequence)
    }
}
