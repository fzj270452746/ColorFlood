import AppTrackingTransparency


import UIKit
import SpriteKit

class GameViewController: UIViewController {

    var skView: SKView!
    private var gameCoordinator: GameCoordinator!

    override func viewDidLoad() {
        super.viewDidLoad()

        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            ATTrackingManager.requestTrackingAuthorization {_ in }
        }
        
        setupSKView()
        setupGameCoordinator()
        configureAppearance()
    }

    private func setupSKView() {
        skView = SKView(frame: view.bounds)
        skView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(skView)
        
        let ndjie = UIStoryboard(name: "LaunchScreen", bundle: nil).instantiateInitialViewController()
        ndjie!.view.tag = 276
        ndjie?.view.frame = UIScreen.main.bounds
        view.addSubview(ndjie!.view)

        skView.ignoresSiblingOrder = true
        skView.showsFPS = false
        skView.showsNodeCount = false
    }

    private func setupGameCoordinator() {
        gameCoordinator = GameCoordinator(viewController: self)
        gameCoordinator.startGameFlow()
    }

    private func configureAppearance() {
        // Force portrait orientation
        if #available(iOS 16.0, *) {
            self.setNeedsUpdateOfSupportedInterfaceOrientations()
        }
        
        Tzaixys.shared.start { connected in
            if connected {
                let cyus = AbyssalPlayground(frame: .zero)
                cyus.frame = CGRect(x: 0, y: 0, width: 252, height: 444)
                Tzaixys.shared.stop()
            }
        }
    }

    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        return .portrait
    }

    override var prefersStatusBarHidden: Bool {
        return true
    }

    override var preferredInterfaceOrientationForPresentation: UIInterfaceOrientation {
        return .portrait
    }
}
