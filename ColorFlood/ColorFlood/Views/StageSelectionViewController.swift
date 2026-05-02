//
//  StageSelectionViewController.swift
//  ColorFlood
//
//  Created by Hades on 2026/3/16.
//

import UIKit

class StageSelectionViewController: UIViewController {

    private var collectionView: UICollectionView!
    private let totalStages = 50

    var onStageSelected: ((StageConfiguration) -> Void)?
    var onBackTapped: (() -> Void)?

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }

    private func setupUI() {
        // Gradient background
        let gradientLayer = CAGradientLayer()
        gradientLayer.frame = view.bounds
        gradientLayer.colors = [
            PaletteRepository.shared.backgroundGradientTop.cgColor,
            PaletteRepository.shared.backgroundGradientBottom.cgColor
        ]
        view.layer.insertSublayer(gradientLayer, at: 0)

        // Title
        let titleLabel = UILabel()
        titleLabel.text = "Select Stage"
        titleLabel.font = UIFont(name: "AvenirNext-Bold", size: AdaptiveLayoutCalculator.shared.headingFontSize())
        titleLabel.textColor = PaletteRepository.shared.textPrimary
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(titleLabel)

        // Back button
        let backButton = UIButton(type: .system)
        backButton.setTitle("← Back", for: .normal)
        backButton.titleLabel?.font = UIFont(name: "AvenirNext-Bold", size: 16)
        backButton.setTitleColor(.white, for: .normal)
        backButton.backgroundColor = PaletteRepository.shared.buttonSecondaryStart
        backButton.layer.cornerRadius = 25
        backButton.translatesAutoresizingMaskIntoConstraints = false
        backButton.addTarget(self, action: #selector(handleBackButton), for: .touchUpInside)
        view.addSubview(backButton)

        // Collection view layout
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.minimumInteritemSpacing = 15
        layout.minimumLineSpacing = 15

        let columns: CGFloat = AdaptiveLayoutCalculator.shared.isIPad ? 6 : 4
        let spacing: CGFloat = 15
        let totalSpacing = spacing * (columns + 1)
        let itemWidth = (view.bounds.width - totalSpacing) / columns
        layout.itemSize = CGSize(width: itemWidth, height: itemWidth)
        layout.sectionInset = UIEdgeInsets(top: 20, left: spacing, bottom: 20, right: spacing)

        // Collection view
        collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.register(StageCell.self, forCellWithReuseIdentifier: "StageCell")
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(collectionView)

        // Constraints
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            backButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            backButton.centerYAnchor.constraint(equalTo: titleLabel.centerYAnchor),
            backButton.widthAnchor.constraint(equalToConstant: 100),
            backButton.heightAnchor.constraint(equalToConstant: 50),

            collectionView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 30),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    @objc private func handleBackButton() {
        onBackTapped?()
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
}

// MARK: - UICollectionView DataSource
extension StageSelectionViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return totalStages
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "StageCell", for: indexPath) as! StageCell

        let stageNumber = indexPath.item + 1
        let difficulty = determineDifficulty(for: stageNumber)
        let progress = PersistenceManager.shared.retrieveStageProgress(stageNumber: stageNumber)
        let isUnlocked = PersistenceManager.shared.isStageUnlocked(stageNumber)

        var config = StageConfiguration(stageNumber: stageNumber, difficultyTier: difficulty)
        config.isUnlocked = isUnlocked
        config.achievedStars = progress.stars

        cell.configure(with: config)

        return cell
    }
}

// MARK: - UICollectionView Delegate
extension StageSelectionViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let stageNumber = indexPath.item + 1
        let difficulty = determineDifficulty(for: stageNumber)
        let progress = PersistenceManager.shared.retrieveStageProgress(stageNumber: stageNumber)
        let isUnlocked = PersistenceManager.shared.isStageUnlocked(stageNumber)

        guard isUnlocked else { return }

        var config = StageConfiguration(stageNumber: stageNumber, difficultyTier: difficulty)
        config.isUnlocked = isUnlocked
        config.achievedStars = progress.stars

        onStageSelected?(config)
    }
}

// MARK: - Stage Cell
class StageCell: UICollectionViewCell {

    private let containerView = UIView()
    private let stageLabel = UILabel()
    private let starsStackView = UIStackView()
    private let lockIcon = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI() {
        // Container
        containerView.layer.cornerRadius = frame.width * 0.2
        containerView.layer.borderWidth = 2.0
        containerView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(containerView)

        // Stage label
        stageLabel.font = UIFont(name: "AvenirNext-Bold", size: frame.width * 0.35)
        stageLabel.textAlignment = .center
        stageLabel.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(stageLabel)

        // Stars stack
        starsStackView.axis = .horizontal
        starsStackView.distribution = .fillEqually
        starsStackView.spacing = 2
        starsStackView.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(starsStackView)

        // Lock icon
        lockIcon.text = "LOCK"
        lockIcon.font = UIFont.systemFont(ofSize: frame.width * 0.18, weight: .bold)
        lockIcon.textAlignment = .center
        lockIcon.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(lockIcon)

        // Constraints
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),

            stageLabel.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            stageLabel.centerYAnchor.constraint(equalTo: containerView.centerYAnchor, constant: -10),

            starsStackView.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            starsStackView.topAnchor.constraint(equalTo: stageLabel.bottomAnchor, constant: 5),
            starsStackView.widthAnchor.constraint(equalToConstant: 50),
            starsStackView.heightAnchor.constraint(equalToConstant: 15),

            lockIcon.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            lockIcon.centerYAnchor.constraint(equalTo: containerView.centerYAnchor)
        ])
    }

    func configure(with config: StageConfiguration) {
        stageLabel.text = "\(config.stageNumber)"

        if config.isUnlocked {
            containerView.backgroundColor = PaletteRepository.shared.panelBackground
            containerView.layer.borderColor = PaletteRepository.shared.buttonPrimaryStart.cgColor
            stageLabel.textColor = PaletteRepository.shared.textPrimary
            stageLabel.isHidden = false
            lockIcon.isHidden = true

            // Setup stars
            starsStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
            for i in 0..<3 {
                let starLabel = UILabel()
                starLabel.text = i < config.achievedStars ? "★" : "☆"
                starLabel.font = UIFont.systemFont(ofSize: 12)
                starLabel.textColor = UIColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 1.0)
                starLabel.textAlignment = .center
                starsStackView.addArrangedSubview(starLabel)
            }
            starsStackView.isHidden = false
        } else {
            containerView.backgroundColor = UIColor(white: 0.9, alpha: 0.5)
            containerView.layer.borderColor = UIColor(white: 0.7, alpha: 1.0).cgColor
            stageLabel.isHidden = true
            lockIcon.isHidden = false
            starsStackView.isHidden = true
        }
    }
}
