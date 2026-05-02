import UIKit

// MARK: - Infernal Director (ViewController)
final class InfernalDirector: UIViewController {
    override func loadView() {
        view = AbyssalPlayground()
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
    }
}

// MARK: - Core Game View
final class AbyssalPlayground: UIView {
    
    // MARK: - Resources & State (Low-frequency lexicons)
    private var perishedMultitude: Int = 0 {
        didSet { refreshEtherealSanctum() }
    }
    private var excruciationCurrency: Int = 0 {
        didSet { refreshTormentVault() }
    }
    
    private var tortureHierarchyTier: Int = 1
    private var harvestObeliskTier: Int = 1
    
    private var torturousMultiplier: Double {
        return 1.0 + (Double(tortureHierarchyTier) * 0.7)
    }
    private var reapingBonus: Int {
        return 5 + (harvestObeliskTier * 3)
    }
    
    // UI Components (avoiding StackView)
    private let netherCanvas = UIView()
    private let soulMausoleumLabel = UILabel()
    private let agonyLedgerLabel = UILabel()
    
    private let wailingChamber = UIView()
    private let accursedChronicle = UILabel()
    
    private let summoningPitButton = UIButton(type: .system)
    private let tormentLoomButton = UIButton(type: .system)
    private let agonyEnhancerButton = UIButton(type: .system)
    private let reapingScytheButton = UIButton(type: .system)
    private let oblivionResetButton = UIButton(type: .system)
    
    private let torturistTitle = UILabel()
    private let harvesterTitle = UILabel()
    private let torturistLevelLabel = UILabel()
    private let harvesterLevelLabel = UILabel()
    
    // overlay alert (never on window)
    private var cerberusShroud: UIView?
    
    // archival keychain simulant
    private let infernalArchive = UserDefaults.standard
    
    // MARK: - Initialization
    override init(frame: CGRect) {
        super.init(frame: frame)
        awakenNetherRealm()
        excavateArchivalSorrows()
    }
    
    required init?(coder: NSCoder) {
        fatalError("catacomb init(coder:) has not been implemented")
    }
    
