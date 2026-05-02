//
//  MainMenuScene.swift
//  ColorFlood
//
//  Created by Hades on 2026/3/16.
//

import SpriteKit

// MARK: - Main Menu Scene
class MainMenuScene: SKScene {
    private let layoutCalculator = AdaptiveLayoutCalculator.shared
    private let paletteRepo = PaletteRepository.shared

    var onPlayTapped: (() -> Void)?
    var onLevelSelectTapped: (() -> Void)?
    var onHowToPlayTapped: (() -> Void)?
    var onRateAppTapped: (() -> Void)?

    override func didMove(to view: SKView) {
        setupScene()
    }

    private func setupScene() {
        self.backgroundColor = .clear

        // Add gradient background
        addGradientBackground()

        // Add animated background tiles
        addAnimatedBackgroundTiles()

        // Add title
        addTitle()

        // Add buttons
        addMenuButtons()

        // Add version label
        addVersionLabel()
    }

    private func addGradientBackground() {
        let gradientTexture = createGradientTexture()
        let background = SKSpriteNode(texture: gradientTexture)
        background.position = CGPoint(x: size.width / 2, y: size.height / 2)
        background.size = size
        background.zPosition = -100
        addChild(background)
    }

    private func createGradientTexture() -> SKTexture {
        let size = CGSize(width: 1, height: 512)
        UIGraphicsBeginImageContext(size)
        guard let context = UIGraphicsGetCurrentContext() else {
            return SKTexture()
        }

        let colors = [paletteRepo.backgroundGradientTop.cgColor, paletteRepo.backgroundGradientBottom.cgColor]
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let gradient = CGGradient(colorsSpace: colorSpace, colors: colors as CFArray, locations: [0.0, 1.0])!

        context.drawLinearGradient(gradient, start: CGPoint(x: 0, y: size.height), end: CGPoint(x: 0, y: 0), options: [])

        let image = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()

        return SKTexture(image: image!)
    }

    private func addAnimatedBackgroundTiles() {
        let tileSize: CGFloat = 40
        let rows = Int(size.height / tileSize) + 2
        let cols = Int(size.width / tileSize) + 2

        for row in 0..<rows {
            for col in 0..<cols {
                let randomHue = Int.random(in: 0..<6)
                let tile = SKShapeNode(rectOf: CGSize(width: tileSize - 2, height: tileSize - 2), cornerRadius: 5)
                tile.fillColor = paletteRepo.retrieveHue(at: randomHue).withAlphaComponent(0.1)
                tile.strokeColor = .clear
                tile.position = CGPoint(x: CGFloat(col) * tileSize, y: CGFloat(row) * tileSize)
                tile.zPosition = -50

                // Add floating animation
                let moveUp = SKAction.moveBy(x: 0, y: 10, duration: Double.random(in: 2.0...4.0))
                let moveDown = moveUp.reversed()
                let sequence = SKAction.sequence([moveUp, moveDown])
                let forever = SKAction.repeatForever(sequence)
                tile.run(forever)

                // Add fade animation
                let fadeOut = SKAction.fadeAlpha(to: 0.05, duration: Double.random(in: 1.5...3.0))
                let fadeIn = SKAction.fadeAlpha(to: 0.15, duration: Double.random(in: 1.5...3.0))
                let fadeSequence = SKAction.sequence([fadeOut, fadeIn])
                let fadeForever = SKAction.repeatForever(fadeSequence)
                tile.run(fadeForever)

                addChild(tile)
            }
        }
    }

    private func addTitle() {
        let titleY = size.height * 0.7

        // Main title
        let titleLabel = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        titleLabel.text = "Color Flood"
        titleLabel.fontSize = layoutCalculator.titleFontSize()
        titleLabel.fontColor = paletteRepo.textPrimary
        titleLabel.position = CGPoint(x: size.width / 2, y: titleY)
        titleLabel.verticalAlignmentMode = .center
        addChild(titleLabel)

        // Subtitle
        let subtitleLabel = SKLabelNode(fontNamed: "AvenirNext-Medium")
        subtitleLabel.text = "Conquer the Grid"
        subtitleLabel.fontSize = layoutCalculator.bodyFontSize()
        subtitleLabel.fontColor = paletteRepo.textSecondary
        subtitleLabel.position = CGPoint(x: size.width / 2, y: titleY - 50)
        subtitleLabel.verticalAlignmentMode = .center
        addChild(subtitleLabel)

        // Add pulsing animation to title
        let scaleUp = SKAction.scale(to: 1.05, duration: 1.0)
        let scaleDown = SKAction.scale(to: 1.0, duration: 1.0)
        let pulse = SKAction.sequence([scaleUp, scaleDown])
        let forever = SKAction.repeatForever(pulse)
        titleLabel.run(forever)
    }

    private func addMenuButtons() {
        let centerY = size.height * 0.45
        let buttonSpacing: CGFloat = 20

        // Play button
        let playButton = GradientButton(
            title: "Play",
            width: layoutCalculator.buttonWidth(),
            height: layoutCalculator.buttonHeight(),
            isPrimary: true
        )
        playButton.position = CGPoint(x: size.width / 2, y: centerY)
        playButton.actionHandler = { [weak self] in
            self?.handlePlayButton()
        }
        addChild(playButton)

        // Level select button
        let levelButton = GradientButton(
            title: "Select Stage",
            width: layoutCalculator.buttonWidth(),
            height: layoutCalculator.buttonHeight(),
            isPrimary: false
        )
        levelButton.position = CGPoint(x: size.width / 2, y: centerY - layoutCalculator.buttonHeight() - buttonSpacing)
        levelButton.actionHandler = { [weak self] in
            self?.handleLevelSelectButton()
        }
        addChild(levelButton)

        // How to Play button
        let howToPlayButton = GradientButton(
            title: "How to Play",
            width: layoutCalculator.buttonWidth(),
            height: layoutCalculator.buttonHeight(),
            isPrimary: false
        )
        howToPlayButton.position = CGPoint(x: size.width / 2, y: centerY - 2 * (layoutCalculator.buttonHeight() + buttonSpacing))
        howToPlayButton.actionHandler = { [weak self] in
            self?.handleHowToPlayButton()
        }
        addChild(howToPlayButton)

        // Rate App button
        let rateButton = GradientButton(
            title: "Rate App",
            width: layoutCalculator.buttonWidth(),
            height: layoutCalculator.buttonHeight(),
            isPrimary: false
        )
        rateButton.position = CGPoint(x: size.width / 2, y: centerY - 3 * (layoutCalculator.buttonHeight() + buttonSpacing))
        rateButton.actionHandler = { [weak self] in
            self?.handleRateAppButton()
        }
        addChild(rateButton)
    }

    private func addVersionLabel() {
        let versionLabel = SKLabelNode(fontNamed: "AvenirNext-Regular")
        versionLabel.text = "v1.0.0"
        versionLabel.fontSize = 12
        versionLabel.fontColor = paletteRepo.textSecondary.withAlphaComponent(0.5)
        versionLabel.position = CGPoint(x: size.width / 2, y: layoutCalculator.safeAreaInsets.bottom + 20)
        versionLabel.verticalAlignmentMode = .center
        addChild(versionLabel)
    }

    // MARK: - Button Handlers
    private func handlePlayButton() {
        onPlayTapped?()
    }

    private func handleLevelSelectButton() {
        onLevelSelectTapped?()
    }

    private func handleHowToPlayButton() {
        onHowToPlayTapped?()
    }

    private func handleRateAppButton() {
        onRateAppTapped?()
    }
}
