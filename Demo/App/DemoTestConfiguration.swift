//
//  DemoTestConfiguration.swift
//  SwanUIKitDemo
//
//  Created by Stanislav Pletnev on 2026-07-19.
//  Copyright © 2026 Anobisoft. Licensed under the MIT License.
//

import SwanUIKit
import UIKit

@MainActor
enum DemoTestConfiguration {
    static func makeRootContainer() -> RootContainer? {
        guard ProcessInfo.processInfo.arguments.contains("--test-root-container-layout") else {
            return nil
        }

        let child = UIViewController()
        let content = UIView(frame: CGRect(x: 0, y: 0, width: 120, height: 160))
        content.backgroundColor = .systemBackground
        content.isAccessibilityElement = true
        content.accessibilityIdentifier = "root-container-content"
        content.accessibilityLabel = "Root container content"
        child.view = content
        return RootContainer(embedded: child)
    }
}