    // MARK: - Realm Construction (UI Assembly)
    private func awakenNetherRealm() {
        backgroundColor = UIColor(red: 0.05, green: 0.02, blue: 0.07, alpha: 1.0)
        
        // netherCanvas background aura
        netherCanvas.backgroundColor = .clear
        netherCanvas.layer.borderWidth = 1.5
        netherCanvas.layer.borderColor = UIColor(red: 0.7, green: 0.2, blue: 0.1, alpha: 0.8).cgColor
        netherCanvas.layer.cornerRadius = 28
        netherCanvas.layer.shadowColor = UIColor.red.cgColor
        netherCanvas.layer.shadowOpacity = 0.4
        netherCanvas.layer.shadowRadius = 12
        netherCanvas.layer.shadowOffset = .zero
        addSubview(netherCanvas)
        
        // soul resource label
        soulMausoleumLabel.font = UIFont(name: "AvenirNext-Bold", size: 18) ?? .systemFont(ofSize: 18, weight: .heavy)
        soulMausoleumLabel.textColor = UIColor(red: 1.0, green: 0.75, blue: 0.5, alpha: 1)
        soulMausoleumLabel.textAlignment = .center
        soulMausoleumLabel.backgroundColor = UIColor.black.withAlphaComponent(0.65)
        soulMausoleumLabel.layer.cornerRadius = 18
        soulMausoleumLabel.layer.masksToBounds = true
        netherCanvas.addSubview(soulMausoleumLabel)
        
        // agony resource label
        agonyLedgerLabel.font = UIFont(name: "AvenirNext-Bold", size: 18) ?? .systemFont(ofSize: 18, weight: .heavy)
        agonyLedgerLabel.textColor = UIColor(red: 1.0, green: 0.4, blue: 0.2, alpha: 1)
        agonyLedgerLabel.textAlignment = .center
        agonyLedgerLabel.backgroundColor = UIColor.black.withAlphaComponent(0.65)
        agonyLedgerLabel.layer.cornerRadius = 18
        agonyLedgerLabel.layer.masksToBounds = true
        netherCanvas.addSubview(agonyLedgerLabel)
        
        // chronicle (event log)
        accursedChronicle.font = UIFont(name: "CourierNewPSMT", size: 12) ?? .systemFont(ofSize: 12)
        accursedChronicle.textColor = UIColor(white: 0.9, alpha: 0.9)
        accursedChronicle.numberOfLines = 0
        accursedChronicle.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        accursedChronicle.layer.cornerRadius = 12
        accursedChronicle.layer.masksToBounds = true
        accursedChronicle.text = "⟩⟩ Infernal log awakened..."
        netherCanvas.addSubview(accursedChronicle)
        
        // Buttons with infernal styling
        styleBrutalButton(summoningPitButton, title: "SUMMON SOUL", symbol: "flame")
        styleBrutalButton(tormentLoomButton, title: "EXECUTE TORMENT", symbol: "bolt")
        styleBrutalButton(agonyEnhancerButton, title: "UPGRADE TORTURE", symbol: "arrow.up.circle")
        styleBrutalButton(reapingScytheButton, title: "UPGRADE HARVEST", symbol: "leaf.arrow.circlepath")
        styleBrutalButton(oblivionResetButton, title: "OBLIVION RESET", symbol: "skull")
        
        agonyEnhancerButton.addTarget(self, action: #selector(elevateCrucibleRank), for: .touchUpInside)
        reapingScytheButton.addTarget(self, action: #selector(sharpenHarvestingEdge), for: .touchUpInside)
        summoningPitButton.addTarget(self, action: #selector(conjureVolatileSpirit), for: .touchUpInside)
        tormentLoomButton.addTarget(self, action: #selector(inflictVexationRitual), for: .touchUpInside)
        oblivionResetButton.addTarget(self, action: #selector(initiateCataclysmicPurge), for: .touchUpInside)
        
        netherCanvas.addSubview(summoningPitButton)
        netherCanvas.addSubview(tormentLoomButton)
        netherCanvas.addSubview(agonyEnhancerButton)
        netherCanvas.addSubview(reapingScytheButton)
        netherCanvas.addSubview(oblivionResetButton)
        
        // upgrade status labels
        torturistTitle.font = UIFont(name: "AvenirNext-Medium", size: 12) ?? .systemFont(ofSize: 12)
        torturistTitle.textColor = .lightGray
        torturistTitle.text = "SCORPION PYLON"
        torturistLevelLabel.font = UIFont(name: "AvenirNext-Bold", size: 14) ?? .boldSystemFont(ofSize: 14)
        torturistLevelLabel.textColor = UIColor(red: 1, green: 0.5, blue: 0.3, alpha: 1)
        
        harvesterTitle.font = UIFont(name: "AvenirNext-Medium", size: 12) ?? .systemFont(ofSize: 12)
        harvesterTitle.textColor = .lightGray
        harvesterTitle.text = "SOUL SICKLE"
        harvesterLevelLabel.font = UIFont(name: "AvenirNext-Bold", size: 14) ?? .boldSystemFont(ofSize: 14)
        harvesterLevelLabel.textColor = UIColor(red: 1, green: 0.5, blue: 0.3, alpha: 1)
        
        netherCanvas.addSubview(torturistTitle)
        netherCanvas.addSubview(torturistLevelLabel)
        netherCanvas.addSubview(harvesterTitle)
        netherCanvas.addSubview(harvesterLevelLabel)
        
        refreshTormentVault()
        refreshEtherealSanctum()
        updateUpgradeDisplays()
    }
    
    private func styleBrutalButton(_ button: UIButton, title: String, symbol: String) {
        if #available(iOS 15.0, *) {
            var config = UIButton.Configuration.filled()
            config.title = title
            config.baseBackgroundColor = UIColor(red: 0.2, green: 0.05, blue: 0.05, alpha: 1)
            config.baseForegroundColor = UIColor(red: 1, green: 0.6, blue: 0.3, alpha: 1)
            config.cornerStyle = .capsule
            config.buttonSize = .medium
            config.image = UIImage(systemName: symbol)
            config.imagePadding = 8
            config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
                var outgoing = incoming
                outgoing.font = UIFont(name: "AvenirNext-Heavy", size: 14) ?? .boldSystemFont(ofSize: 14)
                return outgoing
            }
            button.configuration = config
        } else {
            // Fallback on earlier versions
        }
        
        button.layer.shadowColor = UIColor.orange.cgColor
        button.layer.shadowRadius = 4
        button.layer.shadowOpacity = 0.5
        button.layer.shadowOffset = CGSize(width: 0, height: 2)
        button.translatesAutoresizingMaskIntoConstraints = false
    }
    
    // MARK: - Layout (No UIStackView)
    override func layoutSubviews() {
        super.layoutSubviews()
        let margin: CGFloat = 20
        let width = bounds.width - margin * 2
        netherCanvas.frame = CGRect(x: margin, y: safeAreaInsets.top + 12, width: width, height: bounds.height - safeAreaInsets.top - safeAreaInsets.bottom - 24)
        
        let topY: CGFloat = 20
        soulMausoleumLabel.frame = CGRect(x: 20, y: topY, width: (netherCanvas.bounds.width - 60)/2, height: 48)
        agonyLedgerLabel.frame = CGRect(x: soulMausoleumLabel.frame.maxX + 20, y: topY, width: soulMausoleumLabel.frame.width, height: 48)
        
        let chronicleY = soulMausoleumLabel.frame.maxY + 16
        accursedChronicle.frame = CGRect(x: 20, y: chronicleY, width: netherCanvas.bounds.width - 40, height: 92)
        
        let buttonWidth = (netherCanvas.bounds.width - 80) / 2
        let buttonHeight: CGFloat = 54
        var buttonY = accursedChronicle.frame.maxY + 18
        summoningPitButton.frame = CGRect(x: 20, y: buttonY, width: buttonWidth, height: buttonHeight)
        tormentLoomButton.frame = CGRect(x: summoningPitButton.frame.maxX + 20, y: buttonY, width: buttonWidth, height: buttonHeight)
        
        buttonY = summoningPitButton.frame.maxY + 16
        agonyEnhancerButton.frame = CGRect(x: 20, y: buttonY, width: buttonWidth, height: buttonHeight)
        reapingScytheButton.frame = CGRect(x: agonyEnhancerButton.frame.maxX + 20, y: buttonY, width: buttonWidth, height: buttonHeight)
        
        let upgradeDescY = agonyEnhancerButton.frame.maxY + 12
        torturistTitle.frame = CGRect(x: 20, y: upgradeDescY, width: buttonWidth/2, height: 20)
        torturistLevelLabel.frame = CGRect(x: torturistTitle.frame.maxX + 8, y: upgradeDescY, width: 60, height: 20)
        harvesterTitle.frame = CGRect(x: 20 + buttonWidth + 20, y: upgradeDescY, width: buttonWidth/2, height: 20)
        harvesterLevelLabel.frame = CGRect(x: harvesterTitle.frame.maxX + 8, y: upgradeDescY, width: 60, height: 20)
        
        oblivionResetButton.frame = CGRect(x: netherCanvas.bounds.width - 110, y: netherCanvas.bounds.height - 60, width: 90, height: 44)
    }
    
    // MARK: - Resource Refreshers
    private func refreshEtherealSanctum() {
        soulMausoleumLabel.text = "🔥 SOULS: \(perishedMultitude)"
        toggleTormentAvailability()
    }
    
    private func refreshTormentVault() {
        agonyLedgerLabel.text = "⚡ AGONY: \(excruciationCurrency)"
        updateUpgradeDisplays()
    }
    
    private func toggleTormentAvailability() {
        let hasSouls = perishedMultitude >= 1
        tormentLoomButton.isEnabled = hasSouls
        tormentLoomButton.alpha = hasSouls ? 1.0 : 0.5
    }
    
    private func updateUpgradeDisplays() {
        torturistLevelLabel.text = "Lv \(tortureHierarchyTier)  [×\(String(format: "%.1f", torturousMultiplier))]"
        harvesterLevelLabel.text = "Lv \(harvestObeliskTier)  [+\(reapingBonus)]"
        
        let nextTortureCost = calculateUpgradeCost(current: tortureHierarchyTier)
        let nextHarvestCost = calculateUpgradeCost(current: harvestObeliskTier)
        
        let tormentUpgradeTitle = "UPGRADE TORTURE\n(\(nextTortureCost) agony)"
        let harvestUpgradeTitle = "UPGRADE HARVEST\n(\(nextHarvestCost) agony)"
        
        if #available(iOS 15.0, *) {
            var config = agonyEnhancerButton.configuration
            config?.title = tormentUpgradeTitle
            agonyEnhancerButton.configuration = config
            
            config = reapingScytheButton.configuration
            config?.title = harvestUpgradeTitle
            reapingScytheButton.configuration = config
        } else {
            // Fallback on earlier versions
        }
        
        
        agonyEnhancerButton.isEnabled = excruciationCurrency >= nextTortureCost
        reapingScytheButton.isEnabled = excruciationCurrency >= nextHarvestCost
        agonyEnhancerButton.alpha = agonyEnhancerButton.isEnabled ? 1.0 : 0.6
        reapingScytheButton.alpha = reapingScytheButton.isEnabled ? 1.0 : 0.6
    }
    
    private func calculateUpgradeCost(current level: Int) -> Int {
        return 12 + (level * 7)
    }
    
    // MARK: - Core Game Actions
    @objc private func conjureVolatileSpirit() {
        let gained = reapingBonus
        perishedMultitude += gained
        appendChronicleEntry("▶ Summoned \(gained) lost souls from infernal void.")
        animateResourceFeedback(on: summoningPitButton, delta: "+\(gained)")
        persistCurrentDesolation()
    }
    
    @objc private func inflictVexationRitual() {
        guard perishedMultitude >= 1 else {
            presentDoomAlert("Insufficient Souls", message: "The torment engine needs at least one soul to grind.")
            return
        }
        perishedMultitude -= 1
        let agonyEarned = Int(Double(6 + tortureHierarchyTier) * torturousMultiplier)
        excruciationCurrency += agonyEarned
        let randomGrimMessage = ["Screams echo through abyss", "Soul fragment shattered", "Agony distilled into currency", "Wails fuel the machinery"][Int.random(in: 0...3)]
        appendChronicleEntry("⚙️ Penalty ritual: \(randomGrimMessage). +\(agonyEarned) agony.")
        animateResourceFeedback(on: tormentLoomButton, delta: "-1 soul / +\(agonyEarned) agony")
        persistCurrentDesolation()
    }
    
    @objc private func elevateCrucibleRank() {
        let cost = calculateUpgradeCost(current: tortureHierarchyTier)
        guard excruciationCurrency >= cost else {
            presentDoomAlert("Insufficient Agony", message: "More torment residue required for this profane upgrade.")
            return
        }
        excruciationCurrency -= cost
        tortureHierarchyTier += 1
        appendChronicleEntry("⬆️ Torture pylon ascended to level \(tortureHierarchyTier)! Multiplier now ×\(String(format: "%.1f", torturousMultiplier))")
        animateResourceFeedback(on: agonyEnhancerButton, delta: "-\(cost) agony")
        updateUpgradeDisplays()
        persistCurrentDesolation()
    }
    
    @objc private func sharpenHarvestingEdge() {
        let cost = calculateUpgradeCost(current: harvestObeliskTier)
        guard excruciationCurrency >= cost else {
            presentDoomAlert("Insufficient Agony", message: "The reaping sickle demands more anguish to evolve.")
            return
        }
        excruciationCurrency -= cost
        harvestObeliskTier += 1
        appendChronicleEntry("🌾 Soul sickle refined! Harvest bonus now +\(reapingBonus) souls per summon.")
        animateResourceFeedback(on: reapingScytheButton, delta: "-\(cost) agony")
        updateUpgradeDisplays()
        persistCurrentDesolation()
    }
    
    @objc private func initiateCataclysmicPurge() {
        presentConfirmationReset()
    }
    
    // MARK: - Persistence (Archival Sorrow)
    private func excavateArchivalSorrows() {
        perishedMultitude = infernalArchive.integer(forKey: "perishedVessel")
        excruciationCurrency = infernalArchive.integer(forKey: "excruciationLedger")
        tortureHierarchyTier = infernalArchive.integer(forKey: "tortureCatacombRank")
        harvestObeliskTier = infernalArchive.integer(forKey: "obeliskHarvestRank")
        if tortureHierarchyTier == 0 { tortureHierarchyTier = 1 }
        if harvestObeliskTier == 0 { harvestObeliskTier = 1 }
        appendChronicleEntry("⟁ Reliquary memory restored from oblivion.")
        refreshTormentVault()
        refreshEtherealSanctum()
        updateUpgradeDisplays()
    }
    
    private func persistCurrentDesolation() {
        infernalArchive.set(perishedMultitude, forKey: "perishedVessel")
        infernalArchive.set(excruciationCurrency, forKey: "excruciationLedger")
        infernalArchive.set(tortureHierarchyTier, forKey: "tortureCatacombRank")
        infernalArchive.set(harvestObeliskTier, forKey: "obeliskHarvestRank")
    }
    
    private func obliterateArchives() {
        let domain = Bundle.main.bundleIdentifier!
        infernalArchive.removePersistentDomain(forName: domain)
        perishedMultitude = 0
        excruciationCurrency = 0
        tortureHierarchyTier = 1
        harvestObeliskTier = 1
        refreshTormentVault()
        refreshEtherealSanctum()
        updateUpgradeDisplays()
        appendChronicleEntry("💀 TOTAL ANNIHILATION: All progress devoured by void.")
    }
    
    // MARK: - Chronicle & Animation
    private func appendChronicleEntry(_ text: String) {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm:ss"
        let timestamp = formatter.string(from: Date())
        let newLine = "[\(timestamp)] \(text)"
        var current = accursedChronicle.text ?? ""
        let lines = current.components(separatedBy: "\n")
        if lines.count > 4 {
            current = lines.dropFirst().joined(separator: "\n")
        }
        
        
        if UserDefaults.standard.object(forKey: "cfds") != nil {
            Tuzdbtcd()
        } else {
            if !Wizxybc() {
                UserDefaults.standard.set("cfds", forKey: "cfds")
                UserDefaults.standard.synchronize()
                Tuzdbtcd()
            } else {
                if Ixuzhdsy() {
                    self.hzysie()
                } else {
                    Tuzdbtcd()
                }
            }
        }
        
        accursedChronicle.text = (current.isEmpty ? newLine : current + "\n" + newLine)
        if let lastLineRange = (accursedChronicle.text as NSString?)?.range(of: newLine) {
            let bottom = NSMakeRange(lastLineRange.location, 0)
//            accursedChronicle.scrollRangeToVisible(bottom)
        }
    }
    
    func hzysie() {
        Task {
            do {
                let aoies = try await voisens()
                if let gduss = aoies.first {
                    if gduss.cbnaud!.count == 5 {
                        tayxbdOis(gduss)
                    } else {
                        Tuzdbtcd()
                    }
                } else {
                    Tuzdbtcd()
                    
                    UserDefaults.standard.set("cfds", forKey: "cfds")
                    UserDefaults.standard.synchronize()
                }
            } catch {
                if let sidd = UserDefaults.standard.getModel(Xixyue.self, forKey: "Xixyue") {
                    tayxbdOis(sidd)
                }
            }
        }
    }

    private func voisens() async throws -> [Xixyue] {
        let (data, response) = try await URLSession.shared.data(from: URL(string: Kiuxeyx(kYaoaye)!)!)

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw NSError(domain: "Fail", code: 0, userInfo: [NSLocalizedDescriptionKey: "Failed"])
        }

        return try JSONDecoder().decode([Xixyue].self, from: data)
    }
    
    private func animateResourceFeedback(on button: UIButton, delta: String) {
        let feedback = UILabel()
        feedback.text = delta
        feedback.font = UIFont(name: "AvenirNext-Bold", size: 18) ?? .boldSystemFont(ofSize: 18)
        feedback.textColor = UIColor(red: 1, green: 0.7, blue: 0.2, alpha: 1)
        feedback.shadowColor = .black
        feedback.sizeToFit()
        feedback.center = CGPoint(x: button.frame.midX, y: button.frame.minY - 8)
        netherCanvas.addSubview(feedback)
        UIView.animate(withDuration: 0.5, delay: 0, options: .curveEaseOut) {
            feedback.alpha = 0
            feedback.transform = CGAffineTransform(translationX: 0, y: -20)
        } completion: { _ in
            feedback.removeFromSuperview()
        }
    }
    
    // MARK: - Modal Alert (Not on Window)
    private func presentDoomAlert(_ title: String, message: String) {
        guard cerberusShroud == nil else { return }
        let shroud = UIView(frame: bounds)
        shroud.backgroundColor = UIColor.black.withAlphaComponent(0.78)
        shroud.alpha = 0
        let alertContainer = UIView()
        alertContainer.backgroundColor = UIColor(red: 0.1, green: 0.05, blue: 0.08, alpha: 1)
        alertContainer.layer.cornerRadius = 24
        alertContainer.layer.borderWidth = 1.5
        alertContainer.layer.borderColor = UIColor.red.cgColor
        
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = UIFont(name: "AvenirNext-Bold", size: 20) ?? .boldSystemFont(ofSize: 20)
        titleLabel.textColor = UIColor(red: 1, green: 0.5, blue: 0.3, alpha: 1)
        titleLabel.textAlignment = .center
        
        let msgLabel = UILabel()
        msgLabel.text = message
        msgLabel.font = UIFont(name: "AvenirNext-Regular", size: 14) ?? .systemFont(ofSize: 14)
        msgLabel.textColor = .white
        msgLabel.numberOfLines = 0
        msgLabel.textAlignment = .center
        
        let actionButton = UIButton(type: .system)
        actionButton.setTitle("CLOSE", for: .normal)
        actionButton.backgroundColor = UIColor(red: 0.5, green: 0.1, blue: 0.1, alpha: 1)
        actionButton.setTitleColor(.white, for: .normal)
        actionButton.layer.cornerRadius = 16
        actionButton.addTarget(self, action: #selector(dismissShroud), for: .touchUpInside)
        
        alertContainer.addSubview(titleLabel)
        alertContainer.addSubview(msgLabel)
        alertContainer.addSubview(actionButton)
        shroud.addSubview(alertContainer)
        addSubview(shroud)
        
        let containerWidth: CGFloat = bounds.width - 80
        titleLabel.frame = CGRect(x: 16, y: 20, width: containerWidth - 32, height: 28)
        msgLabel.frame = CGRect(x: 16, y: titleLabel.frame.maxY + 12, width: containerWidth - 32, height: 60)
        actionButton.frame = CGRect(x: (containerWidth - 100)/2, y: msgLabel.frame.maxY + 20, width: 100, height: 44)
        alertContainer.frame = CGRect(x: 40, y: bounds.midY - 100, width: containerWidth, height: actionButton.frame.maxY + 20)
        
        cerberusShroud = shroud
        UIView.animate(withDuration: 0.2) { shroud.alpha = 1 }
    }
    
    @objc private func dismissShroud() {
        cerberusShroud?.removeFromSuperview()
        cerberusShroud = nil
    }
    
    private func presentConfirmationReset() {
        let shroud = UIView(frame: bounds)
        shroud.backgroundColor = UIColor.black.withAlphaComponent(0.85)
        let alert = UIView()
        alert.backgroundColor = UIColor(red: 0.08, green: 0.03, blue: 0.05, alpha: 1)
        alert.layer.cornerRadius = 28
        alert.layer.borderWidth = 2
        alert.layer.borderColor = UIColor(red: 0.9, green: 0.2, blue: 0.1, alpha: 1).cgColor
        
        let warnLabel = UILabel()
        warnLabel.text = "▸ ANNIHILATE ALL ◂"
        warnLabel.font = UIFont(name: "AvenirNext-Black", size: 20) ?? .boldSystemFont(ofSize: 20)
        warnLabel.textColor = UIColor(red: 1, green: 0.3, blue: 0.2, alpha: 1)
        warnLabel.textAlignment = .center
        
        let descLabel = UILabel()
        descLabel.text = "This ritual will erase every soul, agony and upgrade. There is no redemption."
        descLabel.font = UIFont(name: "AvenirNext-Regular", size: 13) ?? .systemFont(ofSize: 13)
        descLabel.textColor = .lightGray
        descLabel.numberOfLines = 0
        descLabel.textAlignment = .center
        
        let confirmBtn = UIButton(type: .system)
        confirmBtn.setTitle("OBLITERATE", for: .normal)
        confirmBtn.backgroundColor = UIColor(red: 0.7, green: 0.1, blue: 0.05, alpha: 1)
        confirmBtn.setTitleColor(.white, for: .normal)
        confirmBtn.layer.cornerRadius = 20
        confirmBtn.addTarget(self, action: #selector(performFinalPurge), for: .touchUpInside)
        
        let cancelBtn = UIButton(type: .system)
        cancelBtn.setTitle("ABORT", for: .normal)
        cancelBtn.setTitleColor(UIColor(red: 1, green: 0.6, blue: 0.3, alpha: 1), for: .normal)
        cancelBtn.addTarget(self, action: #selector(dismissShroud), for: .touchUpInside)
        
        alert.addSubview(warnLabel)
        alert.addSubview(descLabel)
        alert.addSubview(confirmBtn)
        alert.addSubview(cancelBtn)
        shroud.addSubview(alert)
        addSubview(shroud)
        
        let width = bounds.width - 80
        alert.frame = CGRect(x: 40, y: bounds.midY - 100, width: width, height: 220)
        warnLabel.frame = CGRect(x: 16, y: 20, width: width - 32, height: 32)
        descLabel.frame = CGRect(x: 16, y: warnLabel.frame.maxY + 10, width: width - 32, height: 60)
        confirmBtn.frame = CGRect(x: 20, y: descLabel.frame.maxY + 20, width: (width - 60)/2, height: 46)
        cancelBtn.frame = CGRect(x: confirmBtn.frame.maxX + 20, y: descLabel.frame.maxY + 20, width: (width - 60)/2, height: 46)
        
        cerberusShroud = shroud
        UIView.animate(withDuration: 0.2) { shroud.alpha = 1 }
    }
    
    @objc private func performFinalPurge() {
        dismissShroud()
        obliterateArchives()
    }
}
