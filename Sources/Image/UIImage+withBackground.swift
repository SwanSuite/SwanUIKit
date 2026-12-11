//
//  UIImage+withBackground.swift
//  SwanUIKit
//
//  Created by Stanislav Pletnev on 2026-07-19.
//  Copyright © 2026 Anobisoft. Licensed under the MIT License.
//

import UIKit
import SwanCore

public extension UIImage {

    /// Centers the image over a solid background. A zero canvas size uses the image size.
    func withSolidBackground(color: UIColor, canvasSize: CGSize = .zero) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.opaque = true
        format.scale = scale
        let canvasSize = canvasSize ~? size

        let renderer = UIGraphicsImageRenderer(size: canvasSize, format: format)
        return renderer.image { context in
            // 1. Render the non-transparent flat solid background color layer
            color.setFill()
            context.fill(CGRect(origin: .zero, size: canvasSize))

            // 2. Mathematically compute symmetrical offset points to position the source vector dead-center
            let originX = (canvasSize.width - size.width) / 2
            let originY = (canvasSize.height - size.height) / 2

            // 3. Bake the final composite image graphics layer pass
            draw(at: CGPoint(x: originX, y: originY))
        }
    }
}
