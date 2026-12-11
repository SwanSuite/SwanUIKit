//
//  UIImage+Pixel.swift
//  SwanUIKit
//
//  Created by Stanislav Pletnev on 2026-07-16.
//  Copyright © 2026 Anobisoft. Licensed under the MIT License.
//

import UIKit
import SwanCore

public extension UIImage {

    /// A dedicated structural namespace separating dynamic single-pixel rendering assets from general image instances.
    enum Pixel {}
}

@MainActor
public extension UIImage.Pixel {

    private static let cache = Cache<UIColor, UIImage>()

    /// Configures memory thresholds and retention boundaries for the internal dynamic pixel cache engine.
    ///
    /// Since 1x1 pixels occupy a negligible RAM footprint (~4 bytes per node), custom allocation boundaries
    /// should be specified explicitly based on target application runtime requirements.
    ///
    /// - Parameters:
    ///   - countLimit: The maximum number of distinct colored pixels to secure inside memory.
    ///   - totalCostLimit: The maximum integrated byte cost weight allowed before eviction.
    static func configureCache(countLimit: Int = 0, totalCostLimit: Int = 0) {
        cache.countLimit = countLimit
        cache.totalCostLimit = totalCostLimit
    }

    /// Returns a solid 1×1 point image filled with the color resolved for `traits`.
    /// Pass a view's `traitCollection` to match its appearance. Images are cached by resolved color.
    static func makeImage(_ color: UIColor, traits: UITraitCollection = .current) -> UIImage {
        let resolvedColor = color.resolvedColor(with: traits)
        if let cached = cache[resolvedColor] {
            return cached
        }

        let size = CGSize(width: 1.0, height: 1.0)
        let rect = CGRect(origin: .zero, size: size)

        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { rendererContext in
            let context = rendererContext.cgContext
            context.setFillColor(resolvedColor.cgColor)
            context.fill(rect)
        }

        cache[resolvedColor] = image
        return image
    }
}
