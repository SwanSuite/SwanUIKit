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

    private enum Parameter: CaseIterable {
        case spread, radius, verticalOffset, opacity

        var title: String {
            switch self {
            case .spread: "Spread"
            case .radius: "Blur radius"
            case .verticalOffset: "Vertical offset"
            case .opacity: "Opacity"
            }
        }

        var range: ClosedRange<Int> {
            switch self {
            case .spread: 0...12
            case .radius: 0...30
            case .verticalOffset: -16...16
            case .opacity: 0...100
            }
        }

        func defaultValue(isDark: Bool) -> Int {
            switch self {
            case .spread: isDark ? 7 : 0
            case .radius: isDark ? 5 : 8
            case .verticalOffset: isDark ? 0 : 4
            case .opacity: isDark ? 25 : 50
            }
        }

        func formatted(_ value: Int) -> String {
            self == .opacity ? "\(value)%" : "\(value) pt"
        }
    }

    private var sliders: [Parameter: UISlider] = [:]
    private var valueLabels: [Parameter: UILabel] = [:]
    private var overrides: [UIUserInterfaceStyle: [Parameter: Int]] = [:]

    private let plainCard = ShadowShowcaseCard()
        .backgroundColor(.systemBackground)

    private let responsiveCard = ShadowShowcaseCard()
        .backgroundColor(.systemBackground)

    private let neonCard = ShadowShowcaseCard()
        .backgroundColor(.systemBlue.withAlphaComponent(0.5))
        .shadow(radius: 12, color: { _ in .systemBlue }, opacity: 0.35, offset: CGSize(width: 0, height: 6))

    override func viewDidLoad() {
        super.viewDidLoad()
        setupCanvas()
        setupLayout()
        updateResponsiveShadow()
        updateShadowControls(for: view.traitCollection)
        view.registerForTraitChanges([UITraitUserInterfaceStyle.self]) { [weak self] (view: UIView, _) in
            self?.updateShadowControls(for: view.traitCollection)
        }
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
        addDescription(to: responsiveCard, text: "Adaptive Shadow Preview")
        addDescription(to: neonCard, text: "Card: Immersive Shadow\n(System Blue Glow)")

        let appearance = UISegmentedControl(items: ["Window", "Light", "Dark"])
        appearance.accessibilityLabel = "Shadow appearance"
        appearance.selectedSegmentIndex = 0
        appearance.addAction(UIAction { [weak appearance, weak self] _ in
            guard let appearance else { return }
            self?.overrideUserInterfaceStyle = [.unspecified, .light, .dark][appearance.selectedSegmentIndex]
        }, for: .valueChanged)

        let controls = UIStackView(arrangedSubviews: Parameter.allCases.map(makeControl)).axis(.vertical).spacing(12)
        let content = UIStackView(arrangedSubviews: [appearance, responsiveCard, controls, plainCard, neonCard]).autolayout()
            .axis(.vertical)
            .spacing(24)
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
            responsiveCard.heightAnchor.constraint(equalToConstant: 96),
            plainCard.heightAnchor.constraint(equalToConstant: 96),
            neonCard.heightAnchor.constraint(equalTo: plainCard.heightAnchor)
        ].activate()
    }

    private func makeControl(for parameter: Parameter) -> UIView {
        let slider = UISlider()
        slider.accessibilityLabel = parameter == .spread ? "Shadow spread" : parameter.title
        slider.minimumValue = Float(parameter.range.lowerBound)
        slider.maximumValue = Float(parameter.range.upperBound)
        slider.addAction(UIAction { [weak self, weak slider] _ in
            guard let self, let slider else { return }
            setValue(Int(slider.value.rounded()), for: parameter)
        }, for: .valueChanged)
        sliders[parameter] = slider

        let valueLabel = UILabel().textColor(.secondaryLabel)
            .font(.monospacedDigitSystemFont(ofSize: 14, weight: .regular))
        valueLabel.accessibilityIdentifier = "\(parameter.title) value"
        valueLabels[parameter] = valueLabel
        let caption = UIStackView(arrangedSubviews: [UILabel().text(parameter.title), valueLabel])
            .distribution(.equalSpacing)
        return UIStackView(arrangedSubviews: [caption, slider]).axis(.vertical)
    }

    private func setValue(_ value: Int, for parameter: Parameter) {
        let traits = view.traitCollection
        let style = Self.shadowStyle(for: traits)
        if overrides[style]?[parameter] != value {
            overrides[style, default: [:]][parameter] = value
            updateResponsiveShadow()
        }
        updateShadowControls(for: traits)
    }

    private func updateShadowControls(for traits: UITraitCollection) {
        let style = Self.shadowStyle(for: traits)
        for parameter in Parameter.allCases {
            let value = overrides[style]?[parameter] ?? parameter.defaultValue(isDark: style == .dark)
            let formatted = parameter.formatted(value)
            sliders[parameter]?.value = Float(value)
            sliders[parameter]?.accessibilityValue = formatted
            valueLabels[parameter]?.text = formatted
        }
    }

    private func updateResponsiveShadow() {
        responsiveCard.shadow(resolving: { [overrides] traits in
            let style = Self.shadowStyle(for: traits)
            let isDark = style == .dark
            func value(_ parameter: Parameter) -> Int {
                overrides[style]?[parameter] ?? parameter.defaultValue(isDark: isDark)
            }
            return .init(
                radius: Float(value(.radius)),
                color: { _ in isDark ? .white : .black },
                opacity: Float(value(.opacity)) / 100,
                offset: CGSize(width: 0, height: value(.verticalOffset)),
                spread: CGFloat(value(.spread))
            )
        })
    }

    private static func shadowStyle(for traits: UITraitCollection) -> UIUserInterfaceStyle {
        traits.userInterfaceStyle == .dark ? .dark : .light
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
