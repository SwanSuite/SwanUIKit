//
//  TabBarControllerTests.swift
//  SwanUIKit
//
//  Created by Stanislav Pletnev.
//  Copyright © 2026 Anobisoft. Licensed under the MIT License.
//

import Testing
import UIKit
import SwanUIKit

@MainActor
struct TabBarControllerTests {
    @Test
    func defaultControllersUseDistinctTransitionDelegates() {
        let first = TabBarController()
        let second = TabBarController()
        let firstDelegate = first.delegate as? TabBarDelegate
        let secondDelegate = second.delegate as? TabBarDelegate

        #expect(firstDelegate != nil)
        #expect(secondDelegate != nil)
        #expect(firstDelegate !== secondDelegate)
    }

    @Test(arguments: [true, false])
    func parallaxRestoresViewFramesAfterCompletion(cancelled: Bool) async throws {
        try await checkTransition(.parallaxTransition(), cancelled: cancelled)
    }

    @Test(arguments: [true, false])
    func slideFadeRestoresViewFramesAndOpacityAfterCompletion(cancelled: Bool) async throws {
        try await checkTransition(.slideFadeTransition(), cancelled: cancelled)
    }

    private func checkTransition(_ delegate: TabBarDelegate, cancelled: Bool) async throws {
        let context = TabTransitionContext(cancelled: cancelled)
        let controller = UITabBarController()
        controller.viewControllers = [context.outgoing, context.incoming]

        let outgoingFrame = context.outgoing.view.frame
        let incomingFrame = context.incoming.view.frame
        context.outgoing.view.alpha = 0.75
        context.incoming.view.alpha = 0.5
        let animator = try #require(
            delegate.tabBarController(
                controller, animationControllerForTransitionFrom: context.outgoing, to: context.incoming
            )
        )
        let completed = await withCheckedContinuation { continuation in
            context.onCompletion = { continuation.resume(returning: $0) }
            animator.animateTransition(using: context)
        }

        #expect(completed == !cancelled)
        #expect(context.outgoing.view.frame == outgoingFrame)
        #expect((context.outgoing.view.superview != nil) == cancelled)
        #expect((context.incoming.view.superview != nil) == !cancelled)
        #expect(context.incoming.view.frame == (cancelled ? incomingFrame : outgoingFrame))
        #expect(context.outgoing.view.alpha == 0.75)
        #expect(context.incoming.view.alpha == 0.5)
    }
}

@MainActor
private final class TabTransitionContext: NSObject, UIViewControllerContextTransitioning {
    let containerView = UIView(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
    let outgoing = UIViewController()
    let incoming = UIViewController()
    let transitionWasCancelled: Bool
    let isAnimated = true
    let isInteractive = true
    let presentationStyle = UIModalPresentationStyle.none
    let targetTransform = CGAffineTransform.identity
    var onCompletion: ((Bool) -> Void)?

    init(cancelled: Bool) {
        transitionWasCancelled = cancelled
        super.init()
        outgoing.view = UIView(frame: containerView.bounds)
        incoming.view = UIView(frame: .zero)
        containerView.addSubview(outgoing.view)
    }

    func updateInteractiveTransition(_ percentComplete: CGFloat) {}
    func finishInteractiveTransition() {}
    func cancelInteractiveTransition() {}
    func pauseInteractiveTransition() {}

    func completeTransition(_ didComplete: Bool) {
        onCompletion?(didComplete)
    }

    func viewController(forKey key: UITransitionContextViewControllerKey) -> UIViewController? {
        key == .from ? outgoing : incoming
    }

    func view(forKey key: UITransitionContextViewKey) -> UIView? {
        key == .from ? outgoing.view : incoming.view
    }

    func initialFrame(for viewController: UIViewController) -> CGRect {
        viewController.view.frame
    }

    func finalFrame(for viewController: UIViewController) -> CGRect {
        containerView.bounds
    }
}
