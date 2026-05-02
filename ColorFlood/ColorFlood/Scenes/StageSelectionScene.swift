//
//  StageSelectionScene.swift
//  ColorFlood
//
//  Created by Hades on 2026/3/16.
//

import SpriteKit

// MARK: - Stage Selection Scene
class StageSelectionScene: SKScene {
    private let layoutCalculator = AdaptiveLayoutCalculator.shared
    private let paletteRepo = PaletteRepository.shared
    private var stageButtons: [StageButton] = []

    var onStageSelected: ((StageConfiguration) -> Void)?
    var onBackTapped: (() -> Void)?

    private let totalStages = 50
    private var scrollNode: SKNode!
    private var contentNode: SKNode!

    override func didMove(to view: SKView) {
        setupScene()
    }

    private func setupScene() {
        self.backgroundColor = .clear

        // Add gradient background
        addGradientBackground()

        // Add title
        addTitle()

        // Add back button
        addBackButton()

        // Add stage grid
        setupStageGrid()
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

    private func addTitle() {
        let titleLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        titleLabel.text = "Select Stage"
        titleLabel.fontSize = layoutCalculator.headingFontSize()
        titleLabel.fontColor = paletteRepo.textPrimary
        titleLabel.position = CGPoint(x: size.width / 2, y: size.height - layoutCalculator.safeAreaInsets.top - 60)
        titleLabel.verticalAlignmentMode = .center
        addChild(titleLabel)
    }

    private func addBackButton() {
        let backButton = GradientButton(
            title: "← Back",
            width: 100,
            height: 50,
            isPrimary: false
        )
        backButton.position = CGPoint(x: 70, y: size.height - layoutCalculator.safeAreaInsets.top - 60)
        backButton.actionHandler = { [weak self] in
            self?.handleBackButton()
        }
        addChild(backButton)
    }

    private func setupStageGrid() {
        scrollNode = SKNode()
        scrollNode.position = CGPoint(x: 0, y: 0)
        addChild(scrollNode)

        contentNode = SKNode()
        scrollNode.addChild(contentNode)

        let buttonSize: CGFloat = layoutCalculator.isIPad ? 100 : 70
        let spacing: CGFloat = layoutCalculator.isIPad ? 25 : 15
        let columns = layoutCalculator.isIPad ? 6 : 4

        let startY = size.height - layoutCalculator.safeAreaInsets.top - 150
        let totalWidth = CGFloat(columns) * buttonSize + CGFloat(columns - 1) * spacing
        let startX = (size.width - totalWidth) / 2 + buttonSize / 2

        for i in 0..<totalStages {
            let row = i / columns
            let col = i % columns

            let stageNumber = i + 1
            let difficulty = determineDifficulty(for: stageNumber)

            // Load progress from persistence
            let progress = PersistenceManager.shared.retrieveStageProgress(stageNumber: stageNumber)
            let isUnlocked = PersistenceManager.shared.isStageUnlocked(stageNumber)

            var stageConfig = StageConfiguration(stageNumber: stageNumber, difficultyTier: difficulty)
            stageConfig.isUnlocked = isUnlocked
            stageConfig.achievedStars = progress.stars

            let button = StageButton(stageConfig: stageConfig, size: buttonSize)
            let xPos = startX + CGFloat(col) * (buttonSize + spacing)
            let yPos = startY - CGFloat(row) * (buttonSize + spacing)
            button.position = CGPoint(x: xPos, y: yPos)

            button.actionHandler = { [weak self] config in
                self?.handleStageSelection(config)
            }

            stageButtons.append(button)
            contentNode.addChild(button)
        }
    }

    private func determineDifficulty(for stageNumber: Int) -> DifficultyTier {
        if stageNumber <= 10 {
            return .novice
        } else if stageNumber <= 25 {
            return .intermediate
        } else if stageNumber <= 40 {
            return .advanced
        } else {
            return .virtuoso
        }
    }

    private func handleStageSelection(_ config: StageConfiguration) {
        guard config.isUnlocked else { return }
        onStageSelected?(config)
    }

    private func handleBackButton() {
        onBackTapped?()
    }
}

// MARK: - Stage Button
class StageButton: SKNode {
    private let backgroundShape: SKShapeNode
    private let stageLabel: SKLabelNode
    private let starsContainer: SKNode
    private let lockIcon: SKLabelNode

