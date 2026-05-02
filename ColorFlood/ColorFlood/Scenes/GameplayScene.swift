//
//  GameplayScene.swift
//  ColorFlood
//
//  Created by Hades on 2026/3/16.
//

import SpriteKit

// MARK: - Gameplay Scene
class GameplayScene: SKScene {
    private let gridOrchestrator = GridOrchestrator()
    private var tileNodes: [[ChromaticTileNode]] = []
    private var hueSelectionButtons: [HueSelectionButton] = []

    private var stageConfig: StageConfiguration!
    private var movesLabel: SKLabelNode!
    private var stageLabel: SKLabelNode!
    private var pauseButton: GradientButton!

    private let layoutCalculator = AdaptiveLayoutCalculator.shared
    private let paletteRepo = PaletteRepository.shared

    var onStageComplete: ((Int) -> Void)?
    var onStageFailed: (() -> Void)?
    var onPauseRequested: (() -> Void)?

    // MARK: - Initialization
    func configureStage(_ config: StageConfiguration) {
        self.stageConfig = config
        setupScene()
        initializeGameplay()
    }

    // MARK: - Scene Setup
    private func setupScene() {
        self.backgroundColor = .clear

        // Add gradient background
        addGradientBackground()

        // Setup UI elements
        setupTopBar()
        setupColorSelectors()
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

    private func setupTopBar() {
        let topY = size.height - layoutCalculator.safeAreaInsets.top - 60

        // Stage label
        stageLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        stageLabel.fontSize = layoutCalculator.bodyFontSize()
        stageLabel.fontColor = paletteRepo.textPrimary
        stageLabel.text = "Stage \(stageConfig.stageNumber)"
        stageLabel.position = CGPoint(x: size.width / 2, y: topY)
        stageLabel.verticalAlignmentMode = .center
        addChild(stageLabel)

        // Moves label
        movesLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        movesLabel.fontSize = layoutCalculator.headingFontSize()
        movesLabel.fontColor = paletteRepo.textPrimary
        movesLabel.position = CGPoint(x: size.width / 2, y: topY - 50)
        movesLabel.verticalAlignmentMode = .center
        addChild(movesLabel)

        updateMovesDisplay()

        // Pause button
        pauseButton = GradientButton(
            title: "II",
            width: 60,
            height: 60,
            isPrimary: false
        )
        pauseButton.position = CGPoint(x: size.width - 50, y: topY)
        pauseButton.actionHandler = { [weak self] in
            self?.handlePauseButton()
        }
        addChild(pauseButton)
    }

    private func setupColorSelectors() {
        let buttonSize = layoutCalculator.colorSelectorButtonSize()
        let spacing: CGFloat = 15
        let totalWidth = CGFloat(stageConfig.hueVariety) * buttonSize + CGFloat(stageConfig.hueVariety - 1) * spacing
        let startX = (size.width - totalWidth) / 2 + buttonSize / 2
        let yPosition = layoutCalculator.safeAreaInsets.bottom + 100

        for i in 0..<stageConfig.hueVariety {
            let button = HueSelectionButton(hue: i, size: buttonSize)
            let xPosition = startX + CGFloat(i) * (buttonSize + spacing)
            button.position = CGPoint(x: xPosition, y: yPosition)
            button.name = "hueButton_\(i)"

            button.actionHandler = { [weak self] in
                self?.handleColorSelection(hueIndex: i)
            }

            hueSelectionButtons.append(button)
            addChild(button)
        }
    }

    // MARK: - Gameplay Initialization
    private func initializeGameplay() {
        gridOrchestrator.initializeGrid(
            dimension: stageConfig.gridDimension,
            hueCount: stageConfig.hueVariety,
            maxMoves: stageConfig.maximumMoves
        )

        renderGrid()
        updateColorButtonStates()
    }

    private func renderGrid() {
        // Remove existing tiles
        for row in tileNodes {
            for tile in row {
                tile.removeFromParent()
            }
        }
        tileNodes.removeAll()

        let tileDimension = layoutCalculator.calculateTileDimension(gridSize: stageConfig.gridDimension)
        let gridPosition = layoutCalculator.calculateGridPosition(
            gridSize: stageConfig.gridDimension,
            tileDimension: tileDimension
        )

        for row in 0..<stageConfig.gridDimension {
            var rowNodes: [ChromaticTileNode] = []

            for col in 0..<stageConfig.gridDimension {
                let tile = gridOrchestrator.chromaticGrid[row][col]
                let tileNode = ChromaticTileNode(
                    row: row,
                    column: col,
                    hue: tile.hueIdentifier,
                    size: tileDimension
                )

                // Set territory state
                tileNode.setTerritoryState(tile.belongsToTerritory)

                let xPos = gridPosition.x + CGFloat(col) * tileDimension
                let yPos = gridPosition.y + CGFloat(row) * tileDimension
                tileNode.position = CGPoint(x: xPos, y: yPos)

                addChild(tileNode)
                rowNodes.append(tileNode)
            }

            tileNodes.append(rowNodes)
        }
    }

    // MARK: - Game Logic
    private func handleColorSelection(hueIndex: Int) {
        let currentHue = gridOrchestrator.retrieveCurrentTerritoryHue()
        if hueIndex == currentHue {
            return
        }

        let result = gridOrchestrator.executeColorSelection(hueIndex: hueIndex)

        animateExpansion(changedPositions: result.allChanged, newHue: hueIndex)

        updateMovesDisplay()
        updateColorButtonStates()

        if result.victory {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
                self?.handleVictory()
            }
        } else if gridOrchestrator.remainingMoves <= 0 {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
                self?.handleDefeat()
            }
        }
    }

    private func animateExpansion(changedPositions: Set<CoordinatePosition>, newHue: Int) {
        var delay: TimeInterval = 0

        for position in changedPositions {
            let tileNode = tileNodes[position.row][position.column]
            let tile = gridOrchestrator.chromaticGrid[position.row][position.column]
            tileNode.animateColorTransition(to: newHue, delay: delay, isTerritory: tile.belongsToTerritory)
            delay += 0.02
        }
    }

    private func updateMovesDisplay() {
        movesLabel.text = "\(gridOrchestrator.remainingMoves)"

        if gridOrchestrator.remainingMoves <= 5 {
            movesLabel.fontColor = UIColor(red: 1.0, green: 0.3, blue: 0.3, alpha: 1.0)
        } else {
            movesLabel.fontColor = paletteRepo.textPrimary
        }
    }

    private func updateColorButtonStates() {
        let currentHue = gridOrchestrator.retrieveCurrentTerritoryHue()

        for (index, button) in hueSelectionButtons.enumerated() {
            if index == currentHue {
                button.setDisabledState(true)
                button.setActiveState(false)
            } else {
                button.setDisabledState(false)
                button.setActiveState(false)
            }
        }
    }

    // MARK: - Game End Handlers
    private func handleVictory() {
        let stars = stageConfig.calculateStarRating(movesUsed: gridOrchestrator.movesExecuted)
        showVictoryDialog(stars: stars)
    }

    private func handleDefeat() {
        showDefeatDialog()
    }

    private func showVictoryDialog(stars: Int) {
        let dialog = EnhancedDialogPanel(
            width: layoutCalculator.screenWidth * 0.85,
            height: layoutCalculator.screenHeight * 0.4
        )

        dialog.configureContent(
            title: "Victory!",
            message: "Stage completed!\nMoves: \(gridOrchestrator.movesExecuted)\nStars: \(String(repeating: "⭐", count: stars))"
        )

        dialog.addActionButton(title: "Continue", isPrimary: true) { [weak self] in
            dialog.dismissWithAnimation {
                self?.onStageComplete?(stars)
            }
        }

        dialog.position = CGPoint(x: size.width / 2, y: size.height / 2)
        dialog.zPosition = 1000
        addChild(dialog)
        dialog.presentWithAnimation()
    }

    private func showDefeatDialog() {
        let dialog = EnhancedDialogPanel(
            width: layoutCalculator.screenWidth * 0.85,
            height: layoutCalculator.screenHeight * 0.35
        )

        dialog.configureContent(
            title: "Stage Failed",
            message: "Out of moves!\nTry again?"
        )

        dialog.addActionButton(title: "Retry", isPrimary: true) { [weak self] in
            dialog.dismissWithAnimation {
                self?.initializeGameplay()
            }
        }

        dialog.addActionButton(title: "Exit", isPrimary: false) { [weak self] in
            dialog.dismissWithAnimation {
                self?.onStageFailed?()
            }
        }

        dialog.position = CGPoint(x: size.width / 2, y: size.height / 2)
        dialog.zPosition = 1000
        addChild(dialog)
        dialog.presentWithAnimation()
    }

    private func handlePauseButton() {
        onPauseRequested?()
    }
}
