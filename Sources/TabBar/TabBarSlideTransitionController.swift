//
//  TabBarSlideTransitionController.swift
//  SwanUIKit
//
//  Created by Stanislav Pletnev on 2026-07-16.
//  Copyright © 2026 Anobisoft. Licensed under the MIT License.
//

import UIKit

public typealias TabBarDelegate = TabBarTransitionControllerDelegate

/// A declarative registry containing pre-configured, MainActor-isolated `UITabBarControllerDelegate` presentation behaviors.
@MainActor
public extension TabBarDelegate {

    /// A slide transition where the outgoing view controller is removed smoothly to the margins, revealing the incoming view.
    static func removeSlideTransition() -> TabBarDelegate {
        TabBarTransitionControllerDelegate(slide: .init(.removeToRight), .init(.removeToLeft))
    }

    /// A bidirectional cinematic slide transition where view controllers slide parallel to each other simulating page navigation.
    static func moveSlideTransition() -> TabBarDelegate {
        TabBarTransitionControllerDelegate(slide: .init(.fromLeftToRight), .init(.fromRightToLeft))
    }

    /// A stacking slide transition where the incoming view controller slides on top of the current layout boundary.
    static func coverSlideTransition() -> TabBarDelegate {
        TabBarTransitionControllerDelegate(slide: .init(.coverFromLeft), .init(.coverFromRight))
    }

    /// Slides the incoming tab by one viewport width and the outgoing tab by a quarter of that width.
    static func parallaxTransition() -> TabBarDelegate {
        TabBarTransitionControllerDelegate(slide: .init(.parallaxFromLeft), .init(.parallaxFromRight))
    }

    /// Crossfades between tabs as the incoming view moves 24 points and the outgoing view moves 12 points.
    static func slideFadeTransition() -> TabBarDelegate {
        TabBarTransitionControllerDelegate(slide: .init(.slideFadeFromLeft), .init(.slideFadeFromRight))
    }
}

@MainActor
public extension TabBarDelegate {

    /// Convenience initializer to synthesize a tab bar animator using clean directional parameters.
    /// - Parameters:
    ///   - toPrev: The transition applied when navigating backward (to an index lower than the active index).
    ///   - toNext: The transition applied when navigating forward (to an index higher than the active index).
    convenience init(slide toPrev: TabBarSlideTransitioning, _ toNext: TabBarSlideTransitioning) {
        self.init(toPrev: toPrev, toNext: toNext)
    }
}

/// A MainActor-isolated coordinator acting as a `UITabBarControllerDelegate` to intercept and dynamically inject targeted transition animators.
@MainActor
public class TabBarTransitionControllerDelegate: NSObject {

    private let toNext: UIViewControllerAnimatedTransitioning
    private let toPrev: UIViewControllerAnimatedTransitioning

    var interactionController: UIPercentDrivenInteractiveTransition?

    /// Initializes a tab bar animation coordinator context.
    /// - Parameters:
    ///   - toPrev: Animator bound to leftward backward strides.
    ///   - toNext: Animator bound to rightward forward strides.
    public init(toPrev: UIViewControllerAnimatedTransitioning, toNext: UIViewControllerAnimatedTransitioning) {
        self.toPrev = toPrev
        self.toNext = toNext
    }
}

// MARK: - UITabBarControllerDelegate Conformance

extension TabBarDelegate: UITabBarControllerDelegate {

    public func tabBarController(
        _ tabBarController: UITabBarController,
        animationControllerForTransitionFrom fromVC: UIViewController,
        to toVC: UIViewController
    ) -> UIViewControllerAnimatedTransitioning? {

        guard
            let viewControllers = tabBarController.viewControllers, viewControllers.count >= 2,
            let fromIndex = viewControllers.firstIndex(of: fromVC),
            let toIndex = viewControllers.firstIndex(of: toVC)
        else { return nil }

        return toIndex > fromIndex ? toNext : toPrev
    }

    public func tabBarController(
        _ tabBarController: UITabBarController,
        interactionControllerFor animationController: UIViewControllerAnimatedTransitioning
    ) -> UIViewControllerInteractiveTransitioning? {
        return interactionController
    }
}

/// A highly customizable, MainActor-isolated slide transitions animator implementation executing transactional view controller frame mutations.
@MainActor
public class TabBarSlideTransitioning: NSObject {

    /// The structural motion behaviors supported by the animator instance.
    public enum Style {
        case removeToLeft
        case removeToRight
        case fromRightToLeft
        case fromLeftToRight
        case coverFromLeft
        case coverFromRight
        case parallaxFromLeft
        case parallaxFromRight
        case slideFadeFromLeft
        case slideFadeFromRight
    }

