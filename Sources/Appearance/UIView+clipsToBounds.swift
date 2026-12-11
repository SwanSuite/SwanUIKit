//
//  UIView+clipsToBounds.swift
//  SwanUIKit
//
//  Created by Stanislav Pletnev on 2026-07-19.
//  Copyright © 2026 Anobisoft. Licensed under the MIT License.
//

import UIKit

@MainActor
public extension UIView {

    /// Exposes UIKit's `clipsToBounds` property to `UIAppearance`.
    ///
    /// ```swift
    /// StatusConsoleLabel.appearance { proxy in
    ///     proxy._clipsToBounds = true
    /// }
    /// ```
    @IBInspectable
    @objc dynamic var _clipsToBounds: Bool {
        get { clipsToBounds }
        set { clipsToBounds = newValue }
    }
}
