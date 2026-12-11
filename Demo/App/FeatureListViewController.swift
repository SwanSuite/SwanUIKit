//
//  FeatureListViewController.swift
//  SwanUIKitDemo
//
//  Created by Stanislav Pletnev on 2026-07-19.
//  Copyright © 2026 Anobisoft. Licensed under the MIT License.
//

import UIKit
import SwanUIKit

@MainActor
struct FeatureItem {
    let title: String
    let description: String

    let targetControllerFactory: @MainActor () -> UIViewController
}

@MainActor
public final class FeatureListViewController: UIViewController {

    private let tableView = UITableView(frame: .zero, style: .insetGrouped).autolayout()

    private var dataSource: [FeatureItem] = []

    override public func viewDidLoad() {
        super.viewDidLoad()
        setupCanvas()
        generateFeatureRegistry()
        setupTableView()
    }

    private func setupCanvas() {
        title = "Features"
        view.backgroundColor = .systemGroupedBackground
    }

    private func setupTableView() {
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "FeatureCell")

        tableView.estimatedRowHeight = 70
        tableView.rowHeight = UITableView.automaticDimension

        view.addSubview(tableView)

        [
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ].activate()
    }

    private func generateFeatureRegistry() {
        dataSource = [
            FeatureItem(title: "Padding Geometry", description: "Label, image, and text field insets", targetControllerFactory: PaddingShowcaseViewController.init),
            FeatureItem(title: "Adaptive Shadows", description: "Rounded cards with shadows that respond to appearance", targetControllerFactory: ShadowShowcaseViewController.init),
            FeatureItem(title: "Alerts & Actions", description: "Alerts, action sheets, and localized Cancel", targetControllerFactory: AlertShowcaseViewController.init)
        ]
    }
}

extension FeatureListViewController: UITableViewDataSource {

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return dataSource.count
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "FeatureCell", for: indexPath)
        let item = dataSource[indexPath.row]

        var config = UIListContentConfiguration.subtitleCell()

        config.text = item.title
        config.textProperties.font = .systemFont(ofSize: 16, weight: .semibold)
        config.textProperties.color = .label

        config.secondaryText = item.description
        config.secondaryTextProperties.font = .systemFont(ofSize: 12, weight: .regular)
        config.secondaryTextProperties.color = .secondaryLabel

        cell.contentConfiguration = config
        cell.accessoryType = .disclosureIndicator
        return cell
    }
}

extension FeatureListViewController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        guard indexPath.row < dataSource.count else { return }

        let selectedItem = dataSource[indexPath.row]

        let showcaseVC = selectedItem.targetControllerFactory()
        showcaseVC.navigationItem.largeTitleDisplayMode = .never

        self.navigationController?.pushViewController(showcaseVC, animated: true)
    }
}
