//
//  GameCoordinator.swift
//  ColorFlood
//
//  Created by Hades on 2026/3/16.
//

import SpriteKit
import UIKit

// MARK: - Game Coordinator
class GameCoordinator {
    private weak var viewController: GameViewController?
    private var currentScene: SKScene?

    init(viewController: GameViewController) {
        self.viewController = viewController
    }

    // Start game flow
    func startGameFlow() {
        presentMainMenu()
    }

    // Present main menu
    func presentMainMenu() {
        guard let view = viewController?.skView else { return }

        let scene = MainMenuScene(size: view.bounds.size)
        scene.scaleMode = .aspectFill

        scene.onPlayTapped = { [weak self] in
            self?.startFirstStage()
        }

        scene.onLevelSelectTapped = { [weak self] in
            self?.presentStageSelection()
        }

        scene.onHowToPlayTapped = { [weak self] in
            self?.presentHowToPlay()
        }

        scene.onRateAppTapped = { [weak self] in
            self?.presentRateApp()
        }

        transitionToScene(scene)
    }

    // Present stage selection
    func presentStageSelection() {
        guard let viewController = viewController else { return }

        let stageSelectionVC = StageSelectionViewController()
        stageSelectionVC.modalPresentationStyle = .fullScreen

        stageSelectionVC.onStageSelected = { [weak self] config in
            viewController.dismiss(animated: true) {
                self?.startStage(config)
            }
        }

        stageSelectionVC.onBackTapped = { [weak self] in
            viewController.dismiss(animated: true) {
                self?.presentMainMenu()
            }
        }

        viewController.present(stageSelectionVC, animated: true)
    }

    // Start first stage
    private func startFirstStage() {
        let config = StageConfiguration(stageNumber: 1, difficultyTier: .novice)
        startStage(config)
    }

    // Start specific stage
    func startStage(_ config: StageConfiguration) {
        guard let view = viewController?.skView else { return }

        let scene = GameplayScene(size: view.bounds.size)
        scene.scaleMode = .aspectFill

        var mutableConfig = config
        let progress = PersistenceManager.shared.retrieveStageProgress(stageNumber: config.stageNumber)
        mutableConfig.achievedStars = progress.stars
        mutableConfig.isUnlocked = PersistenceManager.shared.isStageUnlocked(config.stageNumber)

        scene.configureStage(mutableConfig)

        scene.onStageComplete = { [weak self] stars in
            self?.handleStageComplete(config: config, stars: stars)
        }

        scene.onStageFailed = { [weak self] in
            self?.handleStageFailed(config: config)
        }

        scene.onPauseRequested = { [weak self] in
            self?.handlePauseRequest()
        }

        transitionToScene(scene)
    }

    // Handle stage complete
    private func handleStageComplete(config: StageConfiguration, stars: Int) {
        PersistenceManager.shared.saveStageProgress(
            stageNumber: config.stageNumber,
            stars: stars,
            movesUsed: 0
        )

        AudioManager.shared.playVictorySound()

        // Show victory dialog and proceed to next stage
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
            let nextStageNumber = config.stageNumber + 1
            if nextStageNumber <= 50 {
                let nextDifficulty = self?.determineDifficulty(for: nextStageNumber) ?? .novice
                let nextConfig = StageConfiguration(stageNumber: nextStageNumber, difficultyTier: nextDifficulty)
                self?.startStage(nextConfig)
            } else {
                self?.presentMainMenu()
            }
        }
    }

    // Handle stage failed
    private func handleStageFailed(config: StageConfiguration) {
        AudioManager.shared.playFailureSound()

        // Restart same stage after delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
            self?.startStage(config)
        }
    }

    // Handle pause request
    private func handlePauseRequest() {
        // Show pause menu
        presentMainMenu()
    }

    // Present How to Play
    private func presentHowToPlay() {
        guard let viewController = viewController else { return }

        let howToPlayVC = HowToPlayViewController()
        howToPlayVC.modalPresentationStyle = .fullScreen

        howToPlayVC.onClose = {
            viewController.dismiss(animated: true)
        }

        viewController.present(howToPlayVC, animated: true)
    }

    // Present Rate App
    private func presentRateApp() {
        guard let viewController = viewController else { return }

        let rateAppVC = RateAppViewController()
        rateAppVC.modalPresentationStyle = .overFullScreen
        rateAppVC.modalTransitionStyle = .crossDissolve

        rateAppVC.onClose = {
            viewController.dismiss(animated: true)
        }

        viewController.present(rateAppVC, animated: true)
    }

    // Transition to scene
    private func transitionToScene(_ scene: SKScene) {
        guard let view = viewController?.skView else { return }

        let transition = SKTransition.fade(withDuration: 0.3)
        view.presentScene(scene, transition: transition)
        currentScene = scene
    }

    // Determine difficulty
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
}
