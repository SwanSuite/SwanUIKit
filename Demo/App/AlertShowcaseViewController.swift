//
//  AlertShowcaseViewController.swift
//  SwanUIKitDemo
//
//  Created by Stanislav Pletnev on 2026-07-19.
//  Copyright © 2026 Anobisoft. Licensed under the MIT License.
//

import UIKit
import SwanUIKit

@MainActor
final class AlertShowcaseViewController: UIViewController {

    private let status = UILabel().text("No action yet").textAlignment(.center)

    override func viewDidLoad() {
        super.viewDidLoad()
        setupCanvas()
        setupControlTriggers()
    }

    private func setupCanvas() {
        title = "Alerts & Actions"
        view.backgroundColor = .systemGroupedBackground
    }

    private func setupControlTriggers() {
        let alertButton = UIButton(configuration: .filled()).autolayout()
        alertButton.configuration?.title = "Present System Alert"
        alertButton.configuration?.baseBackgroundColor = .systemBlue
        alertButton.addAction(UIAction { [weak self] _ in self?.showDemoAlert() }, for: .touchUpInside)

        let sheetButton = UIButton(configuration: .filled()).autolayout()
        sheetButton.configuration?.title = "Present Action Sheet"
        sheetButton.configuration?.baseBackgroundColor = .systemIndigo
        sheetButton.addAction(UIAction { [weak self, weak sheetButton] _ in
            guard let sheetButton else { return }
            self?.showDemoActionSheet(from: sheetButton) }, for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [alertButton, sheetButton, status])
        stack.axis = .vertical
        stack.spacing = 16
        stack.distribution = .fill
        stack.autolayout()

        view.addSubview(stack)

        [
            stack.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24)
        ].activate()
    }

    private func showDemoAlert() {
        let alert = UIAlertController(title: "Confirm Action", message: "Choose Confirm or Cancel.")

        alert.addAction(title: "Confirm", style: .default) { [weak self] _ in
            self?.status.text = "Confirmed"
        }

        alert.addCancel { [weak self] _ in
            self?.status.text = "Cancelled"
        }

        self.present(alert, animated: true)
    }

    private func showDemoActionSheet(from sender: UIButton) {
        let sheet = UIAlertController(title: "Reset Preview", message: "This resets the demo status.", style: .actionSheet)

        sheet.addAction(title: "Reset", style: .destructive) { [weak self] _ in
            self?.status.text = "No action yet"
        }

        sheet.addCancel()
        sheet.popoverPresentationController?.sourceItem = sender

        self.present(sheet, animated: true)
    }
}
