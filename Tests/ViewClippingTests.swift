//
//  ViewClippingTests.swift
//  SwanUIKit
//
//  Copyright © 2026 Anobisoft. Licensed under the MIT License.
//

import Testing
import UIKit
import SwanUIKit

@MainActor
struct ViewClippingTests {
    @Test
    func appearanceAppliesClippingWhenAViewEntersAWindow() {
        AppearanceLabel.appearance { $0.clipsToBounds(true) }

        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 200, height: 200))
        let label = AppearanceLabel(frame: window.bounds)
        #expect(!label.receivedClippingEnable)

        window.addSubview(label)
        window.isHidden = false
        window.layoutIfNeeded()
        label.layoutIfNeeded()

        #expect(label.receivedClippingEnable)
        #expect(label.clipsToBounds)
    }

    @Test
    func appearanceAppliesClippingToAnExistingShadowCardInAStack() {
        guard #available(iOS 17.0, tvOS 17.0, *) else { return }

        let card = AppearanceCard().shadow()
        AppearanceCard.appearance { $0.cornerRadius(16).clipsToBounds(true) }
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 200, height: 200))
        let stack = UIStackView(arrangedSubviews: [card])
        stack.frame = window.bounds
        window.addSubview(stack)
        window.isHidden = false
        window.layoutIfNeeded()
        card.setNeedsLayout()
        card.layoutIfNeeded()

        #expect(card.cornerRadius == 16)
        #expect(card.clipsToBounds)
        #expect(card.shadowLayer.superlayer === stack.layer)
    }

    @Test
    func layoutPreservesDirectClippingAssignmentsAfterChaining() {
        let view = UIView().clipsToBounds(true)
        #expect(view.clipsToBounds)

        view.clipsToBounds = false
        view.setNeedsLayout()
        view.layoutIfNeeded()

        #expect(!view.clipsToBounds)
        #expect(!view._clipsToBounds)
    }

    private final class AppearanceLabel: UILabel {
        private(set) var receivedClippingEnable = false

        override var clipsToBounds: Bool {
            didSet { receivedClippingEnable = receivedClippingEnable || clipsToBounds }
        }
    }

    private final class AppearanceCard: UIView {}
}
