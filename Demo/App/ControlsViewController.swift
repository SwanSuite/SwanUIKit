//
//  ControlsViewController.swift
//  SwanUIKitDemo
//
//  Created by Stanislav Pletnev on 2026-07-19.
//  Copyright © 2026 Anobisoft. Licensed under the MIT License.
//

import SwanUIKit
import UIKit

final class ControlsViewController: UIViewController {
    private let spinner = UIActivityIndicatorView(style: .medium)
        .color(.systemIndigo)
        .hidesWhenStopped(true)
    private let progress = UIProgressView()
        .progressTintColor(.systemIndigo)
        .trackTintColor(.systemGray5)
    private let activity = UISwitch().onTintColor(.systemIndigo)

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Controls"
        view.backgroundColor = .systemGroupedBackground

        let appearance = UISegmentedControl(items: ["System", "Light", "Dark"])
        appearance.selectedSegmentIndex = 0
        appearance.addAction(UIAction { [weak appearance, weak self] _ in
            guard let appearance else { return }
            self?.view.window?.overrideUserInterfaceStyle = [
                .unspecified, .light, .dark
            ][appearance.selectedSegmentIndex]
        }, for: .valueChanged)

        activity.accessibilityLabel = "Show activity"
        activity.addAction(UIAction { [weak self] _ in
            guard let self else { return }
            if activity.isOn {
                spinner.startAnimating()
            } else {
                spinner.stopAnimating()
            }
        }, for: .valueChanged)

        let advance = UIButton(configuration: .tinted())
        advance.configuration?.title = "Advance Progress"
        advance.addAction(UIAction { [weak self] _ in
            guard let progress = self?.progress else { return }
            progress.setProgress(progress.progress >= 1 ? 0 : min(1, progress.progress + 0.25), animated: true)
        }, for: .touchUpInside)

        let activityRow = UIStackView()
            .arrangedSubviews([UILabel().text("Show activity"), spinner, activity])
            .axis(.horizontal)
            .alignment(.center)
            .spacing(12)
        let stack = UIStackView().autolayout()
            .arrangedSubviews([UILabel().text("Appearance"), appearance, activityRow, progress, advance])
            .axis(.vertical)
            .spacing(20)
        view.addSubview(stack)

        let guide = view.safeAreaLayoutGuide
        [
            stack.topAnchor.constraint(equalTo: guide.topAnchor, constant: 24),
            stack.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -24)
        ].activate()
    }
}
