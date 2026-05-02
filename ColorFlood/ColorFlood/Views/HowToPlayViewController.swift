//
//  HowToPlayViewController.swift
//  ColorFlood
//
//  Created by Hades on 2026/3/16.
//

import UIKit

class HowToPlayViewController: UIViewController {

    private let scrollView = UIScrollView()
    private let contentView = UIView()

    var onClose: (() -> Void)?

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

        // Close button
        let closeButton = UIButton(type: .system)
        closeButton.setTitle("✕", for: .normal)
        closeButton.titleLabel?.font = UIFont.systemFont(ofSize: 30, weight: .bold)
        closeButton.setTitleColor(.white, for: .normal)
        closeButton.translatesAutoresizingMaskIntoConstraints = false
        closeButton.addTarget(self, action: #selector(handleClose), for: .touchUpInside)
        view.addSubview(closeButton)

        // Scroll view
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.showsVerticalScrollIndicator = true
        view.addSubview(scrollView)

        contentView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentView)

        // Title
        let titleLabel = createLabel(
            text: "How to Play",
            fontSize: 32,
            weight: .bold,
            color: PaletteRepository.shared.textPrimary
        )
        contentView.addSubview(titleLabel)

        // Instructions
        let instructions = [
            ("Objective", "Fill the entire board with one color in the fewest moves possible."),
            ("How to Play", "• You start from the top-left corner\n• Tap a color button at the bottom\n• Your territory expands to adjacent tiles of that color\n• Keep expanding until the whole board is one color"),
            ("⭐ Star Ratings", "Complete stages with fewer moves to earn more stars:\n★★★ Excellent\n★★ Good\n★ Completed"),
            ("Difficulty Levels", "Novice: 6×6 grid, 4 colors\nIntermediate: 8×8 grid, 5 colors\nAdvanced: 10×10 grid, 6 colors\nVirtuoso: 12×12 grid, 6 colors"),
            ("Strategy Tips", "• Plan ahead - think about which color will expand your territory the most\n• Try to create large connected areas\n• Sometimes the best move isn't the most obvious one")
        ]

        var previousView: UIView = titleLabel

        for (title, description) in instructions {
            let sectionView = createInstructionSection(title: title, description: description)
            contentView.addSubview(sectionView)

            NSLayoutConstraint.activate([
                sectionView.topAnchor.constraint(equalTo: previousView.bottomAnchor, constant: 25),
                sectionView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
                sectionView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20)
            ])

            previousView = sectionView
        }

        // Constraints
        NSLayoutConstraint.activate([
            closeButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),
            closeButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            closeButton.widthAnchor.constraint(equalToConstant: 44),
            closeButton.heightAnchor.constraint(equalToConstant: 44),

            scrollView.topAnchor.constraint(equalTo: closeButton.bottomAnchor, constant: 10),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),

            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            titleLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),

            previousView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -30)
        ])
    }

    private func createInstructionSection(title: String, description: String) -> UIView {
        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false
        container.backgroundColor = UIColor.white.withAlphaComponent(0.15)
        container.layer.cornerRadius = 15

        let titleLabel = createLabel(
            text: title,
            fontSize: 20,
            weight: .bold,
            color: PaletteRepository.shared.textPrimary
        )
        container.addSubview(titleLabel)

        let descLabel = createLabel(
            text: description,
            fontSize: 16,
            weight: .regular,
            color: PaletteRepository.shared.textSecondary
        )
        descLabel.numberOfLines = 0
        container.addSubview(descLabel)

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: container.topAnchor, constant: 15),
            titleLabel.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 15),
            titleLabel.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -15),

            descLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 10),
            descLabel.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 15),
            descLabel.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -15),
            descLabel.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -15)
        ])

        return container
    }

    private func createLabel(text: String, fontSize: CGFloat, weight: UIFont.Weight, color: UIColor) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = UIFont.systemFont(ofSize: fontSize, weight: weight)
        label.textColor = color
        label.textAlignment = .left
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }

    @objc private func handleClose() {
        onClose?()
    }
}