    private let style: Style
    private static let slideFadeIncomingDistance: CGFloat = 24
    private static let slideFadeOutgoingDistance: CGFloat = 12

    /// The geometric baseline time duration of the view layout keyframe interpolation sequence. Defaults to 0.35s.
    public var duration: TimeInterval

    /// Instantiates a specialized viewport slide transition configuration layout profile.
    /// - Parameters:
    ///   - style: The visual frame manipulation motion style case rule.
    ///   - duration: The duration metrics context window. Defaults to 0.35.
    public required init(_ style: Style, duration: TimeInterval = 0.35) {
        self.style = style
        self.duration = duration
    }
}

// MARK: - UIViewControllerAnimatedTransitioning Conformance

extension TabBarSlideTransitioning: UIViewControllerAnimatedTransitioning {

    public func transitionDuration(
        using transitionContext: UIViewControllerContextTransitioning?
    ) -> TimeInterval {
        return duration
    }

    public func animateTransition(
        using transitionContext: UIViewControllerContextTransitioning
    ) {
        guard
            let fromVC = transitionContext.viewController(forKey: .from),
            let toVC = transitionContext.viewController(forKey: .to)
        else {
            transitionContext.completeTransition(false)
            return
        }

        let outgoingFrame = fromVC.view.frame
        let incomingFrame = toVC.view.frame
        let outgoingAlpha = fromVC.view.alpha
        let incomingAlpha = toVC.view.alpha
        let targetFrame = transitionContext.initialFrame(for: fromVC)
        var lFrame = targetFrame
        lFrame.origin.x -= targetFrame.width
        var rFrame = targetFrame
        rFrame.origin.x += targetFrame.width

        switch style {
        case .removeToLeft, .removeToRight:
            toVC.view.frame = targetFrame
        case .fromRightToLeft, .coverFromRight, .parallaxFromRight:
            toVC.view.frame = rFrame
        case .fromLeftToRight, .coverFromLeft, .parallaxFromLeft:
            toVC.view.frame = lFrame
        case .slideFadeFromLeft, .slideFadeFromRight:
            let distance = Self.slideFadeIncomingDistance
            let offset = style == .slideFadeFromLeft ? -distance : distance
            toVC.view.frame = targetFrame.offsetBy(dx: offset, dy: 0)
            toVC.view.alpha = 0
        }

        switch style {
        case .coverFromRight, .coverFromLeft, .parallaxFromLeft, .parallaxFromRight,
             .slideFadeFromLeft, .slideFadeFromRight:
            transitionContext.containerView.addSubview(toVC.view)
        default:
            transitionContext.containerView.insertSubview(toVC.view, at: 0)
        }

        let animations = {
            switch self.style {
            case .removeToLeft:
                fromVC.view.frame = lFrame
            case .removeToRight:
                fromVC.view.frame = rFrame
            case .fromRightToLeft:
                fromVC.view.frame = lFrame
                toVC.view.frame = targetFrame
            case .fromLeftToRight:
                fromVC.view.frame = rFrame
                toVC.view.frame = targetFrame
            case .coverFromLeft, .coverFromRight:
                toVC.view.frame = targetFrame
            case .parallaxFromLeft:
                fromVC.view.frame = targetFrame.offsetBy(dx: targetFrame.width / 4, dy: 0)
                toVC.view.frame = targetFrame
            case .parallaxFromRight:
                fromVC.view.frame = targetFrame.offsetBy(dx: -targetFrame.width / 4, dy: 0)
                toVC.view.frame = targetFrame
            case .slideFadeFromLeft, .slideFadeFromRight:
                let distance = Self.slideFadeOutgoingDistance
                let offset = self.style == .slideFadeFromLeft ? distance : -distance
                fromVC.view.frame = targetFrame.offsetBy(dx: offset, dy: 0)
                toVC.view.frame = targetFrame
                fromVC.view.alpha = 0
                toVC.view.alpha = incomingAlpha
            }
        }

        UIView.animate(withDuration: duration, animations: animations) { _ in
            let didComplete = !transitionContext.transitionWasCancelled
            if didComplete {
                fromVC.view.removeFromSuperview()
            } else {
                toVC.view.removeFromSuperview()
            }
            switch self.style {
            case .slideFadeFromLeft, .slideFadeFromRight:
                fromVC.view.alpha = outgoingAlpha
                toVC.view.alpha = incomingAlpha
                fallthrough
            case .parallaxFromLeft, .parallaxFromRight:
                fromVC.view.frame = outgoingFrame
                if !didComplete {
                    toVC.view.frame = incomingFrame
                }
            default:
                break
            }
            transitionContext.completeTransition(didComplete)
        }
    }
}
