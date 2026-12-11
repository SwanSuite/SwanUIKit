//
//  AppDelegate.swift
//  SwanUIKitDemo
//
//  Created by Stanislav Pletnev on 2026-07-19.
//  Copyright © 2026 Anobisoft. Licensed under the MIT License.
//

import SwanUIKit
import UIKit

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        configurationForConnecting connectingSceneSession: UISceneSession,
        options: UIScene.ConnectionOptions
    ) -> UISceneConfiguration {
        let configuration = UISceneConfiguration(name: nil, sessionRole: connectingSceneSession.role)
        configuration.delegateClass = SceneDelegate.self
        return configuration
    }
}

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options: UIScene.ConnectionOptions) {
        guard let scene = scene as? UIWindowScene else { return }

        if ProcessInfo.processInfo.arguments.contains("--test-root-container-layout") {
            let child = UIViewController()
            let content = UIView(frame: CGRect(x: 0, y: 0, width: 120, height: 160))
            content.backgroundColor = .systemBackground
            content.isAccessibilityElement = true
            content.accessibilityIdentifier = "root-container-content"
            content.accessibilityLabel = "Root container content"
            child.view = content
            window = RootContainer(embedded: child)
                .makeKeyAndVisibleWindow(windowScene: scene, session: session)
            return
        }

        UITextField.appearance { $0.textRectInsets(.init(top: 4, left: 16, bottom: 4, right: 16)) }
        StatusConsoleLabel.appearance {
            $0.numberOfLines(0)
                .font(.monospacedSystemFont(ofSize: 12, weight: .regular))
                .backgroundColor(.secondarySystemGroupedBackground)
                .contentInsets(all: 12)
                .cornerRadius(12)
                .clipsToBounds(true)
        }

        let tabs = TabBarController()
        tabs.viewControllers = [
            tab(FeatureListViewController(), title: "Features", icon: "list.bullet"),
            tab(ImageShowcaseViewController(), title: "Images", icon: "photo"),
            tab(ControlsViewController(), title: "Controls", icon: "slider.horizontal.3")
        ]
        let root = RootContainer(embedded: tabs)
        window = root.makeKeyAndVisibleWindow(windowScene: scene, session: session)
    }

    private func tab(_ controller: UIViewController, title: String, icon: String) -> UINavigationController {
        let navigation = UINavigationController(rootViewController: controller)
        navigation.tabBarItem = UITabBarItem(title: title, image: UIImage(systemName: icon), tag: 0)
        return navigation
    }
}
