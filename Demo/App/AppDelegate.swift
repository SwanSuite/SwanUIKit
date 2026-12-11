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

        if let root = DemoTestConfiguration.makeRootContainer() {
            window = root.makeKeyAndVisibleWindow(windowScene: scene, session: session)
            return
        }

        DemoAppearance.configure()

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
