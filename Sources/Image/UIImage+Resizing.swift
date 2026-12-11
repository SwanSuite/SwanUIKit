//
//  UIImage+Resizing.swift
//  SwanUIKit
//
//  Created by Stanislav Pletnev.
//  Copyright © 2026 Anobisoft. Licensed under the MIT License.
//

import UIKit
import SwanCore

public extension UIImage {

    /// Renders the image at the given size in points. A zero scale uses the image's scale.
    /// Set `opaque` to discard the alpha channel.
    func resized(_ target: CGSize, scale: CGFloat = .zero, opaque: Bool = false) -> UIImage {
        let scale = scale ~? self.scale
        guard target.width.isFinite, target.height.isFinite, scale.isFinite,
              target.width > 0, target.height > 0, scale > 0 else { return self }
        guard size != target || scale != self.scale || opaque else { return self }

        let format = UIGraphicsImageRendererFormat()
        format.scale = scale
        format.opaque = opaque
        return UIGraphicsImageRenderer(size: target, format: format).image { _ in
            draw(in: CGRect(origin: .zero, size: target))
        }
    }

    /// Fits, fills, or stretches the image to the bounding box according to the content mode.
    /// A zero target uses the image's size.
    func scaled(to target: CGSize = .zero, mode: UIView.ContentMode = .scaleAspectFit) -> UIImage {
        let target = target ~? size
        guard size.width > 0, size.height > 0 else { return self }

        switch mode {
        case .scaleAspectFit, .scaleAspectFill:
            let widthRatio = target.width / size.width
            let heightRatio = target.height / size.height
            let ratio = mode == .scaleAspectFit
                ? min(widthRatio, heightRatio)
                : max(widthRatio, heightRatio)
            return resized(CGSize(width: size.width * ratio, height: size.height * ratio))
        case .scaleToFill:
            return resized(target)
        default:
            return resized(CGSize(width: target.height * size.width / size.height, height: target.height))
        }
    }
}