    private let stageConfig: StageConfiguration
    var actionHandler: ((StageConfiguration) -> Void)?

    init(stageConfig: StageConfiguration, size: CGFloat) {
        self.stageConfig = stageConfig

        // Background
        let rect = CGRect(x: -size/2, y: -size/2, width: size, height: size)
        let path = CGPath(roundedRect: rect, cornerWidth: size * 0.2, cornerHeight: size * 0.2, transform: nil)
        backgroundShape = SKShapeNode(path: path)

        if stageConfig.isUnlocked {
            backgroundShape.fillColor = PaletteRepository.shared.panelBackground
            backgroundShape.strokeColor = PaletteRepository.shared.buttonPrimaryStart
        } else {
            backgroundShape.fillColor = UIColor(white: 0.9, alpha: 0.5)
            backgroundShape.strokeColor = UIColor(white: 0.7, alpha: 1.0)
        }
        backgroundShape.lineWidth = 2.0

        // Stage number label
        stageLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        stageLabel.text = "\(stageConfig.stageNumber)"
        stageLabel.fontSize = size * 0.35
        stageLabel.fontColor = PaletteRepository.shared.textPrimary
        stageLabel.verticalAlignmentMode = .center
        stageLabel.position = CGPoint(x: 0, y: size * 0.1)

        // Stars container
        starsContainer = SKNode()
        starsContainer.position = CGPoint(x: 0, y: -size * 0.3)

        // Lock icon
        lockIcon = SKLabelNode(fontNamed: "AvenirNext-Bold")
        lockIcon.text = "LOCK"
        lockIcon.fontSize = size * 0.16
        lockIcon.fontColor = PaletteRepository.shared.textSecondary
        lockIcon.verticalAlignmentMode = .center
        lockIcon.position = CGPoint(x: 0, y: 0)
        lockIcon.isHidden = stageConfig.isUnlocked

        super.init()

        self.addChild(backgroundShape)
        self.addChild(stageLabel)
        self.addChild(starsContainer)
        self.addChild(lockIcon)

        if stageConfig.isUnlocked {
            self.isUserInteractionEnabled = true
            stageLabel.isHidden = false
            displayStars()
        } else {
            self.isUserInteractionEnabled = false
            stageLabel.isHidden = true
        }
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func displayStars() {
        let starSize: CGFloat = 12
        let starSpacing: CGFloat = 5

        for i in 0..<3 {
            let star = SKLabelNode(text: i < stageConfig.achievedStars ? "★" : "☆")
            star.fontSize = starSize
            star.fontColor = UIColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 1.0)
            star.verticalAlignmentMode = .center
            star.position = CGPoint(x: CGFloat(i - 1) * (starSize + starSpacing), y: 0)
            starsContainer.addChild(star)
        }
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard stageConfig.isUnlocked else { return }
        let scaleDown = SKAction.scale(to: 0.9, duration: 0.1)
        self.run(scaleDown)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard stageConfig.isUnlocked else { return }
        let scaleUp = SKAction.scale(to: 1.0, duration: 0.1)
        self.run(scaleUp)

        if let touch = touches.first {
            let location = touch.location(in: self)
            if backgroundShape.contains(location) {
                actionHandler?(stageConfig)
            }
        }
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard stageConfig.isUnlocked else { return }
        let scaleUp = SKAction.scale(to: 1.0, duration: 0.1)
        self.run(scaleUp)
    }
}
