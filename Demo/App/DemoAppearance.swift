//
//  DemoAppearance.swift
//  SwanUIKitDemo
//
//  Created by Stanislav Pletnev on 2026-07-19.
//  Copyright © 2026 Anobisoft. Licensed under the MIT License.
//

import SwanUIKit
import UIKit

@MainActor
enum DemoAppearance {
    static func configure() {
        UITextField.appearance { $0.textRectInsets(.init(top: 4, left: 16, bottom: 4, right: 16)) }
        StatusConsoleLabel.appearance {
            $0.numberOfLines(0)
                .font(.monospacedSystemFont(ofSize: 12, weight: .regular))
                .backgroundColor(.secondarySystemGroupedBackground)
                .contentInsets(all: 12)
                .cornerRadius(12)
                .clipsToBounds(true)
        }
    }
}
