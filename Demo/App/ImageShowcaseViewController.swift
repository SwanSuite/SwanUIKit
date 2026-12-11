//
//  ImageShowcaseViewController.swift
//  SwanUIKitDemo
//
//  Created by Stanislav Pletnev on 2026-07-19.
//  Copyright © 2026 Anobisoft. Licensed under the MIT License.
//

import SwanUIKit
import UIKit

final class ImageShowcaseViewController: UIViewController {
    private let targetSize = CGSize(width: 240, height: 128)
    private let sample = UIImage(systemName: "mountain.2.fill", withConfiguration: UIImage.SymbolConfiguration(pointSize: 64))?
        .withTintColor(.systemIndigo, renderingMode: .alwaysOriginal)
    private let preview = UIImageView()
        .contentMode(.center)
        .cornerRadius(12)
        .clipsToBounds(true)
    private let modes = UISegmentedControl(items: ["Fit", "Fill", "Stretch"])
    private let background = UISwitch().onTintColor(.systemIndigo)
    private let dimensions = UILabel()
        .font(.monospacedDigitSystemFont(ofSize: 14, weight: .regular))
        .textColor(.secondaryLabel)
        .textAlignment(.center)

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Image Processing"
        view.backgroundColor = .systemGroupedBackground

        preview.backgroundColor = .secondarySystemGroupedBackground
        preview.isAccessibilityElement = true
        preview.accessibilityTraits = .image
        preview.accessibilityLabel = "Processed image"
        preview.heightAnchor.constraint(equalToConstant: targetSize.height).isActive = true

        modes.selectedSegmentIndex = 0
        modes.accessibilityLabel = "Scaling mode"
        background.accessibilityLabel = "Solid background"

        for control in [modes, background] as [UIControl] {
            control.addAction(UIAction { [weak self] _ in
                self?.updatePreview()
            }, for: .valueChanged)
        }

        let backgroundRow = UIStackView()
            .arrangedSubviews([UILabel().text("Solid background"), background])
            .axis(.horizontal)
            .alignment(.center)

        let pixel = UIImageView(image: UIImage.Pixel.makeImage(.systemIndigo))
            .contentMode(.scaleToFill)
            .cornerRadius(4)
            .clipsToBounds(true)
        pixel.widthAnchor.constraint(equalToConstant: 16).isActive = true
        pixel.heightAnchor.constraint(equalTo: pixel.widthAnchor).isActive = true
        let pixelRow = UIStackView()
            .arrangedSubviews([pixel, UILabel().text("Color swatch from UIImage.Pixel")])
            .alignment(.center)
            .spacing(8)

        let stack = UIStackView().autolayout()
            .arrangedSubviews([modes, preview, dimensions, backgroundRow, pixelRow])
            .axis(.vertical)
            .spacing(16)
        view.addSubview(stack)

        let guide = view.safeAreaLayoutGuide
        [
            stack.topAnchor.constraint(equalTo: guide.topAnchor, constant: 24),
            stack.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -24)
        ].activate()

        updatePreview()
    }

    private func updatePreview() {
        let image: UIImage?
        switch modes.selectedSegmentIndex {
        case 1:
            image = sample?.scaled(to: targetSize, mode: .scaleAspectFill)
        case 2:
            image = sample?.resized(targetSize)
        default:
            image = sample?.scaled(to: targetSize)
        }

        let result = background.isOn
            ? image?.withSolidBackground(color: .systemYellow)
            : image
        preview.image = result

        if let size = result?.size {
            dimensions.text = "\(Int(size.width.rounded())) × \(Int(size.height.rounded())) pt"
        }
        preview.accessibilityValue = background.isOn ? "Solid background" : "Transparent background"
    }
}
