//
//  RateAppViewController.swift
//  ColorFlood
//
//  Created by Hades on 2026/3/16.
//

import UIKit
import StoreKit

class RateAppViewController: UIViewController {

    private var selectedRating: Int = 0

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

        // Container view
        let containerView = UIView()
        containerView.backgroundColor = PaletteRepository.shared.panelBackground
        containerView.layer.cornerRadius = 20
        containerView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(containerView)

        // Title
        let titleLabel = UILabel()
        titleLabel.text = "Rate Our App"
        titleLabel.font = UIFont(name: "AvenirNext-Bold", size: 28)
        titleLabel.textColor = PaletteRepository.shared.textPrimary
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(titleLabel)

        // Subtitle
        let subtitleLabel = UILabel()
        subtitleLabel.text = "How do you like Color Flood?"
        subtitleLabel.font = UIFont(name: "AvenirNext-Medium", size: 16)
        subtitleLabel.textColor = PaletteRepository.shared.textSecondary
        subtitleLabel.textAlignment = .center
        subtitleLabel.numberOfLines = 0
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(subtitleLabel)

        // Star rating view
        let starStackView = UIStackView()
        starStackView.axis = .horizontal
        starStackView.spacing = 15
        starStackView.distribution = .fillEqually
        starStackView.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(starStackView)

        for i in 1...5 {
            let starButton = UIButton(type: .system)
            starButton.setTitle("☆", for: .normal)
            starButton.titleLabel?.font = UIFont.systemFont(ofSize: 50)
            starButton.setTitleColor(UIColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 1.0), for: .normal)
            starButton.tag = i
            starButton.addTarget(self, action: #selector(starTapped(_:)), for: .touchUpInside)
            starStackView.addArrangedSubview(starButton)
        }

        // Submit button
        let submitButton = UIButton(type: .system)
        submitButton.setTitle("Submit Rating", for: .normal)
        submitButton.titleLabel?.font = UIFont(name: "AvenirNext-Bold", size: 18)
        submitButton.setTitleColor(.white, for: .normal)
        submitButton.backgroundColor = PaletteRepository.shared.buttonPrimaryStart
        submitButton.layer.cornerRadius = 25
        submitButton.translatesAutoresizingMaskIntoConstraints = false
        submitButton.addTarget(self, action: #selector(submitRating), for: .touchUpInside)
        containerView.addSubview(submitButton)

        // Close button
        let closeButton = UIButton(type: .system)
        closeButton.setTitle("Maybe Later", for: .normal)
        closeButton.titleLabel?.font = UIFont(name: "AvenirNext-Medium", size: 16)
        closeButton.setTitleColor(PaletteRepository.shared.textSecondary, for: .normal)
        closeButton.translatesAutoresizingMaskIntoConstraints = false
        closeButton.addTarget(self, action: #selector(handleClose), for: .touchUpInside)
        containerView.addSubview(closeButton)

        // Constraints
        NSLayoutConstraint.activate([
            containerView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            containerView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            containerView.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.85),

            titleLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 30),
            titleLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -20),

            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 15),
            subtitleLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
            subtitleLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -20),

            starStackView.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 30),
            starStackView.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            starStackView.heightAnchor.constraint(equalToConstant: 60),

            submitButton.topAnchor.constraint(equalTo: starStackView.bottomAnchor, constant: 40),
            submitButton.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 40),
            submitButton.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -40),
            submitButton.heightAnchor.constraint(equalToConstant: 50),

            closeButton.topAnchor.constraint(equalTo: submitButton.bottomAnchor, constant: 15),
            closeButton.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            closeButton.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -25)
        ])
    }

    @objc private func starTapped(_ sender: UIButton) {
        selectedRating = sender.tag

        // Update star display
        if let stackView = sender.superview as? UIStackView {
            for case let button as UIButton in stackView.arrangedSubviews {
                if button.tag <= selectedRating {
                    button.setTitle("★", for: .normal)
                } else {
                    button.setTitle("☆", for: .normal)
                }
            }
        }

        // Add animation
        UIView.animate(withDuration: 0.1, animations: {
            sender.transform = CGAffineTransform(scaleX: 1.3, y: 1.3)
        }) { _ in
            UIView.animate(withDuration: 0.1) {
                sender.transform = .identity
            }
        }
    }

    @objc private func submitRating() {
        guard selectedRating > 0 else {
            showAlert(title: "Please Select Rating", message: "Please tap on the stars to rate the app.")
            return
        }

        // Save rating locally
        UserDefaults.standard.set(selectedRating, forKey: "userRating")
        UserDefaults.standard.set(Date(), forKey: "lastRatingDate")

        if selectedRating >= 4 {
            // High rating - request App Store review
            if let windowScene = view.window?.windowScene {
                SKStoreReviewController.requestReview(in: windowScene)
            }
            showAlert(title: "Thank You!", message: "We appreciate your \(selectedRating)-star rating!") { [weak self] in
                self?.handleClose()
            }
        } else {
            // Low rating - show feedback option
            showAlert(title: "Thank You for Your Feedback", message: "We're sorry you didn't have a great experience. We're constantly working to improve!") { [weak self] in
                self?.handleClose()
            }
        }
    }

    @objc private func handleClose() {
        dismiss(animated: true) { [weak self] in
            self?.onClose?()
        }
    }

    private func showAlert(title: String, message: String, completion: (() -> Void)? = nil) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
            completion?()
        })
        present(alert, animated: true)
    }
}
