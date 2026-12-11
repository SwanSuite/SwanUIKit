//
//  ShadowShowcaseViewController.swift
//  SwanUIKitDemo
//
//  Created by Stanislav Pletnev on 2026-07-19.
//  Copyright © 2026 Anobisoft. Licensed under the MIT License.
//

import UIKit
import SwanUIKit

final class ShadowShowcaseCard: UIView {}

@MainActor
final class ShadowShowcaseViewController: UIViewController {

    private let plainCard = ShadowShowcaseCard()
        .backgroundColor(.systemBackground)

    private let responsiveCard = ShadowShowcaseCard()
        .backgroundColor(.systemBackground)
        .shadow(resolving: { traits in
            if traits.userInterfaceStyle == .dark {
                return .init(radius: 12, color: { _ in .white }, opacity: 0.4, offset: .zero)
            }
            return .init(radius: 8, color: { _ in .black }, opacity: 0.5, offset: CGSize(width: 0, height: 4))
        })

    private let neonCard = ShadowShowcaseCard()
        .backgroundColor(.systemBlue.withAlphaComponent(0.5))
        .shadow(radius: 12, color: { _ in .systemBlue }, opacity: 0.35, offset: CGSize(width: 0, height: 6))

    private lazy var stack = UIStackView().autolayout()
        .arrangedSubviews([plainCard, responsiveCard, neonCard])
        .axis(.vertical)
        .spacing(32)
        .distribution(.fillEqually)

    override func viewDidLoad() {
        super.viewDidLoad()
        setupCanvas()
        setupLayout()
    }

    private func setupCanvas() {
        title = "Adaptive Shadows"
        view.backgroundColor = .systemGroupedBackground

        ShadowShowcaseCard.appearance {
            $0
                .cornerRadius(16)
                .clipsToBounds(true) // Triggers public _clipsToBounds routing under the chaining hood natively
        }
    }

    private func setupLayout() {
        addDescription(to: plainCard, text: "Card: Base Frame\n(No Shadow Layer)")
        addDescription(to: responsiveCard, text: "Light: shadow below\nDark: centered glow")
        addDescription(to: neonCard, text: "Card: Immersive Shadow\n(System Blue Glow)")

        let appearance = UISegmentedControl(items: ["Window", "Light", "Dark"])
        appearance.accessibilityLabel = "Shadow appearance"
        appearance.selectedSegmentIndex = 0
        appearance.addAction(UIAction { [weak appearance, weak self] _ in
            guard let appearance else { return }
            self?.overrideUserInterfaceStyle = [.unspecified, .light, .dark][appearance.selectedSegmentIndex]
        }, for: .valueChanged)

        let content = UIStackView(arrangedSubviews: [appearance, stack]).autolayout()
            .axis(.vertical)
            .spacing(32)
        let scrollView = UIScrollView().autolayout()
        view.addSubview(scrollView)
        scrollView.addSubview(content)

        let safeArea = view.safeAreaLayoutGuide
        [
            scrollView.topAnchor.constraint(equalTo: safeArea.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: safeArea.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: safeArea.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: safeArea.bottomAnchor),
            content.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 24),
            content.leadingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.leadingAnchor, constant: 32),
            content.trailingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.trailingAnchor, constant: -32),
            content.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -24),
            stack.heightAnchor.constraint(equalToConstant: 420)
        ].activate()
    }

    private func addDescription(to container: UIView, text: String) {
        let label = UILabel().autolayout()
            .text(text)
            .textColor(container.backgroundColor?.isDark == true ? .white : .label)
            .font(.systemFont(ofSize: 14, weight: .bold))
            .numberOfLines(0)
            .textAlignment(.center)

        container.addSubview(label)

        [
            label.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            label.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 16),
            label.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16)
        ].activate()
    }
}
