//
//  ViewShadowTests.swift
//  SwanUIKit
//
//  Copyright © 2026 Anobisoft. Licensed under the MIT License.
//

import Testing
import UIKit
import SwanUIKit

@MainActor
struct ViewShadowTests {
    @Test
    func interfaceStyleUpdatesTheEntireShadowConfiguration() {
        guard #available(iOS 17.0, tvOS 17.0, *) else { return }

        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 200, height: 200))
        let view = UIView(frame: window.bounds)
        window.addSubview(view)
        window.isHidden = false
        view.layer.cornerRadius = 16
        view.traitOverrides.userInterfaceStyle = .light
        view.updateTraitsIfNeeded()

        var supersededProviderCalls = 0
        view.shadow(resolving: { _ in
            supersededProviderCalls += 1
            return .init()
        })
        view.shadow(resolving: { traits in
            if traits.userInterfaceStyle == .dark {
                return .init(radius: 12, color: { _ in .white }, opacity: 0.25, offset: .zero, spread: 3)
            }
            return .init(radius: 8, color: { _ in .black }, opacity: 0.5, offset: CGSize(width: 0, height: 4))
        })
        let layer = view.shadowLayer
        #expect(layer.shadowRadius == 8)
        #expect(layer.shadowOpacity == 0.5)
        #expect(layer.shadowOffset == CGSize(width: 0, height: 4))
        #expect(layer.shadowColor == UIColor.black.cgColor)
        #expect(layer.shadowPath == UIBezierPath(roundedRect: view.bounds, cornerRadius: 16).cgPath)

        view.traitOverrides.userInterfaceStyle = .dark
        view.updateTraitsIfNeeded()

        #expect(layer.shadowRadius == 12)
        #expect(layer.shadowOpacity == 0.25)
        #expect(layer.shadowOffset == .zero)
        #expect(layer.shadowColor == UIColor.white.cgColor)
        let expandedBounds = view.bounds.insetBy(dx: -3, dy: -3)
        #expect(layer.shadowPath == UIBezierPath(roundedRect: expandedBounds, cornerRadius: 19).cgPath)
        #expect(supersededProviderCalls == 1)

        view.bounds.size = CGSize(width: 120, height: 80)
        view.setNeedsLayout()
        view.layoutIfNeeded()
        #expect(layer.shadowPath?.boundingBox == CGRect(x: -3, y: -3, width: 126, height: 86))
    }

    @Test
    func movingAViewBetweenParentsPreservesItsShadow() {
        guard #available(iOS 17.0, tvOS 17.0, *) else { return }

        let firstParent = UIView()
        let secondParent = UIView()
        let view = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
            .shadow(radius: 8, opacity: 0.5)
        let shadowLayer = view.shadowLayer

        firstParent.addSubview(view)
        view.setNeedsLayout()
        view.layoutIfNeeded()
        #expect(shadowLayer.superlayer === firstParent.layer)

        view.removeFromSuperview()
        #expect(shadowLayer.superlayer == nil)

        secondParent.addSubview(view)
        view.setNeedsLayout()
        view.layoutIfNeeded()
        #expect(view.shadowLayer === shadowLayer)
        #expect(shadowLayer.superlayer === secondParent.layer)
        #expect(shadowLayer.shadowRadius == 8)
        #expect(shadowLayer.shadowOpacity == 0.5)
    }
}
