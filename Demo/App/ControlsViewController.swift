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
    private let transition: DemoTabTransition
    private let spinner = UIActivityIndicatorView(style: .medium)
        .color(.systemIndigo)
        .hidesWhenStopped(true)
    private let progress = UIProgressView()
        .progressTintColor(.systemIndigo)
        .trackTintColor(.systemGray5)
    private let activity = UISwitch().onTintColor(.systemIndigo)

    init(transition: DemoTabTransition) {
        self.transition = transition
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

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

        let transitionControl = UIButton(configuration: .tinted())
        transitionControl.accessibilityLabel = "Tab transition"
        transitionControl.accessibilityValue = transition.style.title
        transitionControl.showsMenuAsPrimaryAction = true
        transitionControl.changesSelectionAsPrimaryAction = true
        transitionControl.menu = UIMenu(options: .singleSelection, children: DemoTabTransition.Style.allCases.map { style in
            UIAction(title: style.title, state: style == transition.style ? .on : .off) { [weak transition, weak transitionControl] _ in
                transition?.style = style
                transitionControl?.accessibilityValue = style.title
            }
        })

        let transitionSettings = UIStackView()
            .arrangedSubviews([
                UILabel().text("Tab transition"),
                transitionControl,
                UILabel().text("Tap a tab or swipe in from the screen edge to try it.")
                    .textColor(.secondaryLabel)
                    .font(.preferredFont(forTextStyle: .footnote))
                    .numberOfLines(0)
            ])
            .axis(.vertical)
            .spacing(8)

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
            .arrangedSubviews([UILabel().text("Appearance"), appearance, transitionSettings, activityRow, progress, advance])
            .axis(.vertical)
            .spacing(20)
        let scrollView = UIScrollView().autolayout()
        view.addSubview(scrollView)
        scrollView.addSubview(stack)

        let guide = view.safeAreaLayoutGuide
        [
            scrollView.topAnchor.constraint(equalTo: guide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: guide.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: guide.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: guide.bottomAnchor),
            stack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 24),
            stack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -24),
            stack.leadingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.trailingAnchor, constant: -24)
        ].activate()
    }
}
