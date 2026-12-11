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

        let transition = DemoTabTransition()
        let tabs = TabBarController(tabBarDelegate: transition.makeDelegate())
        tabs.viewControllers = [
            tab(FeatureListViewController(), title: "Features", icon: "list.bullet"),
            tab(ImageShowcaseViewController(), title: "Images", icon: "photo"),
            tab(ControlsViewController(transition: transition), title: "Controls", icon: "slider.horizontal.3")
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

@MainActor
final class DemoTabTransition {
    enum Style: CaseIterable {
        case slide, cover, remove, parallax, slideFade

        var title: String {
            switch self {
            case .slide: "Slide"
            case .cover: "Cover"
            case .remove: "Remove"
            case .parallax: "Parallax"
            case .slideFade: "Slide & Fade"
            }
        }

        var directions: (previous: TabBarSlideTransitioning.Style, next: TabBarSlideTransitioning.Style) {
            switch self {
            case .slide: (.fromLeftToRight, .fromRightToLeft)
            case .cover: (.coverFromLeft, .coverFromRight)
            case .remove: (.removeToRight, .removeToLeft)
            case .parallax: (.parallaxFromLeft, .parallaxFromRight)
            case .slideFade: (.slideFadeFromLeft, .slideFadeFromRight)
            }
        }
    }

    var style: Style = .slide

    func makeDelegate() -> TabBarDelegate {
        TabBarDelegate(
            toPrev: Animator(transition: self, toNext: false),
            toNext: Animator(transition: self, toNext: true)
        )
    }

    @MainActor
    private final class Animator: NSObject, UIViewControllerAnimatedTransitioning {
        private let transition: DemoTabTransition
        private let toNext: Bool
        private let duration: TimeInterval = 0.35

        init(transition: DemoTabTransition, toNext: Bool) {
            self.transition = transition
            self.toNext = toNext
        }

        func transitionDuration(using transitionContext: UIViewControllerContextTransitioning?) -> TimeInterval {
            duration
        }

        func animateTransition(using transitionContext: UIViewControllerContextTransitioning) {
            let directions = transition.style.directions
            let animator = TabBarSlideTransitioning(toNext ? directions.next : directions.previous, duration: duration)
            animator.animateTransition(using: transitionContext)
        }
    }
}
